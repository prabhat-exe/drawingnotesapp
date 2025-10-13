import 'package:drawingtodo/feature/draw/model/offset.dart';
import 'package:drawingtodo/feature/draw/presentation/draw_screen.dart';
import 'package:drawingtodo/feature/draw/model/stroke.dart';
import 'package:drawingtodo/feature/home/presentation/home_screen.dart';
import 'package:drawingtodo/feature/splash/presentation/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  //Register Adapter
  Hive.registerAdapter(OffsetCustomAdapter());
  Hive.registerAdapter(StrokeAdapter());

  await Hive.openBox<List<Stroke>>('drawing');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Paint Your Dreams',
      theme: ThemeData(),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/draw': (context) => const Drawscreen(),
      },
    );
  }
}
