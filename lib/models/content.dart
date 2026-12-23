import 'dart:convert';
import 'package:model_roast/l10n/content_en.dart';
import 'package:model_roast/l10n/l10n.dart';
import 'package:flutter/services.dart';

/// 六维度的键，顺序固定，用于雷达图与卡片渲染。
const kDimKeys = [
  'iq',
  'eq',
  'stubborn',
  'hallucination',
  'value',
  'obedience',
];

/// 六个维度的名称。顶层 getter：每次读取按当前语言重新求值，支持 `kDimNames[k]`。
Map<String, String> get kDimNames => {
  'iq': L10n.s('智商'),
  'eq': L10n.s('情商'),
  'stubborn': L10n.s('嘴硬'),
  // 雷达图与维度条宽度有限，英文用短标签避免溢出。
  'hallucination': L10n.isEn ? 'Halluc.' : '幻觉',
  'value': L10n.s('性价比'),
  'obedience': L10n.isEn ? 'Obed.' : '服从性',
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
  final String _name;
  final String _desc;
  final Color color;

  const Tier({
    required this.key,
    required String name,
    required String desc,
    required this.color,
  }) : _name = name,
       _desc = desc;

  String get name => L10n.s(_name);
  String get desc => L10n.isEn ? (tierDescEn[key] ?? _desc) : _desc;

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
  final String _tagline;
  String get tagline => L10n.isEn ? (modelTaglineEn[id] ?? _tagline) : _tagline;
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
    required String tagline,
    required this.base,
    this.custom = false,
  }) : _tagline = tagline;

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
      base: {for (final k in kDimKeys) k: (rawBase[k] as num?)?.toInt() ?? 60},
      custom: (json['custom'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'vendor': vendor,
    'region': region,
    'category': category,
    'color':
        '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
    'emoji': emoji,
    'tagline': _tagline,
    'base': base,
    'custom': custom,
  };

  String get categoryLabel => switch (category) {
    'text' => L10n.s('文本'),
    'image' => L10n.s('图像'),
    'video' => L10n.s('视频'),
    'audio' => L10n.s('音频'),
    _ => L10n.s('其他'),
  };
}

class QuizOption {
  final String _text;
  final String? _read;
  final String? enText;
  final String? enRead;
  final Map<String, int> scores;

  const QuizOption({
    required String text,
    required this.scores,
    String? read,
    this.enText,
    this.enRead,
  }) : _text = text,
       _read = read;

  String get text => (L10n.isEn ? enText : null) ?? _text;
  String? get read => (L10n.isEn ? enRead : null) ?? _read;

  factory QuizOption.fromJson(
    Map<String, dynamic> json, {
    String? enText,
    String? enRead,
  }) {
    final raw = (json['scores'] as Map?) ?? const {};
    return QuizOption(
      text: json['text'] as String,
      scores: {
        for (final e in raw.entries) e.key as String: (e.value as num).toInt(),
      },
      read: json['read'] as String?,
      enText: enText,
      enRead: enRead,
    );
  }
}

class QuizQuestion {
  final String id;
  final String _text;
  final List<QuizOption> options;

  /// 经典实验的标题与引导语，普通问卷题为 null。
  final String? _title;
  final String? _intro;

  String get text => (L10n.isEn ? questionTextEn[id] : null) ?? _text;
  String? get title => (L10n.isEn ? questionTitleEn[id] : null) ?? _title;
  String? get intro => (L10n.isEn ? questionTextEn[id] : null) ?? _intro;

  const QuizQuestion({
    required this.id,
    required String text,
    required this.options,
    String? title,
    String? intro,
  }) : _text = text,
       _title = title,
       _intro = intro;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final optTexts = questionOptionsEn[id];
    final optReads = optionReadEn[id];
    final rawOpts = json['options'] as List;
    return QuizQuestion(
      id: id,
      // 经典实验没有 text，用引导语作为题干。
      text: (json['text'] ?? json['intro'] ?? '') as String,
      title: json['title'] as String?,
      intro: json['intro'] as String?,
      options: [
        for (var i = 0; i < rawOpts.length; i++)
          QuizOption.fromJson(
            rawOpts[i] as Map<String, dynamic>,
            enText: (optTexts != null && i < optTexts.length)
                ? optTexts[i]
                : null,
            enRead: (optReads != null && i < optReads.length)
                ? optReads[i]
                : null,
          ),
      ],
    );
  }
}

class Persona {
  final String id;
  final String _name;
  final String emoji;
  final String _tagline;
  final String _desc;

  String get name => (L10n.isEn ? personaNameEn[id] : null) ?? _name;
  String get tagline => (L10n.isEn ? personaTaglineEn[id] : null) ?? _tagline;
  String get desc => (L10n.isEn ? personaDescEn[id] : null) ?? _desc;
  final Map<String, int> vector;
  final List<String> roasts;

  const Persona({
    required this.id,
    required String name,
    required this.emoji,
    required String tagline,
    required String desc,
    required this.vector,
    required this.roasts,
  }) : _name = name,
       _tagline = tagline,
       _desc = desc;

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
  }) => Character(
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
  List<String> roastsFor(
    AiModel model,
    Map<String, int> scores, {
    int count = 3,
  }) {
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
    // 注意：这里是 categories Map 的中文数据键，绝不能翻译。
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
    final characterRoasts =
        (character?.roasts.toList()?..shuffle()) ?? <String>[];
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
  final value =
      int.tryParse(clean.length == 6 ? 'FF$clean' : clean) ?? 0xFF6366F1;
  return Color(value);
}
