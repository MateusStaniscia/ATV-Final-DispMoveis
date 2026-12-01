import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoService {
  static const _pendingUidKey = 'pending_profile_photo_uid';
  static const _avatarSize = 320;
  static const _maxInputBytes = 20 * 1024 * 1024;

  final SharedPreferences _preferences;
  final ImagePicker _picker;

  ProfilePhotoService(this._preferences, {ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  String _photoKey(String uid) => 'profile_photo_$uid';
  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Uint8List? read(String uid) {
    final stored = _preferences.getString(_photoKey(uid));
    if (stored == null || stored.isEmpty) return null;
    try {
      return base64Decode(stored);
    } on FormatException {
      return null;
    }
  }

  Future<bool> choose(String uid) async {
    if (_isAndroid) {
      if (!await _preferences.setString(_pendingUidKey, uid)) {
        throw StateError('Não foi possível iniciar a seleção da foto.');
      }
    }
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 82,
        requestFullMetadata: false,
      );
      if (photo == null) return false;
      await _save(uid, photo);
      return true;
    } finally {
      if (_isAndroid) await _preferences.remove(_pendingUidKey);
    }
  }

  Future<void> remove(String uid) async {
    if (!await _preferences.remove(_photoKey(uid))) {
      throw StateError('Não foi possível remover a foto.');
    }
  }

  // O Android pode reiniciar o app enquanto o seletor está aberto. O resultado
  // pertence à conta que iniciou a operação, mesmo se a sessão tiver mudado.
  Future<void> recoverInterruptedSelection() async {
    if (!_isAndroid) return;
    final uid = _preferences.getString(_pendingUidKey);
    if (uid == null) return;
    try {
      final recovered = await _picker.retrieveLostData();
      final files = recovered.files;
      if (files != null && files.isNotEmpty) await _save(uid, files.first);
    } finally {
      await _preferences.remove(_pendingUidKey);
    }
  }

  Future<void> _save(String uid, XFile file) async {
    final length = await file.length();
    if (length > _maxInputBytes) {
      throw const FormatException('A foto é muito grande. Escolha outra.');
    }
    final bytes = await _avatarBytes(await file.readAsBytes());
    if (!await _preferences.setString(_photoKey(uid), base64Encode(bytes))) {
      throw StateError('Não foi possível guardar a foto.');
    }
  }

  Future<Uint8List> _avatarBytes(Uint8List input) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(input);
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (width, height) {
          final scale = math.min(1.0, _avatarSize / math.max(width, height));
          return ui.TargetImageSize(
            width: math.max(1, (width * scale).round()),
            height: math.max(1, (height * scale).round()),
          );
        },
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final data = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (data == null) throw StateError('A imagem está vazia.');
          return data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (_) {
      throw const FormatException(
        'Não foi possível abrir esta imagem. Escolha outra foto.',
      );
    }
  }
}
