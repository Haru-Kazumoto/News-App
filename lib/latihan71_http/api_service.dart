import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_exception.dart';
import '../models/post.dart';
import '../models/user.dart';

class ApiService {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Post>> fetchPosts() async {
    final data = await _get('/posts') as List;
    return data.map((e) => Post.fromJson(e)).toList();
  }

  Future<Post> fetchPostById(int id) async {
    final data = await _get('/posts/$id');
    return Post.fromJson(data);
  }

  Future<User> fetchUserById(int id) async {
    final data = await _get('/users/$id');
    return User.fromJson(data);
  }

  Future<dynamic> _get(String path) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl$path'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 404) {
        throw ApiException('Data tidak ditemukan', statusCode: 404);
      }
      if (response.statusCode != 200) {
        throw ApiException(
          'Server error (${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
      return jsonDecode(response.body);
    } on TimeoutException {
      throw ApiException('Koneksi timeout, coba lagi');
    } on http.ClientException {
      throw ApiException('Tidak ada koneksi internet');
    }
  }
}
