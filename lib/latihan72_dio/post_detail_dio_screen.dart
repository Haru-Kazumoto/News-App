import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_exception.dart';
import '../models/post.dart';
import 'post_form_screen.dart';
import 'post_providers.dart';

class PostDetailDioScreen extends ConsumerWidget {
  final Post post;

  const PostDetailDioScreen({super.key, required this.post});

  Future<void> _hapus(BuildContext context, WidgetRef ref, Post post) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Post'),
        content: Text('Yakin ingin menghapus "${post.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await ref.read(postListProvider.notifier).hapus(post.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post dihapus')));
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postListProvider).value ?? <Post>[];
    final terbaru = posts.firstWhere(
      (p) => p.id == post.id,
      orElse: () => post,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Post #${terbaru.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostFormScreen(post: terbaru),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _hapus(context, ref, terbaru),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            terbaru.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('User ${terbaru.userId}'),
          const SizedBox(height: 16),
          Text(terbaru.body),
        ],
      ),
    );
  }
}
