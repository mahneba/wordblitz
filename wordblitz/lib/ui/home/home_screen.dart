import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/domain/spaced_repetition.dart';
import 'package:wordblitz/services/notification_service.dart';
import 'package:wordblitz/services/widget_service.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onGoToImport;
  const HomeScreen({super.key, this.onGoToImport});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts _tts = FlutterTts();
  List<WordPair> _words = [];
  int _index = 0;
  int? _selectedSetId;
  bool _loading = true;
  StreamSubscription<(int, int?)>? _notificationSub;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('de-DE');
    _tts.setSpeechRate(0.85);
    // Listen for notification taps that arrive while the app is running.
    // Using a stream avoids the Android race condition where the lifecycle
    // `resumed` event fires before the notification tap callback.
    _notificationSub =
      NotificationService.wordTapStream.listen((tuple) => _jumpToWord(tuple.$1, tuple.$2));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _requestBatteryOptimizationExemption();
      await _loadWords();
    });
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    _tts.stop();
    super.dispose();
  }

  /// Ask the OS to exempt this app from battery optimisation so that
  /// WorkManager periodic tasks fire on schedule even when the screen is off.
  Future<void> _requestBatteryOptimizationExemption() async {
    final status = await Permission.ignoreBatteryOptimizations.status;
    if (!status.isGranted) {
      await Permission.ignoreBatteryOptimizations.request();
    }
  }

  Future<void> _loadWords() async {
    final db = context.read<AppDatabase>();
    // Check if a notification tap requested a specific word and set.
    final (pendingWordId, pendingSetId) = NotificationService.consumePendingWordAndSetId();
    final effectiveSetId = pendingSetId ?? _selectedSetId;
    final words = await db.getStudyWords(
      setId: effectiveSetId,
      limit: 200,
    );
    if (pendingWordId != null) {
      // Fetch the notified word directly and guarantee it is first —
      // no searching needed, works regardless of due date or list size.
      words.removeWhere((w) => w.id == pendingWordId);
      final target = await db.getWordById(pendingWordId);
      if (target != null) words.insert(0, target);
    } else {
      words.shuffle();
    }
    if (mounted) {
      setState(() {
        _words = words;
        _index = 0;
        _loading = false;
        // Set filter to the correct set when loading from a notification.
        if (pendingSetId != null) _selectedSetId = pendingSetId;
      });
      if (words.isNotEmpty) await WidgetService.updateWidget(words[0]);
    }
  }

  /// Jump to a specific word by ID while the app is already visible
  /// (warm-start notification tap).
  Future<void> _jumpToWord(int wordId, int? setId) async {
    // Consume the static pending IDs so they aren't re-applied if HomeScreen
    // is unmounted and remounted later (e.g. user switches tabs and back).
    NotificationService.consumePendingWordAndSetId();
    final db = context.read<AppDatabase>();
    // Load the set, then fetch the notified word directly and put it first.
    final words = await db.getStudyWords(setId: setId, limit: 200);
    words.removeWhere((w) => w.id == wordId);
    final target = await db.getWordById(wordId);
    if (target != null) words.insert(0, target);
    if (mounted) {
      setState(() {
        _selectedSetId = setId;
        _words = words;
        _index = 0;
      });
    }
  }

  Future<void> _next() async {
    if (_words.isEmpty) return;
    final db = context.read<AppDatabase>();
    final word = _words[_index];
    // Auto-mark as "seen" (quality=3, correct)
    final result = SpacedRepetition.calculate(word, 3);
    await db.updateReview(word.id,
        easeFactor: result.easeFactor,
        interval: result.interval,
        repetitions: result.repetitions,
        nextReview: result.nextReviewDate);

    setState(() => _index = (_index + 1) % _words.length);
    // Fire-and-forget: widget update failure should never block the UI
    unawaited(WidgetService.updateWidget(_words[_index]));
  }

  void _prev() {
    if (_words.isEmpty) return;
    setState(() => _index = (_index - 1 + _words.length) % _words.length);
  }

  Future<void> _speak() async {
    if (_words.isEmpty) return;
    await _tts.speak(_words[_index].term);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WordBlitz ⚡'),
        titleTextStyle: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
        actions: [
          _SetFilterButton(
            selectedSetId: _selectedSetId,
            onChanged: (id) {
              setState(() {
                _selectedSetId = id;
                _loading = true;
              });
              _loadWords();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _words.isEmpty
              ? _EmptyState(onImport: widget.onGoToImport ?? () {})
              : _buildCard(colorScheme),
    );
  }

  Widget _buildCard(ColorScheme colorScheme) {
    final word = _words[_index];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Progress
          Text(
            '${_index + 1} / ${_words.length}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colorScheme.outline,
                ),
          ),
          const SizedBox(height: 32),

          // Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24)),
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // Term row with TTS button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          word.term,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up),
                        color: colorScheme.onPrimaryContainer,
                        tooltip: 'Pronounce',
                        onPressed: _speak,
                      ),
                    ],
                  ),

                  const Divider(height: 32),

                  // Translation
                  Text(
                    word.definition,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                        ),
                  ),

                  // Context / examples
                  if (word.termContext != null &&
                      word.termContext!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      word.termContext!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.6),
                            fontStyle: FontStyle.italic,
                          ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Navigation buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.tonal(
                onPressed: _prev,
                child: const Row(children: [
                  Icon(Icons.arrow_back),
                  SizedBox(width: 8),
                  Text('Prev'),
                ]),
              ),
              FilledButton(
                onPressed: _next,
                child: const Row(children: [
                  Text('Next'),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SetFilterButton extends StatelessWidget {
  final int? selectedSetId;
  final ValueChanged<int?> onChanged;

  const _SetFilterButton(
      {required this.selectedSetId, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    return FutureBuilder<List<VocabSet>>(
      future: db.getAllSets(),
      builder: (context, snap) {
        final sets = snap.data ?? [];
        return PopupMenuButton<int?>(
          icon: const Icon(Icons.filter_list),
          tooltip: 'Filter by set',
          onSelected: onChanged,
          itemBuilder: (_) => [
            const PopupMenuItem(value: null, child: Text('All sets')),
            ...sets.map((s) => PopupMenuItem(value: s.id, child: Text(s.name))),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onImport;
  const _EmptyState({required this.onImport});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No vocabulary sets yet.',
              style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('Import a set to get started.',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onImport,
            icon: const Icon(Icons.upload_file),
            label: const Text('Go to Import'),
          ),
        ],
      ),
    );
  }
}
