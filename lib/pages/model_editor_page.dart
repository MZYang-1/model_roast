import 'package:flutter/material.dart';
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
      vendor: _vendor.text.trim().isEmpty ? '自定义' : _vendor.text.trim(),
      region: _region,
      category: _category,
      color: _color,
      emoji: _emoji.text.trim().isEmpty ? '🤖' : _emoji.text.trim(),
      tagline: _tagline.text.trim().isEmpty ? '新来的，还不知道什么脾气' : _tagline.text.trim(),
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
      appBar: AppBar(title: const Text('自定义模型')),
      body: HalftoneBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Field(label: '模型名称', controller: _name, hint: '比如：XX-Pro'),
            const SizedBox(height: 14),
            _Field(label: '厂商', controller: _vendor, hint: '比如：某某科技'),
            const SizedBox(height: 14),
            _Field(label: '一句话槽点', controller: _tagline, hint: '它最让你无语的一点'),
            const SizedBox(height: 14),
            _Field(label: 'Emoji', controller: _emoji, hint: '一个表情当头像'),
            const SizedBox(height: 18),
            const Text('分类', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (key, label) in const [
                  ('text', '文本'),
                  ('image', '图像'),
                  ('video', '视频'),
                  ('audio', '音频'),
                ])
                  GestureDetector(
                    onTap: () => setState(() => _category = key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
            const Text('地区', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final r in const ['国内', '海外'])
                  GestureDetector(
                    onTap: () => setState(() => _region = r),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _region == r ? ComicColors.pink : ComicColors.white,
                        border: Border.all(color: ComicColors.ink, width: 2.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        r,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _region == r ? ComicColors.white : ComicColors.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('头像底色', style: TextStyle(fontWeight: FontWeight.w900)),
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
            ComicButton(label: '保存', color: ComicColors.green, onTap: _save),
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
