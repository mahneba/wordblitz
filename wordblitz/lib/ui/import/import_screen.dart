import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/data/importers/txt_importer.dart';
import 'package:wordblitz/data/importers/csv_importer.dart';
import 'package:wordblitz/data/importers/pdf_importer.dart';
import 'package:wordblitz/data/importers/clipboard_importer.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final _setNameCtrl = TextEditingController();
  bool _loading = false;
  String? _statusMsg;
  bool _statusOk = true;

  Future<void> _importFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'csv', 'pdf'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = File(result.files.single.path!);
    final ext = result.files.single.extension?.toLowerCase() ?? '';
    final defaultName = result.files.single.name
        .replaceAll(RegExp(r'\.\w+$'), '');
    await _doImport(file: file, ext: ext, defaultName: defaultName);
  }

  Future<void> _importClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text == null || data!.text!.isEmpty) {
      _setStatus('Clipboard is empty.', ok: false);
      return;
    }
    await _doImport(clipboardText: data.text);
  }

  // All vocabulary files bundled in assets/vocab/
  // Flutter cannot enumerate asset directories at runtime, so the list
  // is declared explicitly here. Keep in sync with pubspec.yaml.
  static const List<String> _bundledSets = [
    'Adjektiv',
    'Adverbien',
    'Fahren',
    'Gym',
    'Informatik',
    'Learnship',
    'Misc',
    'Verben',
    'Wohnung',
    'der_Kopf',
    'die_Lebensmittel',
    'die_Stadt',
    'german_verb-perfekt_sein',
  ];

  Future<void> _importBuiltIn(String setName) async {
    setState(() => _loading = true);
    try {
      final content =
          await rootBundle.loadString('assets/vocab/$setName.txt');
      await _runImport(
        setName: setName,
        parse: (setId) async => TxtImporter.parse(content, setId),
      );
    } catch (e) {
      _setStatus('Import failed: $e', ok: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _importAllBuiltIn() async {
    setState(() => _loading = true);
    int total = 0;
    int failed = 0;
    for (final setName in _bundledSets) {
      try {
        final content =
            await rootBundle.loadString('assets/vocab/$setName.txt');
        final db = context.read<AppDatabase>();
        // Skip if a set with this name already exists.
        final existing = await db.getAllSets();
        if (existing.any((s) => s.name == setName)) continue;
        final setId =
            await db.insertSet(VocabSetsCompanion.insert(name: setName));
        try {
          final pairs = TxtImporter.parse(content, setId);
          if (pairs.isEmpty) {
            await db.deleteSet(setId);
          } else {
            await db.insertWords(pairs);
            total += pairs.length;
          }
        } catch (_) {
          await db.deleteSet(setId);
          failed++;
        }
      } catch (_) {
        failed++;
      }
    }
    if (mounted) setState(() => _loading = false);
    if (failed == 0) {
      _setStatus('All sets imported ($total words total) ✓', ok: true);
    } else {
      _setStatus('Imported $total words; $failed set(s) failed.', ok: false);
    }
  }

  Future<void> _doImport({
    File? file,
    String? ext,
    String? defaultName,
    String? clipboardText,
  }) async {
    final setName = _setNameCtrl.text.trim().isNotEmpty
        ? _setNameCtrl.text.trim()
        : (defaultName ?? 'Imported Set');

    setState(() => _loading = true);
    try {
      await _runImport(
        setName: setName,
        parse: (setId) async {
          if (clipboardText != null) {
            return ClipboardImporter.parse(clipboardText, setId);
          }
          switch (ext) {
            case 'csv':
              return CsvImporter.parse(await file!.readAsString(), setId);
            case 'pdf':
              return PdfImporter.parse(file!, setId);
            default: // txt
              return TxtImporter.parse(await file!.readAsString(), setId);
          }
        },
      );
    } catch (e) {
      _setStatus('Import failed: $e', ok: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _runImport({
    required String setName,
    required Future<dynamic> Function(int setId) parse,
  }) async {
    final db = context.read<AppDatabase>();
    final setId = await db.insertSet(
      VocabSetsCompanion.insert(name: setName),
    );
    try {
      final pairs = await parse(setId);
      if (pairs.isEmpty) {
        await db.deleteSet(setId);
        _setStatus('No word pairs found. Check file format.', ok: false);
        return;
      }
      await db.insertWords(pairs);
      _setStatus('Imported ${pairs.length} words into "$setName" ✓', ok: true);
      _setNameCtrl.clear();
    } catch (_) {
      // Roll back the empty set so the DB stays clean.
      await db.deleteSet(setId);
      rethrow;
    }
  }

  void _setStatus(String msg, {required bool ok}) {
    if (mounted) setState(() { _statusMsg = msg; _statusOk = ok; });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Import Vocabulary')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _setNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Set name (optional)',
                hintText: 'e.g. Adverbien',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // ── Bundled sets ────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Text('Bundled Vocabulary Sets',
                      style: theme.textTheme.titleMedium),
                ),
                TextButton.icon(
                  onPressed: _loading ? null : _importAllBuiltIn,
                  icon: const Icon(Icons.download_for_offline, size: 18),
                  label: const Text('Import All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._bundledSets.map((name) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _BundledSetTile(
                name: name,
                loading: _loading,
                onImport: () => _importBuiltIn(name),
              ),
            )),
            const SizedBox(height: 16),

            _ImportCard(
              icon: Icons.upload_file,
              title: 'Import from File',
              subtitle: '.txt  .csv  .pdf',
              color: theme.colorScheme.primaryContainer,
              onTap: _loading ? null : _importFile,
            ),
            const SizedBox(height: 12),

            _ImportCard(
              icon: Icons.content_paste,
              title: 'Paste from Clipboard',
              subtitle: 'Paste Quizlet copy-text',
              color: theme.colorScheme.secondaryContainer,
              onTap: _loading ? null : _importClipboard,
            ),

            if (_loading) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],

            if (_statusMsg != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _statusOk
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _statusOk ? Colors.green : Colors.red,
                  ),
                ),
                child: Text(
                  _statusMsg!,
                  style: TextStyle(
                    color: _statusOk
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Text('How to export from Quizlet',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              '1. Open your Quizlet set\n'
              '2. Tap ··· → Export\n'
              '3. Choose "Tab between terms, Newline between rows"\n'
              '4. Save the file and import it here',
              style: TextStyle(height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _BundledSetTile extends StatelessWidget {
  final String name;
  final bool loading;
  final VoidCallback onImport;

  const _BundledSetTile({
    required this.name,
    required this.loading,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        dense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(name.replaceAll('_', ' ')),
        trailing: TextButton(
          onPressed: loading ? null : onImport,
          child: const Text('Import'),
        ),
      ),
    );
  }
}

class _ImportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _ImportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(icon, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
