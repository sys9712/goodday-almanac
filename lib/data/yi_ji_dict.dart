import 'dart:convert';

import 'package:flutter/services.dart';

class YiJiTerm {
  final String term;
  final String plainTitle;
  final String description;
  final String modernHint;
  final String category;

  const YiJiTerm({
    required this.term,
    required this.plainTitle,
    required this.description,
    required this.modernHint,
    required this.category,
  });

  factory YiJiTerm.fromJson(Map<String, dynamic> json) => YiJiTerm(
        term: json['term'] as String? ?? '',
        plainTitle: json['plainTitle'] as String? ?? '',
        description: json['description'] as String? ?? '',
        modernHint: json['modernHint'] as String? ?? '',
        category: json['category'] as String? ?? 'life',
      );
}

class YiJiDict {
  static const _assetPath = 'assets/data/dictionary/yi_ji_terms_zh_tw.json';
  final Map<String, YiJiTerm> _map;

  YiJiDict(this._map);

  static Future<YiJiDict> load() async {
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final list = jsonDecode(raw) as List<dynamic>;
      final map = <String, YiJiTerm>{};
      for (final item in list) {
        final t = YiJiTerm.fromJson(item as Map<String, dynamic>);
        if (t.term.isNotEmpty) map[t.term] = t;
      }
      return YiJiDict(map);
    } catch (_) {
      return YiJiDict(const {});
    }
  }

  YiJiTerm lookup(String term) {
    return _map[term] ??
        YiJiTerm(
          term: term,
          plainTitle: term,
          description: '傳統黃曆常見事項，日常依自身安排與長輩習慣彈性參考即可。',
          modernHint: '目前詞典持續擴充中。',
          category: 'general',
        );
  }
}
