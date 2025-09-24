import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nawabasa/theme.dart';
import 'package:nawabasa/providers/voice_transcriber_provider.dart';
import 'package:nawabasa/screens/voice_transcriber_screen.dart';

void main() {
  runApp(const VoiceTranscriberApp());
}

class VoiceTranscriberApp extends StatelessWidget {
  const VoiceTranscriberApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VoiceTranscriberProvider(),
      child: Consumer<VoiceTranscriberProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            title: 'Voice Transcriber',
            debugShowCheckedModeBanner: false,
            theme: lightTheme(provider.themeColor),
            darkTheme: darkTheme(provider.themeColor),
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const VoiceTranscriberScreen(),
          );
        },
      ),
    );
  }
}
