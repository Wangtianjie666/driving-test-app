import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/question_provider.dart';
import '../providers/settings_provider.dart';
import '../i18n/translations.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestionProvider>();
    final settings = context.watch<SettingsProvider>();
    final t = Translations.of(settings.locale.languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.get('appTitle')),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.pushNamed('settings'),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                '${provider.totalCount}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(t.get('totalQuestions')),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                '${provider.categories.length}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(t.get('categories')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        _MenuButton(
                          icon: Icons.category,
                          label: t.get('categoryPractice'),
                          color: Colors.blue,
                          onTap: () => context.pushNamed('categories'),
                        ),
                        _MenuButton(
                          icon: Icons.shuffle,
                          label: t.get('randomPractice'),
                          color: Colors.green,
                          onTap: () => context.pushNamed('randomPractice'),
                        ),
                        _MenuButton(
                          icon: Icons.quiz,
                          label: t.get('mockExam'),
                          color: Colors.orange,
                          onTap: () => context.pushNamed('exam'),
                        ),
                        _MenuButton(
                          icon: Icons.error_outline,
                          label: t.get('wrongQuestions'),
                          color: Colors.red,
                          onTap: () => context.pushNamed('wrongQuestions'),
                        ),
                        _MenuButton(
                          icon: Icons.bookmark,
                          label: t.get('bookmarks'),
                          color: Colors.purple,
                          onTap: () => context.pushNamed('bookmarks'),
                        ),
                        _MenuButton(
                          icon: Icons.bar_chart,
                          label: t.get('stats'),
                          color: Colors.teal,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
