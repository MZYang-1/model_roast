import 'dart:convert';
import 'package:model_roast/l10n/l10n.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/content.dart';
import '../models/result.dart';

/// 本地存储：全部数据以 JSON 存在 SharedPreferences，无任何网络请求。
class LocalStore {
  static const _kResults = 'results';
  static const _kPosts = 'posts';
  static const _kCustomModels = 'custom_models';
  static const _kTierBoard = 'tier_board';
  static const _kNickname = 'nickname';
  static const _kDisclaimer = 'disclaimer_accepted';

  final SharedPreferences _prefs;

  LocalStore(this._prefs);

  List<TestResult> loadResults() => _readList(_kResults, TestResult.fromJson);

  Future<void> saveResults(List<TestResult> items) =>
      _writeList(_kResults, items.map((e) => e.toJson()).toList());

  List<RoastPost> loadPosts() => _readList(_kPosts, RoastPost.fromJson);

  Future<void> savePosts(List<RoastPost> items) =>
      _writeList(_kPosts, items.map((e) => e.toJson()).toList());

  List<AiModel> loadCustomModels() =>
      _readList(_kCustomModels, AiModel.fromJson);

  Future<void> saveCustomModels(List<AiModel> items) =>
      _writeList(_kCustomModels, items.map((e) => e.toJson()).toList());

  Map<String, String> loadTierBoard() {
    final raw = _prefs.getString(_kTierBoard);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as String),
    );
  }

  Future<void> saveTierBoard(Map<String, String> board) =>
      _prefs.setString(_kTierBoard, jsonEncode(board));

  String loadNickname() => _prefs.getString(_kNickname) ?? L10n.s('匿名锐评人');

  Future<void> saveNickname(String name) => _prefs.setString(_kNickname, name);

  bool loadDisclaimerAccepted() => _prefs.getBool(_kDisclaimer) ?? false;

  Future<void> saveDisclaimerAccepted() => _prefs.setBool(_kDisclaimer, true);

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => parse(e as Map<String, dynamic>)).toList();
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> data) =>
      _prefs.setString(key, jsonEncode(data));
}
