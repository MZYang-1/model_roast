import 'dart:convert';
import 'package:flutter/services.dart';

/// 六维度的键，顺序固定，用于雷达图与卡片渲染。
const kDimKeys = ['iq', 'eq', 'stubborn', 'hallucination', 'value', 'obedience'];

/// 六个维度的中文名。
const kDimNames = {
  'iq': '智商',
  'eq': '情商',
  'stubborn': '嘴硬',
  'hallucination': '幻觉',
  'value': '性价比',
  'obedience': '服从性',
};

class Dimension {
  final String key;
  final String name;
  final String short;
  final String desc;

  const Dimension({
    required this.key,
    required this.name,
    required this.short,
    required this.desc,
  });

  factory Dimension.fromJson(Map<String, dynamic> json) => Dimension(
        key: json['key'] as String,
        name: json['name'] as String,
        short: json['short'] as String,
        desc: json['desc'] as String,
      );
}

class Tier {
  final String key;
  final String name;
  final String desc;
  final Color color;

  const Tier({
    required this.key,
    required this.name,
    required this.desc,
    required this.color,
  });

  factory Tier.fromJson(Map<String, dynamic> json) => Tier(
        key: json['key'] as String,
        name: json['name'] as String,
        desc: json['desc'] as String,
        color: _parseColor(json['color'] as String),
      );
}

class AiModel {
  final String id;
  final String name;
  final String vendor;
  final String region;
  final String category;
  final Color color;
  final String emoji;
  final String tagline;
  final Map<String, int> base;
  final bool custom;

  const AiModel({
    required this.id,
    required this.name,
    required this.vendor,
    required this.region,
    required this.category,
    required this.color,
    required this.emoji,
    required this.tagline,
    required this.base,
    this.custom = false,
  });

  factory AiModel.fromJson(Map<String, dynamic> json) {
    final rawBase = (json['base'] as Map?) ?? const {};
    return AiModel(
      id: json['id'] as String,
      name: json['name'] as String,
      vendor: (json['vendor'] as String?) ?? '未知厂商',
      region: (json['region'] as String?) ?? '国内',
      category: (json['category'] as String?) ?? 'text',
      color: _parseColor((json['color'] as String?) ?? '#6366F1'),
      emoji: (json['emoji'] as String?) ?? '🤖',
      tagline: (json['tagline'] as String?) ?? '',
      base: {
        for (final k in kDimKeys) k: (rawBase[k] as num?)?.toInt() ?? 60,
      },
      custom: (json['custom'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'vendor': vendor,
        'region': region,
        'category': category,
        'color': '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
        'emoji': emoji,
        'tagline': tagline,
        'base': base,
        'custom': custom,
      };

  String get categoryLabel => switch (category) {
        'text' => '文本',
        'image' => '图像',
        'video' => '视频',
        'audio' => '音频',
        _ => '其他',
      };
}

class QuizOption {
  final String text;
  final Map<String, int> scores;
  final String? read;

  const QuizOption({required this.text, required this.scores, this.read});

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    final raw = (json['scores'] as Map?) ?? const {};
    return QuizOption(
      text: json['text'] as String,
      scores: {
        for (final e in raw.entries) e.key as String: (e.value as num).toInt(),
      },
      read: json['read'] as String?,
    );
  }
}

class QuizQuestion {
  final String id;
  final String text;
  final List<QuizOption> options;

  /// 经典实验的标题与引导语，普通问卷题为 null。
  final String? title;
  final String? intro;

  const QuizQuestion({
    required this.id,
    required this.text,
    required this.options,
    this.title,
    this.intro,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] as String,
        // 经典实验没有 text，用引导语作为题干。
        text: (json['text'] ?? json['intro'] ?? '') as String,
        title: json['title'] as String?,
        intro: json['intro'] as String?,
        options: (json['options'] as List)
            .map((e) => QuizOption.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Persona {
  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final String desc;
  final Map<String, int> vector;
  final List<String> roasts;

  const Persona({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.desc,
    required this.vector,
    required this.roasts,
  });

  factory Persona.fromJson(Map<String, dynamic> json) {
    final raw = json['vector'] as Map<String, dynamic>;
    return Persona(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      tagline: json['tagline'] as String,
      desc: json['desc'] as String,
      vector: {for (final k in kDimKeys) k: (raw[k] as num).toInt()},
      roasts: (json['roasts'] as List).cast<String>(),
    );
  }
}

/// 二次元拟人角色：给模型配的名字、人设与立绘。
class Character {
  final String modelId;
  final String name;
  final String title;
  final String personality;
  final String elements;
  final String catchphrase;
  final String voice;
  final List<String> roasts;

  /// 立绘是否已经出图。没出图的角色用 emoji 兜底展示。
  final bool hasBust;
  final bool hasFull;

  const Character({
    required this.modelId,
    required this.name,
    required this.title,
    required this.personality,
    required this.elements,
    required this.catchphrase,
    required this.voice,
    required this.roasts,
    this.hasBust = false,
    this.hasFull = false,
  });

  factory Character.fromJson(
    Map<String, dynamic> json, {
    bool hasBust = false,
    bool hasFull = false,
  }) =>
      Character(
        modelId: json['modelId'] as String,
        name: json['name'] as String,
        title: (json['title'] as String?) ?? '',
        personality: (json['personality'] as String?) ?? '',
        elements: (json['elements'] as String?) ?? '',
        catchphrase: (json['catchphrase'] as String?) ?? '',
        voice: (json['voice'] as String?) ?? '',
        roasts: ((json['roasts'] as List?) ?? const []).cast<String>(),
        hasBust: hasBust,
        hasFull: hasFull,
      );

  String get bustPath => 'assets/images/characters_web/${modelId}_bust.webp';
  String get fullPath => 'assets/images/characters_web/${modelId}_full.webp';
}

/// 内置素材库：模型清单、题目、人格、吐槽、角色，全部来自 assets/data/*.json。
class ContentLibrary {
  final List<Dimension> dimensions;
  final List<Tier> tiers;
  final List<AiModel> models;
  final List<QuizQuestion> questions;
  final List<QuizQuestion> experiments;
  final List<Persona> personas;
  final Map<String, List<String>> categories;
  final Map<String, List<String>> modelRoasts;
  final Map<String, Character> characters;

  const ContentLibrary({
    required this.dimensions,
    required this.tiers,
    required this.models,
    required this.questions,
    required this.experiments,
    required this.personas,
    required this.categories,
    required this.modelRoasts,
    required this.characters,
  });

  /// [read] 默认走 rootBundle，测试时可换成读文件，便于校验素材。
  static Future<ContentLibrary> load({
    Future<String> Function(String path)? read,
  }) async {
    final loader = read ?? (path) => rootBundle.loadString(path);
    Future<Map<String, dynamic>> readJson(String path) async =>
        jsonDecode(await loader(path)) as Map<String, dynamic>;

    final modelsJson = await readJson('assets/data/models.json');
    final questionsJson = await readJson('assets/data/questions.json');
    final personasJson = await readJson('assets/data/personas.json');
    final roastsJson = await readJson('assets/data/roasts.json');
    final charactersJson = await readJson('assets/data/characters.json');
    final artJson = await readJson('assets/data/character_art.json');
    final withBust = (artJson['bust'] as List).cast<String>().toSet();
    final withFull = (artJson['full'] as List).cast<String>().toSet();

    return ContentLibrary(
      dimensions: (modelsJson['dimensions'] as List)
          .map((e) => Dimension.fromJson(e as Map<String, dynamic>))
          .toList(),
      tiers: (modelsJson['tiers'] as List)
          .map((e) => Tier.fromJson(e as Map<String, dynamic>))
          .toList(),
      models: (modelsJson['models'] as List)
          .map((e) => AiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      questions: (questionsJson['questions'] as List)
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      experiments: (questionsJson['experiments'] as List)
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      personas: (personasJson['personas'] as List)
          .map((e) => Persona.fromJson(e as Map<String, dynamic>))
          .toList(),
      categories: (personasJson['categories'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as List).cast<String>()),
      ),
      modelRoasts: roastsJson.map(
        (k, v) => MapEntry(k, (v as List).cast<String>()),
      ),
      characters: {
        for (final e in (charactersJson['characters'] as List))
          (e as Map<String, dynamic>)['modelId'] as String: Character.fromJson(
            e,
            hasBust: withBust.contains(e['modelId'] as String),
            hasFull: withFull.contains(e['modelId'] as String),
          ),
      },
    );
  }

  Character? characterFor(String modelId) => characters[modelId];

  Tier tierByKey(String key) =>
      tiers.firstWhere((t) => t.key == key, orElse: () => tiers.last);

  AiModel? modelById(String id) {
    for (final m in models) {
      if (m.id == id) return m;
    }
    return null;
  }

  Persona personaById(String id) =>
      personas.firstWhere((p) => p.id == id, orElse: () => personas.first);

  /// 取某个模型的吐槽：专属优先，不足时用与其最弱维度对应的通用槽点补齐。
  List<String> roastsFor(AiModel model, Map<String, int> scores, {int count = 3}) {
    final result = <String>[];
    final own = List<String>.from(modelRoasts[model.id] ?? const []);
    own.shuffle();
    result.addAll(own.take(count));

    if (result.length < count) {
      final weak = _weakestCategories(scores);
      final pool = <String>[];
      for (final c in weak) {
        pool.addAll(categories[c] ?? const []);
      }
      pool.shuffle();
      for (final r in pool) {
        if (result.length >= count) break;
        if (!result.contains(r)) result.add(r);
      }
    }
    return result;
  }

  /// 找出与「槽点」相关的通用分类：幻觉、嘴硬、拒绝、涨价等。
  List<String> _weakestCategories(Map<String, int> scores) {
    final pairs = <MapEntry<String, double>>[];
    final v = scores;
    pairs.add(MapEntry('幻觉', v['hallucination']!.toDouble()));
    pairs.add(MapEntry('嘴硬', v['stubborn']!.toDouble()));
    pairs.add(MapEntry('拒绝', (100 - v['obedience']!).toDouble()));
    pairs.add(MapEntry('涨价', (100 - v['value']!).toDouble()));
    pairs.add(MapEntry('彩虹屁', v['eq']!.toDouble()));
    pairs.add(MapEntry('失忆', (100 - v['iq']!).toDouble()));
    pairs.sort((a, b) => b.value.compareTo(a.value));
    return pairs.map((e) => e.key).toList();
  }

  /// 通用吐槽池，供吐槽墙「随机来一条」使用。
  List<String> get allCategoryRoasts =>
      categories.values.expand((e) => e).toList();

  /// 结果页的吐槽组合：角色口吻、模型专属、人格各占一部分，共 [total] 条。
  /// 避免某一类把名额占满，导致其他吐槽永远看不到。
  List<String> composeRoasts(
    AiModel model,
    Map<String, int> scores,
    Persona persona, {
    Character? character,
    int total = 5,
  }) {
    final characterRoasts = (character?.roasts.toList()?..shuffle()) ?? <String>[];
    final personaRoasts = persona.roasts.toList()..shuffle();
    final modelRoasts = roastsFor(model, scores, count: 4);

    final characterQuota = characterRoasts.isEmpty ? 0 : 2;
    final modelQuota = total - characterQuota - 1;

    // 角色、模型、人格三类素材可能有内容重复，组合时去重。
    final picked = <String>[];
    final sources = <Iterable<String>>[
      characterRoasts.take(characterQuota),
      modelRoasts.take(modelQuota),
      personaRoasts.take(1),
      characterRoasts.skip(characterQuota),
      modelRoasts.skip(modelQuota),
      personaRoasts.skip(1),
    ];
    for (final source in sources) {
      for (final roast in source) {
        if (picked.length >= total) break;
        if (!picked.contains(roast)) picked.add(roast);
      }
    }
    return picked;
  }
}

Color _parseColor(String hex) {
  final clean = hex.replaceAll('#', '');
  final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean) ?? 0xFF6366F1;
  return Color(value);
}
