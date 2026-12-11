import 'package:flutter/material.dart';
import 'latihan71_http/post_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const PostListScreen(),
    );
  }
}
