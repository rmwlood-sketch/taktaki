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
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.orange),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isCustomer = true;
  String status = 'اختر دورك';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تكتكي - Taktaki'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => setState(() { isCustomer = true; status = 'انت زبون'; }),
                child: const Text('زبون'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => setState(() { isCustomer = false; status = 'انت سايق'; }),
                child: const Text('سايق'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(status, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 20),
          if (isCustomer)
            ElevatedButton(
              onPressed: () => setState(() => status = 'جاري البحث عن اقرب سايق...'),
              child: const Text('اطلب تكتك - 1500 دينار'),
            )
          else
            ElevatedButton(
              onPressed: () => setState(() => status = 'انت متاح الان'),
              child: const Text('انا متاح'),
            ),
        ],
      ),
    );
  }
}
