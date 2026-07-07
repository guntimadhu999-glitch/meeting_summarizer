import 'package:hive_flutter/hive_flutter.dart';
import '../models/meeting.dart';

class HiveService {
  static const _meetingsBox = 'meetings';
  static const _prefsBox = 'prefs';
  static const _darkModeKey = 'darkMode';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MeetingAdapter());
    Hive.registerAdapter(ActionItemAdapter());
    await Hive.openBox<Meeting>(_meetingsBox);
    await Hive.openBox<dynamic>(_prefsBox);
  }

  static Box<Meeting> get _box => Hive.box<Meeting>(_meetingsBox);
  static Box<dynamic> get _prefs => Hive.box<dynamic>(_prefsBox);

  // Meetings
  static List<Meeting> getAllMeetings() {
    final list = _box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  static Future<void> saveMeeting(Meeting m) => _box.put(m.id, m);

  static Future<void> deleteMeeting(String id) => _box.delete(id);

  static Future<void> clearAll() => _box.clear();

  // Preferences
  static bool getDarkMode() =>
      _prefs.get(_darkModeKey, defaultValue: false) as bool;

  static Future<void> setDarkMode(bool v) => _prefs.put(_darkModeKey, v);
}
