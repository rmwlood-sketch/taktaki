import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const TaktakiApp());

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Taktaki',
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
  int wallet = 25000;
  int rating = 5;
  LatLng myPos = const LatLng(33.4000, 44.2000);
  String myAddress = 'سبع البور - اختر موقعك من الخريطة';

  Future<void> getMyLocation() async {
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فعل الموقع من اعدادات التلفون - GPS')));
      return;
    }
    Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    setState(() {
      myPos = LatLng(pos.latitude, pos.longitude);
      myAddress = 'موقعك الحالي';
    });
  }

  void openRequest() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => RequestScreen(myPos: myPos, onConfirm: (LatLng p, String note) {
      setState(() { myPos = p; myAddress = note; });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال طلبك من: $note - الكابتن جايك - 1000 دينار')));
    })));
  }

  void openCaptain() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CaptainScreen()));
  }

  void openCustomer() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerScreen()));
  }

  final List<Map<String, dynamic>> marketCats = [
    {'name': 'لحوم', 'items': ['لحم غنم كيلو 18000', 'لحم عجل كيلو 16000', 'دجاج كامل 8000', 'صدر دجاج 9000', 'سمك كطان 10000']},
    {'name': 'خضروات', 'items': ['طماطة كيلو 1000', 'خيار كيلو 750', 'بصل كيلو 1000', 'بطاطا كيلو 1250', 'باذنجان كيلو 1000']},
    {'name': 'مواد غذائية', 'items': ['رز عنبر كيلو 3000', 'زيت لتر 3500', 'سكر كيلو 1500', 'شاي علبة 5000', 'بيض طبقة 8000']},
    {'name': 'ادوية', 'items': ['باراسيتول 2000', 'فيتامين سي 5000', 'حليب اطفال 15000', 'حفاضات 12000']},
    {'name': 'غاز وبنزين ونفط', 'items': ['قنينة غاز 8000', 'بنزين 20 لتر 20000', 'نفط ابيض 20 لتر 15000', 'دهن محرك 15000']},
    {'name': 'مأكولات جاهزة', 'items': ['دولمة صحن 8000', 'برياني صحن 7000', 'كباب عروك 5000', 'بيتزا 12000', 'بركر 6000']},
  ];

  void openMarket(String catName, List items) {
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (c) {
      return Container(
        padding: const EdgeInsets.all(16),
        height: 520,
        child: Column(children: [
          Text(catName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Expanded(child: ListView(children: items.map<Widget>((e) {
            return Card(child: ListTile(title: Text(e), trailing: ElevatedButton(onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت اضافة $e - التوصيل 1500')));
            }, child: const Text('إضافة +'))));
          }).toList())),
          const Text('التوصيل: 1500 داخل سبع البور', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, minimumSize: const Size(double.infinity, 50)),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلب السوق - الكابتن جايك - ادفع كاش')));
            },
            child: const Text('اطلب الآن - كاش', style: TextStyle(fontSize: 20, color: Colors.black)),
          ),
        ]),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text('TAKTY - تكتكي في سبع البور'),
        actions: [IconButton(icon: const Icon(Icons.emergency, color: Colors.red), onPressed: () async {
          final u = Uri.parse('tel:911');
          if (await canLaunchUrl(u)) await launchUrl(u);
        })],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Container(
            height: 220,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: FlutterMap(
                options: MapOptions(initialCenter: myPos, initialZoom: 14, onTap: (t, p) {
                  setState(() { myPos = p; myAddress = 'موقع مختار من الخريطة'; });
                }),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.taktaki.app'),
                  MarkerLayer(markers: [Marker(point: myPos, child: const Icon(Icons.location_on, color: Colors.red, size: 45))]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(myAddress, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, minimumSize: const Size(double.infinity, 60)),
            onPressed: openRequest,
            child: const Text('اطلب تكتك - 1000 دينار', style: TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size(double.infinity, 50)),
            onPressed: getMyLocation,
            child: const Text('حدد مكاني الحالي GPS', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 60)),
            onPressed: () {},
            child: const Text('سوق سبع البور - توصيل 1500', style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          const Text('اقسام السوق', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ...marketCats.map((cat) {
            return Card(child: ListTile(
              title: Text(cat['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: const Text('اضغط لعرض كل الانواع والاسعار - التوصيل 1500'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => openMarket(cat['name'], cat['items']),
            ));
          }).toList(),
          const SizedBox(height: 10),
          Card(child: ListTile(title: const Text('محفظة الكابتن'), subtitle: Text('الرصيد: $wallet دينار - العمولة 250 تخصم تلقائيا'), trailing: const Icon(Icons.wallet))),
          Card(child: ListTile(
            title: const Text('تقييم الكابتن'),
            subtitle: Text('التقييم: $rating نجوم'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) {
              return IconButton(icon: Icon(Icons.star, color: i < rating ? Colors.amber : Colors.grey), onPressed: () => setState(() => rating = i + 1));
            })),
          )),
          Card(child: ListTile(
            title: const Text('اتصال داخل التطبيق'),
            subtitle: const Text('رقم الزبون يظهر للكابتن - صورة الكابتن تظهر للزبون - بدون واتساب'),
            trailing: const Icon(Icons.call, color: Colors.green),
            onTap: () async {
              final u = Uri.parse('tel:07892333849');
              if (await canLaunchUrl(u)) await launchUrl(u);
            },
          )),
          const SizedBox(height: 10),
          ElevatedButton(style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)), onPressed: openCaptain, child: const Text('تسجيل كابتن')),
          const SizedBox(height: 6),
          ElevatedButton(style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)), onPressed: openCustomer, child: const Text('تسجيل زبون')),
          const SizedBox(height: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size(double.infinity, 50)),
            onPressed: () async {
              final u = Uri.parse('tel:911');
              if (await canLaunchUrl(u)) await launchUrl(u);
            },
            child: const Text('طوارئ 911', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 6),
          ElevatedButton(onPressed: () {}, child: const Text('لوحة الادمن - TAKTY')),
          const SizedBox(height: 20),
          const Text('جميع الحقوق محفوظه لشركه الأسوار الذهبيه', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ),
    );
  }
}

class RequestScreen extends StatefulWidget {
  final LatLng myPos;
  final Function(LatLng, String) onConfirm;
  const RequestScreen({super.key, required this.myPos, required this.onConfirm});
  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  late LatLng pick;
  final note = TextEditingController();
  @override
  void initState() { super.initState(); pick = widget.myPos; }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حدد مكانك - طلب تكتك')),
      body: Column(children: [
        Expanded(child: FlutterMap(
          options: MapOptions(initialCenter: pick, initialZoom: 14, onTap: (t, p) => setState(() => pick = p)),
          children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.taktaki.app'),
            MarkerLayer(markers: [Marker(point: pick, child: const Icon(Icons.location_on, color: Colors.red, size: 45))]),
          ],
        )),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            const Text('دوس على الخريطة لتحديد مكانك بالضبط', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: note, decoration: const InputDecoration(labelText: 'وصف المكان - مثال: يم المستشفى، يم الجامع', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, minimumSize: const Size(double.infinity, 55)),
              onPressed: () {
                widget.onConfirm(pick, note.text.isEmpty ? 'موقع من الخريطة' : note.text);
                Navigator.pop(context);
              },
              child: const Text('اكد الطلب - 1000 دينار', style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class CaptainScreen extends StatelessWidget {
  const CaptainScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final name = TextEditingController();
    final phone = TextEditingController();
    final tuktuk = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل كابتن')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const Text('سجل ككابتن - ارسل مستمسكاتك للمراجعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم الكامل', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف - مثال: 078xxxx', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: tuktuk, decoration: const InputDecoration(labelText: 'رقم التكتك / اللوحة', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          Card(child: ListTile(title: const Text('صورة البطاقة الموحدة / الهوية'), subtitle: const Text('اضغط لاختيار صورة من الاستوديو'), trailing: const Icon(Icons.upload), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختار صورة الهوية من تلفونك')));
          })),
          Card(child: ListTile(title: const Text('صورة اجازة السوق'), subtitle: const Text('اضغط لاختيار صورة'), trailing: const Icon(Icons.upload), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختار صورة الاجازة')));
          })),
          Card(child: ListTile(title: const Text('صورة التكتك'), subtitle: const Text('صورة واضحة للتكتك من الامام'), trailing: const Icon(Icons.upload), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختار صورة التكتك')));
          })),
          Card(child: ListTile(title: const Text('صورة شخصية للكابتن'), subtitle: const Text('تظهر للزبون'), trailing: const Icon(Icons.person), onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختار صورتك الشخصية')));
          })),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, minimumSize: const Size(double.infinity, 55)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك - الادمن راح يراجع مستمسكاتك ويوافق')));
              Navigator.pop(context);
            },
            child: const Text('ارسل طلب التسجيل', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }
}

class CustomerScreen extends StatelessWidget {
  const CustomerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final name = TextEditingController();
    final phone = TextEditingController();
    final area = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل زبون')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const Text('سجل كزبون - حتى تطلب بسرعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم الكامل', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: area, decoration: const InputDecoration(labelText: 'المنطقة - سبع البور / الغزالية', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          const Text('الدفع: كاش عند التوصيل - لا تحتاج بطاقة', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, minimumSize: const Size(double.infinity, 55)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك - اهلا بيك بتكتكي')));
              Navigator.pop(context);
            },
            child: const Text('سجلني', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }
}
