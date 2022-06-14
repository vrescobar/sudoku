import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sudoku/pages/recognizer_test_page.dart';
import 'package:sudoku/pages/sudoku_page.dart';
import 'package:sudoku/models/sudoku_state.dart';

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
      home: const SudokuPage(difficulty: 0),
      //const RecognizerTestPage(), // const DifficultyPage(), // const SudokuPage(difficulty: 0), //
    );
  }
}

class DifficultyPage extends StatelessWidget {
  const DifficultyPage({Key? key}) : super(key: key);

  start(context, int num) {
    Provider.of<SudokuState>(context, listen: false)
        .reinitialize(difficulty: num);
    return () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SudokuPage(difficulty: num),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RecognizerTestPage(),
                  ),
                );
              },
              icon: const Icon(Icons.settings))
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Select your difficulty'),
            TextButton(onPressed: start(context, 0), child: const Text("Easy")),
            TextButton(
                onPressed: start(context, 1), child: const Text("Medium")),
            TextButton(
                onPressed: start(context, 2), child: const Text("Difficult")),
          ],
        ),
      ),
    );
  }
}
