import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/error_view.dart';
import '../widgets/post_card.dart';
import 'post_detail_dio_screen.dart';
import 'post_form_screen.dart';
import 'post_providers.dart';

class PostListDioScreen extends ConsumerStatefulWidget {
  const PostListDioScreen({super.key});

  @override
  ConsumerState<PostListDioScreen> createState() => _PostListDioScreenState();
}

class _PostListDioScreenState extends ConsumerState<PostListDioScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final posisi = _scrollController.position;
    if (posisi.pixels >= posisi.maxScrollExtent - 200) {
      ref.read(postListProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Latihan 7.2 Dio')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PostFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: postsAsync.when(
        data: (posts) => RefreshIndicator(
          onRefresh: () => ref.refresh(postListProvider.future),
          child: ListView.builder(
            controller: _scrollController,
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return PostCard(
                post: post,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailDioScreen(post: post),
                    ),
                  );
                },
              );
            },
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorView(
          pesan: error.toString(),
          onRetry: () => ref.invalidate(postListProvider),
        ),
      ),
    );
  }
}
