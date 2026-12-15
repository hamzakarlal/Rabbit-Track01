import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Column(children: [
          const ListTile(leading: Icon(Icons.palette_outlined), title: Text('Appearance'), subtitle: Text('Choose the display theme')),
          RadioListTile<ThemeMode>(title: const Text('System default'), value: ThemeMode.system, groupValue: mode, onChanged: (v) => ref.read(themeModeProvider.notifier).setTheme(v!)),
          RadioListTile<ThemeMode>(title: const Text('Light'), value: ThemeMode.light, groupValue: mode, onChanged: (v) => ref.read(themeModeProvider.notifier).setTheme(v!)),
          RadioListTile<ThemeMode>(title: const Text('Dark'), value: ThemeMode.dark, groupValue: mode, onChanged: (v) => ref.read(themeModeProvider.notifier).setTheme(v!)),
        ])),
        const Padding(padding: EdgeInsets.all(12), child: Text('Your appearance choice is saved on this device and restored when the app starts.')),
      ]),
    );
  }
}
