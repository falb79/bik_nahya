import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/dhikr.dart';

/// Loads adhkar from the JSON files in assets.
class AdhkarService {
  static Future<List<Dhikr>> load(String period) async {
    final text = await rootBundle.loadString('assets/adhkar/$period.json');

    // 2. Turn the text into a list
    final list = jsonDecode(text) as List;

    // 3. Turn each item into a Dhikr
    return list.map((item) => Dhikr.fromJson(item)).toList();
  }
}