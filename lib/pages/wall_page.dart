import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import '../models/result.dart';
import '../providers/app_provider.dart';
import '../theme/comic_theme.dart';
import 'share_preview_page.dart';

class WallPage extends ConsumerWidget {
  const WallPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).valueOrNull;
    final app = ref.watch(appProvider);

    return HalftoneBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          ComicBox(
            color: ComicColors.pink,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    '吐槽墙',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: ComicColors.white,
                    ),
                  ),
                ),
                ComicButton(
                  label: '随机来一条',
                  color: ComicColors.yellow,
                  fontSize: 14,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  onTap: library == null
                      ? null
                      : () => _showRandom(context, ref, library, app),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (app.posts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Text(
                '还没有吐槽，点右下角写第一条',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          for (var i = 0; i < app.posts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _PostCard(
                post: app.posts[i],
                accent: ComicColors.accents[i % ComicColors.accents.length],
              ),
            ),
        ],
      ),
    );
  }

  void _showRandom(
    BuildContext context,
    WidgetRef ref,
    ContentLibrary library,
    AppState app,
  ) {
    final pool = <String>[
      ...library.allCategoryRoasts,
      ...library.modelRoasts.values.expand((e) => e),
    ];
    final roast = pool[math.Random().nextInt(pool.length)];
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ComicBox(
          color: ComicColors.yellow,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Sticker(text: '今日吐槽', color: ComicColors.white),
              const SizedBox(height: 14),
              Text(
                '「$roast」',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ComicButton(
                    label: '再来一条',
                    color: ComicColors.white,
                    fontSize: 14,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _showRandom(context, ref, library, app);
                    },
                  ),
                  ComicButton(
                    label: '收下',
                    color: ComicColors.green,
                    fontSize: 14,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    onTap: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostCard extends ConsumerWidget {
  final RoastPost post;
  final Color accent;

  const _PostCard({required this.post, required this.accent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ComicBox(
      color: ComicColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Sticker(text: post.modelName, color: accent),
              const Spacer(),
              Text(
                _formatTime(post.time),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: ComicColors.ink.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            post.content,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              GestureDetector(
                onTap: () => ref.read(appProvider.notifier).likePost(post.id),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, size: 18, color: ComicColors.red),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likes}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SharePreviewPage(
                      post: post,
                      fileName: 'roast_${post.id}',
                      shareText: '「${post.content}」—— 吐槽 ${post.modelName}',
                    ),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.share, size: 18),
                    SizedBox(width: 4),
                    Text('分享', style: TextStyle(fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => ref.read(appProvider.notifier).removePost(post.id),
                child: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ComposeRoastPage extends ConsumerStatefulWidget {
  const ComposeRoastPage({super.key});

  @override
  ConsumerState<ComposeRoastPage> createState() => _ComposeRoastPageState();
}

class _ComposeRoastPageState extends ConsumerState<ComposeRoastPage> {
  final _controller = TextEditingController();
  String? _modelId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider).valueOrNull;
    final app = ref.watch(appProvider);
    if (library == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final models = [...library.models, ...app.customModels];
    _modelId ??= models.first.id;

    return Scaffold(
      appBar: AppBar(title: const Text('写吐槽')),
      body: HalftoneBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('吐槽对象', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            ComicBox(
              color: ComicColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _modelId,
                  items: [
                    for (final m in models)
                      DropdownMenuItem(
                        value: m.id,
                        child: Text(
                          '${m.emoji} ${m.name}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _modelId = v),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('吐槽内容', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            ComicBox(
              color: ComicColors.white,
              child: TextField(
                controller: _controller,
                maxLines: 6,
                maxLength: 200,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: '它又干什么离谱的事了？',
                ),
              ),
            ),
            const SizedBox(height: 20),
            ComicButton(
              label: '发布到我的吐槽墙',
              color: ComicColors.green,
              onTap: () {
                final content = _controller.text.trim();
                if (content.isEmpty || _modelId == null) return;
                final model = models.firstWhere((m) => m.id == _modelId);
                ref.read(appProvider.notifier).addPost(
                      RoastPost(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        modelId: model.id,
                        modelName: model.name,
                        content: content,
                        createdAt: DateTime.now().millisecondsSinceEpoch,
                      ),
                    );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _formatTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return '刚刚';
  if (diff.inHours < 1) return '${diff.inMinutes} 分钟前';
  if (diff.inDays < 1) return '${diff.inHours} 小时前';
  if (diff.inDays < 30) return '${diff.inDays} 天前';
  return '${time.year}-${time.month}-${time.day}';
}
