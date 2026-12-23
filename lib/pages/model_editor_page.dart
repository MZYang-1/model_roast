import 'package:flutter/material.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';

/// 自定义添加模型，应对新模型发布。
class ModelEditorPage extends ConsumerStatefulWidget {
  const ModelEditorPage({super.key});

  @override
  ConsumerState<ModelEditorPage> createState() => _ModelEditorPageState();
}

class _ModelEditorPageState extends ConsumerState<ModelEditorPage> {
  final _name = TextEditingController();
  final _vendor = TextEditingController();
  final _tagline = TextEditingController();
  final _emoji = TextEditingController(text: '🤖');
  String _category = 'text';
  String _region = '国内';
  Color _color = ComicColors.purple;

  @override
  void dispose() {
    _name.dispose();
    _vendor.dispose();
    _tagline.dispose();
    _emoji.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final model = AiModel(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      vendor: _vendor.text.trim().isEmpty ? L10n.s('自定义') : _vendor.text.trim(),
      region: _region,
      category: _category,
      color: _color,
      emoji: _emoji.text.trim().isEmpty ? '🤖' : _emoji.text.trim(),
      tagline: _tagline.text.trim().isEmpty
          ? L10n.s('新来的，还不知道什么脾气')
          : _tagline.text.trim(),
      base: const {
        'iq': 70,
        'eq': 60,
        'stubborn': 50,
        'hallucination': 50,
        'value': 60,
        'obedience': 60,
      },
      custom: true,
    );
    ref.read(appProvider.notifier).addCustomModel(model);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(L10n.s('自定义模型'))),
      body: HalftoneBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Field(
              label: L10n.s('模型名称'),
              controller: _name,
              hint: L10n.s('比如：XX-Pro'),
            ),
            const SizedBox(height: 14),
            _Field(
              label: L10n.s('厂商'),
              controller: _vendor,
              hint: L10n.s('比如：某某科技'),
            ),
            const SizedBox(height: 14),
            _Field(
              label: L10n.s('一句话槽点'),
              controller: _tagline,
              hint: L10n.s('它最让你无语的一点'),
            ),
            const SizedBox(height: 14),
            _Field(label: 'Emoji', controller: _emoji, hint: L10n.s('一个表情当头像')),
            const SizedBox(height: 18),
            Text(L10n.s('分类'), style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (key, label) in [
                  ('text', L10n.s('文本')),
                  ('image', L10n.s('图像')),
                  ('video', L10n.s('视频')),
                  ('audio', L10n.s('音频')),
                ])
                  GestureDetector(
                    onTap: () => setState(() => _category = key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _category == key
                            ? ComicColors.ink
                            : ComicColors.white,
                        border: Border.all(color: ComicColors.ink, width: 2.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _category == key
                              ? ComicColors.yellow
                              : ComicColors.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(L10n.s('地区'), style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final r in ['国内', '海外'])
                  GestureDetector(
                    onTap: () => setState(() => _region = r),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _region == r
                            ? ComicColors.pink
                            : ComicColors.white,
                        border: Border.all(color: ComicColors.ink, width: 2.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        L10n.s(r),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _region == r
                              ? ComicColors.white
                              : ComicColors.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(L10n.s('头像底色'), style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: [
                for (final c in ComicColors.accents)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ComicColors.ink,
                          width: _color == c ? 5 : 2.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            ComicButton(
              label: L10n.s('保存'),
              color: ComicColors.green,
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;

  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        ComicBox(
          color: ComicColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: TextField(
            controller: controller,
            style: const TextStyle(fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
            ),
          ),
        ),
      ],
    );
  }
}
