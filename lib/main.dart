import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() { runApp(const TaktakiApp()); }

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Taktaki - تكتكي',
      theme: ThemeData(primarySwatch: Colors.yellow, scaffoldBackgroundColor: Colors.white),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng myLocation = const LatLng(33.3970, 44.2840);
  String statusText = 'في سبع البور';
  bool hasNewOrder = false;
  bool orderAccepted = false;
  bool inCall = false;
  // بيانات الزبون - تطلع للكابتن
  String customerNumber = '07819806494';
  String customerName = 'زبون - شارع السوداني';
  // بيانات الكابتن - تطلع للزبون
  String captainName = 'كابتن أبو يزن';
  String captainNumber = '07892333849';

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() { myLocation = LatLng(pos.latitude, pos.longitude); });
    } catch (e) {}
  }

  void _openInAppCall() {
    setState(() { inCall = true; });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 45, backgroundColor: Colors.yellow, child: Icon(Icons.person, size: 60, color: Colors.black)),
            const SizedBox(height: 12),
            Text(captainName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('اتصال داخل تكتكي...', style: TextStyle(color: Colors.green)),
            const SizedBox(height: 8),
            const Text('00:00', style: TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(backgroundColor: Colors.grey.shade200, child: const Icon(Icons.mic)),
                const SizedBox(width: 16),
                CircleAvatar(backgroundColor: Colors.grey.shade200, child: const Icon(Icons.volume_up)),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () { Navigator.pop(ctx); setState(() { inCall = false; }); },
                  child: const CircleAvatar(radius: 28, backgroundColor: Colors.red, child: Icon(Icons.call_end, color: Colors.white, size: 30)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.yellow, title: const Text('TAKTY - تكتكي في سبع البور', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 280,
              child: FlutterMap(
                options: MapOptions(initialCenter: myLocation, initialZoom: 14.0),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
                  MarkerLayer(markers: [Marker(point: myLocation, width: 60, height: 60, child: const Icon(Icons.local_taxi, color: Colors.black, size: 45))]),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(statusText, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text('السعر: 1000 د.ع داخل سبع البور', style: TextStyle(fontSize: 15)),
                  const SizedBox(height: 12),
                  // طلب جديد للكابتن
                  if (hasNewOrder && !orderAccepted)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.yellow.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange)),
                      child: Column(
                        children: [
                          Text('طلب جديد من: $customerName', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text('المكان: شارع السوداني - سبع البور'),
                          const SizedBox(height: 10),
                          SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { setState(() { orderAccepted = true; statusText = 'تم قبول الطلب'; }); }, child: const Text('قبول الطلب', style: TextStyle(color: Colors.white, fontSize: 18)))),
                        ],
                      ),
                    ),
                  // بعد القبول - للكابتن: رقم الزبون يطلع
                  // للزبون: صورة الكابتن تطلع
                  if (orderAccepted)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green)),
                      child: Column(
                        children: [
                          const Text('تم قبول الطلب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 12),
                          // صورة الكابتن تطلع للزبون
                          Row(
                            children: [
                              const CircleAvatar(radius: 32, backgroundColor: Colors.yellow, child: Icon(Icons.person, size: 40, color: Colors.black)),
                              const SizedBox(width: 12),
                              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(captainName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                const Text('تكتك - سبع البور', style: TextStyle(color: Colors.grey)),
                                const Text('واصل خلال 5 دقائق', style: TextStyle(color: Colors.green)),
                              ]),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // رقم الزبون يطلع للكابتن
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                            child: Text('رقم الزبون للكابتن: $customerNumber', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(12)),
                              onPressed: _openInAppCall,
                              icon: const Icon(Icons.call, color: Colors.white),
                              label: const Text('اتصال داخل التطبيق', style: TextStyle(color: Colors.white, fontSize: 17)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(14)), onPressed: () { setState(() { hasNewOrder = true; orderAccepted = false; statusText = 'وصل طلب جديد!'; }); }, child: const Text('اطلب تكتك', style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)))),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('تسجيل كابتن'))),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton(onPressed: () {}, child: const Text('تسجيل زبون'))),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {}, child: const Text('طوارئ 911', style: TextStyle(color: Colors.white)))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
