// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/transaction_list_screen.dart';
import 'screens/add_edit_transaction_screen.dart'; // ต้องมีบรรทัดนี้

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TransactionProvider(),
      child: MaterialApp(
        title: 'Expense Tracker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const TransactionListScreen(),
        // ต้องเพิ่มส่วนนี้
        routes: {
          AddEditTransactionScreen.routeName: (ctx) =>
              const AddEditTransactionScreen(),
        },
      ),
    );
  }
}