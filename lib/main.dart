import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'screens/chart_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PatnaSattaApp());
}

class PatnaSattaApp extends StatelessWidget {
  const PatnaSattaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0B1526);
    const gold = Color(0xFFD4AF37);
    return MaterialApp(
      title: 'Patna Satta King',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
          surface: const Color(0xFF101D33),
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF101D33),
          elevation: 0,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          centerTitle: false,
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    return Scaffold(
      appBar: AppBar(
        title: const Text.rich(
          TextSpan(children: [
            TextSpan(
                text: 'PATNA ',
                style: TextStyle(fontWeight: FontWeight.w900, color: gold)),
            TextSpan(
                text: 'SATTA KING',
                style: TextStyle(fontWeight: FontWeight.w900)),
          ]),
        ),
        actions: [
          IconButton(
            tooltip: 'Telegram',
            onPressed: () => _open('https://t.me/patna_satta_king'),
            icon: const Icon(Icons.send_rounded),
          ),
          IconButton(
            tooltip: 'Website',
            onPressed: () => _open('https://patnasattaking.com/'),
            icon: const Icon(Icons.language_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [HomeScreen(), ChartScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.bolt_rounded), label: 'Live Results'),
          NavigationDestination(
              icon: Icon(Icons.table_chart_rounded), label: 'Chart'),
        ],
      ),
    );
  }
}
