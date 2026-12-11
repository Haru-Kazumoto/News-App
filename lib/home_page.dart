import 'package:flutter/material.dart';
import 'latihan71_http/post_list_screen.dart';
import 'latihan72_dio/post_list_dio_screen.dart';
import 'latihan73_upload/profile_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<(String, String, Widget)> menu = [
      ('Latihan 7.1 http', 'Daftar dan detail post', const PostListScreen()),
      ('Latihan 7.2 Dio', 'CRUD post dengan Riverpod', const PostListDioScreen()),
      ('Latihan 7.3 Upload', 'Foto profil multipart', const ProfileScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Praktikum BAB 7')),
      body: ListView.builder(
        itemCount: menu.length,
        itemBuilder: (context, index) {
          final (judul, keterangan, halaman) = menu[index];
          return ListTile(
            title: Text(judul),
            subtitle: Text(keterangan),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => halaman),
              );
            },
          );
        },
      ),
    );
  }
}
