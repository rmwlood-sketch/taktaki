import 'package:flutter/material.dart';
void main() {
  runApp(const TaktakiApp());
}
class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'تكتكي', home: RegisterPage());
  }
}
class RegisterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تكتكي')),
      body: Column(
        children: [
          TextField(decoration: InputDecoration(labelText: 'رقم الموبايل')),
          TextField(decoration: InputDecoration(labelText: 'كود OTP')),
          TextField(decoration: InputDecoration(labelText: 'الاسم')),
          ElevatedButton(onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage())); }, child: Text('زبون')),
          ElevatedButton(onPressed: () { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage())); }, child: Text('سائق')),
          ElevatedButton.icon(onPressed: () {}, icon: Icon(Icons.share), label: Text('مشاركة')),
          ElevatedButton.icon(onPressed: () {}, icon: Icon(Icons.warning), label: Text('911 طوارئ')),
        ],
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تكتكي')),
      body: Column(
        children: [
          Text(status),
          ElevatedButton(onPressed: () { setState(() { status = 'زبون'; }); }, child: Text('زبون')),
          ElevatedButton(onPressed: () { setState(() { status = 'سايق'; }); }, child: Text('سايق')),
          ElevatedButton(onPressed: () { setState(() { status = 'جاري البحث'; }); }, child: Text('اطلب تكتك - 1500')),
          ElevatedButton(onPressed: () { setState(() { status = 'انا متاح'; }); }, child: Text('انا متاح')),
          ElevatedButton.icon(onPressed: () {}, icon: Icon(Icons.share), label: Text('مشاركة')),
          ElevatedButton.icon(onPressed: () {}, icon: Icon(Icons.warning), label: Text('911 طوارئ')),
        ],
