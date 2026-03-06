import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class ApiService {
  final http.Client client;
  
  // O construtor está certo!
  ApiService({http.Client? client}) : client = client ?? http.Client();
  
  final String baseUrl = "https://jsonplaceholder.typicode.com/posts";

  Future<List<Post>> fetchPosts() async {
    // CORREÇÃO: Use "client.get" em vez de "http.get"
    final response = await client.get(Uri.parse(baseUrl)); 
    
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Post.fromJson(json)).toList();
    } else {
      throw Exception("Erro ao carregar posts");
    }
  }

  Future<Post?> createPost(Post post) async {
    // CORREÇÃO: Use "client.post" em vez de "http.post"
    final response = await client.post(
      Uri.parse(baseUrl),
      body: jsonEncode(post.toJson()),
      headers: {"Content-type": "application/json; charset=UTF-8"},
    );

    if (response.statusCode == 201) {
      return Post.fromJson(jsonDecode(response.body));
    }
    return null;
  }
}