import 'package:flutter/material.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';

class EmptyBookmarkListContainer extends StatelessWidget {
  const EmptyBookmarkListContainer({
    super.key,
    this.listName = 'Favourites',
  });

  final String listName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          SizedBox(
            height: context.height * 0.18,
          ),
          Icon(
            Icons.bookmarks_outlined,
            color: context.primaryColor,
            size: 44,
          ),
          const SizedBox(height: 18),
          Text(
            '$listName list is empty',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.isGuestUser
                ? 'Save Movies or TV Shows to your $listName. Guest items are stored on this device and automatically sync when you sign in!'
                : 'Add Movies or TV Shows to your $listName and they will appear here.',
            style: const TextStyle(
              fontWeight: FontWeight.w300,
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
