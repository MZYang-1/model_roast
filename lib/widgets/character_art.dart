import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';

import '../models/content.dart';
import '../theme/comic_theme.dart';

/// 角色立绘。已出图的角色显示立绘；没出图的角色显示 emoji 占位，不留空白框。
class CharacterArt extends StatelessWidget {
  final Character character;
  final bool full;
  final String fallbackEmoji;
  final Color tint;

  const CharacterArt({
    super.key,
    required this.character,
    this.full = false,
    required this.fallbackEmoji,
    this.tint = ComicColors.paper,
  });

  bool get _hasArt => full ? character.hasFull : character.hasBust;

  @override
  Widget build(BuildContext context) {
    if (!_hasArt) return _placeholder();
    final path = full ? character.fullPath : character.bustPath;
    // 立绘是白底，用 contain 才能保住头和脚，白底与卡片背景自然融合。
    return Container(
      color: ComicColors.white,
      alignment: Alignment.topCenter,
      child: Image.asset(
        path,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: tint,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(fallbackEmoji, style: const TextStyle(fontSize: 88)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ComicColors.white,
              border: Border.all(color: ComicColors.ink, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              L10n.s('立绘制作中'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
