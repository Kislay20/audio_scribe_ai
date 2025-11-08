import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/audio_scribe_screen.dart';

void main() {
  runApp(const AudioScribeApp());
}

class AudioScribeApp extends StatelessWidget {
  const AudioScribeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Audio Scribe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigoAccent),
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),
      home: const AudioScribeScreen(),
    );
  }
}
