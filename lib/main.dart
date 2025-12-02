import 'package:flutter/material.dart';
import 'presentation/screens/posts_screen.dart';

void main() {
  runApp(const PostsApp());
}

class PostsApp extends StatelessWidget {
  const PostsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Posts',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          titleTextStyle:TextStyle(
            fontSize:22,
            fontWeight: .bold
          ),
          elevation: 0,
        ),
      ),
      home: const PostsScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
