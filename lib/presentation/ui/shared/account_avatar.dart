import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../domain/entities/session_user.dart';

class AccountAvatar extends StatelessWidget {
  const AccountAvatar({
    super.key,
    required this.user,
    this.localPhoto,
    this.radius = 20,
  });

  final SessionUser user;
  final Uint8List? localPhoto;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = Center(
      child: Icon(
        Icons.person_outline,
        color: colors.onPrimaryContainer,
        size: radius * 1.2,
      ),
    );
    final photoUri = Uri.tryParse(user.photo);
    final defaultPhoto =
        photoUri != null &&
            photoUri.scheme == 'https' &&
            photoUri.host.isNotEmpty
        ? Image.network(
            photoUri.toString(),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
            excludeFromSemantics: true,
          )
        : placeholder;
    final selected = localPhoto;

    return SizedBox.square(
      dimension: radius * 2,
      child: ClipOval(
        child: ColoredBox(
          color: colors.primaryContainer,
          child: selected == null
              ? defaultPhoto
              : Image.memory(
                  selected,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => defaultPhoto,
                  excludeFromSemantics: true,
                ),
        ),
      ),
    );
  }
}
