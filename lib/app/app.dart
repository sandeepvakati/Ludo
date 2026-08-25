/// App Configuration
/// MaterialApp setup with themes and routes

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../screens/home_screen.dart';

class LudoApp extends StatelessWidget {
  const LudoApp({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameProvider()..loadSettings(),
      child: Consumer<GameProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            title: 'Ludo Star Pro',
            debugShowCheckedModeBanner: false,
            theme: provider.currentTheme.copyWith(
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.purple.shade400,
                foregroundColor: Colors.white,
                elevation: 2,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade400,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              cardTheme: CardTheme(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
