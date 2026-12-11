import 'package:flutter/material.dart';

extension UriExt on Uri {
  int get id {
    if (queryParameters.containsKey('id')) {
      final parsed = int.tryParse(queryParameters['id'] ?? '');
      if (parsed != null) return parsed;
    }
    if (fragment.isNotEmpty) {
      final fragUri = Uri.tryParse(fragment);
      if (fragUri != null && fragUri.queryParameters.containsKey('id')) {
        final parsed = int.tryParse(fragUri.queryParameters['id'] ?? '');
        if (parsed != null) return parsed;
      }
    }
    final raw = toString();
    if (raw.contains('=')) {
      final parsed = int.tryParse(raw.split('=').last);
      if (parsed != null) return parsed;
    }
    return 0;
  }
}

int resolveMediaIdFromRoute(BuildContext context, {int fallbackId = 0}) {
  final settings = ModalRoute.of(context)?.settings;
  if (settings?.arguments is int) {
    return settings!.arguments as int;
  }
  final routeName = settings?.name;
  if (routeName != null && routeName.isNotEmpty) {
    final uri = Uri.tryParse(routeName);
    if (uri != null && uri.queryParameters.containsKey('id')) {
      final parsed = int.tryParse(uri.queryParameters['id'] ?? '');
      if (parsed != null && parsed > 0) return parsed;
    }
  }
  final baseId = Uri.base.id;
  if (baseId > 0) return baseId;
  return fallbackId;
}
