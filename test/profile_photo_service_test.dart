import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:piramid_game/data/services/profile_photo_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _GalleryPicker extends Fake implements ImagePicker {
  XFile? selection;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    expect(source, ImageSource.gallery);
    return selection;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );
  late SharedPreferences preferences;
  late _GalleryPicker picker;
  late ProfilePhotoService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    picker = _GalleryPicker()
      ..selection = XFile.fromData(png, name: 'foto.png', length: png.length);
    service = ProfilePhotoService(preferences, picker: picker);
  });

  test(
    'a foto continua disponível localmente apenas para a conta que a escolheu',
    () async {
      expect(await service.choose('alice'), isTrue);
      final stored = service.read('alice')!;
      expect(stored, isNotEmpty);
      await preferences.reload();

      final restored = ProfilePhotoService(preferences);
      expect(restored.read('alice'), orderedEquals(stored));
      expect(restored.read('bob'), isNull);
    },
  );

  test('cancelar a galeria mantém a foto anterior', () async {
    await service.choose('alice');
    final previous = service.read('alice')!;
    picker.selection = null;

    expect(await service.choose('alice'), isFalse);
    expect(service.read('alice'), orderedEquals(previous));
  });

  test('uma imagem inválida mantém a foto anterior', () async {
    await service.choose('alice');
    final previous = service.read('alice')!;
    final invalid = Uint8List.fromList([1, 2, 3]);
    picker.selection = XFile.fromData(
      invalid,
      name: 'invalida.png',
      length: invalid.length,
    );

    await expectLater(service.choose('alice'), throwsFormatException);
    expect(service.read('alice'), orderedEquals(previous));
  });

  test(
    'remover a foto local libera a foto padrão sem afetar outra conta',
    () async {
      await service.choose('alice');
      await service.choose('bob');
      final bobPhoto = service.read('bob')!;

      await service.remove('alice');
      await preferences.reload();

      expect(service.read('alice'), isNull);
      expect(service.read('bob'), orderedEquals(bobPhoto));
    },
  );
}
