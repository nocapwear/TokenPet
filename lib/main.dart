import 'package:flutter/material.dart';
import 'pages/home_page.dart';
void main() {
  runApp(const TokenPetApp());
}

class TokenPetApp extends StatelessWidget {
  const TokenPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "TokenPet",
      home: HomePage(),
    );
  }
}

