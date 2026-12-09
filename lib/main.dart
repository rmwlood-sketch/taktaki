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
      theme: ThemeData(primarySwatch: Colors.amber),
      home: RegisterPage(),
    );
  }
}

class RegisterPage extends StatelessWidget {
  final phoneController = TextEditingController();
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تكتكي - التسجيل')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text('تكتكي - Taktaki', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'رقم الموبايل +964', border: OutlineInputBorder())),
              SizedBox(height: 12),
              ElevatedButton(onPressed: () {}, child: Text('ارسال كود التأكيد')),
              SizedBox(height: 12),
              TextField(controller: codeController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'كود التأكيد OTP', border: OutlineInputBorder())),
              SizedBox(height: 12),
              TextField(controller: nameController, decoration: InputDecoration(labelText: 'الاسم الكامل', border: OutlineInputBorder())),
              SizedBox(height: 16),
              Row(children: [
                Expanded(child: ElevatedButton(onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage())); }, child: Text('زبون'))),
                SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage())); }, child: Text('سائق'))),
              ]),
              SizedBox(height: 12),
              ElevatedButton.icon(onPressed: () {}, icon: Icon(Icons.share), label: Text('مشاركة التطبيق')),
              SizedBox(height: 12),
              ElevatedButton.icon(onPressed: () {}, icon: Icon(Icons.warning), label: Text('911 طوارئ'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red)),
              SizedBox(height: 12),
              Text('بياناتك محمية ومشفرة بأمان', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String status = 'اختر دورك';
  List<Driver> drivers = [
    Driver(name: 'hassen', distance: 500, isAvailable: true),
    Driver(name: 'mohammed', distance: 200, isAvailable: true),
    Driver(name: 'Ahmed', distance: 800, isAvailable: false),
  ];
  void order() {
    var available = drivers.where((d) => d.isAvailable).toList();
    if (available.isEmpty) { setState(() { status = 'لا يوجد سائق متاح'; }); return; }
    available.sort((a, b) => a.distance.compareTo(b.distance));
    setState(() { status = 'جاري البحث عن اقرب سايق... ${available.first.name}'; });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تكتكي - Taktaki')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(status, style: TextStyle(fontSize: 18)),
            SizedBox(height: 16),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () { setState(() { status = 'انت زب
