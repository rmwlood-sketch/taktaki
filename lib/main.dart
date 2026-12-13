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
      title: 'TAKTY - تكتك سبع البور',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class Item {
  final String name; final int price; final String emoji; int qty = 0; bool added = false;
  Item(this.name, this.price, this.emoji);
}

class OrderInfo {
  final String type; final String details; final int total; final String captain;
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
  bool _adminOn = true;
  bool idUploaded = false;
  bool tuktukUploaded = false;
  bool personalUploaded = false;

  List<Item> cart = [];
  int get cartTotal => cart.fold(0, (s, e) => s + (e.price * e.qty));
  int get maswakFee => 2000;
  int get deliveryFee => 1500;
  int get grandTotal => cartTotal + maswakFee + deliveryFee;

  List<OrderInfo> allOrders = [
    OrderInfo('🚕 كروه', 'من السوداني الى المستشفى', 1000, 'كابتن احمد'),
    OrderInfo('🛒 مسواك', 'لحم غنم + دجاج', 29500, 'كابتن علي'),
  ];
  List<CaptainInfo> captains = [
    CaptainInfo('كابتن احمد', '078xxxx', rating: 4.5, complaints: 0),
    CaptainInfo('كابتن علي', '078xxxx', rating: 2.5, complaints: 3, penalty: 'تنبيه'),
  ];
  List<String> customers = ['زبون محمد - سبع البور', 'زبون يوسف - سبع البور'];
  int get krohCount => allOrders.where((e) => e.type.contains('كروه')).length;
  int get maswakCount => allOrders.where((e) => e.type.contains('مسواك')).length;

  List<Map<String, String>> pendingCaptains = [
    {'name': 'كابتن جديد - احمد', 'phone': '078xxxx', 'status': 'بانتظار الموافقة'},
    {'name': 'كابتن جديد - علي', 'phone': '078xxxx', 'status': 'بانتظار الموافقة'},
  ];

  List<Item> meats = [
    Item('لحم غنم كيلو', 18000, '🥩'),
    Item('لحم عجل كيلو', 16000, '🥩'),
    Item('دجاج كامل', 8000, '🍗'),
    Item('صدر دجاج', 9000, '🍗'),
    Item('سمك كطان', 10000, '🐟'),
  ];
  List<Item> vegetables = [
    Item('طماطة كيلو', 1000, '🍅'),
    Item('خيار كيلو', 1000, '🥒'),
    Item('بصل كيلو', 1000, '🧅'),
    Item('بطاطا كيلو', 1500, '🥔'),
    Item('خبز - صمون', 1000, '🍞'),
    Item('مسواك', 1000, '🪥'),
  ];
  List<Item> foods = [
    Item('رز كيلو', 2000, '🍚'),
    Item('زيت لتر', 3000, '🫙'),
    Item('سكر كيلو', 1500, '🧂'),
    Item('شاي', 5000, '🍵'),
    Item('حليب', 3000, '🥛'),
  ];
  List<Item> medicines = [
    Item('براسيتول', 1000, '💊'),
    Item('شراب كحة', 3000, '🩹'),
    Item('بلاستر', 1000, '🩹'),
    Item('فيتامين', 5000, '💊'),
  ];
  List<Item> gas = [
    Item('قنينة غاز', 8000, '🛢️'),
    Item('بنزين لتر', 1000, '⛽'),
    Item('نفط لتر', 1000, '🛢️'),
  ];
  List<Item> readyMeals = [
    Item('دجاج شوي على الفحم', 13000, '🍗'),
    Item('دجاج برياني', 13000, '🍛'),
    Item('كباب لحم شوي', 15000, '🥩'),
    Item('كباب دجاج شوي', 14000, '🍢'),
    Item('همبركر', 3000, '🍔'),
    Item('شاورما لحم', 2000, '🌯'),
    Item('شاورما دجاج', 1500, '🌯'),
  ];

  Widget greenField(String label) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.grey, width: 1), borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.green, width: 3), borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> pickImage(String title) async {
    showModalBottomSheet(
      context: context,
      builder: (c) => Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.camera_alt), title: const Text('افتح الكاميرا'), onTap: () async { Navigator.pop(c); await _picker.pickImage(source: ImageSource.camera); setState(() { if (title == 'الهوية') idUploaded = true; if (title == 'التكتك') tuktukUploaded = true; if (title == 'الشخصية') personalUploaded = true; }); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم رفع $title - تم ارسالها للادارة'))); }),
        ListTile(leading: const Icon(Icons.photo_library), title: const Text('افتح الاستوديو'), onTap: () async { Navigator.pop(c); await _picker.pickImage(source: ImageSource.gallery); setState(() { if (title == 'الهوية') idUploaded = true; if (title == 'التكتك') tuktukUploaded = true; if (title == 'الشخصية') personalUploaded = true; }); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم رفع $title - تم ارسالها للادارة'))); }),
      ]),
    );
  }

  Future<void> call911() async {
    final uri = Uri.parse('tel:911');
    if (await canLaunchUrl(uri)) { await launchUrl(uri); } else { if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اتصال طوارئ 911'))); }
  }

  Future<void> openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/9647819809464');
    if (await canLaunchUrl(uri)) { await launchUrl(uri, mode: LaunchMode.externalApplication); }
  }

  void addToCart(Item item) {
    setState(() {
      var f = cart.where((e) => e.name == item.name);
      if (f.isEmpty) { item.qty = 1; item.added = true; cart.add(item); } else { f.first.qty++; f.first.added = true; }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الاضافة - ${item.name} ${item.price}')));
  }

  void changeQty(Item item, int d) { setState(() { item.qty += d; if (item.qty <= 0) { item.added = false; cart.remove(item); } }); }

  void showRatingDialog(String captainName) {
    int stars = 5; String reason = 'تأخر علي';
    showDialog(context: context, builder: (c) => StatefulBuilder(builder: (c2, setD) => AlertDialog(
      title: Text('شلون كان الكابتن؟ $captainName'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => IconButton(icon: Icon(i < stars ? Icons.star : Icons.star_border, color: Colors.amber, size: 32), onPressed: () => setD(() => stars = i + 1)))),
        const SizedBox(height: 8),
        const Text('اذا عندك شكوى اختار السبب:'),
        DropdownButton<String>(value: reason, isExpanded: true, items: ['تأخر علي', 'طلب فلوس زايدة', 'تصرف مو زين', 'ما وصل الطلب', 'غيره'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => reason = v!)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('تخطي')),
        ElevatedButton(onPressed: () { Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال تقييمك $stars نجوم - شكوى: $reason - راح يوصل اشعار للادارة'))); setState(() { var cap = captains.firstWhere((e) => e.name == captainName, orElse: () => captains.first); cap.rating = (cap.rating + stars) / 2; if (stars <= 2) cap.complaints++; }); }, child: const Text('⚠️ تبليغ / شكوى')),
      ],
    )));
  }

  void sendOrderToCaptain(bool isKroh) {
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text(isKroh ? '🚕 طلب كروه جديد' : '🛒 طلب مسواك جديد'),
      content: Text(isKroh ? 'من: سبع البور - شارع السوداني\nالى: سبع البور - المستشفى\nالسعر: 1000' : 'المواد: ${cart.map((e) => e.name).join(' + ')}\nسعر المواد: $cartTotal\nاجرة المسواك: $maswakFee\nاجرة التوصيل: $deliveryFee\nالمجموع: $grandTotal - كاش\nروح للمحل اول شي، ادفع كاش، اخذ فاتورة، بعدين وصل للزبون'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('❌ رفض')),
        ElevatedButton(onPressed: () { Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ تم قبول الطلب'))); }, child: const Text('✅ قبول')),
        ElevatedButton(onPressed: () { Navigator.pop(c); showRatingDialog('كابتن احمد'); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), child: const Text('⚠️ تبليغ / شكوى')),
      ],
    ));
  }

  void applyPenalty(CaptainInfo cap) {
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text('عقوبة - ${cap.name}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: ['تنبيه اول مرة ⚠️', 'ايقاف يوم واحد ⛔', 'ايقاف اسبوع ⛔', 'حظر نهائي 🚫'].map((e) => ListTile(title: Text(e), onTap: () { setState(() => cap.penalty = e); Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تطبيق عقوبة على ${cap.name}: $e'))); })).toList()),
    ));
  }

  void openMapPage() {
    Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(
      appBar: AppBar(title: const Text('📍 موقعك وموقع الكابتن - سبع البور')),
      body: Column(children: [
        Expanded(child: FlutterMap(options: MapOptions(center: LatLng(33.45, 44.28), zoom: 14.0), children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
          MarkerLayer(markers: [
            Marker(point: LatLng(33.45, 44.28), width: 60, height: 60, child: const Column(children: [Icon(Icons.location_pin, color: Colors.blue, size: 40), Text('📍 انت هنا', style: TextStyle(fontWeight: FontWeight.bold))])),
            Marker(point: LatLng(33.46, 44.29), width: 60, height: 60, child: const Column(children: [Icon(Icons.motorcycle, color: Colors.amber, size: 40), Text('🛺 الكابتن هنا', style: TextStyle(fontWeight: FontWeight.bold))])),
          ]),
        ])),
        Padding(padding: const EdgeInsets.all(12), child: Column(children: [
          const Text('📍 تم تحديد موقعك تلقائيا بواسطة GPS', style: TextStyle(fontWeight: FontWeight.bold)),
          const Text('🛺 الكابتن قريب منك - يتحرك نحوك الآن', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('❌ رفض'))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(c); sendOrderToCaptain(true); }, child: const Text('✅ قبول'))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(c); showRatingDialog('كابتن احمد'); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), child: const Text('⚠️ شكوى'))),
          ]),
        ])),
      ]),
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B2A4A),
      body: _index == 0 ? _buildNewHome() : _index == 1 ? _buildMarket() : _index == 2 ? _buildCaptain() : _index == 3 ? _buildCustomer() : _buildAdmin(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index, type: BottomNavigationBarType.fixed, backgroundColor: const Color(0xFF0B2A4A),
        selectedItemColor: Colors.yellow, unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _index = i),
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

  Widget _buildNewHome() {
    return ListView(padding: const EdgeInsets.all(14), children: [
      Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.yellow, borderRadius: BorderRadius.circular(10)), child: const Text('🛺', style: TextStyle(fontSize: 28))),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('تكتك سبع البور', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), Text('📍 سوق سبع البور الكبير', style: TextStyle(color: Colors.white70))])),
        const Icon(Icons.notifications, color: Colors.white), const SizedBox(width: 8),
        const Icon(Icons.search, color: Colors.white), const SizedBox(width: 8),
        const Icon(Icons.account_circle, color: Colors.white, size: 32),
      ]),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.orange[200], borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('كل احتياجاتك من سوق سبع البور الكبير بلمسة واحدة!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: () => setState(() => _index = 1), style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow), child: const Text('اطلب الآن >', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
      ])),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.yellow)), child: Row(children: [
        Switch(value: _adminOn, onChanged: (v) => setState(() => _adminOn = v), activeColor: Colors.yellow),
        const Icon(Icons.settings, color: Colors.white),
        const SizedBox(width: 8),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('لوحة الإدارة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('إدارة الطلبات والرحلات', style: TextStyle(color: Colors.white70))])),
        IconButton(icon: const Icon(Icons.grid_view, color: Colors.white), onPressed: () => setState(() => _index = 4)),
      ])),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _homeCard('🛒 طلب مسواك', 'من سوق سبع البور الكبير', Colors.green, () => setState(() => _index = 1))),
        const SizedBox(width: 10),
        Expanded(child: _homeCard('🛺 طلب تكتك', 'رحلة سريعة وبسعر مناسب', Colors.yellow, openMapPage)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _homeCard('👤 زبون', 'الملف الشخصي والطلبات', Colors.orange, () => setState(() => _index = 3))),
        const SizedBox(width: 10),
        Expanded(child: _homeCard('🧑‍✈️ كابتن', 'تسجيل دخول السائقين', Colors.blue, () => setState(() => _index = 2))),
      ]),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: call911, style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.all(16)), child: const Text('📞 طوارئ 911', style: TextStyle(color: Colors.white, fontSize: 18))),
    ]);
  }

  Widget _homeCard(String title, String sub, Color color, VoidCallback onTap) {
    return InkWell(onTap: onTap, child: Container(height: 130, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 6), Text(sub, style: const TextStyle(color: Colors.white))])));
  }

  Widget _buildMarket() {
    return ListView(padding: const EdgeInsets.all(12), children: [
      const Text('سوق سبع البور - توصيل 1500', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      _marketSection('لحوم', meats), _marketSection('خضروات', vegetables), _marketSection('مواد غذائية', foods), _marketSection('ادوية', medicines), _marketSection('غاز / بنزين / نفط', gas), _marketSection('مأكولات جاهزة', readyMeals),
      const SizedBox(height: 12),
      if (cart.isNotEmpty) ...[
        const Text('السلة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ...cart.map((e) => Card(child: ListTile(leading: Text(e.emoji, style: const TextStyle(fontSize: 28)), title: Text('${e.name} - ${e.price}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.remove), onPressed: () => changeQty(e, -1)), Text('${e.qty}'), IconButton(icon: const Icon(Icons.add), onPressed: () => changeQty(e, 1))])))),
        Text('سعر المواد: $cartTotal', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18)),
        Text('اجرة المسواك: $maswakFee', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18)),
        Text('اجرة التوصيل: $deliveryFee', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18)),
        Text('المجموع الكلي: $grandTotal', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('الدفع: كاش عند التوصيل', textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
        const SizedBox(height: 12),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(18)), onPressed: () => sendOrderToCaptain(false), child: const Text('🛒 اطلب الآن - كاش', style: TextStyle(fontSize: 20, color: Colors.black))),
      ],
    ]);
  }

  Widget _marketSection(String title, List<Item> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16), Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 8),
      ...items.map((e) => Card(child: ListTile(
        leading: Text(e.emoji, style: const TextStyle(fontSize: 30)),
        title: Text('${e.name} ${e.price}'),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: e.added ? Colors.red : Colors.deepPurple),
          onPressed: () => addToCart(e),
          child: Text(e.added ? '🔴 + إضافة' : '+ إضافة', style: const TextStyle(color: Colors.white)),
        ),
      ))),
    ]);
  }

  Widget _buildCaptain() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('سجل ككابتن - ارسل مستمسكاتك للمراجعة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      greenField('الاسم الكامل'), const SizedBox(height: 10),
      greenField('رقم الهاتف - مثال: 078xxxx'), const SizedBox(height: 10),
      greenField('رقم التكتك / اللوحة'), const SizedBox(height: 10),
      ListTile(title: Text('صورة البطاقة الموحدة / الهوية ${idUploaded ? '✅ تم الرفع' : ''}', style: const TextStyle(color: Colors.white)), trailing: IconButton(icon: Icon(Icons.upload, color: idUploaded ? Colors.green : Colors.white), onPressed: () => pickImage('الهوية'))),
      ListTile(title: Text('صورة التكتك ${tuktukUploaded ? '✅ تم الرفع' : ''}', style: const TextStyle(color: Colors.white)), trailing: IconButton(icon: Icon(Icons.upload, color: tuktukUploaded ? Colors.green : Colors.white), onPressed: () => pickImage('التكتك'))),
      ListTile(title: Text('صورة الشخصية للكابتن ${personalUploaded ? '✅ تم الرفع' : ''}', style: const TextStyle(color: Colors.white)), trailing: IconButton(icon: Icon(Icons.upload, color: personalUploaded ? Colors.green : Colors.white), onPressed: () => pickImage('الشخصية'))),
      const SizedBox(height: 12),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك - راح يجي اشعار للادارة: كابتن جديد رفع مستمسكاته - الادارة تشوف صورك وتوافق او ترفض'))); }, child: const Text('✅ ارسل طلب التسجيل', style: TextStyle(color: Colors.black, fontSize: 18))),
      const SizedBox(height: 12),
      ElevatedButton(onPressed: () => _showWallet(), style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: const Text('🟡 شحن المحفظة', style: TextStyle(color: Colors.white))),
    ]);
  }

  Widget _buildCustomer() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('سجل كزبون', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      greenField('الاسم الكامل'), const SizedBox(height: 10),
      greenField('رقم الهاتف'), const SizedBox(height: 10),
      greenField('المنطقة - سبع البور'), const SizedBox(height: 16),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك - راح يجي اشعار للادارة: زبون جديد سجل'))); }, child: const Text('✅ سجلني', style: TextStyle(color: Colors.black, fontSize: 18))),
    ]);
  }

  void _showWallet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('شحن المحفظة', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('قسم الحسابات', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('يرجى اختيار طريقة الشحن:', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(width: 48, height: 32, decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(6)), child: const Center(child: Text('NEO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              title: const Text('الشحن عن طريق بطاقة نيو'),
              onTap: () { Navigator.pop(c); _showChargeForm('بطاقة نيو'); },
            ),
            ListTile(
              leading: Container(width: 48, height: 32, decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)), child: const Center(child: Text('MC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              title: const Text('الشحن عن طريق بطاقة ماستر كارد'),
              onTap: () { Navigator.pop(c); _showChargeForm('بطاقة ماستر كارد'); },
            ),
            const SizedBox(height: 12),
            const Text('الاشتراكات:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text('الاشتراك الأسبوعي: 5000 دينار'),
            const Text('الاشتراك الشهري: 20000 دينار'),
            const SizedBox(height: 12),
            const Text('للتواصل مع موظف الحسابات:', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('الرقم: 07819809464'),
            const Text('واتساب فقط'),
            ElevatedButton(onPressed: openWhatsApp, child: const Text('مراسلة عبر واتساب')),
          ],
        ),
      ),
    );
  }

  void _showChargeForm(String method) {
    final amt = TextEditingController(); final trans = TextEditingController();
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text('الشحن عن طريق $method'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('قم بالتحويل إلى حساب الإدارة'),
        const Text('اسم الحساب: إدارة تكتكي - سبع البور'),
        const SizedBox(height: 8),
        TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'أدخل المبلغ الذي قمت بتحويله', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        TextField(controller: trans, decoration: const InputDecoration(labelText: 'أدخل رقم الحوالة الوارد في الرسالة', border: OutlineInputBorder())),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
        ElevatedButton(onPressed: () { Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الإرسال - الشحن عن طريق $method - المبلغ: ${amt.text} - رقم الحوالة: ${trans.text} - ستقوم الإدارة بتأكيد الشحن'))); }, child: const Text('✅ إرسال')),
      ],
    ));
  }

  Widget _pendingCaptainsWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('طلبات كباتن جديدة - تشوف صورهم وتوافق او ترفض', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...pendingCaptains.map((cap) => Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                ListTile(title: Text('${cap['name']} - ${cap['phone']}'), subtitle: Text('الحالة: ${cap['status']}')),
                const Text('دوس على اي صورة حتى تكبر وتشوفها واضحة'),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Column(children: [Container(height: 80, color: Colors.grey[300], child: const Center(child: Text('👤\nالشخصية'))), const Text('الشخصية')])),
                  const SizedBox(width: 6),
                  Expanded(child: Column(children: [Container(height: 80, color: Colors.grey[300], child: const Center(child: Text('🪪\nالهوية'))), const Text('الهوية')])),
                  const SizedBox(width: 6),
                  Expanded(child: Column(children: [Container(height: 80, color: Colors.grey[300], child: const Center(child: Text('🛺\nالتكتك'))), const Text('التكتك')])),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { setState(() => cap['status'] = 'تمت الموافقة ✅ - يكدر يشتغل'); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الموافقة على ${cap['name']}'))); }, child: const Text('✅ موافقة', style: TextStyle(color: Colors.white)))),
                  const SizedBox(width: 8),
                  Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { setState(() => cap['status'] = 'تم الرفض ❌'); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم رفض ${cap['name']}'))); }, child: const Text('❌ رفض', style: TextStyle(color: Colors.white)))),
                ]),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildAdmin() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('الادارة - كل تفاصيل التطبيق', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
      Row(children: [Expanded(child: _statCard('عدد الرحلات\nكروه', '$krohCount')), Expanded(child: _statCard('عدد طلبات\nالمسواك', '$maswakCount'))]),
      Row(children: [Expanded(child: _statCard('عدد المشتركين\nالزبائن', '${customers.length}')), Expanded(child: _statCard('عدد الكباتن', '${captains.length}'))]),
      const SizedBox(height: 16),
      _pendingCaptainsWidget(),
      const SizedBox(height: 16),
      const Text('كل الطلبات - كروه او مسواك', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      ...allOrders.map((o) => Card(child: ListTile(title: Text('${o.type} - ${o.details}'), subtitle: Text('الكابتن: ${o.captain}'), trailing: Text('${o.total}', style: const TextStyle(fontWeight: FontWeight.bold))))),
      const SizedBox(height: 16),
      const Text('الكباتن - تقييم وشكاوي وعقوبات', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      ...captains.map((c) => Card(color: c.complaints >= 2 ? Colors.red[50] : null, child: ListTile(title: Text('${c.name} - تقييم: ⭐ ${c.rating}'), subtitle: Text('شكاوي: ${c.complaints} - عقوبة: ${c.penalty}\nرقم: ${c.phone} - المحفظة: الاستقطاع 500 يظهر هنا فقط'), trailing: ElevatedButton(onPressed: () => applyPenalty(c), child: const Text('عقوبة'))))),
      const SizedBox(height: 16),
      const Text('الزبائن', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      ...customers.map((e) => Card(child: ListTile(title: Text(e)))),
    ]);
  }

  Widget _statCard(String title, String value) {
    return Card(color: Colors.yellow[100], child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), Text(title, textAlign: TextAlign.center)])));
  }
}
