import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/dhikr.dart';

/// Loads adhkar from the JSON files in assets.
class AdhkarService {
  static Future<List<Dhikr>> load(String period) async {
    final text = await rootBundle.loadString('assets/adhkar/$period.json');

    // 1. Turn the text into a list
    final list = jsonDecode(text) as List;

    // 2. Turn each item into a Dhikr
    final adhkar = list.map((item) => Dhikr.fromJson(item)).toList();

    // 3. For now: core adhkar only (optional ones come with the أذكاري screen),
    //    and skip Quran texts not copied from tanzil.net yet
    return adhkar.where((d) => d.isCore && !d.isPlaceholder).toList();
  }
}
