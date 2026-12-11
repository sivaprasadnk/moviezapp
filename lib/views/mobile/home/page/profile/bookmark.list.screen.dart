import 'package:flutter/material.dart';
import 'package:moviezapp/views/mobile/home/page/bookmarks/bookmarks.dart';

class BookmarkListScreen extends StatelessWidget {
  const BookmarkListScreen({super.key});

  static const routeName = "/bookmarksMobile";

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const BookmarkScreen(),
      ),
    );
  }
}
