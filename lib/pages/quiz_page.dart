import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import '../models/result.dart';
import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';
import 'result_page.dart';

class QuizPage extends ConsumerStatefulWidget {
  final AiModel model;

  const QuizPage({super.key, required this.model});

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  late final List<QuizQuestion> _items;
  final Map<int, int> _answers = {};
  int _index = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final library = ref.read(libraryProvider).valueOrNull;
    _items = [...?library?.questions, ...?library?.experiments];
  }

  Future<void> _choose(int optionIndex) async {
    setState(() => _answers[_index] = optionIndex);
    if (_index < _items.length - 1) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (mounted) setState(() => _index++);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final library = ref.read(libraryProvider).valueOrNull;
    if (library == null) return;

    final chosen = <QuizOption>[];
    final reads = <String>[];
    for (var i = 0; i < _items.length; i++) {
      final optionIndex = _answers[i];
      if (optionIndex == null) continue;
      final option = _items[i].options[optionIndex];
      chosen.add(option);
      if (option.read != null) {
        final t = _items[i].title;
        reads.add(
          t != null
              ? (L10n.isEn ? '$t: ${option.read}' : '$t${option.read}')
              : '${option.read}',
        );
      }
    }

    final scores = Scoring.computeScores(widget.model, chosen);
    final persona = Scoring.matchPersona(scores, library.personas);
    final tierKey = Scoring.tierKeyFor(scores);
    final character = library.characterFor(widget.model.id);
    final roasts = library.composeRoasts(
      widget.model,
      scores,
      persona,
      character: character,
    );

    final result = TestResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      modelId: widget.model.id,
      modelName: widget.model.name,
      modelEmoji: widget.model.emoji,
      scores: scores,
      personaId: persona.id,
      tierKey: tierKey,
      roasts: roasts.take(5).toList(),
      reads: reads,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    await ref.read(appProvider.notifier).addResult(result);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultPage(result: result)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final item = _items[_index];
    final progress = (_index + 1) / _items.length;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.model.emoji} ${widget.model.name}')),
      body: HalftoneBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: ComicColors.white,
                      border: Border.all(color: ComicColors.ink, width: 3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: ComicColors.pink,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${_index + 1}/${_items.length}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (item.title != null) ...[
              Sticker(
                text: L10n.f('经典实验 · {title}', {'title': item.title ?? ''}),
                color: ComicColors.cyan,
              ),
              const SizedBox(height: 12),
            ],
            ComicBox(
              color: ComicColors.yellow,
              padding: const EdgeInsets.all(18),
              child: Text(
                item.text,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (var i = 0; i < item.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _OptionTile(
                  label: String.fromCharCode(65 + i),
                  text: item.options[i].text,
                  selected: _answers[_index] == i,
                  accent: ComicColors.accents[i % ComicColors.accents.length],
                  onTap: _submitting ? null : () => _choose(i),
                ),
              ),
            if (_index > 0)
              Center(
                child: ComicButton(
                  label: L10n.s('上一题'),
                  color: ComicColors.white,
                  fontSize: 14,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  onTap: () => setState(() => _index--),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final bool selected;
  final Color accent;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.selected,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ComicBox(
      color: selected ? accent : ComicColors.white,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ComicColors.ink,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: ComicColors.yellow,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
