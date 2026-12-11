import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

// ===== زرنا الموحد: اصفر، من تدوس يصير ازرق =====
class ZarButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const ZarButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _ZarButtonStateful(text: text, onTap: onTap);
  }
}

class _ZarButtonStateful extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  const _ZarButtonStateful({required this.text, required this.onTap});
  @override
  State<_ZarButtonStateful> createState() => _ZarState();
}

class _ZarState extends State<_ZarButtonStateful> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => pressed = true),
      onTapUp: (_) {
        setState(() => pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => pressed = false),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16),
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: pressed ? Colors.blue : Colors.yellow,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          widget.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: pressed ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}

// ===== بيانات الطلب المشتركة =====
class OrderData {
  static String customerName = '';
  static String customerPhone = '';
  static String from = 'موقعي الحالي';
  static String to = '';
  static bool requested = false;
  static String priceText = 'السعر داخل سبع البور: 1000 دينار\nخارج سبع البور: 2000 + 500 لكل 2 كم';
}

// ===== الشاشة الرئيسية =====
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('تكتكي', style: TextStyle(color: Colors.yellow, fontSize: 50, fontWeight: FontWeight.bold)),
            Text('في سبع البور', style: TextStyle(color: Colors.white, fontSize: 22)),
            SizedBox(height: 40),
            ZarButton(text: 'انا زبون', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerScreen()));
            }),
            ZarButton(text: 'انا سائق', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => DriverScreen()));
            }),
            ZarButton(text: 'الادارة', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AdminLogin()));
            }),
          ],
        ),
      ),
    );
  }
}

// ===== شاشة الزبون =====
class CustomerScreen extends StatefulWidget {
  @override
  State<CustomerScreen> createState() => _CustomerState();
}

class _CustomerState extends State<CustomerScreen> {
  TextEditingController nameCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController toCtrl = TextEditingController();
  LatLng myPos = LatLng(33.4, 44.3); // سبع البور

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text('اطلب تكتك', style: TextStyle(color: Colors.yellow))),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // الخريطة
            Container(
              height: 250,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
              clipBehavior: Clip.hardEdge,
              child: FlutterMap(
                options: MapOptions(initialCenter: myPos, initialZoom: 14),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
                  MarkerLayer(markers: [
                    Marker(point: myPos, width: 50, height: 50, child: Icon(Icons.location_on, color: Colors.yellow, size: 45))
                  ]),
                ],
              ),
            ),
            SizedBox(height: 12),
            ZarButton(text: 'حدد موقعي', onTap: () {
              setState(() { OrderData.from = 'موقعي الحالي - سبع البور'; });
            }),
            ZarButton(text: 'نقطة الانطلاق', onTap: () {
              setState(() { OrderData.from = 'نقطة الانطلاق'; });
            }),
            ZarButton(text: 'الوجهة', onTap: () {
              setState(() { OrderData.to = toCtrl.text; });
            }),
            TextField(controller: nameCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'اسمك (بيشوفه السائق)', hintStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder())),
            SizedBox(height: 10),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'رقم تلفونك', hintStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder())),
            SizedBox(height: 10),
            TextField(controller: toCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'وين تريد تروح؟', hintStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder())),
            SizedBox(height: 12),

            // زر الطلب الرئيسي
            ZarButton(text: 'اطلب سائق', onTap: () {
              setState(() {
                OrderData.customerName = nameCtrl.text;
                OrderData.customerPhone = phoneCtrl.text;
                OrderData.to = toCtrl.text;
                OrderData.requested = true;
              });
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم استلام طلبك، جاري البحث عن سائق قريب...')));
            }),

            // السعر يطلع بس من يطلب
            if (OrderData.requested) ...[
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.yellow)),
                child: Text(OrderData.priceText, textAlign: TextAlign.center, style: TextStyle(color: Colors.yellow, fontSize: 17)),
              ),
              SizedBox(height: 10),
              Text('تم استلام طلبك، جاري البحث عن سائق قريب...', style: TextStyle(color: Colors.yellow)),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () async {
          final Uri url = Uri.parse('tel:911');
          if (await canLaunchUrl(url)) await launchUrl(url);
        },
        child: Text('911', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

// ===== شاشة السائق =====
class DriverScreen extends StatefulWidget {
  @override
  State<DriverScreen> createState() => _DriverState();
}

class _DriverState extends State<DriverScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text('طلبات الزبائن', style: TextStyle(color: Colors.yellow))),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            if (!OrderData.requested)
              Text('ماكو طلبات هسه، انتظر زبون يطلب...', style: TextStyle(color: Colors.white, fontSize: 18)),
            if (OrderData.requested)
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.yellow)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('طلب جديد!', style: TextStyle(color: Colors.yellow, fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text('اسم الزبون: ${OrderData.customerName}', style: TextStyle(color: Colors.white, fontSize: 18)),
                    Text('رقم الزبون: ${OrderData.customerPhone}', style: TextStyle(color: Colors.white, fontSize: 18)),
                    Text('من: ${OrderData.from}', style: TextStyle(color: Colors.white)),
                    Text('الى: ${OrderData.to}', style: TextStyle(color: Colors.white)),
                    SizedBox(height: 12),
                    // السعر يطلع للسائق ايضا
                    Text(OrderData.priceText, style: TextStyle(color: Colors.yellow, fontSize: 16)),
                    SizedBox(height: 12),
                    ZarButton(text: 'اتصل بالزبون', onTap: () async {
                      final Uri url = Uri.parse('tel:${OrderData.customerPhone}');
                      if (await canLaunchUrl(url)) await launchUrl(url);
                    }),
                    ZarButton(text: 'قبول الطلب', onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم قبول الطلب')));
                    }),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ===== دخول الادارة =====
class AdminLogin extends StatefulWidget {
  @override
  State<AdminLogin> createState() => _AdminState();
}

class _AdminState extends State<AdminLogin> {
  TextEditingController passCtrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text('الادارة', style: TextStyle(color: Colors.yellow))),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: passCtrl, obscureText: true, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'كلمة السر', hintStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder())),
            SizedBox(height: 16),
            ZarButton(text: 'دخول', onTap: () {
              if (passCtrl.text.trim() == 'شيبان القيسي') {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('اهلا بيك بالادارة')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('كلمة السر غلط')));
              }
            }),
          ],
        ),
      ),
    );
  }
}
