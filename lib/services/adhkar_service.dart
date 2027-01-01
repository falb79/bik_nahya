import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/dhikr.dart';
import 'selection_service.dart';

/// Loads adhkar from the JSON files in assets.
class AdhkarService {
  /// All adhkar of the period (core + optional), for the أذكاري screen.
  static Future<List<Dhikr>> loadAll(String period) async {
    final text = await rootBundle.loadString('assets/adhkar/$period.json');

    // 1. Turn the text into a list
    final list = jsonDecode(text) as List;

    // 2. Turn each item into a Dhikr, skipping texts not ready yet
    return list
        .map((item) => Dhikr.fromJson(item))
        .where((d) => !d.isPlaceholder)
        .toList();
  }

  /// Only the adhkar the user chose, for the home screen.
  static Future<List<Dhikr>> load(String period) async {
    final all = await loadAll(period);
    final chosen = await SelectionService.load(period, all);
    return all.where((d) => chosen.contains(d.id)).toList();
  }
}
