import 'package:flutter/material.dart';

import 'app_theme.dart';

class SectionPalette {
  final Color background, tint, accent;
  final IconData icon;
  const SectionPalette(this.background, this.tint, this.accent, this.icon);

  SectionPalette forBrightness(Brightness brightness) {
    if (brightness == Brightness.light) return this;
    return SectionPalette(
      Color.lerp(background, AppColors.darkBackground, .92)!,
      Color.lerp(tint, AppColors.darkSurface, .78)!,
      Color.lerp(accent, AppColors.darkTextPrimary, .58)!,
      icon,
    );
  }

  static const home = SectionPalette(
    Color(0xFFF4F0E8),
    Color(0xFFDCE6D4),
    Color(0xFF244D3B),
    Icons.home_rounded,
  );
  static const herd = SectionPalette(
    Color(0xFFF5EADF),
    Color(0xFFEAD6C2),
    Color(0xFF805335),
    Icons.pets_rounded,
  );
  static const care = SectionPalette(
    Color(0xFFE9F4F0),
    Color(0xFFD1E9DF),
    Color(0xFF246653),
    Icons.health_and_safety_rounded,
  );
  static const breeding = SectionPalette(
    Color(0xFFF6EAF1),
    Color(0xFFEAD3E2),
    Color(0xFF86446F),
    Icons.favorite_rounded,
  );
  static const finance = SectionPalette(
    Color(0xFFF7EED9),
    Color(0xFFF0DDA9),
    Color(0xFF815413),
    Icons.account_balance_wallet_rounded,
  );
  static const operations = SectionPalette(
    Color(0xFFEAF0FA),
    Color(0xFFD4E1F5),
    Color(0xFF365C91),
    Icons.inventory_2_rounded,
  );
  static const reports = SectionPalette(
    Color(0xFFF0EBF8),
    Color(0xFFDED2F0),
    Color(0xFF65458C),
    Icons.bar_chart_rounded,
  );
  static const inbox = SectionPalette(
    Color(0xFFFCECE5),
    Color(0xFFF5D7C7),
    Color(0xFF954A2E),
    Icons.notifications_rounded,
  );
  static const assistant = SectionPalette(
    Color(0xFFE5F2F5),
    Color(0xFFCBE7EE),
    Color(0xFF246576),
    Icons.auto_awesome_rounded,
  );
  static const vaccination = SectionPalette(
    Color(0xFFE7F3FA),
    Color(0xFFCDE6F5),
    Color(0xFF316788),
    Icons.vaccines_rounded,
  );
  static const feeding = SectionPalette(
    Color(0xFFF0F4DF),
    Color(0xFFDFE8BC),
    Color(0xFF526626),
    Icons.restaurant_rounded,
  );
  static const kindling = SectionPalette(
    Color(0xFFFBEAE9),
    Color(0xFFF3D3D1),
    Color(0xFF945251),
    Icons.child_care_rounded,
  );
  static const sales = SectionPalette(
    Color(0xFFE7F3DF),
    Color(0xFFD1E8C3),
    Color(0xFF3D6929),
    Icons.sell_rounded,
  );
  static const expenses = SectionPalette(
    Color(0xFFFBE9DF),
    Color(0xFFF3D1BC),
    Color(0xFF92512E),
    Icons.receipt_long_rounded,
  );
  static const housing = SectionPalette(
    Color(0xFFE9EEFA),
    Color(0xFFD3DDF4),
    Color(0xFF425D93),
    Icons.home_work_rounded,
  );
  static const profile = SectionPalette(
    Color(0xFFF1EDF7),
    Color(0xFFE1D8EE),
    Color(0xFF675185),
    Icons.person_rounded,
  );

  static SectionPalette forPath(String path) {
    final root = path.split('/').where((p) => p.isNotEmpty).firstOrNull;
    return switch (root) {
      'rabbits' => herd,
      'health' => care,
      'vaccination' => vaccination,
      'feeding' => feeding,
      'breeding' => breeding,
      'kindling' => kindling,
      'finance' => finance,
      'expenses' => expenses,
      'sales' => sales,
      'cages' => housing,
      'inventory' || 'farm' => operations,
      'profile' => profile,
      'reports' => reports,
      'notifications' || 'weather' => inbox,
      'assistant' => assistant,
      _ => home,
    };
  }
}
