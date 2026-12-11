import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ReleaseReminderItem {
  final int movieId;
  final String title;
  final String releaseDate;
  final String posterPath;
  final String createdAt;

  const ReleaseReminderItem({
    required this.movieId,
    required this.title,
    required this.releaseDate,
    required this.posterPath,
    required this.createdAt,
  });

  factory ReleaseReminderItem.fromMap(Map<String, dynamic> map) {
    return ReleaseReminderItem(
      movieId: (map['movieId'] as num).toInt(),
      title: (map['title'] ?? '').toString(),
      releaseDate: (map['releaseDate'] ?? '').toString(),
      posterPath: (map['posterPath'] ?? '').toString(),
      createdAt: (map['createdAt'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'movieId': movieId,
        'title': title,
        'releaseDate': releaseDate,
        'posterPath': posterPath,
        'createdAt': createdAt,
      };
}

class ReleaseReminderService {
  static const String _storageKey = 'upcoming_release_reminders_v1';
  static const String _channelId = 'movie_release_reminders_channel';
  static const String _channelName = 'Upcoming Movie Releases';

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@drawable/notif_icon');
      const initSettings = InitializationSettings(android: androidSettings);
      await _notifications.initialize(initSettings);

      final androidPlugin =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      _initialized = true;
    } catch (err) {
      debugPrint('ReleaseReminderService init failed: $err');
    }
  }

  static bool isUpcomingDate(String releaseDate) {
    final parsed = DateTime.tryParse(releaseDate);
    if (parsed == null) return false;
    final today = DateTime.now();
    final todayMidnight = DateTime(today.year, today.month, today.day);
    return parsed.isAfter(todayMidnight);
  }

  static Future<List<ReleaseReminderItem>> getReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_storageKey) ?? [];
      return rawList
          .map((e) => ReleaseReminderItem.fromMap(
              json.decode(e) as Map<String, dynamic>))
          .toList();
    } catch (err) {
      debugPrint('getReminders failed: $err');
      return [];
    }
  }

  static Future<bool> hasReminder(int movieId) async {
    final list = await getReminders();
    return list.any((r) => r.movieId == movieId);
  }

  static Future<bool> toggleReminder({
    required int movieId,
    required String title,
    required String releaseDate,
    required String posterPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getReminders();
    final exists = current.any((r) => r.movieId == movieId);

    if (exists) {
      current.removeWhere((r) => r.movieId == movieId);
      await prefs.setStringList(
        _storageKey,
        current.map((e) => json.encode(e.toMap())).toList(),
      );
      if (!kIsWeb) {
        try {
          await _ensureInitialized();
          await _notifications.cancel(movieId.hashCode & 0x7fffffff);
        } catch (err) {
          debugPrint('Cancel notification failed: $err');
        }
      }
      return false;
    } else {
      final item = ReleaseReminderItem(
        movieId: movieId,
        title: title,
        releaseDate: releaseDate,
        posterPath: posterPath,
        createdAt: DateTime.now().toIso8601String(),
      );
      current.insert(0, item);
      await prefs.setStringList(
        _storageKey,
        current.map((e) => json.encode(e.toMap())).toList(),
      );
      await _scheduleLocalNotification(item);
      return true;
    }
  }

  static Future<void> _scheduleLocalNotification(
      ReleaseReminderItem item) async {
    if (kIsWeb) return;
    try {
      await _ensureInitialized();
      final parsedDate = DateTime.tryParse(item.releaseDate);
      if (parsedDate == null) return;

      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Notifications for upcoming movie releases',
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);

      final notifId = item.movieId.hashCode & 0x7fffffff;

      // Schedule at 9:00 AM UTC/local on release morning (if in the future).
      final targetDateTime = DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
        9,
        0,
      );

      if (targetDateTime.isAfter(DateTime.now())) {
        final scheduledTz = tz.TZDateTime.from(targetDateTime, tz.local);
        await _notifications.zonedSchedule(
          notifId,
          'Now Releasing: ${item.title}',
          '${item.title} releases today (${item.releaseDate})! Open MoviezApp for details & trailers.',
          scheduledTz,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'movie:${item.movieId}',
        );
      }
    } catch (err) {
      debugPrint('_scheduleLocalNotification failed: $err');
    }
  }
}
