import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';
import '../widgets/share_card.dart';
import 'share_preview_page.dart';

/// 段位榜：把模型分配到 夯 / 顶级 / 人上人 / NPC / 拉完了 五档。
class TierBoardPage extends ConsumerWidget {
  const TierBoardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).valueOrNull;
    final app = ref.watch(appProvider);
    if (library == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final all = [...library.models, ...app.customModels];
    final board = <Tier, List<AiModel>>{for (final t in library.tiers) t: []};
    app.tierBoard.forEach((modelId, tierKey) {
      final model = all.where((m) => m.id == modelId).firstOrNull;
      if (model == null) return;
      board[library.tierByKey(tierKey)]!.add(model);
    });

    return HalftoneBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          ComicBox(
            color: ComicColors.cyan,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L10n.s('段位榜'),
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        L10n.s('点模型把它送进某一档，再点一次移出。'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                ComicButton(
                  label: L10n.s('分享榜单'),
                  color: ComicColors.yellow,
                  fontSize: 14,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SharePreviewPage(
                        customCard: TierBoardShareCard(board: board),
                        fileName: 'tier_board',
                        shareText: L10n.s('我的大模型段位榜'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final tier in library.tiers)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _TierRow(
                tier: tier,
                models: board[tier]!,
                onModelTap: (model) =>
                    _showPicker(context, ref, model, library),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            L10n.s('未上榜的模型'),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in all.where(
                (m) => !app.tierBoard.containsKey(m.id),
              ))
                _ModelChip(
                  model: m,
                  onTap: () => _showPicker(context, ref, m, library),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (app.tierBoard.isNotEmpty)
            Center(
              child: ComicButton(
                label: L10n.s('清空榜单'),
                color: ComicColors.white,
                fontSize: 14,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                onTap: () => ref.read(appProvider.notifier).clearTierBoard(),
              ),
            ),
        ],
      ),
    );
  }

  void _showPicker(
    BuildContext context,
    WidgetRef ref,
    AiModel model,
    ContentLibrary library,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: ComicColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(color: ComicColors.ink, width: 4),
            left: BorderSide(color: ComicColors.ink, width: 4),
            right: BorderSide(color: ComicColors.ink, width: 4),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                L10n.f('{model} 放哪一档？', {
                  'model': '${model.emoji} ${model.name}',
                }),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              for (final tier in library.tiers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ComicButton(
                    label: '${tier.name} · ${tier.desc}',
                    color: tier.color,
                    onTap: () {
                      ref
                          .read(appProvider.notifier)
                          .setTier(model.id, tier.key);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  final Tier tier;
  final List<AiModel> models;
  final ValueChanged<AiModel> onModelTap;

  const _TierRow({
    required this.tier,
    required this.models,
    required this.onModelTap,
  });

  @override
  Widget build(BuildContext context) {
    return ComicBox(
      color: tier.color.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Sticker(text: tier.name, color: tier.color, fontSize: 18),
              const SizedBox(width: 10),
              Text(
                tier.desc,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (models.isEmpty)
            Text(
              L10n.s('（还没人上榜）'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: ComicColors.ink.withValues(alpha: 0.5),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in models)
                  _ModelChip(model: m, onTap: () => onModelTap(m)),
              ],
            ),
        ],
      ),
    );
  }
}

class _ModelChip extends StatelessWidget {
  final AiModel model;
  final VoidCallback onTap;

  const _ModelChip({required this.model, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ComicColors.white,
          border: Border.all(color: ComicColors.ink, width: 2.5),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: ComicColors.ink, offset: Offset(2, 2)),
          ],
        ),
        child: Text(
          '${model.emoji} ${model.name}',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
