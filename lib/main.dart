import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:justvote/data/constants.dart';
import 'package:justvote/data/notifiers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash_screen.dart';

void main() {
  runApp(const JustVoteApp());
}

class JustVoteApp extends StatefulWidget {
  const JustVoteApp({super.key});

  @override
  State<JustVoteApp> createState() => _JustVoteAppState();
}

class _JustVoteAppState extends State<JustVoteApp> {

  @override
   void initState() {
    initThemeMode();
    super.initState();
  }

  void initThemeMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? repeat = prefs.getBool(KConstants.themeModekey);
    isDarkModeNotifier.value = repeat ?? false;
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Just Vote",
       theme: ThemeData(
        textTheme: GoogleFonts.nunitoTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          brightness:Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        textTheme: GoogleFonts.nunitoTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.white,
          brightness: Brightness.dark,
        ),
      ),
      home: const SplashScreen(),
      themeMode: ThemeMode.system,
    );
  }
}
