import 'package:dio/dio.dart';
import '../core/dio_error.dart';
import '../models/post.dart';
import 'post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  final Dio _dio;

  PostRepositoryImpl(this._dio);

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<Post>> getPosts({int page = 1}) {
    return _guard(() async {
      final response = await _dio.get(
        '/posts',
        queryParameters: {'_page': page, '_limit': 20},
      );
      final data = response.data as List;
      return data.map((e) => Post.fromJson(e)).toList();
    });
  }

  @override
  Future<Post> getPostById(int id) {
    return _guard(() async {
      final response = await _dio.get('/posts/$id');
      return Post.fromJson(response.data);
    });
  }

  @override
  Future<Post> createPost(Post post) {
    return _guard(() async {
      final data = post.toJson();
      data.remove('id');
      final response = await _dio.post('/posts', data: data);
      return Post.fromJson(response.data);
    });
  }

  @override
  Future<Post> updatePost(Post post) {
    return _guard(() async {
      final response = await _dio.put('/posts/${post.id}', data: post.toJson());
      return Post.fromJson(response.data);
    });
  }

  @override
  Future<void> deletePost(int id) {
    return _guard(() async {
      await _dio.delete('/posts/$id');
    });
  }
}
