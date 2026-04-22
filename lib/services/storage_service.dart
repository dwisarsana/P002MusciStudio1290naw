import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/basement_model.dart';

class StorageService {
  static const String _historyKey = 'basement_history';

  Future<void> saveBasements(List<BasementModel> basements) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = basements.map((g) => jsonEncode(g.toJson())).toList();
    await prefs.setStringList(_historyKey, jsonList);
  }

  Future<List<BasementModel>> loadBasements() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_historyKey);
    
    if (jsonList == null) return [];

    return jsonList.map((jsonStr) {
      return BasementModel.fromJson(jsonDecode(jsonStr));
    }).toList();
  }

  Future<void> toggleFavorite(String id) async {
    final basements = await loadBasements();
    final index = basements.indexWhere((g) => g.id == id);
    if (index != -1) {
      final g = basements[index];
      basements[index] = BasementModel(
        id: g.id,
        originalImagePath: g.originalImagePath,
        resultImagePath: g.resultImagePath,
        styleName: g.styleName,
        timestamp: g.timestamp,
        settings: g.settings,
        isFavorite: !g.isFavorite,
      );
      await saveBasements(basements);
    }
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
