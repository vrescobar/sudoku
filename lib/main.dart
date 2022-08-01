import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/models/timer_state.dart';
import 'package:sudoku/pages/difficulty_page.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/pages/debug_page.dart';
import 'package:sudoku/pages/sudoku_page.dart';
import 'package:sudoku/widgets/webview_tfl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.landscapeLeft
  ]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SudokuState()),
        ChangeNotifierProvider(create: (_) => TimerState()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sudoku',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
      ),
      builder: (context, Widget? child) {
        return WebViewTFLite(
          child: child ?? Container(),
        );
      },
      routes: {
        DifficultyPage.pageRoute: (context) => const DifficultyPage(),
        if (kDebugMode) DebugPage.pageRoute: (context) => const DebugPage(),
        SudokuPage.pageRoute: (context) {
          return const SudokuPage();
        },
      },
      debugShowCheckedModeBanner: kDebugMode,
    );
  }
}
