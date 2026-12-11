import 'package:flutter/material.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../widgets/error_view.dart';
import 'api_service.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;
  final int userId;

  const PostDetailScreen({
    super.key,
    required this.postId,
    required this.userId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _api = ApiService();
  late Future<(Post, User)> _futureDetail;

  @override
  void initState() {
    super.initState();
    _futureDetail = _ambilDetail();
  }

  Future<(Post, User)> _ambilDetail() async {
    final hasil = await Future.wait([
      _api.fetchPostById(widget.postId),
      _api.fetchUserById(widget.userId),
    ]);
    return (hasil[0] as Post, hasil[1] as User);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Post')),
      body: FutureBuilder<(Post, User)>(
        future: _futureDetail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(
              pesan: snapshot.error.toString(),
              onRetry: () {
                setState(() {
                  _futureDetail = _ambilDetail();
                });
              },
            );
          }
          final (post, user) = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(post.body),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Penulis',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('${user.name} (@${user.username})'),
                      Text('Email: ${user.email}'),
                      Text('Telepon: ${user.phone}'),
                      Text('Website: ${user.website}'),
                      Text('Perusahaan: ${user.companyName}'),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
