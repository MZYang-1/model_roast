import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';

/// 免责声明正文，启动弹窗与「关于」页共用一份文案，避免两处说法不一致。
/// 用顶层 getter 而非 const：每次读取按当前语言求值，调用处保持原样。
String get kDisclaimerTitle => L10n.s('开始前先读一下');

List<String> get kDisclaimerBody => [
  L10n.s('这是一个娱乐性质的吐槽工具。'),
  L10n.s('所有段位、人格诊断和吐槽文案，都是作者的个人玩票观点，仅供娱乐，不构成对任何产品的事实性评价或评测结论。'),
  L10n.s('文中的角色立绘由 AI 生成。'),
  L10n.s('所有数据只保存在你自己的手机上：不联网、不上传、不收集任何个人信息。'),
];

/// 商标声明，放在「关于」页。
String get kTrademarkNote => L10n.s(
  'ChatGPT、OpenAI、Claude、Anthropic、Gemini、Google、Grok、DeepSeek、豆包、通义千问、Kimi、腾讯元宝、文心一言、智谱、MiniMax、小米 MiMo 等名称与标识均归各自权利人所有，本项目仅作评论与戏仿用途引用，与上述厂商无任何关联或背书关系。',
);

/// 首次启动的免责声明。未确认前每次启动都会出现，不可点外部关闭。
Future<void> showDisclaimerDialog(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ComicBox(
          color: ComicColors.yellow,
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kDisclaimerTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Sticker(text: L10n.s('重要'), color: ComicColors.pink),
                ],
              ),
              const SizedBox(height: 12),
              for (final line in kDisclaimerBody)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    line,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.55,
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ComicButton(
                    label: L10n.s('我看懂了'),
                    color: ComicColors.green,
                    fontSize: 15,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    onTap: () {
                      ref.read(appProvider.notifier).acceptDisclaimer();
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
