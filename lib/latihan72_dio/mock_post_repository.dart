import '../core/api_exception.dart';
import '../models/post.dart';
import 'post_repository.dart';

class MockPostRepository implements PostRepository {
  final List<Post> _data = List.generate(
    45,
    (i) => Post(
      id: i + 1,
      userId: i % 10 + 1,
      title: 'Post contoh ${i + 1}',
      body: 'Ini isi post contoh nomor ${i + 1} dari mode Mock.',
    ),
  );
  int _idBerikutnya = 46;

  Future<void> _jeda() {
    return Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Future<List<Post>> getPosts({int page = 1}) async {
    await _jeda();
    return _data.skip((page - 1) * 20).take(20).toList();
  }

  @override
  Future<Post> getPostById(int id) async {
    await _jeda();
    final index = _data.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw ApiException('Data tidak ditemukan', statusCode: 404);
    }
    return _data[index];
  }

  @override
  Future<Post> createPost(Post post) async {
    await _jeda();
    final baru = post.copyWith(id: _idBerikutnya);
    _idBerikutnya++;
    _data.add(baru);
    return baru;
  }

  @override
  Future<Post> updatePost(Post post) async {
    await _jeda();
    final index = _data.indexWhere((p) => p.id == post.id);
    if (index == -1) {
      throw ApiException('Data tidak ditemukan', statusCode: 404);
    }
    _data[index] = post;
    return post;
  }

  @override
  Future<void> deletePost(int id) async {
    await _jeda();
    _data.removeWhere((p) => p.id == id);
  }
}
