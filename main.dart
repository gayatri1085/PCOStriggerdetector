import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'models/user_profile.dart';
import 'models/daily_log.dart';
import 'models/cycle_event.dart';
import 'providers/health_provider.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(DailyLogAdapter());
  Hive.registerAdapter(CycleEventAdapter());
  Hive.registerAdapter(SymptomAdapter());
  Hive.registerAdapter(FoodIntakeAdapter());
  Hive.registerAdapter(LifestyleAdapter());
  
  runApp(const PCOSInsightApp());
}

class PCOSInsightApp extends StatelessWidget {
  const PCOSInsightApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthProvider()),
      ],
      child: MaterialApp(
        title: 'PCOS Insight AI 🌸',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryPurple,
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(
            Theme.of(context).textTheme,
          ),
        ),
        home: FutureBuilder(
          future: Hive.openBox('user_profile'),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              final box = Hive.box('user_profile');
              final hasProfile = box.containsKey('profile');
              return hasProfile ? const DashboardScreen() : const OnboardingScreen();
            }
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(AppColors.primaryPurple),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
