import 'package:flutter/material.dart';
import 'package:ucsn_cake_lab/ucsn_lab/lab_page.dart';

/// Local host for testing the same payment screen without a Cake installation.
void main() => runApp(
  const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'UCSN • Helyi próba',
    home: UcsnLabPage(),
  ),
);
