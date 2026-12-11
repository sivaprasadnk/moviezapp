import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moviezapp/utils/extensions/build.context.extension.dart';

class SearchTextField extends StatefulWidget {
  const SearchTextField({
    super.key,
    this.controller,
  });

  final TextEditingController? controller;

  @override
  State<SearchTextField> createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends State<SearchTextField> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  Timer? _historyTimer;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        TextEditingController(text: context.moviesProvider.searchQuery);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _historyTimer?.cancel();
    _focusNode.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onChanged(String raw) {
    setState(() {});
    _debounce?.cancel();
    _historyTimer?.cancel();
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      context.moviesProvider.updateQuery('');
      context.moviesProvider.clearSearchList();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      context.moviesProvider.searchAll(trimmed, saveToHistory: false);
    });

    if (trimmed.length >= 3) {
      _historyTimer = Timer(const Duration(milliseconds: 1400), () {
        if (!mounted) return;
        context.moviesProvider.addRecentSearch(trimmed);
      });
    }
  }

  void _onSubmit(String raw) {
    _debounce?.cancel();
    _historyTimer?.cancel();
    context.unfocus();
    final trimmed = raw.trim();
    if (trimmed.isNotEmpty) {
      context.moviesProvider.searchAll(trimmed, saveToHistory: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: true,
        style: const TextStyle(color: Colors.black87, fontSize: 14.5),
        onChanged: _onChanged,
        onSubmitted: _onSubmit,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search movies, TV shows, or actors...',
          hintStyle: const TextStyle(color: Colors.black45, fontSize: 13.5),
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.search, color: Colors.black54, size: 20),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.black54, size: 18),
                  onPressed: () {
                    _debounce?.cancel();
                    _historyTimer?.cancel();
                    _controller.clear();
                    setState(() {});
                    context.moviesProvider.updateQuery('');
                    context.moviesProvider.clearSearchList();
                  },
                )
              : null,
        ),
      ),
    );
  }
}
