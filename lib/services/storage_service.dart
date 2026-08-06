import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/music_studio_model.dart';

class StorageService {
  static const String _historyKey = 'musicStudio_history';

  Future<void> saveMusicStudios(List<MusicStudioModel> musicStudios) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = musicStudios.map((g) => jsonEncode(g.toJson())).toList();
    await prefs.setStringList(_historyKey, jsonList);
  }

  Future<List<MusicStudioModel>> loadMusicStudios() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_historyKey);
    
    if (jsonList == null) return [];

    return jsonList.map((jsonStr) {
      return MusicStudioModel.fromJson(jsonDecode(jsonStr));
    }).toList();
  }

  Future<void> toggleFavorite(String id) async {
    final musicStudios = await loadMusicStudios();
    final index = musicStudios.indexWhere((g) => g.id == id);
    if (index != -1) {
      final g = musicStudios[index];
      musicStudios[index] = MusicStudioModel(
        id: g.id,
        originalImagePath: g.originalImagePath,
        resultImagePath: g.resultImagePath,
        styleName: g.styleName,
        timestamp: g.timestamp,
        settings: g.settings,
        isFavorite: !g.isFavorite,
      );
      await saveMusicStudios(musicStudios);
    }
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
