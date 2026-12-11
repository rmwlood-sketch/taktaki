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
        scaffoldBackgroundColor: const Color(0xFF0F2233),
        primaryColor: const Color(0xFFFFC400),
        fontFamily: 'Cairo',
      ),
      home: const MainHomePage(),
    );
  }
}

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});
  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  int currentIndex = 0;
  String name = '';
  String phone = '';
  String adminPass = '';
  final String adminSecret = 'شيبان القيسي';
  String orderStatus = '';
  LatLng center = const LatLng(33.4300, 44.3400);

  Future<void> openWhatsAppDriver() async {
    final msg = Uri.encodeComponent('مرحبا، انا سائق تكتك، اريد التسجيل في تكتكي. اسمي: $name، رقمي: $phone');
    final url = Uri.parse('https://wa.me/9647819806494?text=$msg');
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> callEmergency() async {
    final url = Uri.parse('tel:911');
    await launchUrl(url);
  }

  void orderTaktak() {
    setState(() { orderStatus = 'تم استلام طلبك، جاري البحث عن سائق قريب...'; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم استلام طلبك، جاري البحث عن سائق قريب')));
  }

  void showCustomerRegister() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF162E44),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('تسجيل زبون', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFFC400))),
            const SizedBox(height: 16),
            TextField(onChanged: (v) => name = v, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'اسمك الكامل', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(onChanged: (v) => phone = v, keyboardType: TextInputType.phone, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'رقم الموبايل', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC400), foregroundColor: Colors.black),
                onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك كزبون، اهلا بيك في تكتكي'))); },
                child: const Text('دخول كزبون - بدون كود', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showDriverRegister() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF162E44),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('تسجيل كابتن', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFFC400))),
            const SizedBox(height: 12),
            const Text('انضم كسائق واربح', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(onChanged: (v) => name = v, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'اسمك الكامل', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(onChanged: (v) => phone = v, keyboardType: TextInputType.phone, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'رقم الموبايل', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
                onPressed: () { Navigator.pop(context); openWhatsAppDriver(); },
                child: const Text('سجل كابتن عبر واتساب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showAdminLogin() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF162E44),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('لوحة الإدارة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFFC400))),
            const SizedBox(height: 16),
            TextField(onChanged: (v) => adminPass = v, obscureText: true, textAlign: TextAlign.right, decoration: const InputDecoration(labelText: 'كلمة سر الادارة', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC400), foregroundColor: Colors.black),
                onPressed: () {
                  if (adminPass.trim() == adminSecret) {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage()));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذه الصفحة للادارة فقط')));
                  }
                },
                child: const Text('دخول الادارة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showOrderPage() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => OrderPage(onOrder: orderTaktak)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2233),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Text('مرحباً بك في تكتكي!', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                  const Icon(Icons.notifications_none, color: Colors.white, size: 28),
                ],
              ),
              const SizedBox(height: 18),
              // Logo
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFFFC400), borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.directions_car, size: 42, color: Colors.black),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('تكتكي', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFFFFC400), height: 1)),
                          Text('TUKTUKI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFFC400))),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('سرعة، أمان، وبأفضل سعر', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 16),
              // Location Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF162E44), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('تحديد موقعي', textAlign: TextAlign.right, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: const [
                              Text('موقعي الحالي: بغداد، العراق', style: TextStyle(color: Colors.white70, fontSize: 13)),
                              SizedBox(width: 4),
                              Icon(Icons.location_on, color: Colors.redAccent, size: 18),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text('تحديد موقعي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  SizedBox(width: 6),
                                  Icon(Icons.my_location, color: Color(0xFFFFC400), size: 18),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 130, height: 90,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FlutterMap(
                          options: MapOptions(initialCenter: center, initialZoom: 13, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
                          children: [
                            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
                            MarkerLayer(markers: [Marker(point: center, width: 40, height: 40, child: const Icon(Icons.location_on, color: Color(0xFFFFC400), size: 36))]),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1A3A52), Color(0xFF0F2233)]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('تكتكي', textAlign: TextAlign.right, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFFFC400), height: 1)),
                          const Text('TUKTUKI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFFC400))),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xFFFFC400), borderRadius: BorderRadius.circular(8)),
                            child: const Text('طلب تكتك بضغطة زر!', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 140, height: 90,
                      decoration: BoxDecoration(color: const Color(0xFFFFC400), borderRadius: BorderRadius.circular(14)),
                      child: const Center(child: Icon(Icons.directions_car, size: 64, color: Colors.black)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (orderStatus.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFF162E44), borderRadius: BorderRadius.circular(12), border: Border.all(color: Color(0xFFFFC400))),
                  child: Text(orderStatus, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFFC400), fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 14),
              ],
              // Two big cards
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: showOrderPage,
                      child: Container(
                        height: 150,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: const Color(0xFFFFC400), borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.directions_car, size: 48, color: Colors.black),
                            SizedBox(height: 8),
                            Text('طلب تكتك', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                            Text('احجز مشوارك الآن', style: TextStyle(color: Colors.black87, fontSize: 12)),
                            Text('Book Tuk-Tuk', style: TextStyle(color: Colors.black54, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 150,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFFFF6B35), borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.fastfood, size: 44, color: Colors.white),
                          SizedBox(height: 8),
                          Text('طلبات طعام', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('أشهى الوجبات لبابك', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          Text('Food Delivery', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Register driver / customer
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: showDriverRegister,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: const Color(0xFF162E44), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Icon(Icons.support_agent, color: Colors.tealAccent, size: 32),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('تسجيل كابتن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('انضم كسائق واربح', style: TextStyle(color: Colors.white60, fontSize: 11))])),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: showCustomerRegister,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: const Color(0xFF1B5E5A), borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Icon(Icons.person, color: Colors.cyanAccent, size: 32),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('تسجيل زبون', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text('إنشاء حساب راكب', style: TextStyle(color: Colors.white70, fontSize: 11))])),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Admin
              GestureDetector(
                onTap: showAdminLogin,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFF4A4A8A), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.dashboard, color: Colors.white, size: 32),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('لوحة الإدارة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)), Text('لوحة التحكم والإدارة', style: TextStyle(color: Colors.white70, fontSize: 12))])),
                      const SizedBox(width: 8),
                      Container(width: 36, height: 36, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle), child: const Icon(Icons.settings, color: Colors.white, size: 20)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Emergency
              GestureDetector(
                onTap: callEmergency,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFB71C1C), borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(width: 40, height: 40, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle), child: const Icon(Icons.emergency, color: Colors.white, size: 24)),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('زر الطوارئ 911', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)), Text('اتصال فوري بالطوارئ | Emergency Call 911', style: TextStyle(color: Colors.white70, fontSize: 11))])),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0A1A29),
        selectedItemColor: const Color(0xFFFFC400),
        unselectedItemColor: Colors.white54,
        currentIndex: currentIndex,
        onTap: (i) => setState(() => currentIndex = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'رحلاتي'),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: 'العروض'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب'),
        ],
      ),
    );
  }
}

class OrderPage extends StatefulWidget {
  final VoidCallback onOrder;
  const OrderPage({super.key, required this.onOrder});
  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  LatLng center = const LatLng(33.4300, 44.3400);
  String fromText = 'مركز سبع البور';
  String toText = 'اختر الوجهة';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2233),
      appBar: AppBar(title: const Text('طلب تكتك'), backgroundColor: const Color(0xFF0F2233)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF162E44), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Row(children: [
                    _mapBtn('حدد موقعي', true, () { setState(() => fromText = 'موقعي الحالي - مركز سبع البور'); }),
                    const SizedBox(width: 8),
                    _mapBtn('الوجهة', false, () { setState(() => toText = 'مستشفى سبع البور'); }),
                    const SizedBox(width: 8),
                    _mapBtn('نقطة الانطلاق', false, () { setState(() => fromText = 'مركز سبع البور'); }),
                  ]),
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
                  Text('من: $fromText', textAlign: TextAlign.right, style: const TextStyle(color: Colors.white70)),
                  Text('إلى: $toText', textAlign: TextAlign.right, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC400), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () { widget.onOrder(); Navigator.pop(context); },
                child: const Text('اطلب سائق', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('السعر داخل سبع البور: 1000 دينار. خارج سبع البور: 2000 + 500 لكل 2 كم.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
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
      backgroundColor: const Color(0xFF0F2233),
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
