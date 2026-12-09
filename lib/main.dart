import 'package:flutter/material.dart';

void main() {
  runApp(const TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تكتكي',
      home: RegisterPage(),
    );
  }
}

class RegisterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تكتكي'),
      ),
      body: Column(
        children: [Image.network(
  'https://i.imgur.com/8Qm8Z0s.jpg',
  height: 200,
),
           TextField(
            decoration: InputDecoration(
              labelText: 'رقم الموبايل',
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            child: Text('زبون'),
          ),
        ],
      ),
    );
  }
}
