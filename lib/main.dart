import 'package:flutter/material.dart';

void main() => runApp(const AccessReviewApp());

class AccessReviewApp extends StatelessWidget {
  const AccessReviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Access Review',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const Scaffold(
        body: Center(child: Text('Access Review · development baseline')),
      ),
    );
  }
}
