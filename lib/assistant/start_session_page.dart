import 'package:flutter/material.dart';

class StartSessionPage extends StatelessWidget {
  const StartSessionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Start Session")),
      body: const Center(
        child: Text("This is the Start Session Page"),
      ),
    );
  }
}
