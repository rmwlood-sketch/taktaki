import 'package:flutter/material.dart';

void main() {
  runApp(const TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تكتكي',
      home: RegisterPage(),
    );
  }
}

class RegisterPage extends StatelessWidget {
  final phone = TextEditingController();
  final name = TextEditingController();
  final code = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تكتكي - التسجيل'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text('تكتكي'),
              SizedBox(height: 16),
              TextField(
                controller: phone,
                decoration: InputDecoration(
                  labelText: 'رقم الموبايل',
                ),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {},
                child: Text('ارسال كود'),
              ),
              SizedBox(height: 12),
              TextField(
                controller: code,
                decoration: InputDecoration(
                  labelText: 'كود OTP',
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: 'الاسم',
                ),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HomePage(),
                          ),
                        );
                      },
                      child: Text('زبون'),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HomePage(),
                          ),
                        );
                      },
                      child: Text('سائق'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {},
                icon: Icon(Icons.share),
