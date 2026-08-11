import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/shared/splash_screen.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'services/sms_monitor_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  final notificationProvider = NotificationProvider();
  await notificationProvider.init();

  // Start background SMS monitoring for instant mobile status bar notifications
  SmsMonitorService().startMonitoring(notificationProvider);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: notificationProvider),
      ],
      child: const ElderShieldApp(),
    ),
  );
}

class ElderShieldApp extends StatelessWidget {
  const ElderShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElderShield',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: SplashScreen(),
    );
  }
}
