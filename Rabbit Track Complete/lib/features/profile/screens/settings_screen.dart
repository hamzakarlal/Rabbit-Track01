import '../../../widgets/journal_app_bar.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/demo_seed_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../widgets/common_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _cityCtrl = TextEditingController();
  bool _seeding = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        _cityCtrl.text = p.getString('farm_weather_city') ?? 'Abbottabad';
      }
    });
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveWeatherCity() async {
    final city = _cityCtrl.text.trim();
    if (city.isEmpty) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('farm_weather_city', city);
    if (mounted) {
      showSuccessSnackbar(context, 'Default weather city saved: $city');
    }
  }

  Future<void> _seedDemo() async {
    final farmId = ref.read(currentFarmIdProvider);
    if (farmId == null || farmId.isEmpty) return;
    setState(() => _seeding = true);
    try {
      final count = await DemoSeedService.seedFarmData(farmId);
      if (mounted) {
        showSuccessSnackbar(
          context,
          'Loaded $count sample farm records into Firebase!',
        );
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Could not load sample data: $e');
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      appBar: journalAppBar(
        section: 'OWNER SETTINGS',
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.palette_outlined),
                  title: Text('Appearance'),
                  subtitle: Text('Choose the display theme'),
                ),
                RadioListTile<ThemeMode>(
                  title: Text(
                    kIsWeb ? 'Farm default (light)' : 'System default',
                  ),
                  value: ThemeMode.system,
                  groupValue: mode,
                  onChanged: (v) =>
                      ref.read(themeModeProvider.notifier).setTheme(v!),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Light'),
                  value: ThemeMode.light,
                  groupValue: mode,
                  onChanged: (v) =>
                      ref.read(themeModeProvider.notifier).setTheme(v!),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark'),
                  value: ThemeMode.dark,
                  groupValue: mode,
                  onChanged: (v) =>
                      ref.read(themeModeProvider.notifier).setTheme(v!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weather Location Preference',
                    style: AppTextStyles.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cityCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Default Farm City',
                            prefixIcon: Icon(Icons.location_city_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _saveWeatherCity,
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primarySurface,
                child: Icon(Icons.auto_awesome, color: AppColors.primary),
              ),
              title: const Text('Populate Sample Farm Data'),
              subtitle: const Text(
                'Adds/refreshes dummy rabbits, cages, vaccines, breeding, sales & expenses in Firebase.',
              ),
              trailing: _seeding
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              onTap: _seeding ? null : _seedDemo,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(user?.email ?? 'Signed in'),
                  subtitle: const Text('Firebase Authentication Account'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Sign Out',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    final confirm = await showConfirmationDialog(
                      context,
                      title: 'Sign Out?',
                      content: 'Are you sure you want to sign out?',
                      confirmLabel: 'Sign Out',
                    );
                    if (confirm && context.mounted) {
                      await ref.read(authNotifierProvider.notifier).signOut();
                      if (context.mounted) context.go('/auth/login');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
