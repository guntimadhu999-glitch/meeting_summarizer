import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/hive_service.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const MeetingSummarizerApp());
}

class MeetingSummarizerApp extends StatefulWidget {
  const MeetingSummarizerApp({super.key});

  // ignore: library_private_types_in_public_api
  static _MeetingSummarizerAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MeetingSummarizerAppState>();

  @override
  State<MeetingSummarizerApp> createState() => _MeetingSummarizerAppState();
}

class _MeetingSummarizerAppState extends State<MeetingSummarizerApp> {
  late bool _dark;

  @override
  void initState() {
    super.initState();
    _dark = HiveService.getDarkMode();
  }

  void setDarkMode(bool val) {
    setState(() => _dark = val);
    HiveService.setDarkMode(val);
  }

  bool get isDark => _dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeetMind',
      debugShowCheckedModeBanner: false,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}
