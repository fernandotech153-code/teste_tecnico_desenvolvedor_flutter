import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';

class LocalStorageService {
  static const String _key = 'cached_posts';

  // Salva a lista completa de posts localmente
  Future<void> savePosts(List<Post> posts) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      posts.map((post) => {
        'id': post.id,
        'title': post.title,
        'body': post.body,
      }).toList(),
    );
    await prefs.setString(_key, encodedData);
  }

  // Recupera os posts salvos
  Future<List<Post>> loadPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString(_key);
    
    if (savedData != null) {
      final List<dynamic> decodedData = jsonDecode(savedData);
      return decodedData.map((json) => Post.fromJson(json)).toList();
    }
    return [];
  }
}