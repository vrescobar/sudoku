import 'dart:ui';
import 'package:flutter/material.dart';

class OverlayBlurred extends StatelessWidget {
  final Widget child;

  const OverlayBlurred({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
            color: Colors.grey.withOpacity(0.1),
            alignment: Alignment.center,
            child: child),
      ),
    );
  }
}
