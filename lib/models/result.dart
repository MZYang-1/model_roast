import 'dart:math' as math;

import '../models/content.dart';

/// 一次人格测试的结果。
class TestResult {
  final String id;
  final String modelId;
  final String modelName;
  final String modelEmoji;
  final Map<String, int> scores;
  final String personaId;
  final String tierKey;
  final List<String> roasts;
  final List<String> reads;
  final int createdAt;

  const TestResult({
    required this.id,
    required this.modelId,
    required this.modelName,
    required this.modelEmoji,
    required this.scores,
    required this.personaId,
    required this.tierKey,
    required this.roasts,
    required this.reads,
    required this.createdAt,
  });

  factory TestResult.fromJson(Map<String, dynamic> json) => TestResult(
        id: json['id'] as String,
        modelId: json['modelId'] as String,
        modelName: json['modelName'] as String,
        modelEmoji: (json['modelEmoji'] as String?) ?? '🤖',
        scores: ((json['scores'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        personaId: json['personaId'] as String,
        tierKey: json['tierKey'] as String,
        roasts: ((json['roasts'] as List?) ?? const []).cast<String>(),
        reads: ((json['reads'] as List?) ?? const []).cast<String>(),
        createdAt: (json['createdAt'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'modelId': modelId,
        'modelName': modelName,
        'modelEmoji': modelEmoji,
        'scores': scores,
        'personaId': personaId,
        'tierKey': tierKey,
        'roasts': roasts,
        'reads': reads,
        'createdAt': createdAt,
      };

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(createdAt);
}

/// 吐槽墙上的一条用户吐槽。
class RoastPost {
  final String id;
  final String modelId;
  final String modelName;
  final String content;
  final int createdAt;
  final int likes;

  const RoastPost({
    required this.id,
    required this.modelId,
    required this.modelName,
    required this.content,
    required this.createdAt,
    this.likes = 0,
  });

  factory RoastPost.fromJson(Map<String, dynamic> json) => RoastPost(
        id: json['id'] as String,
        modelId: json['modelId'] as String,
        modelName: (json['modelName'] as String?) ?? '',
        content: json['content'] as String,
        createdAt: (json['createdAt'] as num).toInt(),
        likes: ((json['likes'] as num?) ?? 0).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'modelId': modelId,
        'modelName': modelName,
        'content': content,
        'createdAt': createdAt,
        'likes': likes,
      };

  RoastPost copyWith({int? likes}) => RoastPost(
        id: id,
        modelId: modelId,
        modelName: modelName,
        content: content,
        createdAt: createdAt,
        likes: likes ?? this.likes,
      );

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(createdAt);
}

/// 计分引擎：把用户选项的加减分叠到模型基准分上，再算人格与段位。
class Scoring {
  static Map<String, int> computeScores(
    AiModel model,
    List<QuizOption> chosen,
  ) {
    final scores = Map<String, int>.from(model.base);
    for (final option in chosen) {
      option.scores.forEach((k, delta) {
        scores[k] = (scores[k] ?? 60) + delta;
      });
    }
    return scores.map((k, v) => MapEntry(k, v.clamp(0, 100)));
  }

  /// 综合分：智商、情商、性价比加分，幻觉与嘴硬扣分。
  static double composite(Map<String, int> s) {
    double v(String k) => s[k]!.toDouble();
    return v('iq') * 0.30 +
        v('eq') * 0.15 +
        v('value') * 0.20 +
        v('obedience') * 0.10 +
        (100 - v('hallucination')) * 0.20 +
        (100 - v('stubborn')) * 0.05;
  }

  static String tierKeyFor(Map<String, int> scores) {
    final c = composite(scores);
    if (c >= 78) return 'hang';
    if (c >= 68) return 'top';
    if (c >= 58) return 'human';
    if (c >= 48) return 'npc';
    return 'done';
  }

  /// 人格匹配：与预设人格向量做最近邻。
  static Persona matchPersona(
    Map<String, int> scores,
    List<Persona> personas,
  ) {
    Persona best = personas.first;
    double bestDistance = double.infinity;
    for (final p in personas) {
      var d = 0.0;
      for (final k in kDimKeys) {
        final diff = (scores[k]! - p.vector[k]!).toDouble();
        d += diff * diff;
      }
      if (d < bestDistance) {
        bestDistance = d;
        best = p;
      }
    }
    return best;
  }

  /// 人格匹配度百分比，用于结果页展示「像了 XX%」。
  static int similarity(Map<String, int> scores, Persona persona) {
    var d = 0.0;
    for (final k in kDimKeys) {
      final diff = (scores[k]! - persona.vector[k]!).toDouble();
      d += diff * diff;
    }
    final rms = math.sqrt(d / kDimKeys.length);
    return (100 - rms).clamp(0, 100).round();
  }
}
