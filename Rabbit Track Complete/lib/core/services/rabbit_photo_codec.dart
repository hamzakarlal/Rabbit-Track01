import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Keeps photos small enough to fit alongside rabbit fields in Firestore.
String encodeRabbitPhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Unsupported image.');
  var image = img.bakeOrientation(decoded);
  if (image.width > 900 || image.height > 900) {
    image = img.copyResize(image,
      width: image.width >= image.height ? 900 : null,
      height: image.height > image.width ? 900 : null,
    );
  }
  for (var quality = 80; quality >= 35; quality -= 15) {
    final jpeg = img.encodeJpg(image, quality: quality);
    if (jpeg.length <= 220000) {
      return 'data:image/jpeg;base64,${base64Encode(jpeg)}';
    }
  }
  image = img.copyResize(image, width: image.width > image.height ? 500 : null,
    height: image.height >= image.width ? 500 : null);
  final jpeg = img.encodeJpg(image, quality: 55);
  if (jpeg.length > 220000) throw const FormatException('Photo is too large.');
  return 'data:image/jpeg;base64,${base64Encode(jpeg)}';
}

Uint8List? decodeRabbitPhoto(String? value) {
  const prefix = 'data:image/jpeg;base64,';
  if (value == null || !value.startsWith(prefix)) return null;
  try {
    return base64Decode(value.substring(prefix.length));
  } on FormatException {
    return null;
  }
}
