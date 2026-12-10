import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/content.dart';
import '../models/result.dart';
import '../services/local_store.dart';

final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider 未初始化'),
);

final localStoreProvider = Provider<LocalStore>(
  (ref) => LocalStore(ref.watch(sharedPrefsProvider)),
);

final libraryProvider = FutureProvider<ContentLibrary>((ref) async {
  return ContentLibrary.load();
});

class AppState {
  final List<TestResult> results;
  final List<RoastPost> posts;
  final List<AiModel> customModels;
  final Map<String, String> tierBoard;
  final String nickname;

  /// 首次启动的免责声明是否已确认。
  final bool disclaimerAccepted;

  const AppState({
    required this.results,
    required this.posts,
    required this.customModels,
    required this.tierBoard,
    required this.nickname,
    this.disclaimerAccepted = false,
  });

  AppState copyWith({
    List<TestResult>? results,
    List<RoastPost>? posts,
    List<AiModel>? customModels,
    Map<String, String>? tierBoard,
    String? nickname,
    bool? disclaimerAccepted,
  }) =>
      AppState(
        results: results ?? this.results,
        posts: posts ?? this.posts,
        customModels: customModels ?? this.customModels,
        tierBoard: tierBoard ?? this.tierBoard,
        nickname: nickname ?? this.nickname,
        disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
      );
}

class AppNotifier extends StateNotifier<AppState> {
  final LocalStore _store;

  AppNotifier(this._store)
      : super(
          AppState(
            results: _store.loadResults(),
            posts: _store.loadPosts(),
            customModels: _store.loadCustomModels(),
            tierBoard: _store.loadTierBoard(),
            nickname: _store.loadNickname(),
            disclaimerAccepted: _store.loadDisclaimerAccepted(),
          ),
        );

  Future<void> acceptDisclaimer() async {
    state = state.copyWith(disclaimerAccepted: true);
    await _store.saveDisclaimerAccepted();
  }

  Future<void> addResult(TestResult result) async {
    final next = [result, ...state.results];
    state = state.copyWith(results: next);
    await _store.saveResults(next);
  }

  Future<void> removeResult(String id) async {
    final next = state.results.where((e) => e.id != id).toList();
    state = state.copyWith(results: next);
    await _store.saveResults(next);
  }

  Future<void> addPost(RoastPost post) async {
    final next = [post, ...state.posts];
    state = state.copyWith(posts: next);
    await _store.savePosts(next);
  }

  Future<void> removePost(String id) async {
    final next = state.posts.where((e) => e.id != id).toList();
    state = state.copyWith(posts: next);
    await _store.savePosts(next);
  }

  Future<void> likePost(String id) async {
    final next = state.posts
        .map((p) => p.id == id ? p.copyWith(likes: p.likes + 1) : p)
        .toList();
    state = state.copyWith(posts: next);
    await _store.savePosts(next);
  }

  Future<void> addCustomModel(AiModel model) async {
    final next = [...state.customModels, model];
    state = state.copyWith(customModels: next);
    await _store.saveCustomModels(next);
  }

  Future<void> removeCustomModel(String id) async {
    final next = state.customModels.where((e) => e.id != id).toList();
    state = state.copyWith(customModels: next);
    await _store.saveCustomModels(next);
  }

  Future<void> setTier(String modelId, String tierKey) async {
    final next = Map<String, String>.from(state.tierBoard);
    if (next[modelId] == tierKey) {
      next.remove(modelId);
    } else {
      next[modelId] = tierKey;
    }
    state = state.copyWith(tierBoard: next);
    await _store.saveTierBoard(next);
  }

  Future<void> clearTierBoard() async {
    state = state.copyWith(tierBoard: {});
    await _store.saveTierBoard({});
  }

  Future<void> setNickname(String name) async {
    state = state.copyWith(nickname: name);
    await _store.saveNickname(name);
  }
}

final appProvider = StateNotifierProvider<AppNotifier, AppState>(
  (ref) => AppNotifier(ref.watch(localStoreProvider)),
);
