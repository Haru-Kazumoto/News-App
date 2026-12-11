import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_exception.dart';
import '../models/post.dart';
import 'dio_client.dart';
import 'mock_post_repository.dart';
import 'post_repository.dart';
import 'post_repository_impl.dart';

const pakaiMock = false;

final postRepositoryProvider = Provider<PostRepository>((ref) {
  if (pakaiMock) {
    return MockPostRepository();
  }
  return PostRepositoryImpl(buatDio());
});

class PostListNotifier extends AsyncNotifier<List<Post>> {
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  Future<List<Post>> build() async {
    _page = 1;
    final posts = await ref.watch(postRepositoryProvider).getPosts();
    _hasMore = posts.length == 20;
    return posts;
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || state.isLoading || state.hasError) {
      return;
    }
    _isLoadingMore = true;
    try {
      final baru = await ref
          .read(postRepositoryProvider)
          .getPosts(page: _page + 1);
      _page++;
      _hasMore = baru.length == 20;
      state = AsyncData([...?state.value, ...baru]);
    } on ApiException {
      _hasMore = false;
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> tambah(Post post) async {
    final baru = await ref.read(postRepositoryProvider).createPost(post);
    state = AsyncData([baru, ...?state.value]);
  }

  Future<void> ubah(Post post) async {
    final hasil = await ref.read(postRepositoryProvider).updatePost(post);
    state = AsyncData([
      for (final p in state.value ?? <Post>[])
        if (p.id == hasil.id) hasil else p,
    ]);
  }

  Future<void> hapus(int id) async {
    await ref.read(postRepositoryProvider).deletePost(id);
    state = AsyncData([
      for (final p in state.value ?? <Post>[])
        if (p.id != id) p,
    ]);
  }
}

final postListProvider = AsyncNotifierProvider<PostListNotifier, List<Post>>(
  PostListNotifier.new,
);
