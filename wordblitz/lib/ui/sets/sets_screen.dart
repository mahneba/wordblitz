import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wordblitz/data/db/database.dart';

class SetsScreen extends StatelessWidget {
  const SetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Sets')),
      body: StreamBuilder<List<VocabSet>>(
        stream: db.watchAllSets(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final sets = snap.data ?? [];
          if (sets.isEmpty) {
            return const Center(
              child: Text('No sets yet. Go to Import to add one.',
                  style: TextStyle(color: Colors.grey)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _SetTile(set: sets[i]),
          );
        },
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  final VocabSet set;
  const _SetTile({required this.set});

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    return FutureBuilder<int>(
      future: db.countWordsForSet(set.id),
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                set.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                    color:
                        Theme.of(context).colorScheme.onPrimaryContainer),
              ),
            ),
            title: Text(set.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
                '$count words · ${set.sourceLanguage} → ${set.targetLanguage}'
                '\nImported ${_formatDate(set.importedAt)}'),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Delete set',
              onPressed: () => _confirmDelete(context, db),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, AppDatabase db) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete set?'),
        content: Text(
            'This will permanently delete "${set.name}" and all its words.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await db.deleteSet(set.id);
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
