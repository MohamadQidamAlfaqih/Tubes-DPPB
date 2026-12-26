import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/exercise_screen.dart';
import 'screens/jadwal_screen.dart';
import 'screens/jumping_jack_screen.dart';
import 'screens/login_screen.dart';
import 'screens/plank_siku_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/pull_up_screen.dart';
import 'screens/push_up_screen.dart';
import 'screens/reminder_screen.dart';
import 'screens/sit_up_screen.dart';
import 'screens/squat_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HidupSehatApp());
}

class HidupSehatApp extends StatelessWidget {
  const HidupSehatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HIDUP SEHAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006B2E),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4FAF5),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/exercise': (context) => const ExerciseScreen(),
        '/push-up': (context) => const PushUpScreen(),
        '/pull-up': (context) => const PullUpScreen(),
        '/sit-up': (context) => const SitUpScreen(),
        '/squat': (context) => const SquatScreen(),
        '/plank-siku': (context) => const PlankSikuScreen(),
        '/jumping-jack': (context) => const JumpingJackScreen(),
        '/reminder': (context) => const ReminderScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/jadwal') {
          final namaLatihan =
          settings.arguments is String ? settings.arguments as String : null;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (context) => JadwalScreen(
              initialNamaLatihan: namaLatihan,
            ),
          );
        }
        return null;
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Halaman Tidak Ditemukan')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rute "${settings.name}" belum terdaftar.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/dashboard',
                            (route) => false,
                      ),
                      child: const Text('Kembali ke Dashboard'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}