import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'widgets/boundless_logo.dart';
import 'providers/document_provider.dart';
import 'providers/formatting_provider.dart';

void main() {
  runApp(const BWEApp());
}

class BWEApp extends StatelessWidget {
  const BWEApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
        ChangeNotifierProvider(create: (_) => FormattingProvider()),
      ],
      child: MaterialApp(
        title: 'Boundless Write',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: BoundlessBrand.violet),
          useMaterial3: true,
          fontFamily: 'JetBrainsMono',
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: BoundlessBrand.violet,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          fontFamily: 'JetBrainsMono',
        ),
        themeMode: ThemeMode.system,
        home: const AppEntry(),
      ),
    );
  }
}

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool _showSplash = true;

  void _completeSplash() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      child: _showSplash
          ? SplashScreen(
              key: const ValueKey('splash'),
              onComplete: _completeSplash,
            )
          : const HomeScreen(key: ValueKey('home')),
    );
  }
}
