import 'package:flutter/material.dart';
import 'package:sudoku/sudoku_page.dart';

void main() {
  runApp(const MyApp());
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
      home: const DifficultyPage(),
    );
  }
}

class DifficultyPage extends StatelessWidget {
  const DifficultyPage({Key? key}) : super(key: key);

  start(context, int num) {
    return () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => SudokuPage(difficulty: 0)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
