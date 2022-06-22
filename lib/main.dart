import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/pages/difficulty_page.dart';
import 'package:sudoku/models/sudoku_state.dart';
import 'package:sudoku/pages/recognizer_test_page.dart';
import 'package:sudoku/pages/sudoku_page.dart';
import 'package:sudoku/widgets/webview_tfl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SudokuState()),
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
        // Thanks to the builder the WebView is initialized only once
        // in the whole app
        return WebViewTFLite(child: child ?? Container());
      },
      routes: {
        DifficultyPage.pageRoute: (context) => const DifficultyPage(),
        if (kDebugMode)
          RecognizerTestPage.pageRoute: (context) => const RecognizerTestPage(),
        SudokuPage.pageRoute: (context) {
          var args = ModalRoute.of(context)?.settings.arguments as Difficulty?;
          return SudokuPage(args ?? Difficulty.beginner);
        },
      },
      debugShowCheckedModeBanner: kDebugMode,
    );
  }
}
