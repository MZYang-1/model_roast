import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';
import 'model_editor_page.dart';
import 'quiz_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _category = 'text';
  String _region = '全部';

  static const _categories = [
    ('text', '文本'),
    ('image', '图像'),
    ('video', '视频'),
    ('audio', '音频'),
  ];

  @override
  Widget build(BuildContext context) {
    final libraryAsync = ref.watch(libraryProvider);
    final app = ref.watch(appProvider);

    return libraryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('素材加载失败：$e')),
      data: (library) {
        final all = [...library.models, ...app.customModels];
        final models = all
            .where((m) => m.category == _category)
            .where((m) => _region == '全部' || m.region == _region)
            .toList();

        return HalftoneBackground(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              _HeroBanner(count: all.length),
              const SizedBox(height: 18),
              _CategoryTabs(
                categories: _categories,
                selected: _category,
                onSelect: (c) => setState(() => _category = c),
              ),
              const SizedBox(height: 12),
              _RegionFilter(
                selected: _region,
                onSelect: (r) => setState(() => _region = r),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < models.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ModelCard(
                    model: models[i],
                    accent: ComicColors.accents[i % ComicColors.accents.length],
                  ),
                ),
              if (models.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    '这个分类还没有模型，点右下角加一个',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              const SizedBox(height: 8),
              Center(
                child: ComicButton(
                  label: '自定义添加模型',
                  color: ComicColors.cyan,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ModelEditorPage()),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final int count;

  const _HeroBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return ComicBox(
      color: ComicColors.yellow,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '给它做个 AI 格测试',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                ),
              ),
              Transform.rotate(
                angle: 0.12,
                child: const Sticker(
                  text: '锐评',
                  color: ComicColors.pink,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '选一个模型，回答 11 道题，看它到底是什么人格、排在哪个段位。',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ComicColors.ink,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '已收录 $count 个模型',
              style: const TextStyle(
                color: ComicColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  final List<(String, String)> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  const _CategoryTabs({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (key, label) in categories)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => onSelect(key),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected == key
                        ? ComicColors.ink
                        : ComicColors.white,
                    border: Border.all(color: ComicColors.ink, width: 3),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(color: ComicColors.ink, offset: Offset(3, 3)),
                    ],
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: selected == key
                          ? ComicColors.yellow
                          : ComicColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RegionFilter extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _RegionFilter({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const regions = ['全部', '国内', '海外'];
    return Row(
      children: [
        for (final r in regions)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(r),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: selected == r ? ComicColors.pink : ComicColors.white,
                  border: Border.all(color: ComicColors.ink, width: 2.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: selected == r
                        ? ComicColors.white
                        : ComicColors.ink,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ModelCard extends StatelessWidget {
  final AiModel model;
  final Color accent;

  const _ModelCard({required this.model, required this.accent});

  @override
  Widget build(BuildContext context) {
    return ComicBox(
      color: ComicColors.white,
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => QuizPage(model: model)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              border: Border.all(color: ComicColors.ink, width: 3),
            ),
            child: Text(model.emoji, style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        model.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: model.region == '国内'
                            ? ComicColors.red
                            : ComicColors.cyan,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        model.region,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: ComicColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  model.vendor,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ComicColors.ink.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  model.tagline,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, size: 18),
        ],
      ),
    );
  }
}
