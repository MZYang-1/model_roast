import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';
import '../widgets/disclaimer.dart';
import 'model_editor_page.dart';
import 'result_page.dart';

class MinePage extends ConsumerWidget {
  const MinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final library = ref.watch(libraryProvider).valueOrNull;

    return HalftoneBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          ComicBox(
            color: ComicColors.purple,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ComicColors.yellow,
                    shape: BoxShape.circle,
                    border: Border.all(color: ComicColors.ink, width: 3),
                  ),
                  child: const Text('😎', style: TextStyle(fontSize: 30)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.nickname,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: ComicColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '测试 ${app.results.length} 次 · 吐槽 ${app.posts.length} 条',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ComicColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                ComicButton(
                  label: '改名',
                  color: ComicColors.white,
                  fontSize: 13,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  onTap: () => _editNickname(context, ref, app.nickname),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('测试记录', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (app.results.isEmpty)
            const Text(
              '还没测过，回首页挑一个模型。',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          for (var i = 0; i < app.results.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ResultTile(
                index: i,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ResultPage(result: app.results[i]),
                  ),
                ),
                onDelete: () =>
                    ref.read(appProvider.notifier).removeResult(app.results[i].id),
              ),
            ),
          const SizedBox(height: 14),
          const Text('我的自定义模型', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          if (app.customModels.isEmpty)
            const Text(
              '还没有自定义模型。',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          for (final m in app.customModels)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ComicBox(
                color: ComicColors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Text(m.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        m.name,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          ref.read(appProvider.notifier).removeCustomModel(m.id),
                      child: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          ComicButton(
            label: '添加自定义模型',
            color: ComicColors.cyan,
            fontSize: 14,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ModelEditorPage()),
            ),
          ),
          const SizedBox(height: 24),
          const Text('关于', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ComicBox(
            color: ComicColors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI吐槽大会 · Roastboard',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  '所有数据只存在你的手机里，不联网、不上传。'
                  '${library == null ? '' : '\n内置 ${library.models.length} 个模型、${library.personas.length} 种人格、${library.characters.length} 个拟人角色。'}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '免责声明',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                for (final line in kDisclaimerBody)
                  Text(
                    line,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.55,
                      color: ComicColors.ink.withValues(alpha: 0.75),
                    ),
                  ),
                const SizedBox(height: 10),
                const Text(
                  '商标说明',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  kTrademarkNote,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.55,
                    color: ComicColors.ink.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 12),
                ComicButton(
                  label: '再看一遍免责声明',
                  color: ComicColors.cyan,
                  fontSize: 13,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  onTap: () => showDisclaimerDialog(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editNickname(BuildContext context, WidgetRef ref, String current) {
    final controller = TextEditingController(text: current);
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ComicBox(
          color: ComicColors.yellow,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('锐评人昵称', style: TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: ComicColors.white,
                  border: Border.all(color: ComicColors.ink, width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: controller,
                  maxLength: 12,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
              ),
              const SizedBox(height: 12),
              ComicButton(
                label: '保存',
                color: ComicColors.green,
                fontSize: 14,
                onTap: () {
                  final name = controller.text.trim();
                  if (name.isNotEmpty) {
                    ref.read(appProvider.notifier).setNickname(name);
                  }
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends ConsumerWidget {
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ResultTile({
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(appProvider).results[index];
    final library = ref.watch(libraryProvider).valueOrNull;
    final persona = library?.personaById(result.personaId);
    final tier = library?.tierByKey(result.tierKey);

    return ComicBox(
      color: ComicColors.white,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          Text(result.modelEmoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.modelName,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  persona == null ? '' : '${persona.emoji} ${persona.name}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (tier != null) Sticker(text: tier.name, color: tier.color),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.delete_outline, size: 20),
          ),
        ],
      ),
    );
  }
}
