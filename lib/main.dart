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

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sudoku',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
      ),
      routes: {
        DifficultyPage.pageRoute: (context) =>
            const WebViewTFLite(child: DifficultyPage()),
        if (kDebugMode)
          RecognizerTestPage.pageRoute: (context) =>
              const WebViewTFLite(child: RecognizerTestPage()),
        SudokuPage.pageRoute: (context) {
          var args = ModalRoute.of(context)?.settings.arguments as Difficulty?;
          return WebViewTFLite(child: SudokuPage(args ?? Difficulty.beginner));
        },
      },
      debugShowCheckedModeBanner: kDebugMode,
    );
  }
}
