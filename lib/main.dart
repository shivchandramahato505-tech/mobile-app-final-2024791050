import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';

void main() {
  runApp(const TasteBudApp());
}

// Keeps the project name and shared themes at the top of the widget tree.
class TasteBudApp extends StatefulWidget {
  const TasteBudApp({super.key});

  @override
  State<TasteBudApp> createState() => _TasteBudAppState();
}

class _TasteBudAppState extends State<TasteBudApp> {
  static const String _darkModePreferenceKey = 'taste_bud_dark_mode';
  static const Color _lightGreen = Color(0xFF9ACB87);

  ThemeMode _themeMode = ThemeMode.light;
  bool _didChooseTheme = false;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      if (!mounted || _didChooseTheme) return;
      final bool isDarkMode =
          preferences.getBool(_darkModePreferenceKey) ?? false;
      setState(() {
        _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
      });
    } catch (_) {
      // Keep the app in light mode if saved settings cannot be read.
    }
  }

  Future<void> _toggleThemeMode() async {
    _didChooseTheme = true;
    final ThemeMode nextMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _themeMode = nextMode);

    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      await preferences.setBool(
        _darkModePreferenceKey,
        nextMode == ThemeMode.dark,
      );
    } catch (_) {
      // The selected theme still applies for this session.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taste Bud',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _lightGreen,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7FAF4),
        appBarTheme: const AppBarTheme(
          backgroundColor: _lightGreen,
          foregroundColor: Color(0xFF17351D),
          centerTitle: true,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _lightGreen,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101610),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF203523),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: TasteBudHome(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleThemeMode,
      ),
    );
  }
}

// This stateful widget owns the three tabs and the app-wide app bar.
class TasteBudHome extends StatefulWidget {
  const TasteBudHome({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<TasteBudHome> createState() => _TasteBudHomeState();
}

class _TasteBudHomeState extends State<TasteBudHome> {
  int _selectedIndex = 0;
  final GlobalKey<FavoritesScreenState> _favoritesKey =
      GlobalKey<FavoritesScreenState>();

  // IndexedStack keeps each tab's state when the user switches tabs.
  late final List<Widget> _pages = [
    const HomeScreen(),
    const SearchScreen(),
    FavoritesScreen(key: _favoritesKey),
  ];

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);

    // Reload local storage whenever the Favorites tab is selected.
    if (index == 2) {
      _favoritesKey.currentState?.refresh();
    }
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('About Taste Bud'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/about_photo.jpg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    // Shows a person icon if the photo cannot be loaded.
                    errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stack,
                    ) {
                      return Container(
                        width: 100,
                        height: 100,
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.person,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Mahato Shiv Chandra'),
                const SizedBox(height: 4),
                const Text('Student ID: 2024791050'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Taste Bud'),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: 'About Taste Bud',
            onPressed: _showAboutDialog,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _selectTab,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
