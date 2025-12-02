import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class PostsRepository {
  static const _baseUrl = 'jsonplaceholder.typicode.com';
  static const int limit = 20;

  final http.Client httpClient;

  PostsRepository({http.Client? httpClient})
    : httpClient = httpClient ?? http.Client();

  Future<List<Post>> fetchPosts({required int page}) async {
    final uri = Uri.https(_baseUrl, '/posts', {
      '_page': page.toString(),
      '_limit': limit.toString(),
    });

    final response = await httpClient.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error fetching posts: ${response.statusCode}');
    }

    final List decoded = json.decode(response.body) as List;
    return decoded
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
