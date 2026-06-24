import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/question_provider.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('分類練習')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.categories.length,
        itemBuilder: (context, index) {
          final category = provider.categories[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.folder),
              title: Text(category),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                context.pushNamed('practice', extra: category);
              },
            ),
          );
        },
      ),
    );
  }
}