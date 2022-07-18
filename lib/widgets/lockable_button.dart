import 'package:flutter/material.dart';

class LockableButton extends StatelessWidget {
  final IconData functionIcon;

  final Function() action;
  final bool activeCondition;

  const LockableButton({
    Key? key,
    required this.functionIcon,
    required this.action,
    required this.activeCondition,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
        onPressed: action,
        icon: Stack(children: [
          Icon(functionIcon),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 15),
            child: Icon(
              activeCondition ? Icons.lock_open_outlined : Icons.lock_sharp,
              size: 16,
            ),
          ),
        ]));
  }
}
