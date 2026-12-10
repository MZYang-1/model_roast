import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:model_roast/main.dart';
import 'package:model_roast/providers/app_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  /// 素材库是异步加载的，循环推进时间直到目标出现，避免被 loading 动画卡住。
  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('从首页选模型、答完 11 题、进入结果页', (tester) async {
    SharedPreferences.setMockInitialValues({'disclaimer_accepted': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const ModelRoastApp(),
      ),
    );
    await pumpUntil(tester, find.text('给它做个 AI 格测试'));

    expect(find.text('给它做个 AI 格测试'), findsOneWidget);
    expect(find.text('ChatGPT'), findsOneWidget);

    await tester.tap(find.text('ChatGPT'));
    await tester.pumpAndSettle();

    // 8 道问卷 + 3 个经典实验，共 11 题，每题选 A。
    for (var i = 0; i < 11; i++) {
      expect(find.text('${i + 1}/11'), findsOneWidget);
      await tester.tap(find.text('A').first);
      // 选项有 180ms 的过渡延迟，需要推进时间才能切到下一题。
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    expect(find.text('诊断结果'), findsOneWidget);
    // 有拟人角色的模型，结果页顶部展示立绘、名字与口头禅。
    expect(find.text('小普'), findsOneWidget);
    expect(find.text('「让我先给你讲讲这个问题的背景。」'), findsOneWidget);

    final resultList = find.descendant(
      of: find.byType(Scaffold),
      matching: find.byType(ListView),
    );
    await tester.dragUntilVisible(
      find.text('六维画像'),
      resultList.last,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.text('六维画像'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('生成分享卡片'),
      resultList.last,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.text('生成分享卡片'), findsOneWidget);

    await tester.tap(find.text('生成分享卡片'));
    await tester.pumpAndSettle();
    expect(find.text('分享卡片'), findsOneWidget);
    expect(find.text('分享到社交媒体'), findsOneWidget);
  });
}
