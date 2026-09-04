import 'package:flutter/material.dart';

void main() {
  runApp(const WebsApp());
}

class WebsApp extends StatelessWidget {
  const WebsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Webs',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Webs'),
        ),
        body: const Center(
          child: Text(
            'Welcome to Webs',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}