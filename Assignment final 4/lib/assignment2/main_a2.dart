import 'package:flutter/material.dart';

import 'models/rabbit.dart';
import 'screens/add_rabbit_screen.dart';
import 'screens/cages_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/rabbit_detail_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vaccination_screen.dart';
import 'theme/a2_theme.dart';

void main() {
  runApp(const RabbitTrackUIApp());
}

class RabbitTrackUIApp extends StatelessWidget {
  const RabbitTrackUIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rabbit Track',
      debugShowCheckedModeBanner: false,
      theme: A2Theme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/cages': (context) => const CagesScreen(),
        '/add-rabbit': (context) => const AddRabbitScreen(),
        '/vaccinations': (context) => const VaccinationScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/detail') {
          final rabbit = (settings.arguments as Rabbit?) ?? dummyRabbits.first;
          return MaterialPageRoute(
            builder: (context) => RabbitDetailScreen(
              rabbit: rabbit,
              imagePath: rabbit.imagePath,
            ),
          );
        }
        return null;
      },
    );
  }
}
