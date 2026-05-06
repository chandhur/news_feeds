import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class FeedRepository {
  final String baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<Post>> fetchPosts(int page, int limit) async {
    final response = await http.get(Uri.parse('$baseUrl?_page=$page&_limit=$limit'));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Post.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }
}
