import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';

import 'en_table.dart';

/// 界面语言。`code` 用于持久化与 `MaterialApp.locale`，`label` 是选项里显示的本族语言名。
enum UiLang {
  zh('zh', '简体中文'),
  en('en', 'English');

  const UiLang(this.code, this.label);
  final String code;
  final String label;
}

/// 轻量本地化层。
///
/// 设计取舍：本项目原本全部是硬编码中文字面量，没有 gen-l10n 代码生成。
/// 这里用「中文原文作 key」的运行时词典，好处是改动面最小、漏翻时自动回落中文
/// （不会出现空白或 `missing value`）；代价是中文文案改字时需要同步 `en_table.dart`
/// 的 key，可用 [unusedKeys] 做检查。
///
/// 词典查找发生在 build/paint 期间，因此语言切换后必须让页面重建
/// （`main.dart` 里用 `KeyedSubtree(key: ValueKey(lang))` 强制重挂载）。
class L10n {
  L10n._();

  static const prefsKey = 'ui_lang';

  /// 当前界面语言。启动时由 [resolve] 设置。
  static UiLang lang = UiLang.zh;

  /// 用户选择的模式：`'system'`（跟随系统）、`'zh'`、`'en'`。
  static String mode = 'system';

  /// 语言变化通知：MaterialApp 外层监听它，切语言时整树重建。
  static final ValueNotifier<UiLang> notifier = ValueNotifier(UiLang.zh);

  static bool get isEn => lang == UiLang.en;

  /// 静态文案翻译。
  static String s(String zh) {
    if (!isEn) return zh;
    final hit = enTable[zh];
    return hit ?? zh;
  }

  /// 带占位符的文案，占位符写作 `{n}`。
  static String f(String zh, Map<String, String> args) {
    var out = s(zh);
    args.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }

  /// 运营内容（题目、人格、吐槽）取文案：英文字段缺失时回落中文。
  static String pick(String zh, String? enText) {
    if (isEn && enText != null && enText.isNotEmpty) return enText;
    return zh;
  }

  /// 按系统语言推断：中文环境走中文，其余走英文。
  static UiLang fromSystem(List<Locale> locales) {
    for (final l in locales) {
      final code = l.languageCode.toLowerCase();
      if (code == 'zh') return UiLang.zh;
      if (code.isNotEmpty) return UiLang.en;
    }
    return UiLang.zh;
  }

  /// 用户手动选过就听用户的，否则跟随系统。
  static UiLang resolve(SharedPreferences prefs, List<Locale> systemLocales) {
    final saved = prefs.getString(prefsKey) ?? 'system';
    mode = saved;
    final next = switch (saved) {
      'en' => UiLang.en,
      'zh' => UiLang.zh,
      _ => fromSystem(systemLocales),
    };
    lang = next;
    notifier.value = next;
    return next;
  }

  /// [value] 传 null 表示跟随系统。
  static Future<void> saveMode(
    SharedPreferences prefs,
    String modeValue,
    List<Locale> systemLocales,
  ) async {
    mode = modeValue;
    lang = switch (modeValue) {
      'en' => UiLang.en,
      'zh' => UiLang.zh,
      _ => fromSystem(systemLocales),
    };
    notifier.value = lang;
    await prefs.setString(prefsKey, modeValue);
  }

  /// 词典里有、但当前代码里已经找不到的 key —— 中文原文改字后留下的死条目。
  static List<String> unusedKeys(Iterable<String> used) {
    final usedSet = used.toSet();
    return enTable.keys
        .where((k) => !usedSet.contains(k))
        .toList(growable: false);
  }
}
