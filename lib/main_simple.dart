// main_simple.dart - Versione ultra-minima senza font personalizzati
import 'package:flutter/material.dart';

void main() {
  runApp(const UltraSimpleApp());
}

class UltraSimpleApp extends StatelessWidget {
  const UltraSimpleApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test Ultra Simple',
      // NESSUN FONT PERSONALIZZATO
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // fontFamily: 'Poppins', // RIMOSSO
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Test Semplice'),
        ),
        body: const Center(
          child: Text(
            'Se vedi questo, l\'app funziona!',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
} 