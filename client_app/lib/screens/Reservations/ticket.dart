import 'package:client_app/screens/Home/home.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MYApp());
}

class MYApp extends StatelessWidget {
  const MYApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: TableTicket());
  }
}

class TableTicket extends StatelessWidget {
  const TableTicket({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Table Ticket'),
        backgroundColor: Colors.green, // Customize color as needed
      ),
      body: const Center(child: Text('Your Table Ticket Details Here')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to Home screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        },
        child: const Icon(Icons.home),
        backgroundColor: Colors.green,
      ),
    );
  }
}
