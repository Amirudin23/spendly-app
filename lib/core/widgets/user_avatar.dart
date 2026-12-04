import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.displayName,
    this.photoBase64,
    this.photoUrl,
    this.radius = 32,
    super.key,
  });

  final String displayName;
  final String? photoBase64;
  final String? photoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final profileImage = _profileImage;
    final fallbackImage = _networkImage;
    final initial = displayName.trim().isEmpty
        ? '?'
        : displayName.trim().characters.first.toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundImage: profileImage ?? fallbackImage,
      child: profileImage == null && fallbackImage == null
          ? Text(initial)
          : null,
    );
  }

  ImageProvider<Object>? get _profileImage {
    final encoded = photoBase64;
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final bytes = base64Decode(encoded);
      return MemoryImage(Uint8List.fromList(bytes));
    } on FormatException {
      return null;
    }
  }

  ImageProvider<Object>? get _networkImage {
    final url = photoUrl;
    if (url == null || url.isEmpty) return null;
    return NetworkImage(url);
  }
}
