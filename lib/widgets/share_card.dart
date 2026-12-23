import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';

import '../models/content.dart';
import '../models/result.dart';
import '../theme/comic_theme.dart';
import 'character_art.dart';
import 'radar_chart.dart';

/// 可截图的分享卡片。固定宽度 360，供 RepaintBoundary 渲染成 PNG。
class ShareCard extends StatelessWidget {
  final TestResult result;
  final Persona persona;
  final Tier tier;
  final String nickname;
  final Character? character;

  const ShareCard({
    super.key,
    required this.result,
    required this.persona,
    required this.tier,
    required this.nickname,
    this.character,
  });

  @override
  Widget build(BuildContext context) {
    // 有立绘时卡片内容更多，只放一条吐槽，控制整体高度。
    final c = character;
    final art = c != null && c.hasBust;
    final topRoasts = result.roasts.take(art ? 1 : 2).toList();
    return Container(
      width: 360,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ComicColors.paper,
        border: Border.all(color: ComicColors.ink, width: 4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ComicColors.yellow,
                  shape: BoxShape.circle,
                  border: Border.all(color: ComicColors.ink, width: 3),
                ),
                child: Text(
                  result.modelEmoji,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.modelName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      L10n.s('的 AI 格诊断'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ComicColors.ink.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Sticker(text: tier.name, color: tier.color, fontSize: 20),
            ],
          ),
          const SizedBox(height: 16),
          if (c != null) ...[
            if (art) ...[
              SizedBox(
                height: 230,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CharacterArt(
                    character: c,
                    fallbackEmoji: result.modelEmoji,
                    tint: tier.color.withValues(alpha: 0.22),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 8),
                Sticker(text: c.title, color: tier.color, fontSize: 12),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: ComicColors.yellow,
                border: Border.all(color: ComicColors.ink, width: 2.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '「${c.catchphrase}」',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: ComicColors.pink,
              border: Border.all(color: ComicColors.ink, width: 3),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: ComicColors.ink, offset: Offset(4, 4)),
              ],
            ),
            child: Column(
              children: [
                Text(
                  '${persona.emoji} ${persona.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: ComicColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  persona.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ComicColors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: RadarChart(
              scores: result.scores,
              color: ComicColors.cyan,
              size: 180,
            ),
          ),
          const SizedBox(height: 10),
          for (final r in topRoasts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ComicColors.white,
                  border: Border.all(color: ComicColors.ink, width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '「$r」',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  L10n.f('锐评人：{name}', {'name': nickname}),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ComicColors.ink.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  L10n.s('AI吐槽大会 · AI格测试'),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: ComicColors.ink,
                  ),
                ),
              ),
            ],
          ),
          if (art)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                L10n.s('角色立绘由 AI 生成'),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: ComicColors.ink.withValues(alpha: 0.45),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 吐槽墙专用的分享卡片。
class RoastShareCard extends StatelessWidget {
  final RoastPost post;
  final String nickname;

  const RoastShareCard({super.key, required this.post, required this.nickname});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: ComicColors.yellow,
        border: Border.all(color: ComicColors.ink, width: 4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Sticker(text: L10n.s('今日吐槽'), color: ComicColors.white, fontSize: 16),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ComicColors.white,
              border: Border.all(color: ComicColors.ink, width: 3),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: ComicColors.ink, offset: Offset(4, 4)),
              ],
            ),
            child: Text(
              post.content,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '—— 吐槽 ${post.modelName}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                nickname,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ComicColors.ink.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            L10n.s('AI吐槽大会'),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

/// 段位榜分享卡片。
class TierBoardShareCard extends StatelessWidget {
  final Map<Tier, List<AiModel>> board;

  const TierBoardShareCard({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ComicColors.paper,
        border: Border.all(color: ComicColors.ink, width: 4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            L10n.s('我的大模型段位榜'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            L10n.s('夯 > 顶级 > 人上人 > NPC > 拉完了'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ComicColors.ink.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 14),
          for (final entry in board.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: entry.key.color.withValues(alpha: 0.35),
                  border: Border.all(color: ComicColors.ink, width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 62,
                      child: Text(
                        entry.key.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value.isEmpty
                            ? L10n.s('（空）')
                            : entry.value
                                  .map((m) => '${m.emoji}${m.name}')
                                  .join('  '),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            L10n.s('AI吐槽大会'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
