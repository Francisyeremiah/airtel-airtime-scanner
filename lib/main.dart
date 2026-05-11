import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:airtel_airtime_scanner/ui/screens/home_screen.dart';

void main() {
  // Ensure bindings are initialized before setting orientations
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  // Official Airtel Brand Color
  static const Color airtelRed = Color(0xFFD71921);

  @override
  Widget build(BuildContext context) {
    // This makes the status bar transparent so your custom red header
    // flows all the way to the top of the screen.
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return MaterialApp(
      title: 'Airtel Scanner',
      // REMOVE DEBUG BANNER
      debugShowCheckedModeBanner: false,

      themeMode:
          ThemeMode.light, // Set to light to maintain the Airtel brand look
      theme: ThemeData(
        colorSchemeSeed: airtelRed,
        useMaterial3: true,
        fontFamily: 'Roboto', // Professional, clean font
      ),
      // If you want a dark theme later, keep this:
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: airtelRed,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
