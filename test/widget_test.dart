import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:model_roast/models/content.dart';
import 'package:model_roast/models/result.dart';

void main() {
  const model = AiModel(
    id: 'demo',
    name: 'Demo',
    vendor: 'Test',
    region: '国内',
    category: 'text',
    color: Color(0xFF6366F1),
    emoji: '🤖',
    tagline: '',
    base: {
      'iq': 80,
      'eq': 60,
      'stubborn': 50,
      'hallucination': 40,
      'value': 70,
      'obedience': 60,
    },
  );

  test('选项加减分叠加到基准分并限制在 0-100', () {
    final scores = Scoring.computeScores(model, const [
      QuizOption(text: 'a', scores: {'iq': 10, 'hallucination': 80}),
      QuizOption(text: 'b', scores: {'eq': -100}),
    ]);
    expect(scores['iq'], 90);
    expect(scores['hallucination'], 100);
    expect(scores['eq'], 0);
  });

  test('综合分越高段位越高', () {
    final strong = Scoring.tierKeyFor({
      'iq': 95,
      'eq': 85,
      'stubborn': 30,
      'hallucination': 20,
      'value': 90,
      'obedience': 80,
    });
    final weak = Scoring.tierKeyFor({
      'iq': 30,
      'eq': 30,
      'stubborn': 90,
      'hallucination': 90,
      'value': 20,
      'obedience': 30,
    });
    expect(strong, 'hang');
    expect(weak, 'done');
  });

  test('内置素材库可完整解析', () async {
    final library = await ContentLibrary.load(
      read: (path) => File(path).readAsString(),
    );
    expect(library.dimensions.length, 6);
    expect(library.tiers.length, 5);
    expect(library.models.length, greaterThanOrEqualTo(40));
    expect(library.questions.length, 8);
    expect(library.experiments.length, 3);
    expect(library.personas.length, 10);
    for (final m in library.models) {
      expect(library.modelRoasts[m.id], isNotNull, reason: '${m.name} 缺少专属吐槽');
      expect(m.base.length, 6);
    }
    for (final q in [...library.questions, ...library.experiments]) {
      expect(q.options.length, 4);
    }
    for (final p in library.personas) {
      expect(p.vector.length, 6);
    }
  });

  test('拟人角色数据完整，立绘文件存在', () async {
    final library = await ContentLibrary.load(
      read: (path) => File(path).readAsString(),
    );
    expect(library.characters.length, library.models.length);
    for (final c in library.characters.values) {
      expect(c.name, isNotEmpty);
      expect(c.catchphrase, isNotEmpty);
      expect(c.roasts.length, greaterThanOrEqualTo(4));
      expect(library.modelById(c.modelId), isNotNull);
    }
    // 立绘清单必须和磁盘上的文件一致：清单说有就得有，没出图的角色走 emoji 兜底。
    for (final c in library.characters.values) {
      final hasBust =
          File('assets/images/characters_web/${c.modelId}_bust.webp').existsSync();
      final hasFull =
          File('assets/images/characters_web/${c.modelId}_full.webp').existsSync();
      expect(c.hasBust, hasBust, reason: '${c.name} 的胸像清单与文件不一致');
      expect(c.hasFull, hasFull, reason: '${c.name} 的全身图清单与文件不一致');
    }
    final withArt = library.characters.values.where((c) => c.hasBust);
    expect(withArt.length, greaterThanOrEqualTo(32));
    expect(
      library.characters.values.where((c) => !c.hasBust).length,
      15,
      reason: '余额用尽，剩余 15 个角色应为 emoji 兜底',
    );
    // 每个角色的资源路径命名必须一致，否则新增立绘时会放错目录。
    for (final c in library.characters.values) {
      expect(c.bustPath, 'assets/images/characters_web/${c.modelId}_bust.webp');
      expect(c.fullPath, 'assets/images/characters_web/${c.modelId}_full.webp');
    }
  });

  test('结果页吐槽组合：有角色时三类素材都出现', () async {
    final library = await ContentLibrary.load(
      read: (path) => File(path).readAsString(),
    );

    for (final model in library.models) {
      final persona = Scoring.matchPersona(model.base, library.personas);
      final character = library.characterFor(model.id);
      final roasts = library.composeRoasts(
        model,
        model.base,
        persona,
        character: character,
      );

      expect(roasts.length, 5, reason: '${model.name} 吐槽数量不对');
      expect(roasts.toSet().length, 5, reason: '${model.name} 吐槽有重复');
      expect(
        roasts.any((r) => library.modelRoasts[model.id]!.contains(r)),
        isTrue,
        reason: '${model.name} 的专属吐槽没出现在结果里',
      );
      if (character != null) {
        expect(
          roasts.any((r) => character.roasts.contains(r)),
          isTrue,
          reason: '${character.name} 的角色口吻吐槽没出现',
        );
      }
    }
  });

  test('人格匹配走最近邻', () {
    const personas = [
      Persona(
        id: 'a',
        name: 'A',
        emoji: '🅰️',
        tagline: '',
        desc: '',
        vector: {
          'iq': 100,
          'eq': 0,
          'stubborn': 0,
          'hallucination': 0,
          'value': 0,
          'obedience': 0,
        },
        roasts: [],
      ),
      Persona(
        id: 'b',
        name: 'B',
        emoji: '🅱️',
        tagline: '',
        desc: '',
        vector: {
          'iq': 0,
          'eq': 100,
          'stubborn': 0,
          'hallucination': 0,
          'value': 0,
          'obedience': 0,
        },
        roasts: [],
      ),
    ];
    final matched = Scoring.matchPersona({
      'iq': 10,
      'eq': 90,
      'stubborn': 5,
      'hallucination': 5,
      'value': 5,
      'obedience': 5,
    }, personas);
    expect(matched.id, 'b');
  });
}
