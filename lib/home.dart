import 'package:flutter/material.dart';

// ignore: must_be_immutable
class SudokuPage extends StatefulWidget {
  late DateTime startTime;
  final int difficulty;

  SudokuPage({Key? key, required this.difficulty}) : super(key: key) {
    startTime = DateTime.now();
  }

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  @override
  Widget build(BuildContext context) {
    final elapsedTime = DateTime.now().difference(widget.startTime).toString();
    final String difficulty = widget.difficulty == 0
        ? "easy"
        : widget.difficulty == 1
            ? "medium"
            : "hard";
    return Scaffold(
      appBar: AppBar(
        title: Text('Sudoku $difficulty: $elapsedTime'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var j = 1; j < 10; j++) ...[
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 1; i < 10; i++) ...[
                      SudokuCell(num: i),
                    ]
                  ],
                ),
              )
            ],
          ],
        ),
      ),
    );
  }
}

class SudokuCell extends StatelessWidget {
  final int num;
  const SudokuCell({Key? key, required this.num}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(),
        shape: BoxShape.rectangle,
      ),
      child: SizedBox(
        width: 50,
        height: 50,
        child: Center(
          child: Text(num.toString()),
        ),
      ),
    );
  }
}
