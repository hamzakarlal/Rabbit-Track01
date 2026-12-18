import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_track/core/theme/section_palette.dart';

void main() {
  test('section colors adapt to dark mode and preserve light mode', () {
    for (final path in ['/', '/rabbits', '/cages', '/finance', '/health']) {
      final palette = SectionPalette.forPath(path);
      expect(palette.forBrightness(Brightness.light), same(palette));
      final dark = palette.forBrightness(Brightness.dark);
      expect(dark.background.computeLuminance(), lessThan(.1));
      expect(
        dark.accent.computeLuminance(),
        greaterThan(dark.background.computeLuminance()),
      );
    }
  });
}
