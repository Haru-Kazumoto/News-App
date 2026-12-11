import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  @override
  Future<List<Post>> build() {
    return ref.watch(postRepositoryProvider).getPosts();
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
