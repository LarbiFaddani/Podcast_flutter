import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/category_model.dart';

class CatalogLocalSource {
  Future<List<Category>> loadCatalog() async {
    final jsonString =
        await rootBundle.loadString('assets/data/catalog.json');

    final jsonMap = json.decode(jsonString);
    final categories = jsonMap['categories'] as List;

    return categories.map((c) => Category.fromJson(c)).toList();
  }
}
