import 'package:flutter/material.dart';

class TransactionDetailPage extends StatelessWidget {
  final String id;
  const TransactionDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction Detail')),
      body: Center(
        child: Text('Transaction ID: $id'),
      ),
    );
  }
}
