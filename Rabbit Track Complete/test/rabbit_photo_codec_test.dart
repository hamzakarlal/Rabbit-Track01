import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:rabbit_track/core/services/rabbit_photo_codec.dart';

void main() {
  test('stores a resized photo within the Firestore size budget', () {
    final source = img.Image(width: 1600, height: 1200);
    img.fill(source, color: img.ColorRgb8(100, 150, 80));
    final encoded = encodeRabbitPhoto(img.encodePng(source));
    final bytes = decodeRabbitPhoto(encoded)!;
    final photo = img.decodeJpg(bytes)!;
    expect(bytes.length, lessThanOrEqualTo(220000));
    expect(photo.width, lessThanOrEqualTo(900));
    expect(photo.height, lessThanOrEqualTo(900));
  });

  test('ignores existing URLs and malformed photo data', () {
    expect(decodeRabbitPhoto('https://example.com/photo.jpg'), isNull);
    expect(decodeRabbitPhoto('data:image/jpeg;base64,%%%'), isNull);
  });
}
