import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseMessaging.instance.requestPermission();
  runApp(const TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'Taktaki - تكتكي', home: const HomePage());
  }
}

const List<String> sections22 = [
  'الصيدلية / الأطباء',
  'الافران والمخابز',
  'البقالة / علوة مخضر',
  'اللحوم والدجاج والأسماك',
  'الملابس النسائية',
  'الملابس الرجالية',
  'ملابس الاطفال',
  'الكوزمتك ومستحضرات التجميل',
  'الاحذية والشحاطات',
  'المعجنات والحلويات',
  'الحلاقة / حجز مكانك',
  'محطات الغسل والتشحيم / حجز مكانك',
  'محطات تبديل الدهن',
  'المطاعم والكافتريات',
  'البيتزا والمأكولات الجاهزة',
  'محطات النفط والغاز والبانزين',
  'العاب الاطفال',
  'المكتبات والقرطاسية',
  'الانشائية والعدد اليدوية والكهربائية',
  'المفروشات المنزلية',
  'المزادات والاغراض المنزلية',
  'الموبايلات',
];

List<Map<String, dynamic>> cart = [];
double get cartTotal => cart.fold(0, (s, e) => s + (e['price'] as double) * (e['qty'] as int));

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0B2E),
      appBar: AppBar(backgroundColor: const Color(0xFF1A0B2E), centerTitle: true, title: const Text('تكتكي - سوق سبع البور الكبير', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        child: Column(children: [
          const SizedBox(height: 10),
          Row(children: [Expanded(child: _bigCard('تكتكي', () => _karwa())), Expanded(child: _bigCard('دراجتي دليفري', () => _market()))]),
          GestureDetector(onTap: _market, child: Container(margin: const EdgeInsets.all(10), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('سوق سبع البور الكبير', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)), Text('تسوق الآن', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))]))),
          _yellow('اطلب تكتك الآن', _karwa),
          _yellow('اطلب للتسوق', _market),
          _purple('سجل كابتن', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaptainPage()))),
          _purple('سجل نشاطك التجاري', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopPage()))),
          _purple('سجل زبون', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerPage()))),
          _purple('الاداره', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage()))),
        ]),
      ),
      bottomNavigationBar: BottomNavigationBar(backgroundColor: const Color(0xFF1A0B2E), selectedItemColor: Colors.cyan, unselectedItemColor: Colors.white70, currentIndex: tab, onTap: (i) => setState(() => tab = i), items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'), BottomNavigationBarItem(icon: Icon(Icons.list), label: 'طلباتي'), BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: 'العروض'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب')]),
    );
  }
  Widget _bigCard(String t, VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(children: [const Icon(Icons.delivery_dining, size: 60, color: Colors.amber), Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))])));
  Widget _yellow(String t, VoidCallback onTap) => Container(width: double.infinity, margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: ElevatedButton(onPressed: onTap, style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: Text(t, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18))));
  Widget _purple(String t, VoidCallback onTap) => Container(width: double.infinity, margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: ElevatedButton(onPressed: onTap, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A2B7A), padding: const EdgeInsets.all(14)), child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))));
  void _karwa() => Navigator.push(context, MaterialPageRoute(builder: (_) => const KarwaPage()));
  void _market() => Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketPage()));
} 
class MarketPage extends StatelessWidget {
  const MarketPage({super.key});
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('سوق سبع البور الكبير'), backgroundColor: const Color(0xFF1A0B2E)), body: ListView.builder(itemCount: sections22.length, itemBuilder: (c, i) => ListTile(title: Text(sections22[i], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16), onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => SectionPage(section: sections22[i]))))), floatingActionButton: FloatingActionButton.extended(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())), backgroundColor: Colors.yellow, label: Text('السلة - ${cartTotal.toInt()} د.ع', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), icon: const Icon(Icons.shopping_cart, color: Colors.black)));
  }
}

class SectionPage extends StatelessWidget {
  final String section; const SectionPage({super.key, required this.section});
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: Text(section), backgroundColor: const Color(0xFF1A0B2E)), body: StreamBuilder(stream: FirebaseFirestore.instance.collection('products').where('section', isEqualTo: section).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.yellow)); if ((snap.data as dynamic).docs.isEmpty) return const Center(child: Text('لا توجد مواد بعد', style: TextStyle(color: Colors.white))); return ListView(children: (snap.data as dynamic).docs.map<Widget>((d) { final m = d.data() as Map<String, dynamic>; return Card(margin: const EdgeInsets.all(8), child: ListTile(title: Text(m['name'] ?? ''), subtitle: Text('السعر: ${m['price']} د.ع - ${m['shop'] ?? ''}'), trailing: ElevatedButton(onPressed: () { cart.add({'section': section, 'shop': m['shop'] ?? '', 'name': m['name'] ?? '', 'price': (m['price'] ?? 0).toDouble(), 'qty': 1}); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت الاضافة للسلة'))); }, child: const Text('اضافة')))); }).toList()); }));
  }
}

class CartPage extends StatefulWidget { const CartPage({super.key}); @override State<CartPage> createState() => _CartPageState(); }
class _CartPageState extends State<CartPage> {
  final n = TextEditingController(), p = TextEditingController(), a = TextEditingController();
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('السلة'), backgroundColor: const Color(0xFF1A0B2E)), body: Column(children: [Expanded(child: ListView(children: cart.map((e) => ListTile(title: Text('${e['name']} - ${e['section']}', style: const TextStyle(color: Colors.white)), trailing: Text('${(e['price'] as double) * (e['qty'] as int)} د.ع', style: const TextStyle(color: Colors.yellow)))).toList())), Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text('المجموع النهائي: ${cartTotal.toInt()} د.ع - الدفع كاش', style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold, fontSize: 20)), _f(n, 'اسم الزبون'), _f(p, 'رقم الهاتف'), _f(a, 'العنوان'), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow), onPressed: _send, child: const Text('اطلب الآن - يتحول لابو الدراجة', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))))]))]));
  }
  Widget _f(TextEditingController c, String h) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: TextField(controller: c, decoration: InputDecoration(hintText: h, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))));
  Future<void> _send() async { Position? pos; try { pos = await Geolocator.getCurrentPosition(); } catch (_) {} await FirebaseFirestore.instance.collection('orders').add({'type': 'مسواك', 'items': cart, 'total': cartTotal, 'customerName': n.text, 'customerPhone': p.text, 'address': a.text, 'status': 'pending', 'driverType': 'دراجة', 'payment': 'كاش', 'lat': pos?.latitude, 'lng': pos?.longitude, 'createdAt': FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('admin_notifications').add({'title': 'طلب مسواك جديد', 'total': cartTotal, 'customer': n.text, 'createdAt': FieldValue.serverTimestamp(), 'seen': false}); cart.clear(); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال الطلب لابو الدراجة'))); Navigator.pop(context); }
}

class KarwaPage extends StatefulWidget { const KarwaPage({super.key}); @override State<KarwaPage> createState() => _KarwaPageState(); }
class _KarwaPageState extends State<KarwaPage> {
  final f = TextEditingController(), t = TextEditingController(), ph = TextEditingController();
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('اطلب تكتك - كروة'), backgroundColor: const Color(0xFF1A0B2E)), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [_f2(f, 'من وين؟'), _f2(t, 'لوين؟'), _f2(ph, 'رقم الهاتف'), const Text('السعر: 1000 د.ع - الدفع كاش', style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold)), const SizedBox(height: 16), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: _send, child: const Text('اطلب تكتك الآن', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))))])));
  Widget _f2(TextEditingController c, String h) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: TextField(controller: c, decoration: InputDecoration(hintText: h, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))));
  Future<void> _send() async { Position? pos; try { pos = await Geolocator.getCurrentPosition(); } catch (_) {} await FirebaseFirestore.instance.collection('orders').add({'type': 'كروة', 'from': f.text, 'to': t.text, 'customerPhone': ph.text, 'price': 1000, 'status': 'pending', 'driverType': 'تكتك', 'payment': 'كاش', 'lat': pos?.latitude, 'lng': pos?.longitude, 'createdAt': FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('admin_notifications').add({'title': 'طلب كروة جديد', 'from': f.text, 'to': t.text, 'createdAt': FieldValue.serverTimestamp(), 'seen': false}); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلب الكروة لابو التكتك'))); Navigator.pop(context); }
} 
class CaptainPage extends StatefulWidget { const CaptainPage({super.key}); @override State<CaptainPage> createState() => _CaptainPageState(); }
class _CaptainPageState extends State<CaptainPage> {
  String type = 'تكتك'; final n = TextEditingController(), ph = TextEditingController(), pl = TextEditingController();
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('سجل كابتن'), backgroundColor: const Color(0xFF1A0B2E)), body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [Row(children: [Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: type == 'تكتك' ? Colors.yellow : Colors.white24), onPressed: () => setState(() => type = 'تكتك'), child: Text('تكتك', style: TextStyle(color: type == 'تكتك' ? Colors.black : Colors.white)))), const SizedBox(width: 10), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: type == 'دراجة' ? Colors.yellow : Colors.white24), onPressed: () => setState(() => type = 'دراجة'), child: Text('دراجة', style: TextStyle(color: type == 'دراجة' ? Colors.black : Colors.white))))]), _f3(n, 'الاسم الكامل'), _f3(ph, 'رقم الهاتف'), _f3(pl, type == 'تكتك' ? 'رقم التكتك / اللوحة' : 'رقم الدراجة / اللوحة'), const ListTile(title: Text('صورة الهوية', style: TextStyle(color: Colors.white)), trailing: Icon(Icons.upload, color: Colors.white)), ListTile(title: Text(type == 'تكتك' ? 'صورة التكتك' : 'صورة الدراجة', style: const TextStyle(color: Colors.white)), trailing: const Icon(Icons.upload, color: Colors.white)), const ListTile(title: Text('الصورة الشخصية', style: TextStyle(color: Colors.white)), trailing: Icon(Icons.upload, color: Colors.white)), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: _send, child: const Text('✅ ارسل طلب التسجيل', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)))), const SizedBox(height: 10), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(16)), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletPage(role: 'كابتن'))), child: const Text('🟡 شحن المحفظة', style: TextStyle(color: Colors.white))))])));
  Widget _f3(TextEditingController c, String h) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: TextField(controller: c, decoration: InputDecoration(hintText: h, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))));
  Future<void> _send() async { await FirebaseFirestore.instance.collection('captains').add({'name': n.text, 'phone': ph.text, 'plate': pl.text, 'type': type, 'status': 'pending', 'wallet': 0, 'createdAt': FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('admin_notifications').add({'title': 'كابتن جديد سجل - $type', 'name': n.text, 'createdAt': FieldValue.serverTimestamp(), 'seen': false}); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك للادارة'))); Navigator.pop(context); }
}

class ShopPage extends StatefulWidget { const ShopPage({super.key}); @override State<ShopPage> createState() => _ShopPageState(); }
class _ShopPageState extends State<ShopPage> {
  String section = sections22[13]; final n = TextEditingController(), a = TextEditingController(), ph = TextEditingController(), it = TextEditingController(), pr = TextEditingController();
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('سجل نشاطك التجاري'), backgroundColor: const Color(0xFF1A0B2E)), body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [DropdownButton<String>(value: section, isExpanded: true, dropdownColor: Colors.white, items: sections22.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => section = v!)), _f4(n, 'اسم النشاط التجاري'), _f4(a, 'العنوان'), _f4(ph, 'رقم التلفون'), const ListTile(title: Text('تحميل صور او فيديو', style: TextStyle(color: Colors.white)), trailing: Icon(Icons.upload, color: Colors.white)), _f4(it, 'نوع المادة'), _f4(pr, 'سعرها'), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: _send, child: const Text('اضافة النشاط والمادة', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))))])));
  Widget _f4(TextEditingController c, String h) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: TextField(controller: c, decoration: InputDecoration(hintText: h, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))));
  Future<void> _send() async { final s = await FirebaseFirestore.instance.collection('shops').add({'name': n.text, 'address': a.text, 'phone': ph.text, 'section': section, 'createdAt': FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('products').add({'shop': n.text, 'shopId': s.id, 'section': section, 'name': it.text, 'price': double.tryParse(pr.text) ?? 0, 'createdAt': FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('admin_notifications').add({'title': 'نشاط تجاري جديد', 'name': n.text, 'section': section, 'createdAt': FieldValue.serverTimestamp(), 'seen': false}); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم اضافة نشاطك'))); Navigator.pop(context); }
}

class CustomerPage extends StatefulWidget { const CustomerPage({super.key}); @override State<CustomerPage> createState() => _CustomerPageState(); }
class _CustomerPageState extends State<CustomerPage> {
  final n = TextEditingController(), p = TextEditingController();
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('سجل زبون'), backgroundColor: const Color(0xFF1A0B2E)), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [TextField(controller: n, decoration: const InputDecoration(hintText: 'الاسم', filled: true, fillColor: Colors.white)), const SizedBox(height: 10), TextField(controller: p, decoration: const InputDecoration(hintText: 'رقم الهاتف', filled: true, fillColor: Colors.white)), const SizedBox(height: 16), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow), onPressed: () async { await FirebaseFirestore.instance.collection('users').add({'name': n.text, 'phone': p.text, 'createdAt': FieldValue.serverTimestamp()}); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك'))); Navigator.pop(context); }, child: const Text('سجل', style: TextStyle(color: Colors.black))))])));
}

class WalletPage extends StatelessWidget {
  final String role; const WalletPage({super.key, required this.role});
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: Text('المحفظة - $role'), backgroundColor: const Color(0xFF1A0B2E)), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: const Column(children: [Text('الرصيد الحالي'), Text('0 د.ع', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))])), ListTile(title: const Text('شحن زين كاش', style: TextStyle(color: Colors.white)), onTap: () async { await FirebaseFirestore.instance.collection('admin_notifications').add({'title': 'شحن محفظة - $role - زين كاش', 'createdAt': FieldValue.serverTimestamp(), 'seen': false}); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم طلب الشحن - 07819806494'))); }), ListTile(title: const Text('شحن ماستر كارد', style: TextStyle(color: Colors.white)), onTap: () async { await FirebaseFirestore.instance.collection('admin_notifications').add({'title': 'شحن محفظة - $role - ماستر', 'createdAt': FieldValue.serverTimestamp(), 'seen': false}); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم طلب الشحن - 07819806494'))); })])));
}

class AdminPage extends StatefulWidget { const AdminPage({super.key}); @override State<AdminPage> createState() => _AdminPageState(); }
class _AdminPageState extends State<AdminPage> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF1A0B2E), appBar: AppBar(title: const Text('الاداره - تكتكي'), backgroundColor: const Color(0xFF1A0B2E), centerTitle: true), body: Column(children: [Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: _tabBtn('الطلبات', 0)), Expanded(child: _tabBtn('الكباتن', 1)), Expanded(child: _tabBtn('المحلات', 2)), Expanded(child: _tabBtn('الشحن', 3))])), Expanded(child: tab == 0 ? _orders() : tab == 1 ? _captains() : tab == 2 ? _shops() : _topups())]));
  }
  Widget _tabBtn(String t, int i) => Padding(padding: const EdgeInsets.all(4), child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: tab == i ? Colors.yellow : Colors.white24), onPressed: () => setState(() => tab = i), child: Text(t, style: TextStyle(color: tab == i ? Colors.black : Colors.white, fontWeight: FontWeight.bold))));
  Widget _orders() => StreamBuilder(stream: FirebaseFirestore.instance.collection('orders').orderBy('createdAt', descending: true).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.yellow)); if ((snap.data as dynamic).docs.isEmpty) return const Center(child: Text('لا توجد طلبات بعد', style: TextStyle(color: Colors.white))); return ListView(children: (snap.data as dynamic).docs.map<Widget>((d) { final m = d.data() as Map<String, dynamic>; return Card(margin: const EdgeInsets.all(8), child: ListTile(title: Text('${m['type'] ?? ''} - ${m['customerName'] ?? m['from'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('المجموع: ${m['total'] ?? m['price'] ?? ''} - الحالة: ${m['status'] ?? ''}\nالهاتف: ${m['customerPhone'] ?? ''}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => FirebaseFirestore.instance.collection('orders').doc(d.id).update({'status': 'accepted'})), IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => FirebaseFirestore.instance.collection('orders').doc(d.id).update({'status': 'rejected'}))]))); }).toList()); });
  Widget _captains() => StreamBuilder(stream: FirebaseFirestore.instance.collection('captains').orderBy('createdAt', descending: true).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.yellow)); if ((snap.data as dynamic).docs.isEmpty) return const Center(child: Text('لا يوجد كباتن بعد', style: TextStyle(color: Colors.white))); return ListView(children: (snap.data as dynamic).docs.map<Widget>((d) { final m = d.data() as Map<String, dynamic>; return Card(margin: const EdgeInsets.all(8), child: ListTile(title: Text('${m['name'] ?? ''} - ${m['type'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('هاتف: ${m['phone'] ?? ''} - لوحة: ${m['plate'] ?? ''} - الحالة: ${m['status'] ?? ''} - المحفظة: ${m['wallet'] ?? 0}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => FirebaseFirestore.instance.collection('captains').doc(d.id).update({'status': 'approved'})), IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => FirebaseFirestore.instance.collection('captains').doc(d.id).update({'status': 'rejected'}))]))); }).toList()); });
  Widget _shops() => StreamBuilder(stream: FirebaseFirestore.instance.collection('shops').orderBy('createdAt', descending: true).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.yellow)); return ListView(children: (snap.data as dynamic).docs.map<Widget>((d) { final m = d.data() as Map<String, dynamic>; return Card(margin: const EdgeInsets.all(8), child: ListTile(title: Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${m['section'] ?? ''} - ${m['phone'] ?? ''} - ${m['address'] ?? ''}'))); }).toList()); });
  Widget _topups() => StreamBuilder(stream: FirebaseFirestore.instance.collection('admin_notifications').orderBy('createdAt', descending: true).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.yellow)); return ListView(children: (snap.data as dynamic).docs.map<Widget>((d) { final m = d.data() as Map<String, dynamic>; return Card(margin: const EdgeInsets.all(8), child: ListTile(title: Text(m['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${m['name'] ?? ''} - ${m['customer'] ?? ''}'))); }).toList()); });
}
