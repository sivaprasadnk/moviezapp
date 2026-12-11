import 'package:flutter/material.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';
import 'package:moviezapp/views/common/discover.content.dart';
import 'package:moviezapp/views/web/home/widgets/copyright.text.dart';
import 'package:moviezapp/views/web/home/widgets/web.scaffold.dart';

class DiscoverScreenWeb extends StatelessWidget {
  const DiscoverScreenWeb({super.key});

  static const routeName = '/discover';

  @override
  Widget build(BuildContext context) {
    return WebScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.width * 0.1),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24),
              DiscoverContent(isWeb: true),
              CopyrightText(),
            ],
          ),
        ),
      ),
    );
  }
}
