import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() { runApp(const TaktakiApp()); }

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'Taktaki', theme: ThemeData(primarySwatch: Colors.yellow, scaffoldBackgroundColor: Colors.white), home: const HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng myLocation = const LatLng(33.3970, 44.2840);
  String statusText = 'تكتي في سبع البور';
  bool hasNewOrder = false;
  bool orderAccepted = false;
  bool tripFinished = false;
  bool showAdmin = false;
  int rating = 0;
  String customerNumber = '07819806494';
  String captainName = 'كابتن أبو يزن';
  int price = 1000;
  int walletBalance = 10000;
  int commission = 250;
  int tripsToday = 0;
  int totalCaptains = 4;
  int totalCustomers = 12;

  @override
  void initState() { super.initState(); _getLocation(); }

  Future<void> _getLocation() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() { myLocation = LatLng(pos.latitude, pos.longitude); });
    } catch (e) {}
  }

  void _openInAppCall() {
    showDialog(context: context, barrierDismissible: false, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 45, backgroundColor: Colors.yellow, child: Icon(Icons.person, size: 60, color: Colors.black)),
        const SizedBox(height: 12),
        Text(captainName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('اتصال داخل تكتكي...', style: TextStyle(color: Colors.green)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircleAvatar(backgroundColor: Colors.grey.shade200, child: const Icon(Icons.mic)),
          const SizedBox(width: 16),
          CircleAvatar(backgroundColor: Colors.grey.shade200, child: const Icon(Icons.volume_up)),
          const SizedBox(width: 16),
          GestureDetector(onTap: () => Navigator.pop(ctx), child: const CircleAvatar(radius: 28, backgroundColor: Colors.red, child: Icon(Icons.call_end, color: Colors.white, size: 30))),
        ]),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.yellow, title: const Text('TAKTY - تكتي في سبع البور', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)), centerTitle: true, actions: [IconButton(onPressed: () { setState(() { showAdmin = !showAdmin; }); }, icon: const Icon(Icons.admin_panel_settings, color: Colors.black))]),
      body: SingleChildScrollView(
        child: Column(children: [
          // بانر نهائي
          Container(width: double.infinity, padding: const EdgeInsets.all(14), color: Colors.black, child: const Column(children: [Text('TAKTY', style: TextStyle(color: Colors.yellow, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 3)), Text('تكتي في سبع البور - اطلب تكتكك هسه', style: TextStyle(color: Colors.white, fontSize: 14))])),
          SizedBox(height: 240, child: FlutterMap(options: MapOptions(initialCenter: myLocation, initialZoom: 14.0), children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
            MarkerLayer(markers: [Marker(point: myLocation, width: 60, height: 60, child: const Icon(Icons.local_taxi, color: Colors.black, size: 45))]),
          ])),
          Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            if (showAdmin)
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue)), child: Column(children: [
                const Text('لوحة الادارة - تكتكي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(children: [Expanded(child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Column(children: [Text('$totalCaptains', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Text('كابتن')]))), const SizedBox(width: 8), Expanded(child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Column(children: [Text('$totalCustomers', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Text('زبون')]))), const SizedBox(width: 8), Expanded(child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Column(children: [Text('$tripsToday', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Text('رحلة اليوم')])))]),
                const SizedBox(height: 8),
                Text('اجمالي العمولات: ${tripsToday * commission} د.ع', style: const TextStyle(fontWeight: FontWeight.bold)),
              ])),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)), child: Row(children: [
              const Icon(Icons.account_balance_wallet, color: Colors.yellow, size: 32),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('محفظة الكابتن: $walletBalance د.ع', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), Text('رحلات اليوم: $tripsToday - عمولة: $commission د.ع', style: const TextStyle(color: Colors.white70, fontSize: 12))])),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow), onPressed: () { setState(() { walletBalance += 5000; }); }, child: const Text('اشحن 5000', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
            ])),
            const SizedBox(height: 10),
            Text(statusText, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('السعر: $price د.ع داخل سبع البور', style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 10),
            if (hasNewOrder && !orderAccepted)
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.yellow.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange)), child: Column(children: [
                const Text('طلب جديد - شارع السوداني', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () {
                  if (walletBalance < commission) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رصيدك غير كافي - اشحن المحفظة اول'))); return; }
                  setState(() { orderAccepted = true; statusText = 'تم قبول الطلب'; walletBalance -= commission; });
                }, child: const Text('قبول الطلب', style: TextStyle(color: Colors.white, fontSize: 16)))),
              ])),
            if (orderAccepted && !tripFinished)
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green)), child: Column(children: [
                Row(children: [const CircleAvatar(radius: 32, backgroundColor: Colors.yellow, child: Icon(Icons.person, size: 40, color: Colors.black)), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(captainName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), const Text('واصل خلال 5 دقائق', style: TextStyle(color: Colors.green))])]),
                const SizedBox(height: 12),
                Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Text('رقم الزبون للكابتن: $customerNumber', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: _openInAppCall, icon: const Icon(Icons.call, color: Colors.white), label: const Text('اتصال داخل التطبيق', style: TextStyle(color: Colors.white)))),
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.black), onPressed: () { setState(() { tripFinished = true; tripsToday += 1; statusText = 'انتهت الرحلة - قيم الكابتن'; }); }, child: const Text('انهاء الرحلة', style: TextStyle(color: Colors.white)))),
              ])),
            if (tripFinished)
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.yellow.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange)), child: Column(children: [
                Text('السعر النهائي: $price د.ع', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('قيم الكابتن', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => IconButton(onPressed: () { setState(() { rating = i + 1; }); }, icon: Icon(rating > i ? Icons.star : Icons.star_border, color: Colors.orange, size: 38)))),
                SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { setState(() { hasNewOrder = false; orderAccepted = false; tripFinished = false; rating = 0; statusText = 'شكرا - تم ارسال التقييم'; }); }, child: const Text('ارسال التقييم', style: TextStyle(color: Colors.white)))),
              ])),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(14)), onPressed: () { setState(() { hasNewOrder = true; orderAccepted = false; tripFinished = false; statusText = 'وصل طلب جديد!'; }); }, child: const Text('اطلب تكتك', style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)))),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('تسجيل كابتن'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('تسجيل زبون'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {}, child: const Text('طوارئ 911', style: TextStyle(color: Colors.white))))]),
            const SizedBox(height: 10),
            const Text('جميع الحقوق محفوظة لشركة الأسوار الذهبية - تكتكي', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ])),
        ]),
      ),
    );
  }
}
