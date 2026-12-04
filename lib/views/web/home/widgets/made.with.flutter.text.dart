import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter/material.dart';

class MadeWithFlutterText extends StatelessWidget {
  const MadeWithFlutterText({
    Key? key,
    required this.size,
  }) : super(key: key);

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          ' Made with ',
          style: TextStyle(
            fontSize: size,
            color: Colors.grey,
          ),
        ),
        AvatarGlow(
          glowColor: Colors.grey,
          glowCount: 1,
          child: const Icon(
            Icons.favorite,
            color: Colors.red,
          ),
        ),
        Text(
          ' in ',
          style: TextStyle(
            fontSize: size,
            color: Colors.grey,
          ),
        ),
        FlutterLogo(
          size: size,
        ),
        Text(
          ' Flutter  ',
          style: TextStyle(
            fontSize: size,
            color: Colors.grey,
            // fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }
}
