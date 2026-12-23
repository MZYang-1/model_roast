import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/result.dart';
import '../providers/app_provider.dart';
import '../services/share_service.dart';
import '../theme/comic_theme.dart';
import '../widgets/share_card.dart';

/// 通用分享预览页：把任意卡片渲染出来，支持系统分享。
class SharePreviewPage extends ConsumerWidget {
  final TestResult? result;
  final RoastPost? post;
  final Widget? customCard;
  final String fileName;
  final String? shareText;

  const SharePreviewPage({
    super.key,
    this.result,
    this.post,
    this.customCard,
    this.fileName = 'model_roast',
    this.shareText,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = GlobalKey();
    final library = ref.watch(libraryProvider).valueOrNull;
    final nickname = ref.watch(appProvider).nickname;

    Widget card;
    if (result != null && library != null) {
      card = ShareCard(
        result: result!,
        persona: library.personaById(result!.personaId),
        tier: library.tierByKey(result!.tierKey),
        nickname: nickname,
        character: library.characterFor(result!.modelId),
      );
    } else if (post != null) {
      card = RoastShareCard(post: post!, nickname: nickname);
    } else {
      card = customCard ?? const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(title: Text(L10n.s('分享卡片'))),
      body: HalftoneBackground(
        child: Column(
          children: [
            Expanded(
              child: Center(
                // 卡片可能比屏幕高，整体等比缩小展示；
                // RepaintBoundary 仍在卡片自身尺寸上，导出图片不受缩放影响。
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: RepaintBoundary(key: key, child: card),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Row(
                children: [
                  Expanded(
                    child: ComicButton(
                      label: L10n.s('分享到社交媒体'),
                      color: ComicColors.green,
                      onTap: () async {
                        await ShareService.shareBoundary(
                          key,
                          fileName: fileName,
                          text: shareText,
                        );
                      },
                    ),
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
