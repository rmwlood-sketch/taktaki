import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() { runApp(const TaktyApp()); }

class TaktyApp extends StatelessWidget {
  const TaktyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TAKTY - تكتكي في سبع البور',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class Item {
  final String name; final int price; int qty = 0;
  Item(this.name, this.price);
}

class OrderInfo {
  final String type; // كروه او مسواك
  final String details; final int total; final String captain;
  OrderInfo(this.type, this.details, this.total, this.captain);
}

class CaptainInfo {
  final String name; final String phone; double rating; int complaints; String penalty;
  CaptainInfo(this.name, this.phone, {this.rating = 5.0, this.complaints = 0, this.penalty = 'لا يوجد'});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final ImagePicker _picker = ImagePicker();

  List<Item> cart = [];
  int get cartTotal => cart.fold(0, (s, e) => s + (e.price * e.qty));

  // بيانات تجريبية للادارة - راح تتغير من الاشعارات الحقيقية
  List<OrderInfo> allOrders = [
    OrderInfo('🚕 كروه', 'من السوداني الى المستشفى', 1000, 'كابتن احمد'),
    OrderInfo('🛒 مسواك', 'لحم غنم + دجاج', 27500, 'كابتن علي'),
  ];
  List<CaptainInfo> captains = [
    CaptainInfo('كابتن احمد', '078xxxx', rating: 4.5, complaints: 0),
    CaptainInfo('كابتن علي', '078xxxx', rating: 2.5, complaints: 3, penalty: 'تنبيه'),
  ];
  List<String> customers = ['زبون محمد - سبع البور', 'زبون يوسف - سبع البور'];
  int get krohCount => allOrders.where((e) => e.type.contains('كروه')).length;
  int get maswakCount => allOrders.where((e) => e.type.contains('مسواك')).length;

  List<Item> meats = [
    Item('لحم غنم كيلو', 18000), Item('لحم عجل كيلو', 16000),
    Item('دجاج كامل', 8000), Item('صدر دجاج', 9000), Item('سمك كطان', 10000),
  ];
  List<Item> vegetables = [
    Item('طماطة كيلو', 1000), Item('خيار كيلو', 1000),
    Item('بصل كيلو', 1000), Item('بطاطا كيلو', 1500),
    Item('خبز - صمون', 1000), Item('مسواك', 1000),
  ];
  List<Item> foods = [
    Item('رز كيلو', 2000), Item('زيت لتر', 3000),
    Item('سكر كيلو', 1500), Item('شاي', 5000), Item('حليب', 3000),
  ];
  List<Item> medicines = [
    Item('براسيتول', 1000), Item('شراب كحة', 3000),
    Item('بلاستر', 1000), Item('فيتامين', 5000),
  ];
  List<Item> gas = [
    Item('قنينة غاز', 8000), Item('بنزين لتر', 1000), Item('نفط لتر', 1000),
  ];
  // مأكولات جاهزة الجديدة - 7 مواد
  List<Item> readyMeals = [
    Item('دجاج شوي على الفحم', 13000),
    Item('دجاج برياني', 13000),
    Item('كباب لحم شوي', 15000),
    Item('كباب دجاج شوي', 14000),
    Item('همبركر', 3000),
    Item('شاورما لحم', 2000),
    Item('شاورما دجاج', 1500),
  ];

  Future<void> pickImage(String title) async {
    showModalBottomSheet(
      context: context,
      builder: (c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(leading: const Icon(Icons.camera_alt), title: const Text('افتح الكاميرا'), onTap: () async { Navigator.pop(c); await _picker.pickImage(source: ImageSource.camera); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اختيار $title من الكاميرا'))); }),
          ListTile(leading: const Icon(Icons.photo_library), title: const Text('افتح الاستوديو'), onTap: () async { Navigator.pop(c); await _picker.pickImage(source: ImageSource.gallery); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اختيار $title من الاستوديو'))); }),
        ],
      ),
    );
  }

  Future<void> call911() async {
    final uri = Uri.parse('tel:911');
    if (await canLaunchUrl(uri)) { await launchUrl(uri); }
    else { if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اتصال طوارئ 911'))); }
  }

  void addToCart(Item item) {
    setState(() {
      var f = cart.where((e) => e.name == item.name);
      if (f.isEmpty) { item.qty = 1; cart.add(item); } else { f.first.qty++; }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الاضافة - ${item.name} ${item.price}')));
  }

  void changeQty(Item item, int d) { setState(() { item.qty += d; if (item.qty <= 0) cart.remove(item); }); }

  // تقييم وشكوى بعد الطلب
  void showRatingDialog(String captainName) {
    int stars = 5;
    String reason = 'تأخر علي';
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c2, setD) => AlertDialog(
          title: Text('شلون كان الكابتن؟ $captainName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => IconButton(icon: Icon(i < stars ? Icons.star : Icons.star_border, color: Colors.amber, size: 32), onPressed: () => setD(() => stars = i + 1)))),
              const SizedBox(height: 8),
              const Text('اذا عندك شكوى اختار السبب:'),
              DropdownButton<String>(value: reason, isExpanded: true, items: ['تأخر علي', 'طلب فلوس زايدة', 'تصرف مو زين', 'ما وصل الطلب', 'غيره'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => reason = v!)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('تخطي')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال تقييمك $stars نجوم - شكوى: $reason - راح يوصل اشعار للادارة')));
                setState(() { var cap = captains.firstWhere((e) => e.name == captainName, orElse: () => captains.first); cap.rating = (cap.rating + stars) / 2; if (stars <= 2) cap.complaints++; });
              },
              child: const Text('تبليغ / شكوى + تقييم'),
            ),
          ],
        ),
      ),
    );
  }

  void sendOrderToCaptain(bool isKroh) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isKroh ? '🚕 طلب كروه جديد' : '🛒 طلب مسواك جديد'),
        content: Text(isKroh ? 'من: سبع البور - شارع السوداني\nالى: سبع البور - المستشفى\nالسعر: 1000' : 'المواد: ${cart.map((e) => e.name).join(' + ')}\nسعر المواد: $cartTotal\nالتوصيل: 1500\nالمجموع: ${cartTotal + 1500} - كاش\nروح للمحل اول شي، ادفع كاش، اخذ فاتورة، بعدين وصل للزبون'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('رفض')),
          ElevatedButton(onPressed: () { Navigator.pop(c); showRatingDialog('كابتن احمد'); }, child: const Text('قبول - وبعد التوصيل قيم الكابتن')),
        ],
      ),
    );
  }

  void applyPenalty(CaptainInfo cap) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('عقوبة - ${cap.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: ['تنبيه اول مرة ⚠️', 'ايقاف يوم واحد ⛔', 'ايقاف اسبوع ⛔', 'حظر نهائي 🚫'].map((e) => ListTile(title: Text(e), onTap: () { setState(() => cap.penalty = e); Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تطبيق عقوبة على ${cap.name}: $e'))); })).toList()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF1E5A8A), title: const Text('تكتكي في سبع البور - TAKTY', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), actions: [IconButton(icon: const Icon(Icons.local_hospital, color: Colors.red, size: 32), onPressed: call911)]),
      body: _index == 0 ? _buildHome() : _index == 1 ? _buildMarket() : _index == 2 ? _buildCaptain() : _index == 3 ? _buildCustomer() : _buildAdmin(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index, type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: Colors.amber[800], unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_basket), label: 'سوق سبع البور'),
          BottomNavigationBarItem(icon: Icon(Icons.motorcycle), label: 'تسجيل كابتن'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'تسجيل زبون'),
          BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'الادارة'),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      SizedBox(height: 250, child: FlutterMap(options: MapOptions(center: LatLng(33.45, 44.28), zoom: 13.0), children: [TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki')])),
      const SizedBox(height: 12),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E5A8A), padding: const EdgeInsets.all(18)), onPressed: () {}, child: const Text('GPS حدد مكاني الحالي', style: TextStyle(fontSize: 18))),
      const SizedBox(height: 12),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(18)), onPressed: () => sendOrderToCaptain(true), child: const Text('اطلب تكتك - كروه 1000 داخل سبع البور', style: TextStyle(fontSize: 18, color: Colors.black))),
      const SizedBox(height: 12),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(18)), onPressed: () => setState(() => _index = 1), child: const Text('سوق سبع البور - توصيل 1500', style: TextStyle(fontSize: 18, color: Colors.white))),
      const SizedBox(height: 12),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.all(18)), onPressed: call911, child: const Text('طوارئ 911', style: TextStyle(fontSize: 18, color: Colors.white))),
    ]);
  }

  Widget _buildMarket() {
    return ListView(padding: const EdgeInsets.all(12), children: [
      _marketSection('لحوم', meats), _marketSection('خضروات', vegetables), _marketSection('مواد غذائية', foods), _marketSection('ادوية', medicines), _marketSection('غاز / بنزين / نفط', gas), _marketSection('مأكولات جاهزة', readyMeals),
      const SizedBox(height: 12),
      if (cart.isNotEmpty) ...[
        const Text('السلة', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ...cart.map((e) => Card(child: ListTile(title: Text('${e.name} - ${e.price}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.remove), onPressed: () => changeQty(e, -1)), Text('${e.qty}'), IconButton(icon: const Icon(Icons.add), onPressed: () => changeQty(e, 1))])))),
        Text('سعر المواد: $cartTotal', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
        const Text('التوصيل: 1500 داخل سبع البور', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
        Text('المجموع الكلي: ${cartTotal + 1500}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('الدفع: كاش عند التوصيل', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(18)), onPressed: () => sendOrderToCaptain(false), child: const Text('اطلب الآن - كاش', style: TextStyle(fontSize: 20, color: Colors.black))),
      ] else ...[
        const Text('التوصيل: 1500 داخل سبع البور', textAlign: TextAlign.center),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(18)), onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اضف مادة اولا بالضغط على + إضافة'))), child: const Text('اطلب الآن - كاش', style: TextStyle(color: Colors.black))),
      ],
    ]);
  }

  Widget _marketSection(String title, List<Item> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 8),
      ...items.map((e) => Card(child: ListTile(title: Text('${e.name} ${e.price}'), trailing: ElevatedButton(onPressed: () => addToCart(e), child: const Text('+ إضافة'))))),
    ]);
  }

  Widget _buildCaptain() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('سجل ككابتن - ارسل مستمسكاتك للمراجعة', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const TextField(decoration: InputDecoration(labelText: 'الاسم الكامل', border: OutlineInputBorder())), const SizedBox(height: 10),
      const TextField(decoration: InputDecoration(labelText: 'رقم الهاتف - مثال: 078xxxx', border: OutlineInputBorder()), keyboardType: TextInputType.phone), const SizedBox(height: 10),
      const TextField(decoration: InputDecoration(labelText: 'رقم التكتك / اللوحة', border: OutlineInputBorder())), const SizedBox(height: 10),
      ListTile(title: const Text('صورة البطاقة الموحدة / الهوية'), trailing: IconButton(icon: const Icon(Icons.upload), onPressed: () => pickImage('الهوية'))),
      ListTile(title: const Text('صورة التكتك - صورة واضحة للتكتك من الامام'), trailing: IconButton(icon: const Icon(Icons.upload), onPressed: () => pickImage('التكتك'))),
      ListTile(title: const Text('صورة الشخصية للكابتن - تظهر للزبون'), trailing: IconButton(icon: const Icon(Icons.upload), onPressed: () => pickImage('الشخصية'))),
      const SizedBox(height: 12),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك - راح يجي اشعار للادارة: كابتن جديد رفع مستمسكاته'))); }, child: const Text('ارسل طلب التسجيل', style: TextStyle(color: Colors.black, fontSize: 18))),
    ]);
  }

  Widget _buildCustomer() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('سجل كزبون', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      const TextField(decoration: InputDecoration(labelText: 'الاسم الكامل', border: OutlineInputBorder())), const SizedBox(height: 10),
      const TextField(decoration: InputDecoration(labelText: 'رقم الهاتف', border: OutlineInputBorder()), keyboardType: TextInputType.phone), const SizedBox(height: 10),
      const TextField(decoration: InputDecoration(labelText: 'المنطقة - سبع البور', border: OutlineInputBorder())), const SizedBox(height: 16),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك - راح يجي اشعار للادارة: زبون جديد سجل'))); }, child: const Text('سجلني', style: TextStyle(color: Colors.black, fontSize: 18))),
    ]);
  }

  // ===== صفحة الادارة - الجديدة =====
  Widget _buildAdmin() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('الادارة - كل تفاصيل التطبيق', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _statCard('عدد الرحلات\nكروه', '$krohCount')),
        Expanded(child: _statCard('عدد طلبات\nالمسواك', '$maswakCount')),
      ]),
      Row(children: [
        Expanded(child: _statCard('عدد المشتركين\nالزبائن', '${customers.length}')),
        Expanded(child: _statCard('عدد الكباتن', '${captains.length}')),
      ]),
      const SizedBox(height: 16),
      const Text('كل الطلبات - كروه او مسواك', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ...allOrders.map((o) => Card(child: ListTile(title: Text('${o.type} - ${o.details}'), subtitle: Text('الكابتن: ${o.captain}'), trailing: Text('${o.total}', style: const TextStyle(fontWeight: FontWeight.bold))))),
      const SizedBox(height: 16),
      const Text('الكباتن - تقييم وشكاوي وعقوبات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ...captains.map((c) => Card(
        color: c.complaints >= 2 ? Colors.red[50] : null,
        child: ListTile(
          title: Text('${c.name} - تقييم: ⭐ ${c.rating}'),
          subtitle: Text('شكاوي: ${c.complaints} - عقوبة: ${c.penalty}\nرقم: ${c.phone}'),
          trailing: ElevatedButton(onPressed: () => applyPenalty(c), child: const Text('عقوبة')),
        ),
      )),
      const SizedBox(height: 16),
      const Text('الزبائن', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ...customers.map((e) => Card(child: ListTile(title: Text(e)))),
    ]);
  }

  Widget _statCard(String title, String value) {
    return Card(color: Colors.yellow[100], child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), Text(title, textAlign: TextAlign.center)])));
  }
}
