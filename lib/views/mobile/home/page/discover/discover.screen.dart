import 'package:flutter/material.dart';
import 'package:moviezapp/views/common/discover.content.dart';

class DiscoverScreenMobile extends StatelessWidget {
  const DiscoverScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: DiscoverContent(isWeb: false),
      ),
    );
  }
}
