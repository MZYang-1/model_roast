import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:model_roast/main.dart';
import 'package:model_roast/providers/app_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Map<String, Object>? prefs,
}) async {
  // prefs 为 null 时不重置 mock，用来验证上一次运行写入的确认状态是否留住了。
  if (prefs != null) SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(instance)],
      child: const ModelRoastApp(),
    ),
  );
  // 素材是异步加载的，等到弹窗或首页出现为止。
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.text('开始前先读一下').evaluate().isNotEmpty ||
        find.text('给它做个 AI 格测试').evaluate().isNotEmpty) {
      break;
    }
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('首次启动弹出免责声明，确认后不再出现', (tester) async {
    await pumpApp(tester, prefs: {});

    expect(find.text('开始前先读一下'), findsOneWidget);
    expect(find.text('我看懂了'), findsOneWidget);
    // 不可绕过：没有「跳过」这类出口。
    expect(find.text('跳过'), findsNothing);

    await tester.tap(find.text('我看懂了'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('开始前先读一下'), findsNothing);

    // 不重置 mock，直接重启 App，验证确认状态已经写进本地存储。
    await pumpApp(tester);
    expect(find.text('开始前先读一下'), findsNothing);
    expect(find.text('给它做个 AI 格测试'), findsOneWidget);
  });
}
