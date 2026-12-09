import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/care.dart';
import 'screens/fitness.dart';
import 'screens/food.dart';
import 'screens/home.dart';
import 'screens/settings.dart';
import 'screens/sunnah.dart';
import 'screens/water.dart';
import 'models.dart';
import 'services/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const FitraApp()));
}

class FitraApp extends StatelessWidget {
  const FitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    const modes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];
    return MaterialApp(
      title: 'فِطرة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: modes[ci(s.profile.theme, 0, 2)],
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: s.profile.onboarded ? const Shell() : const Onboarding(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(go: (n) => setState(() => i = n)),
      const SunnahPage(),
      const FitnessPage(),
      const FoodPage(),
      const WaterPage(),
      const CarePage(),
    ];
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: KeyedSubtree(key: ValueKey(i), child: pages[i]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (n) => setState(() => i = n),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'اليوم'),
          NavigationDestination(icon: Icon(Icons.spa_rounded), label: 'السنن'),
          NavigationDestination(icon: Icon(Icons.fitness_center_rounded), label: 'لياقة'),
          NavigationDestination(icon: Icon(Icons.restaurant_rounded), label: 'أكل'),
          NavigationDestination(icon: Icon(Icons.water_drop_rounded), label: 'ماء'),
          NavigationDestination(icon: Icon(Icons.face_retouching_natural_rounded), label: 'عناية'),
        ],
      ),
    );
  }
}
