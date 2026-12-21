import 'package:flutter/material.dart';

void main() {
  runApp(const PokedexScaffoldApp());
}

class PokedexScaffoldApp extends StatelessWidget {
  const PokedexScaffoldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Pokédex')),
      ),
    );
  }
}
