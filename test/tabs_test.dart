import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:model_roast/main.dart';
import 'package:model_roast/pages/tier_board_page.dart';
import 'package:model_roast/providers/app_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 手动推进若干帧，等动画与异步加载结束。
Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 底部导航与标题栏文字可能同名，统一在导航栏内查找。
Finder nav(String label) => find.descendant(
      of: find.byKey(const Key('bottomNav')),
      matching: find.text(label),
    );

void main() {
  testWidgets('吐槽墙、段位榜、我的三个页面可用', (tester) async {
    SharedPreferences.setMockInitialValues({'disclaimer_accepted': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const ModelRoastApp(),
      ),
    );
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('给它做个 AI 格测试').evaluate().isNotEmpty) break;
    }
    await settle(tester);

    await tester.tap(nav('吐槽墙'));
    await settle(tester);
    expect(find.text('还没有吐槽，点右下角写第一条'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '它又一本正经地胡说了');
    await tester.tap(find.text('发布到我的吐槽墙'));
    await settle(tester);
    expect(find.text('它又一本正经地胡说了'), findsOneWidget);

    await tester.tap(nav('段位榜'));
    await settle(tester);
    final boardList = find.descendant(
      of: find.byType(TierBoardPage),
      matching: find.byType(ListView),
    );
    await tester.dragUntilVisible(
      find.text('未上榜的模型'),
      boardList,
      const Offset(0, -300),
    );
    await settle(tester);
    expect(find.text('未上榜的模型'), findsOneWidget);
    await tester.tap(find.text('🧠 ChatGPT').first);
    await settle(tester);
    await tester.tap(find.text('夯 · 闭眼用'));
    await settle(tester);

    await tester.tap(nav('我的'));
    await settle(tester);
    expect(find.text('测试记录'), findsOneWidget);
    expect(find.text('我的自定义模型'), findsOneWidget);
  });
}
