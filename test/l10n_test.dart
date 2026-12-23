import 'dart:io' show File;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:model_roast/main.dart';
import 'package:model_roast/models/content.dart';
import 'package:model_roast/pages/model_editor_page.dart';
import 'package:model_roast/providers/app_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpFrames(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder nav(String label) => find.descendant(
  of: find.byKey(const Key('bottomNav')),
  matching: find.text(label),
);

void usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

bool hasHan(String s) => RegExp(r'[一-鿿]').hasMatch(s);

Future<ContentLibrary> loadLibrary() =>
    ContentLibrary.load(read: (path) => File(path).readAsString());

void main() {
  late ContentLibrary lib;

  setUp(() async {
    L10n.lang = UiLang.zh;
    L10n.mode = 'system';
    L10n.notifier.value = UiLang.zh;
    // setUp 运行在真实异步区，提前把素材库读进内存供 widget 测试注入。
    lib = await loadLibrary();
  });

  test('英文内容覆盖完整，且吐槽金句与兜底查表在英文模式下仍正常', () async {
    expect(lib.questions.length + lib.experiments.length, 11);
    expect(lib.personas.length, 10);

    L10n.lang = UiLang.en;
    for (final q in [...lib.questions, ...lib.experiments]) {
      expect(q.text, isNotEmpty);
      expect(hasHan(q.text), isFalse, reason: '${q.id} 题干仍是中文');
      for (final o in q.options) {
        expect(hasHan(o.text), isFalse, reason: '${q.id} 选项仍是中文');
        if (o.read != null) {
          expect(hasHan(o.read!), isFalse, reason: '${q.id} 实验解读仍是中文');
        }
      }
    }
    for (final p in lib.personas) {
      expect(hasHan(p.name), isFalse);
      expect(hasHan(p.tagline), isFalse);
      expect(hasHan(p.desc), isFalse);
    }
    for (final t in lib.tiers) {
      expect(hasHan(t.name), isFalse);
      expect(hasHan(t.desc), isFalse);
    }
    for (final m in lib.models) {
      expect(m.tagline, isNotEmpty);
      expect(hasHan(m.tagline), isFalse, reason: '${m.id} tagline 未翻译');
    }

    // 自定义模型不在内置翻译表内：回落用户输入，region 不翻译。
    final custom = AiModel(
      id: 'custom_1',
      name: 'TestModel',
      vendor: 'V',
      region: '国内',
      category: 'text',
      color: const Color(0xFF000000),
      emoji: '🤖',
      tagline: '用户自己写的槽点',
      base: const {'iq': 60},
      custom: true,
    );
    expect(custom.tagline, '用户自己写的槽点');
    expect(custom.region, '国内');

    // 无专属吐槽的模型触发通用槽点池兜底：分类中文键不能被翻译。
    final orphan = AiModel(
      id: 'no_such_model',
      name: 'Orphan',
      vendor: 'V',
      region: '海外',
      category: 'text',
      color: const Color(0xFF000000),
      emoji: '🤖',
      tagline: 't',
      base: const {},
    );
    final roasts = lib.roastsFor(orphan, {
      'hallucination': 99,
      'stubborn': 90,
      'obedience': 10,
      'value': 20,
      'eq': 80,
      'iq': 30,
    }, count: 3);
    expect(roasts.length, 3);
    expect(
      lib.composeRoasts(
        custom,
        const {
          'iq': 50,
          'eq': 50,
          'stubborn': 50,
          'hallucination': 90,
          'value': 50,
          'obedience': 50,
        },
        lib.personas.first,
        total: 3,
      ),
      isNotEmpty,
    );

    // 切回中文后原值恢复。
    L10n.lang = UiLang.zh;
    expect(hasHan(lib.questions.first.text), isTrue);
    expect(lib.tiers.first.name, '夯');
  });

  testWidgets('英文模式下首页地区筛选仍然有效（数据值不随界面翻译）', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({
      'disclaimer_accepted': true,
      'ui_lang': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    L10n.resolve(prefs, const [Locale('en')]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          libraryProvider.overrideWith((ref) async => lib),
        ],
        child: const ModelRoastApp(),
      ),
    );
    for (var i = 0; i < 50 && find.text('ChatGPT').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await pumpFrames(tester);
    expect(find.byKey(const Key('bottomNav')), findsOneWidget);
    expect(nav('Test'), findsOneWidget);
    expect(nav('Mine'), findsOneWidget);

    // 切到 Domestic：国内模型在列表里，海外模型被过滤掉。
    await tester.tap(find.text('Domestic').first);
    await pumpFrames(tester, frames: 4);
    expect(find.text('DeepSeek'), findsWidgets);
    expect(find.text('ChatGPT'), findsNothing);

    // 切回 Overseas：ChatGPT 回来，豆包消失。
    await tester.tap(find.text('Overseas').first);
    await pumpFrames(tester, frames: 4);
    expect(find.text('ChatGPT'), findsWidgets);
    expect(find.text('豆包'), findsNothing);
  });

  testWidgets('英文模式下新增自定义模型：region 仍存中文原值', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({
      'disclaimer_accepted': true,
      'ui_lang': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    L10n.resolve(prefs, const [Locale('en')]);

    final container = ProviderContainer(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        libraryProvider.overrideWith((ref) async => lib),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ModelEditorPage()),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester);

    await tester.enterText(find.byType(TextField).first, 'MyModel');
    await tester.tap(find.text('Domestic').first);
    await tester.tap(find.text('Save'));
    await pumpFrames(tester);

    final customs = container.read(appProvider).customModels;
    expect(customs.length, 1);
    expect(customs.first.region, '国内');
  });

  testWidgets('我的页切换 English 立即全局生效并持久化', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({'disclaimer_accepted': true});
    final prefs = await SharedPreferences.getInstance();
    L10n.resolve(prefs, const [Locale('zh', 'CN')]);
    expect(L10n.lang, UiLang.zh);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          libraryProvider.overrideWith((ref) async => lib),
        ],
        child: const ModelRoastApp(),
      ),
    );
    for (var i = 0; i < 50 && find.text('ChatGPT').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await pumpFrames(tester);

    await tester.tap(nav('我的'));
    await pumpFrames(tester);
    await tester.dragUntilVisible(
      find.text('English'),
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await pumpFrames(tester, frames: 4);
    await tester.tap(find.text('English'));
    await pumpFrames(tester, frames: 6);

    expect(prefs.getString('ui_lang'), 'en');
    expect(L10n.lang, UiLang.en);
    expect(nav('Test'), findsOneWidget);
    expect(nav('Mine'), findsOneWidget);
  });

  testWidgets('英文完整闭环：答题 11 题 -> 英文报告（含金句提示）-> 分享卡片', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({
      'disclaimer_accepted': true,
      'ui_lang': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    L10n.resolve(prefs, const [Locale('en')]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          libraryProvider.overrideWith((ref) async => lib),
        ],
        child: const ModelRoastApp(),
      ),
    );
    await pumpFrames(tester);

    await tester.tap(find.text('ChatGPT'));
    await pumpFrames(tester);

    for (var i = 0; i < 11; i++) {
      expect(find.text('${i + 1}/11'), findsOneWidget);
      await tester.tap(find.text('A').first);
      await tester.pump(const Duration(milliseconds: 300));
      await pumpFrames(tester, frames: 6);
    }

    expect(find.text('The verdict'), findsOneWidget);

    final listView = find.descendant(
      of: find.byType(Scaffold),
      matching: find.byType(ListView),
    );
    const roastNote =
        'English roast lines are on the way — enjoying the original Chinese for now:';
    await tester.dragUntilVisible(
      find.text(roastNote),
      listView.last,
      const Offset(0, -300),
    );
    await pumpFrames(tester, frames: 4);
    expect(find.text(roastNote), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Create share card'),
      listView.last,
      const Offset(0, -300),
    );
    await pumpFrames(tester, frames: 4);
    await tester.tap(find.text('Create share card'));
    await pumpFrames(tester, frames: 12);
    expect(find.text('Share card'), findsOneWidget);
  });
}
