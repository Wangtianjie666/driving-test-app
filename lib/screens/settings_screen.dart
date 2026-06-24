import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../i18n/translations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final t = Translations.of(settings.locale.languageCode);

    return Scaffold(
      appBar: AppBar(title: Text(t.get('settings'))),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(t.get('language')),
            subtitle: Text(
              SettingsProvider.languages.firstWhere(
                (l) => l['code'] == settings.locale.languageCode,
              )['name']!,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguagePicker(context, settings),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: Text(t.get('darkMode')),
            value: settings.isDarkMode,
            onChanged: (_) => settings.toggleDarkMode(),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Translations.of(settings.locale.languageCode).get('language')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: SettingsProvider.languages.map((lang) {
              return RadioListTile<String>(
                title: Text(lang['name']!),
                value: lang['code']!,
                groupValue: settings.locale.languageCode,
                onChanged: (code) {
                  if (code != null) {
                    settings.setLanguage(code);
                    Navigator.pop(context);
                  }
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
