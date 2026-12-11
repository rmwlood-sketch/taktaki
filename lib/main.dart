import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF111111),
        primaryColor: const Color(0xFFFFC400),
      ),
      home: const RegisterPage(),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  String role = 'زبون';
  String name = '';
  String phone = '';
  String adminPass = '';

  // كلمة سر الادارة - بس انت تعرفها
  final String adminSecret = 'شيبان القيسي';

  Future<void> openWhatsAppDriver() async {
    final msg = Uri.encodeComponent('مرحبا، انا سائق تكتك، اريد التسجيل في تكتكي. اسمي: $name، رقمي: $phone');
    final url = Uri.parse('https://wa.me/9647819806494?text=$msg');
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Text('تكتكي في سبع البور', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
              const Text('تكتك سبع البور، يوصلك وين ما تريد', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _roleBtn('زبون'),
                  const SizedBox(width: 8),
                  _roleBtn('سائق'),
                  const SizedBox(width: 8),
                  _roleBtn('الإدارة'),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: 140, height: 140,
                decoration: const BoxDecoration(color: Color(0xFFFFC400), shape: BoxShape.circle),
                child: const Center(child: Text('ش', style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.black))),
              ),
              const Text('الزبون بدون صورة - خصوصية', style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 20),
              if (role == 'الإدارة') ...[
                TextField(
                  onChanged: (v) => adminPass = v,
                  obscureText: true,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'كلمة سر الادارة', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock)),
                ),
                const SizedBox(height: 12),
                const Text('دخول الادارة بكلمة سر فقط، مو بالرقم', style: TextStyle(color: Colors.white54, fontSize: 12)),
              ] else ...[
                TextField(
                  onChanged: (v) => name = v,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'اسمك الكامل', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => phone = v,
                  keyboardType: TextInputType.phone,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'رقم الموبايل', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC400), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  onPressed: () {
                    if (role == 'الإدارة') {
                      if (adminPass.trim() == adminSecret) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage()));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذه الصفحة للادارة فقط')));
                      }
                      return;
                    }
                    if (role == 'سائق') {
                      openWhatsAppDriver();
                      return;
                    }
                    Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage(name: name, phone: phone)));
                  },
                  child: Text(role == 'سائق' ? 'سجل كابتن عبر واتساب' : role == 'الإدارة' ? 'دخول الادارة' : 'دخول كزبون - بدون كود', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),
              const Text('الزبون: تدخل مباشرة للخريطة، بدون كود', style: TextStyle(color: Colors.white54)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleBtn(String t) {
    bool sel = role == t;
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: sel ? const Color(0xFFFFC400) : Colors.transparent, foregroundColor: sel ? Colors.black : const Color(0xFFFFC400), side: const BorderSide(color: Color(0xFFFFC400)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        onPressed: () => setState(() => role = t),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String name;
  final String phone;
  const HomePage({super.key, required this.name, required this.phone});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  LatLng center = const LatLng(33.4300, 44.3400);
  String fromText = 'مركز سبع البور';
  String toText = 'اختر الوجهة';
  String myName = '';
  String orderStatus = '';

  int calcPrice() {
    return 1000;
  }

  Future<void> callEmergency() async {
    final url = Uri.parse('tel:911');
    await launchUrl(url);
  }

  void orderTaktak() {
    setState(() {
      orderStatus = 'تم استلام طلبك، جاري البحث عن سائق قريب...';
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم استلام طلبك، جاري البحث عن سائق قريب')));
  }

  @override
  void initState() {
    super.initState();
    myName = widget.name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.directions_car, color: Color(0xFFFFC400), size: 36),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: const [
                          Text('تكتكي', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFFFFC400))),
                          Text('تكتك سبع البور، يوصلك وين ما تريد', style: TextStyle(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _topBtn('زبون', true),
                      const SizedBox(width: 8),
                      _topBtn('سائق', false),
                      const SizedBox(width: 8),
                      _topBtn('الإدارة', false),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _mapBtn('حدد موقعي', true, () {
                              setState(() => fromText = 'موقعي الحالي - مركز سبع البور');
                            }),
                            const SizedBox(width: 8),
                            _mapBtn('الوجهة', false, () {
                              setState(() => toText = 'مستشفى سبع البور');
                            }),
                            const SizedBox(width: 8),
                            _mapBtn('نقطة الانطلاق', false, () {
                              setState(() => fromText = 'مركز سبع البور');
                            }),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 280,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: FlutterMap(
                              options: MapOptions(initialCenter: center, initialZoom: 14),
                              children: [
                                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
                                MarkerLayer(markers: [Marker(point: center, width: 60, height: 60, child: const Icon(Icons.location_on, color: Color(0xFFFFC400), size: 50))]),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text('اضغط "حدد موقعي" أو اضغط على الخريطة لتحديد نقطة الانطلاق.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('اسمك (يشوفه السائق)', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    onChanged: (v) => myName = v,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(hintText: 'مثلاً: علي', filled: true, fillColor: const Color(0xFF1A1A1A), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC400), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: orderTaktak,
                      child: const Text('اطلب سائق', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  if (orderStatus.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(12), border: Border.all(color: Color(0xFFFFC400))),
                      child: Text(orderStatus, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFFC400), fontWeight: FontWeight.bold)),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text('السعر داخل سبع البور: ${calcPrice()} دينار. خارج سبع البور: 2000 + 500 لكل 2 كم.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
            Positioned(
              left: 16, bottom: 20,
              child: GestureDetector(
                onTap: callEmergency,
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(color: const Color(0xFFFF6B6B), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                  child: const Center(child: Text('911', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBtn(String t, bool sel) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: sel ? const Color(0xFFFFC400) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFC400))),
        child: Text(t, textAlign: TextAlign.center, style: TextStyle(color: sel ? Colors.black : const Color(0xFFFFC400), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _mapBtn(String t, bool sel, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(color: sel ? const Color(0xFFFFC400) : Colors.black, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)),
          child: Text(t, textAlign: TextAlign.center, style: TextStyle(color: sel ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      ),
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(title: const Text('الادارة - تكتكي'), backgroundColor: Colors.black),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('الطلبات اليوم: 0', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('السائقين: 0', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('الفلوس اليوم: 0 دينار - بالبداية مجاني', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
