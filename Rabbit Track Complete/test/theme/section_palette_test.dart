import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_track/core/theme/section_palette.dart';

void main() {
  test('web default palette retains the farm preview colors', () {
    expect(SectionPalette.forPath('/').background, const Color(0xFFF4F0E8));
    expect(
      SectionPalette.forPath('/cages').background,
      const Color(0xFFE9EEFA),
    );
    expect(
      SectionPalette.forPath('/finance').background,
      const Color(0xFFF7EED9),
    );
  });
}
