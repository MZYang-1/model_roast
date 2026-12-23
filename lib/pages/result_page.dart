import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import '../models/result.dart';
import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';
import '../widgets/character_art.dart';
import '../widgets/radar_chart.dart';
import 'share_preview_page.dart';

class ResultPage extends ConsumerWidget {
  final TestResult result;

  const ResultPage({super.key, required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).valueOrNull;
    if (library == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final persona = library.personaById(result.personaId);
    final tier = library.tierByKey(result.tierKey);
    final model = library.modelById(result.modelId);
    final character = library.characterFor(result.modelId);
    final similarity = Scoring.similarity(result.scores, persona);

    return Scaffold(
      appBar: AppBar(title: Text(L10n.s('诊断结果'))),
      body: HalftoneBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            if (character != null) ...[
              _CharacterHero(
                character: character,
                modelName: result.modelName,
                emoji: result.modelEmoji,
                tier: tier,
              ),
              const SizedBox(height: 16),
            ],
            ComicBox(
              color: ComicColors.yellow,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    '${result.modelEmoji} ${result.modelName}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${persona.emoji} ${persona.name}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    persona.tagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Sticker(
                        text: L10n.f('段位：{tier}', {'tier': tier.name}),
                        color: tier.color,
                        fontSize: 16,
                      ),
                      Sticker(
                        text: L10n.f('相似度 {sim}%', {'sim': '$similarity'}),
                        color: ComicColors.white,
                        rotate: 0.05,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ComicBox(
              color: ComicColors.white,
              child: Column(
                children: [
                  Text(
                    L10n.s('六维画像'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  RadarChart(
                    scores: result.scores,
                    baseline: model?.base,
                    color: ComicColors.pink,
                  ),
                  if (model != null)
                    Text(
                      L10n.s('灰色为该模型的「官方人设」，彩色为你的实测印象'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ComicColors.ink.withValues(alpha: 0.55),
                      ),
                    ),
                  const SizedBox(height: 12),
                  DimBars(scores: result.scores),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ComicBox(
              color: ComicColors.cyan,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.s('人格解读'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    persona.desc,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            if (result.reads.isNotEmpty) ...[
              const SizedBox(height: 16),
              ComicBox(
                color: ComicColors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.s('实验观察'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final read in result.reads)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '• ',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            Expanded(
                              child: Text(
                                read,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            ComicBox(
              color: ComicColors.pink,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.s('锐评'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: ComicColors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (L10n.isEn)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        L10n.s('英文版金句正在路上，以下保留中文原味：'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ComicColors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ),
                  for (final roast in result.roasts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ComicColors.white,
                          border: Border.all(
                            color: ComicColors.ink,
                            width: 2.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          L10n.isEn ? '“$roast”' : '「$roast」',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ComicButton(
              label: L10n.s('生成分享卡片'),
              color: ComicColors.green,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SharePreviewPage(result: result),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 结果页顶部的角色立绘区：全身立绘 + 名字 + 口头禅。
class _CharacterHero extends StatelessWidget {
  final Character character;
  final String modelName;
  final String emoji;
  final Tier tier;

  const _CharacterHero({
    required this.character,
    required this.modelName,
    required this.emoji,
    required this.tier,
  });

  @override
  Widget build(BuildContext context) {
    // 没立绘的角色用矮一些的占位块，避免一大片空白。
    final artHeight = character.hasFull ? 420.0 : 190.0;
    return ComicBox(
      color: ComicColors.white,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          SizedBox(
            height: artHeight,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CharacterArt(
                character: character,
                full: true,
                fallbackEmoji: emoji,
                tint: tier.color.withValues(alpha: 0.22),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                character.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              Sticker(text: character.title, color: tier.color),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            L10n.f('{model} 的拟人形态', {'model': modelName}),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ComicColors.ink.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ComicColors.yellow,
              border: Border.all(color: ComicColors.ink, width: 2.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '「${character.catchphrase}」',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            character.personality,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            L10n.f('代表元素：{elements}', {'elements': character.elements}),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ComicColors.ink.withValues(alpha: 0.6),
            ),
          ),
          if (character.hasFull) ...[
            const SizedBox(height: 4),
            Text(
              L10n.s('立绘由 AI 生成'),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: ComicColors.ink.withValues(alpha: 0.4),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
