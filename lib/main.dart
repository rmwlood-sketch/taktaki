import 'dart:async';import 'dart:convert';import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
const String oneSignalAppId = 'bd57fcf4-cc09-470e-8dfb-a4137c58b958';
Future<void> sendPush(String externalId, String title, String body) async {
  try {
    var doc = await FirebaseFirestore.instance.collection('config').doc('onesignal').get();
    String key = (doc.data()?['restKey'] ?? '').toString().trim();
    if (key.isEmpty || externalId.isEmpty) {
      await FirebaseFirestore.instance.collection('push_debug').add({'to': externalId, 'title': title, 'result': 'empty_key_or_id', 'keyLen': key.length, 'at': FieldValue.serverTimestamp()});
      return;
    }
    var res = await http.post(
      Uri.parse('https://api.onesignal.com/notifications'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Key $key'},
      body: jsonEncode({
        'priority': 10,
        'android_visibility': 1,
        'app_id': oneSignalAppId,
        'include_aliases': {'external_id': [externalId]},
        'target_channel': 'push',
        'headings': {'en': title},
        'contents': {'en': body},
      }),
    );
    await FirebaseFirestore.instance.collection('push_debug').add({'to': externalId, 'title': title, 'status': res.statusCode, 'result': res.body, 'at': FieldValue.serverTimestamp()});
  } catch (e) {
    try {
      await FirebaseFirestore.instance.collection('push_debug').add({'to': externalId, 'title': title, 'result': 'error: $e', 'at': FieldValue.serverTimestamp()});
    } catch (_) {}
  }
}
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try { await Firebase.initializeApp(); } catch (_) {}
  OneSignal.initialize(oneSignalAppId); try { await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(const AndroidNotificationChannel('taktaki', 'Taktaki', importance: Importance.max, playSound: true)); } catch (_) {} /*(oneSignalAppId);
  */ OneSignal.Notifications.requestPermission(true);  try {
    var prefs = await SharedPreferences.getInstance();
    String savedPhone = prefs.getString('myCaptainPhone') ?? prefs.getString('phone') ?? prefs.getString('myPhone') ?? prefs.getString('userPhone') ?? prefs.getString('customerPhone') ?? prefs.getString('captainPhone') ?? prefs.getString('phoneNumber') ?? prefs.getString('capPhone') ?? prefs.getString('custPhone') ?? '';
if (savedPhone.isEmpty) savedPhone = prefs.getString('custPhone') ?? ''; if (savedPhone.isEmpty) savedPhone = prefs.getString('capPhone') ?? '';     if (savedPhone.isNotEmpty) OneSignal.login(savedPhone);
  } catch (_) {}

  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
try {  await flutterLocalNotificationsPlugin.initialize(initializationSettings); } catch (_) {}
     
  runApp(const TaktakiApp());
}

class Product {
String name; String price; String image; String video; String shop; String quantity; String category; String variant;
Product({required this.name, required this.price, required this.image, required this.video, required this.shop, this.quantity = '', this.category = '', this.variant = ''});
}

class CaptainInfo {
  String name; String phone; String vehicleType; String vehicleNumber; String vehicleColor; String photo; double rating; String penalty;
  CaptainInfo({required this.name, required this.phone, required this.vehicleType, required this.vehicleNumber, required this.vehicleColor, required this.photo, this.rating = 5.0, this.penalty = ''});
}

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تكتكي - سبع البور',
      theme: ThemeData(primarySwatch: Colors.orange, fontFamily: 'Cairo', inputDecorationTheme: InputDecorationTheme(focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blue, width: 2)), border: OutlineInputBorder())), /*())'),
      */ home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
final sections = _HomePageState().sections;
final adminPhone = '07819809464';class _HomePageState extends State<HomePage> {
  String adminPassword = 'شيبان القيسي';
  String adminPhone = '07819809464';
  double walletBalance = 0;
  List<Map<String, dynamic>> customers = [];
  List<CaptainInfo> captains = [

    
  ];
  List<Map<String, dynamic>> orders = [];
  List<Product> products = [];List<Map<String, dynamic>> cart = [];int lastCartAt = 0;
  
  LatLng? customerPos;
  LatLng? captainPos;FlutterTts tts = FlutterTts(); int lastEta = -1; bool arrivedSpoken = false; dynamic capSub; dynamic capTimer;dynamic capGpsSub;List<LatLng> routePts = []; LatLng? lastRoutePos; bool routeLoading = false; Future<void> fetchRoute(LatLng from, LatLng to) async { if (routeLoading) return; if (lastRoutePos != null && Geolocator.distanceBetween(from.latitude, from.longitude, lastRoutePos!.latitude, lastRoutePos!.longitude) < 30) return; routeLoading = true; lastRoutePos = from; try { var u = Uri.parse('https://router.project-osrm.org/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}?overview=full&geometries=geojson'); var r = await http.get(u).timeout(Duration(seconds: 6)); if (r.statusCode == 200) { var j = jsonDecode(r.body); var coords = j['routes'][0]['geometry']['coordinates'] as List; var pts = coords.map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())).toList(); if (mounted && pts.length > 1) setState(() { routePts = pts; }); } } catch (e) {} routeLoading = false; }
  String selectedSection = '';dynamic prodSub; dynamic chatSub; dynamic shopChatSub; dynamic custSub; dynamic capOrderSub; dynamic capAcceptedSub; Set<String> _seenCapAccepted = {}; dynamic cancelSub; dynamic gpsSub;

  
      List<Map<String, String>> sections = [
    {'name': 'قسم الصيدليه / الأطباء', 'image': 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=200'},
    {'name': 'قسم المطاعم والكافتريات', 'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=200'},
    {'name': 'قسم الملابس الرجاليه', 'image': 'https://images.unsplash.com/photo-1617137968427-85924c800a22?w=200'},
    {'name': 'قسم الملابس النسائيه', 'image': 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=200'},
    {'name': 'قسم ملابس الاطفال', 'image': 'https://images.unsplash.com/photo-1622290291468-a28f7a7dc6a8?w=200'},
    {'name': 'قسم الكوزمتك ومستحضرات التجميل', 'image': 'https://images.unsplash.com/photo-1592945403244-b3fbafd7f539?w=200'},
    {'name': 'قسم الانشائيه والعدد اليدويه', 'image': 'https://images.unsplash.com/photo-1530124566582-a618bc2615dc?w=200'},
    {'name': 'قسم البقاله / علوه مخضر', 'image': 'https://images.unsplash.com/photo-1542838132-92c7b3f7a1e6?w=200'},
    {'name': 'قسم الحلاقه / حجز مكانك', 'image': 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=200'},
    {'name': 'قسم محطات الغسل والتشحيم', 'image': 'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?w=200'},
    {'name': 'قسم محطات الغاز والبانزين والنفط', 'image': 'https://images.unsplash.com/photo-1527018601619-a508a2be00cd?w=200'},
    {'name': 'قسم الحلويات والكيك', 'image': 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=200'},
    {'name': 'قسم المأكولات الجاهزه / بيتزا همبركر شاورما', 'image': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=200'},
    {'name': 'قسم العاب الاطفال', 'image': 'https://images.unsplash.com/photo-1558060370-d644479cb6f7?w=200'},
    {'name': 'قسم المفروشات المنزليه', 'image': 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=200'},
    {'name': 'قسم المزادات والأثاث المنزلي', 'image': 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=200'},
    {'name': 'قسم الموبايلات والاكسسوارات', 'image': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=200'},
    {'name': 'قسم المخابز والافران', 'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=200'},
    {'name': 'قسم المولات والأسواق', 'image': 'https://images.unsplash.com/photo-1578916171728-46686eac8d58?w=200'},
{'name': 'قسم المكتبات والقرطاسيه', 'image': 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=200'},
{'name': 'قسم الصيانه والتصليح', 'image': 'https://images.unsplash.com/photo-1530124566582-a618bc2615dc?w=200'},
{'name': 'قسم أصحاب المهن والحرف', 'image': 'https://images.unsplash.com/photo-1504307651254-35680f356dfd?w=200'},
{'name': 'قسم السيارات والنقل', 'image': 'https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?w=200'},
{'name': 'قسم الماء والغاز', 'image': 'https://images.unsplash.com/photo-1527018601619-a508a2be00cd?w=200'},
{'name': 'قسم الغسيل والتنظيف', 'image': 'https://images.unsplash.com/photo-1545173168-9f1947eebb7f?w=200'},
{'name': 'قسم الاثاث والمواد المنزليه', 'image': 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=200'},
{'name': 'قسم الالكترونيات والاجهزه', 'image': 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=200'},
  ];

void saveData(){} String capName = ''; String capPhone = '';   @override
  void initState() {
    super.initState();
     _loadMe();
        Future.delayed(const Duration(seconds: 2), () async {
      var prefs = await SharedPreferences.getInstance();
      String myN = prefs.getString('myName') ??
          prefs.getString('myCaptainName') ??
          prefs.getString('myShopName') ??
          'مستخدم';
      var phones = [
        prefs.getString('myPhone') ?? '',
        prefs.getString('myCaptainPhone') ?? '',
        prefs.getString('myShopPhone') ?? '',
      ].where((e) => e.isNotEmpty).toSet();
      for (var p in phones) {
        if (mounted) _listenCalls(p, myN);
      }
    });
    prodSub?.cancel(); prodSub = FirebaseFirestore.instance.collection('products').snapshots().listen((snap) {
      if (!mounted) return;
      setState(() {
        products..clear()..addAll(snap.docs.map((d) {
          var m = d.data();
          return Product(
            name: (m['name'] ?? '').toString(),
            price: (m['price'] ?? '').toString(),
            image: (m['image'] ?? '').toString(),
            video: (m['video'] ?? '').toString(),
            shop: (m['shop'] ?? '').toString(),
            quantity: (m['quantity'] ?? '').toString(),
            category: (m['category'] ?? '').toString(),
            variant: (m['variant'] ?? '').toString(),
          );
        }).toList());
      });
    });
    _setupPush();
    SharedPreferences.getInstance().then((p) {
      capPhone = p.getString('myCaptainPhone') ?? '';
      capName = p.getString('myCaptainName') ?? '';
      if (mounted) setState(() {});
      _listenCaptainOrders();
      _listenCancel();
    });
    _startGps();
    _listenCustomerOrders();
 _checkSub();    _listenChatSound();_listenShopChatSound();
  }
Future<void> _listenShopChatSound() async {
  var prefs = await SharedPreferences.getInstance();
  var mine = [prefs.getString('myPhone') ?? '', prefs.getString('myShopPhone') ?? ''].where((e) => e.isNotEmpty).toSet();
  if (mine.isEmpty) return;
  bool first = true;
  shopChatSub?.cancel(); shopChatSub = FirebaseFirestore.instance.collectionGroup('messages').orderBy('time', descending: true).limit(1).snapshots().listen((snap) async {
    if (first) { first = false; return; }
    if (snap.docs.isEmpty) return;
    var m = snap.docs.first.data();
    if (mine.contains(m['sender'])) return;
    var od = await snap.docs.first.reference.parent.parent?.get();
    var o = od?.data() as Map<String, dynamic>?;
    var phones = (o?['phones'] as List?)?.map((e) => '$e').toList() ?? [];
    if (!phones.any(mine.contains)) return;
    flutterLocalNotificationsPlugin.show(3, '💬 رسالة جديدة من المحل', (m['text'] ?? '').toString(), const NotificationDetails(android: AndroidNotificationDetails('chat', 'محادثة', importance: Importance.max, priority: Priority.high, playSound: true, enableVibration: true)));
  });
}
Future<void> _listenChatSound() async { var prefs = await SharedPreferences.getInstance(); String me1 = prefs.getString('myCaptainPhone') ?? ''; String me2 = prefs.getString('myPhone') ?? ''; bool first = true; chatSub?.cancel(); chatSub = FirebaseFirestore.instance.collectionGroup('messages').orderBy('time', descending: true).limit(1).snapshots().listen((snap) async { if (first) { first = false; return; } if (snap.docs.isEmpty) return; var m = snap.docs.first.data(); if (m['sender'] == me1 || m['sender'] == me2) return; var od = await snap.docs.first.reference.parent.parent?.get(); var o = od?.data() as Map<String, dynamic>?; var ph = [o?['phone'], o?['customerPhone'], o?['captainPhone']]; if (o == null || !(ph.contains(me1) || ph.contains(me2))) return;flutterLocalNotificationsPlugin.show(2, '💬 رسالة جديدة', m['text'] ?? '', const NotificationDetails(android: AndroidNotificationDetails('chat', 'محادثة', importance: Importance.max, priority: Priority.high, playSound: true, enableVibration: true))); }); }void _openChat2(String orderId) async { var prefs = await SharedPreferences.getInstance(); String me = prefs.getString('myCaptainPhone') ?? prefs.getString('myPhone') ?? '';  String myName = prefs.getString('myCaptainName') ?? prefs.getString('myName') ?? 'مستخدم';TextEditingController msg = TextEditingController(); if (!mounted) return; Navigator.push(context, MaterialPageRoute(builder: (c) => StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(), builder: (c, osnap) { var o = osnap.hasData ? osnap.data!.data() as Map<String, dynamic>? ?? {} : {}; String other = o['captainPhone'] == me ? (o['customerPhone'] ?? '') : (o['captainPhone'] ?? ''); String otherName = o['captainPhone'] == me ? (o['customerName'] ?? 'الزبون') : (o['captainName'] ?? 'الكابتن'); bool ringing = o['callStatus'] == 'ringing' && o['callFrom'] != me; if (ringing) return Scaffold(backgroundColor: const Color(0xFF0B141A), body: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const CircleAvatar(radius: 70, backgroundColor: Colors.grey, child: Icon(Icons.person, size: 80, color: Colors.white)), const SizedBox(height: 20), const Text('مكالمة واردة...', style: TextStyle(color: Colors.white70, fontSize: 18)), Text(otherName, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)), const SizedBox(height: 80), Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [Column(children: [FloatingActionButton(backgroundColor: Colors.red, onPressed: () { FirebaseFirestore.instance.collection('orders').doc(orderId).update({'callStatus': 'rejected'}); }, child: const Icon(Icons.call_end, color: Colors.white)), const Text('رفض', style: TextStyle(color: Colors.white))]), Column(children: [FloatingActionButton(backgroundColor: Colors.blue, onPressed: () { FirebaseFirestore.instance.collection('orders').doc(orderId).update({'callStatus': 'accepted'}); /*launchUrl(Uri.parse('tel:$other')); }, */ }, child: const Icon(Icons.call, color: Colors.white)), const Text('رد', style: TextStyle(color: Colors.white))])])])); return Scaffold(backgroundColor: const Color(0xFF0B141A), appBar: AppBar(backgroundColor: const Color(0xFF1F2C34), leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.blue), onPressed: () => Navigator.pop(c)), title: Row(children: [const CircleAvatar(backgroundColor: Colors.grey, child: Icon(Icons.person, color: Colors.white)), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(otherName, style: const TextStyle(color: Colors.white, fontSize: 16)), const Text('متصل الآن', style: TextStyle(color: Colors.white70, fontSize: 12))])]), actions: [IconButton(icon: const Icon(Icons.call, color: Colors.green), onPressed: () => _showCall(me, myName, other, otherName, true)),IconButton(icon: const Icon(Icons.videocam_outlined, color: Colors.blue), onPressed: () { FirebaseFirestore.instance.collection('orders').doc(orderId).update({'callStatus': 'ringing', 'callFrom': me, 'callType': 'video'}); })]), body: Column(children: [Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).collection('messages').orderBy('time').snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); return ListView(children: snap.data!.docs.map((doc) { var m = doc.data() as Map<String, dynamic>; bool mine = m['sender'] == me; var t = m['time'] is Timestamp ? (m['time'] as Timestamp).toDate() : null; String time = t == null ? '' : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'; return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: const EdgeInsets.all(6), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: mine ? const Color(0xFF005C4B) : const Color(0xFF1F2C34), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(m['text'] ?? '', style: const TextStyle(color: Colors.white)), Text(time, style: const TextStyle(color: Colors.white54, fontSize: 10))]))); }).toList()); })), Padding(padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: TextField(controller: msg, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'اكتب رسالة...', hintStyle: const TextStyle(color: Colors.white54), filled: true, fillColor: const Color(0xFF1F2C34), border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none), suffixIcon: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.mic, color: Colors.blue), Icon(Icons.attach_file, color: Colors.blue), Icon(Icons.emoji_emotions_outlined, color: Colors.blue)])))), const SizedBox(width: 8), FloatingActionButton(backgroundColor: Colors.blue, onPressed: () { if (msg.text.trim().isEmpty) return; FirebaseFirestore.instance.collection('orders').doc(orderId).collection('messages').add({'text': msg.text.trim(), 'sender': me, 'time': FieldValue.serverTimestamp()}); msg.clear(); }, child: const Icon(Icons.send, color: Colors.white))]))])); }))); } _openChat(String orderId) async { var prefs = await SharedPreferences.getInstance(); String me = prefs.getString('myCaptainPhone') ?? prefs.getString('myPhone') ?? ''; TextEditingController msg = TextEditingController(); if (!mounted) return; Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(appBar: AppBar(title: const Text('💬 محادثة')), body: Column(children: [Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).collection('messages').orderBy('time').snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); return ListView(children: snap.data!.docs.map((doc) { var m = doc.data() as Map<String, dynamic>; bool mine = m['sender'] == me; return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: const EdgeInsets.all(6), padding: const EdgeInsets.all(10), color: mine ? Colors.green[100] : Colors.grey[200], child: Text(m['text'] ?? ''))); }).toList()); })), Row(children: [Expanded(child: TextField(controller: msg, decoration: const InputDecoration(hintText: 'اكتب رسالة'))), IconButton(icon: const Icon(Icons.send), onPressed: () { if (msg.text.trim().isEmpty) return; FirebaseFirestore.instance.collection('orders').doc(orderId).collection('messages').add({'text': msg.text.trim(), 'sender': me, 'time': FieldValue.serverTimestamp()}); msg.clear(); })])])))); }void _showCustomerMap(String orderId) { Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(appBar: AppBar(title: const Text('🛺 السائق في الطريق')), body: StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Center(child: CircularProgressIndicator()); var d = snap.data!.data() as Map<String, dynamic>; LatLng custPos = LatLng((d['lat'] as num?)?.toDouble() ?? 33.45, (d['lng'] as num?)?.toDouble() ?? 44.25); LatLng capPos = LatLng((d['captainLat'] as num?)?.toDouble() ?? custPos.latitude, (d['captainLng'] as num?)?.toDouble() ?? custPos.longitude);fetchRoute(capPos, custPos); return Column(children: [Expanded(child: FlutterMap(options: MapOptions(initialCenter: custPos, initialZoom: 15), children: [/*TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'), */TileLayer(urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),PolylineLayer(polylines: [Polyline(points: routePts.length >  1? routePts : [capPos, custPos], strokeWidth: 5, color: Colors.blue)]), MarkerLayer(markers: [Marker(point: custPos, width: 50, height: 50, child: const Icon(Icons.location_pin, color: Colors.blue, size: 40)), Marker(point: capPos, width: 50, height: 50, child: const Text('🛺', style: TextStyle(fontSize: 36)))])])), if ((d['captainPhoto'] ?? '').toString().isNotEmpty) Image.memory(base64Decode(d['captainPhoto']), height: 80), Text('الكابتن: ${d['captainName'] ?? ''} - ${d['captainPhone'] ?? ''}'), ElevatedButton(onPressed: () { launchUrl(Uri.parse('tel:${d['captainPhone']}')); }, child: const Text('📞 اتصل بالكابتن')),ElevatedButton(onPressed: () => _openChat2(orderId), child: const Text('💬 محادثة'))]); })))); }void _showCustomerMap2(String orderId)
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 { Navigator.push(context, MaterialPageRoute(builder: (c) => StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(), builder: (c, snap) { if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator())); var d = snap.data!.data() as Map<String, dynamic>; bool accepted = d['status'] == 'accepted';if (accepted && !_acceptedSounded.contains(orderId)) { _acceptedSounded.add(orderId); showOrderSound(); } LatLng custPos = LatLng((d['lat'] as num?)?.toDouble() ?? 33.45, (d['lng'] as num?)?.toDouble() ?? 44.25); LatLng capPos = LatLng((d['captainLat'] as num?)?.toDouble() ?? custPos.latitude, (d['captainLng'] as num?)?.toDouble() ?? custPos.longitude);if (accepted && d['captainLat'] != null) { double dist = Geolocator.distanceBetween(capPos.latitude, capPos.longitude, custPos.latitude, custPos.longitude); int eta = (dist / 250).ceil(); if (eta < 1) eta = 1; if (dist < 60 && !arrivedSpoken) { arrivedSpoken = true; tts.setLanguage('ar'); tts.speak('تم وصول الكابتن'); } else if (eta != lastEta && (lastEta == -1 || eta == 5 || eta == 2)) { lastEta = eta; tts.setLanguage('ar'); tts.speak('الوقت المتبقي للوصول $eta دقيقة'); } }; if (accepted && d['captainLat'] != null) fetchRoute(capPos, custPos);return Scaffold(appBar: AppBar(title: Text(accepted ? 'السائق في الطريق'  : '🔍 البحث عن أقرب سائق')), body: Column(children: [Expanded(child: FlutterMap(options: MapOptions(initialCenter: custPos, initialZoom: 16), children: [/*TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'), */ TileLayer(urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),if (accepted && d['captainLat'] != null) PolylineLayer(polylines: [Polyline(points: routePts.length > 1 ? routePts : [capPos, custPos], strokeWidth: 5, color: Colors.blue)]),MarkerLayer(markers: [Marker(point: custPos, width: 90, height: 60, child: const Column(children: [Text('الانطلاق', style: TextStyle(backgroundColor: Colors.white, fontWeight: FontWeight.bold)), Icon(Icons.circle, color: Colors.orange, size: 28)])), if (accepted) Marker(point: capPos, width: 50, height: 50, child: Text(d['vehicleType'] == 'كيا' ? '🛻' : d['vehicleType'] == 'تكسي' ? '🚕' : d['vehicleType'] == 'نقل أثاث' ? '🚚' : d['vehicleType'] == 'دراجة' ? '🏍️' : '🛺', style: const TextStyle(fontSize: 36)))])])), Container(width: double.infinity, padding: const EdgeInsets.all(10), color: Colors.white, child: Column(children: [Text(accepted ? 'السائق في الطريق اليك' : d['status']=='completed' ? '✅ تم إنهاء الطلب' : (d['captainCancelled']==true ? 'الكابتن لغى الرحلة سيتم تحويلك لكابتن آخر' : 'البحث عن أقرب سائق'),  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), if(d['status']!='completed' &&  (!accepted) )const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),if (d['status']!='completed' && (!accepted)) ElevatedButton(onPressed: () => _cancelOrder2(orderId, ''), child: const Text('❌ إلغاء الطلب')), if (accepted && (d['captainPhoto'] ?? '').toString().isNotEmpty) Image.memory(base64Decode(d['captainPhoto']), height: 60, width: 60, fit: BoxFit.cover), if (accepted) Text('الكابتن: ${d['captainName'] ?? ''} - ${d['captainPhone'] ?? ''}'),if (accepted) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)), onPressed: () => showRatingDialog('${d['captainName'] ?? ''}', '${d['captainPhone'] ?? ''}'), child: const Text('⭐ قيم الكابتن')),if (accepted) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), onPressed: () async { var prefs = await SharedPreferences.getInstance(); String p = prefs.getString('myPhone') ?? prefs.getString('myCaptainPhone') ?? ''; String n = prefs.getString('myName') ?? prefs.getString('myCaptainName') ?? 'زبون'; if (p.isNotEmpty) _showCall(p, n, '${d['captainPhone'] ?? ''}', '${d['captainName'] ?? 'الكابتن'}', true); }, child: const Text('📞 اتصال بالكابتن')), if (accepted) Row(mainAxisAlignment: MainAxisAlignment.center, children: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14)),onPressed: () { launchUrl(Uri.parse('tel:${d['captainPhone']}'), mode: LaunchMode.externalApplication); }, child: const Text('📞 اتصل بالكابتن')), const SizedBox(width: 10), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14)),onPressed: () => _openChat2(orderId), child: const Text('💬 محادثة')),const SizedBox(width: 8),ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14)), onPressed: () => _cancelOrder2(orderId, '${d['captainPhone'] ?? ''}'), child: const Text('❌ إلغاء الطلب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))])]))]));})));} void _cancelOrder2(String orderId, String capPhone) { String reason = 'غيرت رأيي'; final ctrl = TextEditingController(); showDialog(context: context, builder: (c) => StatefulBuilder(builder: (c, setS) => AlertDialog(title: const Text('شنو سبب الإلغاء؟'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [for (final r in ['تأخر الكابتن', 'غيرت رأيي', 'طلبت بالغلط', 'لقيت وسيلة ثانية', 'سبب ثاني']) RadioListTile<String>(title: Text(r), value: r, groupValue: reason, onChanged: (v) => setS(() => reason = v!)), if (reason == 'سبب ثاني') TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اكتب السبب'))])), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('تراجع')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () async { final rs = (reason == 'سبب ثاني' && ctrl.text.trim().isNotEmpty) ? ctrl.text.trim() : reason; await FirebaseFirestore.instance.collection('orders').doc(orderId).update({'status': 'cancelled', 'cancelReason': rs, 'cancelledBy': 'customer'}); sendPush(capPhone, 'الزبون لغى الطلب', 'السبب: ' + rs); if (c.mounted) Navigator.pop(c); if (mounted) { Navigator.of(context).popUntil((r) => r.isFirst);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء الطلب'))); } }, child: const Text('تأكيد الإلغاء'))]))); }void _showCaptainMap(Map<String, dynamic> d, String orderId) {  routePts=[]; lastRoutePos=null; routeLoading=false;double? clat = (d['lat'] as num?)?.toDouble(); double? clng = (d['lng'] as num?)?.toDouble(); LatLng custPos = (clat != null && clng != null) ? LatLng(clat, clng) : (customerPos ?? LatLng(33.45, 44.25)); LatLng myPos = customerPos ?? custPos; fetchRoute(myPos, custPos);showDialog(context: context, builder: (c) => StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(), builder: (c, snap) { var od = snap.data?.data() as Map<String, dynamic>? ?? {}; myPos = LatLng((od['captainLat'] as num?)?.toDouble() ?? myPos.latitude, (od['captainLng'] as num?)?.toDouble() ?? myPos.longitude);custPos = (od['shopLat'] != null && od['pickedUp'] != true) ? LatLng((od['shopLat'] as num).toDouble(), (od['shopLng'] as num).toDouble()) : LatLng((od['lat'] as num?)?.toDouble() ?? custPos.latitude, (od['lng'] as num?)?.toDouble() ?? custPos.longitude);  fetchRoute(myPos, custPos); return AlertDialog(insetPadding: EdgeInsets.zero, contentPadding: EdgeInsets.zero, title: const Text('📍 موقع الزبون'), content: SizedBox(width: double.maxFinite, height: MediaQuery.of(c).size.height * 0.85, child: FlutterMap(options: MapOptions(initialCenter: custPos, initialZoom: 15), children: [TileLayer(urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'), PolylineLayer(polylines: [Polyline(points: routePts.length > 1 ? routePts : [myPos, custPos], strokeWidth: 5, color: Colors.blue)]),MarkerLayer(markers: [Marker(point: custPos, width: 50, height: 50, child: const Icon(Icons.location_pin, color: Colors.red, size: 40)), Marker(point: myPos, width: 50, height: 50, child: const Text('🛺', style: TextStyle(fontSize: 36)))])])), actions: [ElevatedButton(onPressed: () => _openChat2(orderId), child: const Text('💬 محادثة')),if (od['shopLat'] != null && od['pickedUp'] != true) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white), onPressed: () { routePts = []; lastRoutePos = null; FirebaseFirestore.instance.collection('orders').doc(orderId).update({'pickedUp': true, 'pickedUpAt': FieldValue.serverTimestamp()}); }, child: const Text('📦 استلمت الطلب')),ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () { capTimer?.cancel(); capGpsSub?.cancel(); FirebaseFirestore.instance.collection('orders').doc(orderId).update({'status':'completed','completedAt':FieldValue.serverTimestamp()}); Navigator.pop(c); } ,child: const Text('✅ إنهاء الطلب')),TextButton(onPressed: () { capTimer?.cancel(); capGpsSub?.cancel(); FirebaseFirestore.instance.collection('orders').doc(orderId).update({'status':'waiting','captainPhone':'','captainName':'','rejectedBy':FieldValue.arrayUnion([capPhone]) ,'captainCancelled':true}); Navigator.pop(c); }, child: const Text('إلغاء الطلب', style: TextStyle(color: Colors.red)))]);})); }Set<String> _seenAccepted = {};
Future<void> _listenCustomerOrders() async { var prefs = await SharedPreferences.getInstance(); String? myPhone = prefs.getString('myPhone'); if (myPhone == null || myPhone.isEmpty) return; custSub?.cancel(); custSub = FirebaseFirestore.instance.collection('orders').where('customerPhone', isEqualTo: myPhone).where('status', isEqualTo: 'accepted').snapshots().listen((snap) { for (var doc in snap.docs) { if (_seenAccepted.contains(doc.id)) continue; _seenAccepted.add(doc.id); var d = doc.data(); if (!mounted) continue;_showCustomerMap2(doc.id);  ;  return;showDialog(context: context, builder: (c) => AlertDialog(title: const Text('✅ الكابتن قبل طلبك'), content: Column(mainAxisSize: MainAxisSize.min, children: [if ((d['captainPhoto'] ?? '').toString().isNotEmpty) Image.memory(base64Decode(d['captainPhoto']), height: 100), Text('الكابتن: ${d['captainName'] ?? ''}\nرقمه: ${d['captainPhone'] ?? ''}'), ]),actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('تمام')), ElevatedButton(onPressed: () { /*launchUrl(Uri.parse('tel:${d['captainPhone']}')); }, */ }, child: const Text('📞 اتصل بالكابتن'))])); } }); }Set<String> _seenOrders = {};bool _cancelFirst=true;
bool _orderDialogOpen = false ;bool _sendingOrder = false;int _lastPaySub = 0;Future<void> _listenCaptainOrders() async { var prefs = await SharedPreferences.getInstance(); String? capPhone = prefs.getString('myCaptainPhone'); String? capName = prefs.getString('myCaptainName'); if (capPhone == null || capPhone.isEmpty) return;  FirebaseFirestore.instance.collection('captains').doc(capPhone).snapshots().listen((capDoc) {
if (capDoc.data()?['subActive'] == true && capDoc.data()?['approved'] == true) {
  if (capSub == null) {
    capSub = 1;
    _startCaptainOrders(capPhone, capName);
  }
} else {
  capOrderSub?.cancel();
  capOrderSub = null;
  capSub = null;
}
});
}
void _startCaptainOrders(String? capPhone, String? capName) async {
  var prefs = await SharedPreferences.getInstance();
  String? capPhoto = prefs.getString('myCaptainPhoto'); String myVType = prefs.getString('myVehicleType') ?? 'تكتك'; String myVColor = prefs.getString('myVehicleColor') ?? ''; String myVNum = prefs.getString('myVehicleNumber') ?? ''; capAcceptedSub?.cancel(); if (capPhone != null && capPhone.isNotEmpty) capAcceptedSub = FirebaseFirestore.instance.collection('orders').where('captainPhone', isEqualTo: capPhone).where('status', isEqualTo: 'accepted').snapshots().listen((snap) { for (var doc in snap.docs) { if (_seenCapAccepted.contains(doc.id)) continue; var d = doc.data(); var ts = d['createdAt']; if (ts is Timestamp && DateTime.now().difference(ts.toDate()).inMinutes > 30) { _seenCapAccepted.add(doc.id); continue; } _seenCapAccepted.add(doc.id); if (!mounted) continue; showOrderSound(); _showCaptainMap(d, doc.id); capGpsSub?.cancel(); capGpsSub = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5)).listen((pos) { FirebaseFirestore.instance.collection('orders').doc(doc.id).update({'captainLat': pos.latitude, 'captainLng': pos.longitude}); }); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ الزبون وافق على سعرك، روح لموقعه'))); } }); capOrderSub?.cancel(); capOrderSub = FirebaseFirestore.instance.collection('orders').where('status', isEqualTo: 'waiting').snapshots().listen((snap) { if (_orderDialogOpen) return;for (var doc in snap.docs) { var d = doc.data(); var ts = d['createdAt']; if (ts is Timestamp && DateTime.now().difference(ts.toDate()).inMinutes > 15) continue; if (d['customerPhone'] == capPhone) continue; if ((d['rejectedBy'] ?? []).contains(capPhone)) continue; if ((d['offeredBy'] ?? []).contains(capPhone)) continue; String ov = (d['vehicleType'] ?? '').toString(); if (ov.isNotEmpty && ov != myVType) continue; if (ov.isEmpty && myVType != 'تكتك' && myVType != 'دراجة') continue; var priceCtrl = TextEditingController(); if (!mounted) continue;showOrderSound(); flutterLocalNotificationsPlugin.show(0, '🛺 طلب جديد', 'من: ${d['from'] ?? d['items'] ?? ''} الاجرة: ${d['fare']} دينار', const NotificationDetails(android: AndroidNotificationDetails('taktaki', 'طلبات', importance: Importance.max, priority: Priority.max, playSound: true, enableVibration: true))); _orderDialogOpen = true;showDialog(context: context, builder: (c) => AlertDialog(title: const Text('🛺 طلب جديد'), content: ov.isEmpty ? Text('من: ${d['from'] ?? d['items'] ?? ''}\nالى: ${(d['to'] ?? '').toString().isNotEmpty ? d['to'] : d['customerAddress'] ?? ''}\nالاجرة: ${d['fare']} دينار\nرقم الزبون: ${d['customerPhone']}') : Column(mainAxisSize: MainAxisSize.min, children: [Text('طلب $ov\nمن: ${d['from'] ?? ''}\nالى: ${d['to'] ?? ''}\n${(d['note'] ?? '').toString().isEmpty ? '' : 'ملاحظة: ${d['note']}\n'}رقم الزبون: ${d['customerPhone']}\n\nالكروة انت تحددها، والزبون يوافق او يرفض'), TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'اكتب الكروة بالدينار'))]), actions: [TextButton(onPressed: () { FirebaseFirestore.instance.collection('orders').doc(doc.id).update({'rejectedBy':FieldValue.arrayUnion([capPhone])}); Navigator.pop(c); },style: TextButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),  child: const Text('رفض')), ElevatedButton(onPressed: () async {
  if (ov.isNotEmpty) { int price = int.tryParse(priceCtrl.text.trim()) ?? 0; if (price <= 0) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('اكتب الكروة اولا'))); return; } await FirebaseFirestore.instance.collection('orders').doc(doc.id).update({'offers.$capPhone': {'name': capName ?? '', 'price': price, 'vehicleColor': myVColor, 'vehicleNumber': myVNum}, 'offeredBy': FieldValue.arrayUnion([capPhone])}); sendPush((d['customerPhone'] ?? '').toString(), '💰 وصلك سعر جديد', 'سائق $ov دز سعر $price دينار'); Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال سعرك للزبون ✅ انتظر موافقته'))); return; }
  bool ok = false;
  try {
    await FirebaseFirestore.instance.runTransaction((tx) async {
      var ref = FirebaseFirestore.instance.collection('orders').doc(doc.id);
      var snap = await tx.get(ref);
      if (snap.data()?['status'] != 'waiting') throw Exception('taken');
      tx.update(ref, {'status': 'accepted', 'captainPhone': capPhone, 'captainName': capName ?? '', 'captainPhoto': capPhoto ?? '', 'captainLat': customerPos?.latitude, 'captainLng': customerPos?.longitude});
    });
    ok = true;
  } catch (_) {}
  if (!ok) {
    Navigator.pop(c);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الطلب انأخذ من كابتن ثاني')));
    return;
  }
  sendPush((d['customerPhone'] ?? '').toString(), '✅ الكابتن قبل طلبك', 'الكابتن ${capName ?? ''} في الطريق اليك');
  Navigator.pop(c); 
 _seenCapAccepted.add(doc.id); _showCaptainMap(d, doc.id);    capGpsSub?.cancel(); capGpsSub = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5)).listen((pos) { FirebaseFirestore.instance.collection('orders').doc(doc.id).update({'captainLat': pos.latitude, 'captainLng': pos.longitude}); }); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('قبلت الطلب ✅ اتصل بالزبون'))); },style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),  child: Text(ov.isEmpty ? 'قبول' : 'إرسال السعر'))])).then((_) => _orderDialogOpen = false) ;break;}});}void _listenCancel() async { if (capPhone.isEmpty) { var p0 = await SharedPreferences.getInstance(); capPhone = p0.getString('myCaptainPhone') ?? ''; } if (capPhone.isEmpty) return; ;cancelSub?.cancel(); cancelSub = FirebaseFirestore.instance.collection('orders').where('captainPhone',isEqualTo:capPhone)
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         .snapshots().listen((snap){bool first=_cancelFirst;_cancelFirst=false;for(var doc in snap.docs){if(doc.data()['status']!='cancelled'||doc.data()['cancelledBy']!='customer')continue;if(_seenOrders.contains('c'+doc.id))continue;_seenOrders.add('c'+doc.id);if(first)continue;if(!mounted)return;showOrderSound();showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('❌ الزبون لغى الطلب'),content:const Text('الزبون لغى الرحلة، لا تروح للموقع'),actions:[ElevatedButton(onPressed:(){capTimer?.cancel();capGpsSub?.cancel();Navigator.pop(c);},child:const Text('تمام'))]));}});}Future<void> _loadMe() async { var prefs = await SharedPreferences.getInstance(); String? p = prefs.getString('myPhone'); String? n = prefs.getString('myName'); if (p != null && p.isNotEmpty) { setState(() => customers.add({'name': n ?? '', 'phone': p})); } }
  Future<void> _setupPush() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(); await ((await  SharedPreferences.getInstance()).getString('myCaptainPhone') != null ? messaging.subscribeToTopic : messaging.unsubscribeFromTopic)('captains'); await messaging.subscribeToTopic('all'); 
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message.notification!.title ?? 'اشعار جديد')));
      }
    });
  }
Future<void> _startGps() async { try { if (!await Geolocator.isLocationServiceEnabled()) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تفعيل خدمة GPS لتحديد موقعك'))); await tts.setLanguage('ar'); await tts.speak('يرجى تفعيل خدمة GPS لتحديد موقعك'); return; }var perm = await Geolocator.requestPermission(); if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اسمح للتطبيق يعرف موقعك حتى الكابتن يوصلك'))); return; }gpsSub?.cancel(); gpsSub = Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5)).listen((pos) { if (mounted) setState(() => customerPos = LatLng(pos.latitude, pos.longitude)); }); } catch (e) {} }  void _registerCustomer() {
     
    TextEditingController name = TextEditingController();
    TextEditingController phone = TextEditingController();
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(backgroundColor: const Color(0xFF38086B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('تسجيل زبون جديد',  textAlign: TextAlign.center,style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, style: const TextStyle(color: Colors.white),decoration: const InputDecoration(labelText: 'الاسم',  prefixIcon: Icon(Icons.person, color: Colors.amber), hintText: 'أدخل الاسم الكامل', hintStyle: TextStyle(color: Colors.white54),labelStyle: TextStyle(color: Colors.amber), filled: true, fillColor: Color(0xFF551A9E), border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))))),
              TextField(controller: phone, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone, color: Colors.amber), hintText: '07xxxxxxxxx', hintStyle: TextStyle(color: Colors.white54), labelStyle: TextStyle(color: Colors.amber), filled: true, fillColor: Color(0xFF551A9E), border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))))),
            ],
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white))),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async{
                if (name.text.trim().isEmpty || phone.text.trim().isEmpty) return;
     var prefs = await SharedPreferences.getInstance(); await prefs.setString('myPhone', phone.text.trim()); await prefs.setString('myName', name.text.trim());
                 FirebaseFirestore.instance.collection('customers').doc(phone.text.trim()).set({'name': name.text.trim(), 'phone': phone.text.trim(), 'createdAt': FieldValue.serverTimestamp()});
                setState(() => customers.add({'name': name.text.trim(), 'phone': phone.text.trim()}));
                OneSignal.login(phone.text.trim()); Navigator.pop(c);
                ScaffoldMessenger .of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك كزبون ✅')));await tts.setLanguage('ar'); await tts.speak('مرحباً بكم، تم تسجيلكم بنجاح');
              },
              child: const Text('تسجيل'),
            ),
          ],
        );
      },
    );
  }

  void _registerCaptain() {
    TextEditingController name = TextEditingController();
    TextEditingController phone = TextEditingController();
    TextEditingController vNum = TextEditingController();
    String vType = 'تكتك';
    String vColor = 'احمر';String capPhoto = '';
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            return AlertDialog(backgroundColor: const Color(0xFF38086B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('تسجيل كابتن جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: name,style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'اسم الكابتن')),
                    TextField(controller: phone,  style: const TextStyle(color: Colors.white),keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                    TextField(controller: vNum,  style: const TextStyle(color: Colors.white),decoration: const InputDecoration(labelText: 'رقم المركبة')),
                    DropdownButton<String>(value: vType,  style: const TextStyle(color: Colors.white), dropdownColor: const Color(0xFF551A9E), iconEnabledColor: Colors.amber,isExpanded: true, items: const [DropdownMenuItem(value: 'تكتك', child: Text('تكتك 🛺')), DropdownMenuItem(value: 'دراجة', child: Text('دراجة 🏍️')), DropdownMenuItem(value: 'كيا', child: Text('كيا 🛻')), DropdownMenuItem(value: 'تكسي', child: Text('تكسي 🚕')), DropdownMenuItem(value: 'نقل أثاث', child: Text('نقل أثاث 🚚'))], onChanged: (v) => setD(() => vType = v!)),
                    DropdownButton<String>(value: vColor,  style: const TextStyle(color: Colors.white), dropdownColor: const Color(0xFF551A9E), iconEnabledColor: Colors.amber,isExpanded: true, items: const [DropdownMenuItem(value: 'احمر', child: Text('احمر')), DropdownMenuItem(value: 'اسود', child: Text('اسود')), DropdownMenuItem(value: 'ابيض', child: Text('ابيض')), DropdownMenuItem(value: 'اصفر', child: Text('اصفر'))], onChanged: (v) => setD(() => vColor = v!)),ElevatedButton(onPressed: () async { var src = await showDialog<ImageSource>(context: context, builder: (d) => AlertDialog(title: Text('صورة الكابتن الحقيقية'), actions: [TextButton(onPressed: () => Navigator.pop(d, ImageSource.camera), child: Text('📷 كاميرا')), TextButton(onPressed: () => Navigator.pop(d, ImageSource.gallery), child: Text('🖼️ استوديو'))])); if (src == null) return; var img = await ImagePicker().pickImage(source: src, imageQuality: 30, maxWidth: 300); if (img != null) { var bytes = await img.readAsBytes(); setD(() => capPhoto = base64Encode(bytes)); } }, child: Text(capPhoto.isEmpty ? '📷 اختار صورة الكابتن' : '✅ تم اختيار الصورة')),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () async{
                    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || vNum.text.trim().isEmpty) return;
               var prefs = await SharedPreferences.getInstance(); await prefs.setString('myCaptainPhone', phone.text.trim()); await prefs.setString('myCaptainName', name.text.trim()); await prefs.setString('myVehicleType', vType); await prefs.setString('myVehicleColor', vColor); await prefs.setString('myVehicleNumber', vNum.text.trim());   await prefs.setString('myCaptainPhoto', capPhoto);     FirebaseFirestore.instance.collection('captains').doc(phone.text.trim()).set({'name': name.text.trim(), 'phone': phone.text.trim(), 'vehicleType': vType, 'vehicleNumber': vNum.text.trim(), 'vehicleColor': vColor, 'photo':capPhoto ,  'createdAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
                    setState(() => captains.add(CaptainInfo(name: name.text.trim(), phone: phone.text.trim(), vehicleType: vType, vehicleNumber: vNum.text.trim(), vehicleColor: vColor, photo: capPhoto)));
                    capName = name.text.trim(); capPhone = phone.text.trim(); saveData(); sendPush(adminPhone, '🛺 كابتن جديد', 'كابتن سجل وينتظر موافقتك'); OneSignal.login(phone.text.trim()); Navigator.pop(c);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, duration: Duration(seconds: 6), content: Text('⏳ تم تسجيلك، بانتظار موافقة الادارة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))) );await tts.setLanguage('ar'); await tts.speak('مرحباً بكم في تطبيق تكتكي، يرجى الانتظار حتى تتم الموافقة من الإدارة');
                
                 }, child: const Text('تسجيل'),
                ),
              ],
            );
          },
        );
      },
    );
  }

Future<void> _checkShopThenAdd(String sectionName) async {
 var prefs = await SharedPreferences.getInstance(); String? mySection = prefs.getString('myShopSection'); String? phone = prefs.getString('myShopPhone_$sectionName') ?? (mySection == sectionName ? prefs.getString('myShopPhone') : null); if (phone != null && phone.isNotEmpty) { mySection = sectionName; await prefs.setString('myShopPhone', phone); await prefs.setString('myShopSection', sectionName); var sn = prefs.getString('myShopName_$sectionName'); if (sn != null) await prefs.setString('myShopName', sn); var sa = prefs.getString('myShopAddress_$sectionName'); if (sa != null) await prefs.setString('myShopAddress', sa); } 
    
  
  if (phone == null || phone.isEmpty) {
    _registerShopOwner(sectionName);
    return;
  }
  if (mySection != sectionName) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, duration: const Duration(seconds: 6), content: Text('انت مسجل بقسم $mySection، ما تكدر تضيف بهذا القسم', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));
    return;
  }
  var doc = await FirebaseFirestore.instance.collection('shops').doc(phone).get();
  if (!doc.exists) {
    _registerShopOwner(sectionName);
    return;
  }
  if (doc.data()?['approved'] != true) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, duration: Duration(seconds: 6), content: Text('⏳ محلك بعده بانتظار موافقة الادارة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));
    return;
  }
  _addProduct(sectionName);
}  void _registerShopOwner(String sectionName) {
  TextEditingController shop = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController address = TextEditingController();
  showDialog(
    context: context,
    builder: (c) {
      return AlertDialog(
        title: Text('تسجيل محل - $sectionName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: shop, decoration: const InputDecoration(labelText: 'اسم المحل')),
            TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
            TextField(controller: address, decoration: const InputDecoration(labelText: 'العنوان')),
            const SizedBox(height: 8),
            const Text('بعد موافقة الادارة تكدر تضيف بضاعتك: صورة + فيديو + سعر من يمك', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('الغاء')),
          ElevatedButton(
            onPressed: () async {
              if (shop.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) return;
              var doc = FirebaseFirestore.instance.collection('shops').doc(phone.text.trim());
              var old = await doc.get();
              var prefs = await SharedPreferences.getInstance();
              await prefs.setString('myShopPhone', phone.text.trim());
              await prefs.setString('myShopName', shop.text.trim());
              await prefs.setString('myShopSection', sectionName);
              await prefs.setString('myShopAddress', address.text.trim());await prefs.setString('myShopPhone_$sectionName', phone.text.trim()); await prefs.setString('myShopName_$sectionName', shop.text.trim()); await prefs.setString('myShopAddress_$sectionName', address.text.trim()); 
              OneSignal.login(phone.text.trim());
              if (old.exists && old.data()?['approved'] == true) {
                if (!mounted) return;
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, duration: Duration(seconds: 6), content: Text('انت مسجل وموافق عليك، تكدر تضيف بضاعتك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));
                return;
              }
              await doc.set({'name': shop.text.trim(), 'phone': phone.text.trim(), 'address': address.text.trim(), 'section': sectionName, 'approved': false, 'createdAt': FieldValue.serverTimestamp()});
              sendPush(adminPhone, '🏪 محل جديد', 'صاحب محل سجل وينتظر موافقتك');
              if (!mounted) return;
              Navigator.pop(c);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, duration: Duration(seconds: 6), content: Text('⏳ تم تسجيل المحل، بانتظار موافقة الادارة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));await tts.setLanguage('ar'); await tts.speak('مرحباً بكم في تطبيق تكتكي، يرجى الانتظار حتى تتم الموافقة من الإدارة');
            },
            child: const Text('تسجيل'),
          ),
        ],
      );
    },
  );
}
  void _askShopCount() {
    int count = 1;
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            return AlertDialog(
              title: const Text('كم محل تريد تطلب منه؟'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('عدد المحلات: $count', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(onPressed: () { if (count > 1) setD(() => count--); }, icon: const Icon(Icons.remove_circle, color: Colors.red, size: 32)),
                      const SizedBox(width: 20),
                      IconButton(onPressed: () { if (count < 3) setD(() => count++); }, icon: const Icon(Icons.add_circle, color: Colors.green, size: 32)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('الكروه: ${count == 1 ? 1500 : count == 2 ? 1750 : 2000} دينار', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Text('التوصيل بدراجة، واذا ماكو دراجة يتحول لتكتك', style: TextStyle(fontSize: 12)),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(c);
                    sendOrderToCaptain(false, shopCount: count);
                  },
                  child: const Text('اطلب هسه'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _orderVehicle(String type) {
    TextEditingController fromCtrl = TextEditingController();
    TextEditingController toCtrl = TextEditingController();
    TextEditingController noteCtrl = TextEditingController();
    showDialog(context: context, builder: (c) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
      title: Text('اطلب $type'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: fromCtrl, decoration: const InputDecoration(labelText: 'حدد مكانك')),
        TextField(controller: toCtrl, decoration: const InputDecoration(labelText: 'الى اين')),
        TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'ملاحظة - اختياري')),
        const SizedBox(height: 10),
        const Text('الكروة يحددها السائق، وانت توافق او ترفض', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('موقعك ينأخذ بالـ GPS من تدوس اطلب', style: TextStyle(fontSize: 12)),
      ]),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white), onPressed: () async {
        if (_sendingOrder) return;
        if (customerPos == null) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('انتظر يلقط موقعك GPS اول'))); return; }
        if (fromCtrl.text.trim().isEmpty || toCtrl.text.trim().isEmpty) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('اكتب مكانك ووين رايح'))); return; }
        var prefs = await SharedPreferences.getInstance();
        String myPhone = prefs.getString('myPhone') ?? '';
        if (myPhone.isEmpty) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('يرجى التسجيل كزبون اولا'))); tts.setLanguage('ar'); tts.speak('يرجى التسجيل كزبون حتى تتمكن من الطلب'); return; }
        _sendingOrder = true;
        var ref = await FirebaseFirestore.instance.collection('orders').add({'type': type, 'vehicleType': type, 'from': fromCtrl.text.trim(), 'to': toCtrl.text.trim(), 'note': noteCtrl.text.trim(), 'fare': 0, 'offers': {}, 'offeredBy': [], 'customerPhone': myPhone, 'lat': customerPos?.latitude, 'lng': customerPos?.longitude, 'status': 'waiting', 'createdAt': FieldValue.serverTimestamp()});
        _sendingOrder = false;
        Navigator.pop(c);
        _showOffersPage(ref.id, type);
        FirebaseFirestore.instance.collection('captains').get().then((snap) { for (var d in snap.docs) { if (d.data()['approved'] == true && d.data()['vehicleType'] == type) sendPush(d.id, 'طلب $type جديد', 'اكو زبون يريد $type بسبع البور، افتح تكتكي ودز سعرك'); } });
      }, child: const Text('اطلب هسه'))],
    )));
  }
  void _showOffersPage(String orderId, String type) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: Text('أسعار سواق $type'), backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white),
      body: StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(), builder: (c, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        var d = snap.data!.data() as Map<String, dynamic>? ?? {};
        if (d['status'] == 'accepted') return const Center(child: Text('✅ وافقت على السائق، هو في الطريق اليك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)));
        Map offers = (d['offers'] ?? {}) as Map;
        return Column(children: [
          const Padding(padding: EdgeInsets.all(14), child: Text('انتظر السواق يدزون أسعارهم، واختار اللي يناسبك', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          Expanded(child: offers.isEmpty ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 12), Text('⏳ بانتظار أسعار السواق...', style: TextStyle(fontSize: 17))])) : ListView(padding: const EdgeInsets.all(10), children: offers.entries.map((e) {
            Map o = e.value as Map;
            return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${o['name'] ?? 'سائق'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text('$type - ${o['vehicleColor'] ?? ''} - رقم المركبة: ${o['vehicleNumber'] ?? ''}'),
              Text('الكروة: ${o['price']} دينار', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () async {
                  bool ok = false;
                  try { await FirebaseFirestore.instance.runTransaction((tx) async { var ref = FirebaseFirestore.instance.collection('orders').doc(orderId); var s = await tx.get(ref); if (s.data()?['status'] != 'waiting') throw Exception('taken'); tx.update(ref, {'status': 'accepted', 'captainPhone': e.key, 'captainName': o['name'] ?? '', 'fare': o['price']}); }); ok = true; } catch (_) {}
                  if (!ok) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذا الطلب ما عاد متاح'))); return; }
                  sendPush(e.key.toString(), '✅ الزبون وافق على سعرك', 'الزبون وافق على ${o['price']} دينار، روح لموقعه');
                  _seenAccepted.add(orderId);
                  Navigator.pop(context);
                  _showCustomerMap2(orderId);
                }, child: const Text('موافقة'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { FirebaseFirestore.instance.collection('orders').doc(orderId).update({'offers.${e.key}': FieldValue.delete()}); }, child: const Text('رفض'))),
              ]),
            ])));
          }).toList())),
          Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () async { await FirebaseFirestore.instance.collection('orders').doc(orderId).update({'status': 'cancelled', 'cancelledBy': 'customer'}); Navigator.pop(context); }, child: const Text('إلغاء الطلب')))),
        ]);
      }),
    ))));
  }
void _orderTaktak() {
TextEditingController fromCtrl = TextEditingController();
TextEditingController toCtrl = TextEditingController();
showDialog(context: context, builder: (c) { return AlertDialog(title: const Text('🛺 اطلب تكتك - نقل 1000'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: fromCtrl, decoration: const InputDecoration(labelText: 'حدد مكانك')), TextField(controller: toCtrl, decoration: const InputDecoration(labelText: 'الى اين')), const SizedBox(height: 10), const Text('الاجرة: 1000 دينار', style: TextStyle(fontWeight: FontWeight.bold)), const Text('موقعك ينأخذ بالـ GPS من تدوس اطلب', style: TextStyle(fontSize: 12))]), actions: [ElevatedButton(onPressed: () async { if (_sendingOrder) return; if (customerPos == null) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('انتظر يلقط موقعك GPS اول'))); return; }if (fromCtrl.text.trim().isEmpty || toCtrl.text.trim().isEmpty) return; var prefs = await SharedPreferences.getInstance(); String myPhone = prefs.getString('myPhone') ?? ''; if (myPhone.isEmpty) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('يرجى التسجيل كزبون لطلب تكتك'))); tts.setLanguage('ar'); tts.speak('يرجى التسجيل كزبون حتى تتمكن من طلب تكتك'); return; }_sendingOrder = true; double? lat; double? lng;   lat = customerPos?.latitude; lng = customerPos?.longitude;  var ref = await FirebaseFirestore.instance.collection('orders').add({'type': 'نقل', 'from': fromCtrl.text.trim(), 'to': toCtrl.text.trim(), 'fare': 1000, 'customerPhone': myPhone, 'lat': lat, 'lng': lng, 'status': 'waiting', 'createdAt': FieldValue.serverTimestamp()}); _sendingOrder = false;Navigator.pop(c);                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         _seenAccepted.add(ref.id);_showCustomerMap2(ref.id); FirebaseFirestore.instance.collection('captains').get().then((snap) { for (var d in snap.docs) { if (d.data()['approved'] == true) sendPush(d.id, '🛺 طلب تكتك جديد', 'اكو زبون يريد تكتك بسبع البور، افتح تكتكي'); } });ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك للكابتن ✅'))); }, child: const Text('اطلب هسه'))]); });
}
  void sendOrderToCaptain(bool fromMap, {int shopCount = 1})async {
    int fare = 1500 + (shopCount - 1) * 500;
    Map<String, dynamic> order = {
      'shopCount': shopCount,
      'items': selectedSection.isEmpty ? 'طلب عام' : selectedSection,
      'fare': fare,
      'customerPhone': customers.isEmpty ? '07800000000' : customers.last['phone'],
    };
 double? lat; double? lng;lat = customerPos?.latitude; lng = customerPos?.longitude;  order['lat'] = lat; order['lng'] = lng; order['type'] = 'توصيل'; order['status'] = 'waiting';  FirebaseFirestore.instance.collection('orders').add({...order, 'createdAt': FieldValue.serverTimestamp()});  FirebaseFirestore.instance.collection('captains').get().then((snap) { for (var d in snap.docs) { String p = (d.data()['phone'] ?? '').toString(); if (p.isEmpty) p = d.id; if (p.isNotEmpty) sendPush(p, 'طلب جديد', 'اكو طلب جديد بسبع البور، افتح تكتكي'); } }); setState(() => orders.add(order));
 setState(() => orders.add(order));
    showCaptainOrderView(order);
  }

  void showCaptainOrderView(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: const Text('🛒 طلب جديد للكابتن'),
          content: Text(
            'عدد المحلات: ${order['shopCount'] ?? 1}\n'
            'المواد: ${order['items'] ?? ''}\n'
            'الكروه الك: ${order['fare'] ?? 1500}\n\n'
            '📱 رقم الزبون: ${order['customerPhone'] ?? '—'}\n'
            'اتصل بيه من توصل، وسلمه طلب جاهز',
          ),
          actions: [
            ElevatedButton(onPressed: () async { final uri = Uri.parse('tel:${order['customerPhone'] ?? ''}'); try { await launchUrl(uri); } catch (_) {} }, style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: const Text('📞 اتصل بالزبون', style: TextStyle(color: Colors.white))),
            ElevatedButton(onPressed: () => Navigator.pop(c), style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan), child: const Text('✅ اقبل الطلب', style: TextStyle(color: Colors.white))),
          ],
        );
      },
    );
  }

  void applyPenalty(CaptainInfo cap) {
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text('عقوبة - ${cap.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['تنبيه اول مرة ⚠️', 'ايقاف يوم واحد ⛔', 'ايقاف اسبوع ⛔', 'حظر نهائي 🚫'].map((e) => ListTile(title: Text(e), onTap: () { setState(() => cap.penalty = e); Navigator.pop(c); })).toList(),
          ),
        );
      },
    );
  }
  Future<void> openMapPage() async {
    var prefs2 = await SharedPreferences.getInstance();
String? myPhone2 = prefs2.getString('myPhone');
if (myPhone2 != null && myPhone2.isNotEmpty) {
  var qs = await FirebaseFirestore.instance.collection('orders').where('customerPhone', isEqualTo: myPhone2).get();
  var docs = qs.docs.where((d) => d.data()['status'] == 'waiting' || d.data()['status'] == 'accepted' || d.data()['status'] == 'waiting_shop').toList();
  if (docs.isNotEmpty) {
    docs.sort((a, b) { var ta = a.data()['createdAt']; var tb = b.data()['createdAt']; if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta); return 0; });
    if (!mounted) return;
_seenAccepted.add(docs.first.id);    _showCustomerMap2(docs.first.id);
    return;
  }
}
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ماكو طلب حاليا')));
return;
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شغل GPS من تلفونك اول شي')));
      return;
    }
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لازم تسمح للتطبيق يعرف موقعك')));
        return;
      }
    }
    Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    LatLng myPos = LatLng(pos.latitude, pos.longitude);
    LatLng capPos = LatLng(pos.latitude + 0.005, pos.longitude + 0.005);
    setState(() { customerPos = myPos; captainPos = capPos; });
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (c) {
          return Scaffold(
            appBar: AppBar(title: const Text('📍 موقعك وموقع الكابتن - سبع البور')),
            body: Column(
              children: [
                Expanded(
                  child: FlutterMap(
  options: MapOptions(
  initialCenter: myPos,
  initialZoom: 15.0,
),
                    children: [
                      /*TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
                      
*/ TileLayer(urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),PolylineLayer(polylines: [Polyline(points: [myPos, capPos], strokeWidth: 5, color: Colors.blue)]),                        MarkerLayer(markers: [  Marker(point: myPos, width: 50, height: 50, child: const Icon(Icons.location_pin, color: Colors.blue, size: 40)),
                        Marker(point: capPos, width: 50, height: 50, child: const Text('🛺', style: TextStyle(fontSize: 36))),
                      ]),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('📍 موقعك الحقيقي: ${myPos.latitude.toStringAsFixed(4)} , ${myPos.longitude.toStringAsFixed(4)}', style: const TextStyle(fontSize: 13)),
                      const Text('🛺 الكابتن قريب منك - يتحرك وياك لحظة بلحظة', style: TextStyle(fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(
  children: [
    Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.grey), onPressed: () => Navigator.pop(c), child: const Text('اغلاق', style: TextStyle(color: Colors.white, fontSize: 13)))),
    const SizedBox(width: 6),
    Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: () { Navigator.pop(c); showRatingDialog('الكابتن'); }, child: const Text('⚠️ شكوى', style: TextStyle(color: Colors.white, fontSize: 13)))),
  ],
),
                        ],
                      ),),
                    ],
                  ),
                
              
            
          );
        },
      ),
    );
  }

  void showRatingDialog(String name, [String capPhone = '']) {
    int stars = 5;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setSt) => AlertDialog(
        title: Text('قيم الكابتن $name'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('شلون كانت خدمته؟'),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(onTap: () => setSt(() => stars = i + 1), child: Text(i < stars ? '⭐' : '☆', style: const TextStyle(fontSize: 34))))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('تراجع')),
          ElevatedButton(onPressed: () async {
            Navigator.pop(c);
            if (capPhone.isNotEmpty) {
              var ref = FirebaseFirestore.instance.collection('captains').doc(capPhone);
              var snap = await ref.get();
              var d = (snap.data() as Map<String, dynamic>?) ?? {};
              num old = d['rating'] ?? 5.0;
              int cnt = d['ratingCount'] ?? 0;
              double avg = (old * cnt + stars) / (cnt + 1);
              await ref.set({'rating': double.parse(avg.toStringAsFixed(1)), 'ratingCount': cnt + 1}, SetOptions(merge: true));sendPush(adminPhone, 'تقييم كابتن ⭐', 'الكابتن $name ($capPhone) أخذ $stars من 5');
if (stars <= 3) { await FirebaseFirestore.instance.collection('complaints').add({'captainName': name, 'captainPhone': capPhone, 'stars': stars, 'createdAt': FieldValue.serverTimestamp()}); sendPush(adminPhone, '⚠️ شكوى على كابتن', 'الكابتن $name ($capPhone) أخذ $stars من 5'); }
              sendPush(capPhone, 'تقييم جديد ⭐', 'الزبون قيمك $stars من 5');
            }
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('شكرا على تقييمك $stars ⭐')));
          }, child: const Text('ارسال التقييم')),
        ],
      )),
    );
  }
  void showRatingDialogOld(String name) {
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text('قيم $name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('شلون كانت خدمته؟'),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => const Text('⭐', style: TextStyle(fontSize: 28)))),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شكرا على تقييمك ⭐⭐⭐⭐⭐')));
              },
              child:  Text(' ارسال التقييم'),
            ),
          ],
        );
      },
    );
  }
  void _showAdminPanel() {
    TextEditingController pass = TextEditingController();
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: const Text('🔐 دخول الادارة'),
          content: TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة السر')),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(c);
                if (pass.text.trim() == adminPassword) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('👑 الاداره - تكتكي')),
                    body: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('captains').snapshots(), builder: (c, snap) { if (!snap.hasData) return const SizedBox(); return Column(children: snap.data!.docs.map((doc) { var d = doc.data() as Map<String, dynamic>; return Card(child: ListTile(title: Text('${d['approved']==true?'✅ موافق عليه: ':'⏳ كابتن ينتظر: '}${d['name'] ?? ''}'), subtitle: Text(doc.id), onTap: () { var amt = TextEditingController(); showDialog(context: context, builder: (c2) => AlertDialog(title: Text('شحن محفظة - ${d['name'] ?? ''}'), content: TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')), actions: [TextButton(onPressed: () => Navigator.pop(c2), child: const Text('تراجع')), ElevatedButton(onPressed: () { int v = int.tryParse(amt.text.trim()) ?? 0; if (v > 0) { doc.reference.set({'wallet': FieldValue.increment(v)}, SetOptions(merge: true)); sendPush(doc.id, 'تم شحن محفظتك', 'انضاف $v دينار لمحفظتك'); } Navigator.pop(c2); }, child: const Text('شحن'))])); }, trailing: d['approved']==true?ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white), onPressed: () { showDialog(context: context, builder: (c2) => AlertDialog(title: Text('عقوبة - ${d['name'] ?? ''}'), content: Column(mainAxisSize: MainAxisSize.min, children: ['تنبيه اول مرة ⚠️', 'ايقاف ⛔', 'حظر نهائي 🚫', 'الغاء العقوبة ✅'].map((e) => ListTile(title: Text(e), onTap: () { doc.reference.update({'penalty': e == 'الغاء العقوبة ✅' ? '' : e, 'approved': e == 'تنبيه اول مرة ⚠️' || e == 'الغاء العقوبة ✅'}); sendPush(doc.id, 'عقوبة من الادارة', e); Navigator.pop(c2); })).toList()))); }, child: const Text('عقوبة')): Row(mainAxisSize: MainAxisSize.min, children: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), onPressed: () { doc.reference.update({'approved': true}); sendPush(doc.id, 'تمت الموافقة', 'الادارة وافقت عليك، تكدر تستلم طلبات'); }, child: const Text('موافقة')), const SizedBox(width: 6), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { doc.reference.delete(); }, child: const Text('رفض'))]))); }).toList()); }),StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('shops').where('approved', isEqualTo: false).snapshots(), builder: (c, snap) { if (!snap.hasData) return const SizedBox(); return Column(children: snap.data!.docs.map((doc) { var d = doc.data() as Map<String, dynamic>; return Card(child: ListTile(title: Text('⏳ محل ينتظر: ${d['shopName'] ?? d['name'] ?? ''}'), subtitle: Text(doc.id), trailing: Row(mainAxisSize: MainAxisSize.min, children: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), onPressed: () { doc.reference.update({'approved': true}); sendPush(doc.id, 'الموافقة', 'الادارة وافقت عليك، تكدر تضيف بضاعتك'); }, child: const Text('موافقة')), const SizedBox(width: 6), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { doc.reference.delete(); }, child: const Text('رفض'))]))); }).toList()); }),
                     StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('shops').snapshots(), builder: (c, snap) { if (!snap.hasData) return const SizedBox(); return Column(children: snap.data!.docs.map((doc) { var d = doc.data() as Map<String, dynamic>; return Card(child: ListTile(title: Text('${d['approved']==true?'✅ محل موافق عليه: ':'⏳ محل ينتظر: '}${d['name'] ?? ''}'), subtitle: Text('${doc.id} | ${d['section'] ?? ''} | محفظة: ${d['wallet'] ?? 0}'), onTap: () { var amt = TextEditingController(); showDialog(context: context, builder: (c2) => AlertDialog(title: Text('شحن محفظة - ${d['name'] ?? ''}'), content: TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')), actions: [TextButton(onPressed: () => Navigator.pop(c2), child: const Text('تراجع')), ElevatedButton(onPressed: () { int v = int.tryParse(amt.text.trim()) ?? 0; if (v > 0) { doc.reference.set({'wallet': FieldValue.increment(v)}, SetOptions(merge: true)); sendPush(doc.id, 'تم شحن محفظتك', 'انضاف $v دينار لمحفظتك'); } Navigator.pop(c2); }, child: const Text('شحن'))])); }, trailing: d['approved']==true ? null : Row(mainAxisSize: MainAxisSize.min, children: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () { doc.reference.set({'approved': true}, SetOptions(merge: true)); sendPush(doc.id, 'تمت الموافقة', 'محلك صار موافق عليه، تكدر تضيف بضاعتك'); }, child: const Text('موافقة')), const SizedBox(width: 6), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { doc.reference.delete(); }, child: const Text('رفض'))]))); }).toList()); }),   StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('community_ads').where('approved', isEqualTo: false).snapshots(), builder: (c, snap) { if (!snap.hasData) return const SizedBox(); return Column(children: [Card(child: ListTile(title: Text('📢 إعلانات تنتظر الموافقة: ${snap.data!.docs.length}'))), ...snap.data!.docs.map((doc) { var d = doc.data() as Map<String, dynamic>; return Card(child: Column(children: [ListTile(title: Text('⏳ ${d['section'] ?? ''}: ${d['title'] ?? ''}'), subtitle: Text('${d['desc'] ?? ''}\n${d['extra'] ?? ''}\nالسعر: ${d['price'] ?? ''}\n📞 ${d['phone'] ?? ''} ${d['phone2'] ?? ''}')), Row(children: [Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () { doc.reference.update({'approved': true}); sendPush((d['phone'] ?? '').toString(), 'تمت الموافقة', 'إعلانك صار منشور'); }, child: const Text('موافقة'))), const SizedBox(width: 6), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { doc.reference.delete(); }, child: const Text('رفض')))])])); })]); }),
                        StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('community_ads').where('approved', isEqualTo: true).snapshots(), builder: (c, snap) { if (!snap.hasData) return const SizedBox(); return Column(children: [Card(child: ListTile(title: Text('📢 إعلانات منشورة: ${snap.data!.docs.length}'))), ...snap.data!.docs.map((doc) { var d = doc.data() as Map<String, dynamic>; return Card(child: ListTile(title: Text('${d['section'] ?? ''}: ${d['title'] ?? ''}'), subtitle: Text('📞 ${d['phone'] ?? ''}'), trailing: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { showDialog(context: context, builder: (c2) => AlertDialog(title: const Text('حذف الإعلان؟'), content: Text('${d['title'] ?? ''}'), actions: [TextButton(onPressed: () => Navigator.pop(c2), child: const Text('تراجع')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () { doc.reference.delete(); Navigator.pop(c2); }, child: const Text('حذف'))])); }, child: const Text('حذف')))); })]); }),
                        Card(child: ListTile(title: const Text('📞 أضف رقم مهم'), subtitle: const Text('أرقام مهمة للإدارة بس'), onTap: () => _addCommunityAd('أرقام مهمة', admin: true))),
                        Card(child: ListTile(title: const Text('📊 احصائيات'), subtitle: StreamBuilder<QuerySnapshot>(stream:FirebaseFirestore.instance.collection('captains').snapshots(),builder:(c,s)=> Text('زبائن: ${customers.length} | كباتن: ${s.data?.docs.length??0} | طلبات: ${orders.length}')))),
                        Card(child: ListTile(title: const Text('👥 الكباتن'), subtitle: Text(captains.map((e) => e.name).join(' ، ')))),
                        Card(child: ListTile(title: const Text('📦 الطلبات'), subtitle: Text(orders.isEmpty ? 'ماكو طلبات بعد' : orders.map((e) => e['items'].toString()).join(' | ')))),
                        Card(child: ListTile(title: const Text('💰 المحفظة'), subtitle: const Text('اشتراك اسبوعي 5000 | شهري 20000'))),
                        Card(child: ListTile(title: const Text('📞 رقم الادمن'), subtitle: Text(adminPhone))),
                      ],
                    ),
                  )));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('كلمة السر غلط')));
                }
              },
              child: const Text('دخول'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _checkSub() async {
    var prefs = await SharedPreferences.getInstance();
    String cap = prefs.getString('myCaptainPhone') ?? '';
    String shop = prefs.getString('myShopPhone') ?? '';
    if (cap.isEmpty && shop.isEmpty) return;
    var refs = <DocumentReference>[];
    if (cap.isNotEmpty) refs.add(FirebaseFirestore.instance.collection('captains').doc(cap));
    if (shop.isNotEmpty) refs.add(FirebaseFirestore.instance.collection('shops').doc(shop));
    var snap = await refs.first.get();
    var d = (snap.data() as Map<String, dynamic>?) ?? {};
    if (d['subUntil'] is! Timestamp) return;
    DateTime until = (d['subUntil'] as Timestamp).toDate();
    int days = d['subDays'] ?? 7;
    int price = days >= 30 ? 20000 : 5000;
    num bal = d['wallet'] ?? 0;
    bool changed = false;
    while (until.isBefore(DateTime.now()) && bal >= price) { bal -= price; until = until.add(Duration(days: days)); changed = true; }
    bool active = until.isAfter(DateTime.now());
    if (changed) await refs.first.set({'wallet': bal, 'subUntil': Timestamp.fromDate(until), 'subActive': active}, SetOptions(merge: true));
    else if (d['subActive'] != active) await refs.first.set({'subActive': active}, SetOptions(merge: true));
    for (var r in refs.skip(1)) { await r.set({'subUntil': Timestamp.fromDate(until), 'subActive': active}, SetOptions(merge: true)); }
    if (!active && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اشتراكك منتهي، اشحن محفظتك حتى يتجدد')));
  }
  Future<void> _paySub(int price, int days) async {
        int nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs - _lastPaySub < 3000) return;
    _lastPaySub = nowMs;
    var prefs = await SharedPreferences.getInstance();
    String cap = prefs.getString('myCaptainPhone') ?? '';
    String shop = prefs.getString('myShopPhone') ?? '';
    if (cap.isEmpty && shop.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل كابتن او محل اول'))); return; }
    var refs = <DocumentReference>[];
    if (cap.isNotEmpty) refs.add(FirebaseFirestore.instance.collection('captains').doc(cap));
    if (shop.isNotEmpty) refs.add(FirebaseFirestore.instance.collection('shops').doc(shop));
    var snap = await refs.first.get();
    var d = (snap.data() as Map<String, dynamic>?) ?? {};
    num bal = d['wallet'] ?? 0;
        if (bal < price) { await tts.setLanguage('ar'); await tts.speak('رصيدك لا يكفي، رصيدك $bal دينار'); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('رصيدك $bal ما يكفي، اشحن اول'))); return; }
    DateTime until = DateTime.now();
    if (d['subUntil'] is Timestamp && (d['subUntil'] as Timestamp).toDate().isAfter(until)) until = (d['subUntil'] as Timestamp).toDate();
    until = until.add(Duration(days: days));
    await refs.first.set({'wallet': FieldValue.increment(-price), 'subUntil': Timestamp.fromDate(until), 'subDays': days, 'subActive': true}, SetOptions(merge: true));
    for (var r in refs.skip(1)) { await r.set({'subUntil': Timestamp.fromDate(until), 'subDays': days, 'subActive': true}, SetOptions(merge: true)); }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الاشتراك، ينتهي ${until.day}/${until.month}/${until.year}')));
  }
  void _showWalletPage() async { var prefs = await SharedPreferences.getInstance(); String phone = prefs.getString('myCaptainPhone') ?? '';String coll = (prefs.getString('myCaptainPhone') ?? '').isNotEmpty ? 'captains' : 'shops'; if (phone.isEmpty) phone = prefs.getString('myShopPhone') ?? '';  if (!mounted) return; 
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: const Text('💰 محفظتي'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamBuilder<DocumentSnapshot>(stream: FirebaseFirestore.instance.collection(coll).doc(phone.isEmpty ? 'x' : phone).snapshots(), builder: (c, snap) { var d = snap.data?.data() as Map<String, dynamic>? ?? {}; return Text('رصيدك: ${d['wallet'] ?? 0} دينار', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)); }),
              const SizedBox(height: 10),
              
              const Text('شحن عبر زين كاش / ماستر كارد'),
                const Text('للشحن تواصل واتساب: 07819806494', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 10),
              const Text('اشتراك اسبوعي 5000 | شهري 20000', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10), Row(mainAxisAlignment: MainAxisAlignment.center, children: [ElevatedButton(onPressed: () => _paySub(5000, 7), child: const Text('اسبوعي 5000')), const SizedBox(width: 8), ElevatedButton(onPressed: () => _paySub(20000, 30), child: const Text('شهري 20000'))]),    ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async { final uri = Uri.parse('https://wa.me/9647819809464'); try { await launchUrl(uri); } catch (_) {} },
              child: const Text('شحن واتساب'),
            ),
          ],
        );
      },
    );
  }
void _showShopInbox() async {
var prefs = await SharedPreferences.getInstance();
String me = prefs.getString('myShopPhone') ?? '';
if (!mounted) return;
if (me.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل محل اول شي'))); return; }
Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(
appBar: AppBar(title: const Text('💬 رسائلي')),
body: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('shopChats').where('phones', arrayContains: me).snapshots(), builder: (c, snap) {
if (!snap.hasData) return const Center(child: CircularProgressIndicator());
var docs = snap.data!.docs;
if (docs.isEmpty) return const Center(child: Text('ماكو رسائل بعد'));
return ListView.builder(itemCount: docs.length, itemBuilder: (c, i) {
var d = docs[i].data() as Map<String, dynamic>;
var phones = List<String>.from(d['phones'] ?? []);
String other = phones.firstWhere((p) => p != me, orElse: () => '');
return Card(child: ListTile(leading: const Icon(Icons.person, color: Colors.blue), title: Text(other), subtitle: Text((d['last'] ?? '').toString()), trailing: const Icon(Icons.chat, color: Colors.green), onTap: () => _showShopChat(other, other, true)));
});
}),
)));
}void _showShopChat(String withName, String withPhone, [bool asShop = false]) async {
var prefs = await SharedPreferences.getInstance();
String shopMe = prefs.getString('myShopPhone') ?? '';
if (!asShop && shopMe.isNotEmpty && shopMe == withPhone) { _showShopInbox(); return; }
String me = asShop ? shopMe : (prefs.getString('myPhone') ?? '');
  String myName = asShop ? (prefs.getString('myShopName') ?? 'المحل') : (prefs.getString('myName') ?? 'زبون');
if (!mounted) return;
if (me.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل زبون اول شي'))); return; }
var ids = [me, withPhone]..sort();
String chatId = ids.join('_');
TextEditingController msg = TextEditingController();
Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(backgroundColor: const Color(0xFF0B141A), appBar: AppBar(backgroundColor: const Color(0xFF1F2C34), foregroundColor: Colors.white, title: Text('💬 $withName'), actions: [IconButton(icon: const Icon(Icons.call, color: Colors.green), onPressed: () => _showCall(me, myName, withPhone, withName, true))]),
body: Column(children: [
Expanded(child: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('shopChats').doc(chatId).collection('messages').orderBy('time').snapshots(), builder: (c, snap) {
if (!snap.hasData) return const Center(child: CircularProgressIndicator());
var docs = snap.data!.docs;
if (docs.isEmpty) return const Center(child: Text('ماكو رسائل بعد، اكتب اول رسالة', style: TextStyle(color: Colors.white)));
return ListView.builder(padding: const EdgeInsets.all(10), itemCount: docs.length, itemBuilder: (c, i) {
var m = docs[i].data() as Map<String, dynamic>;
bool mine = m['sender'] == me;
return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: const EdgeInsets.symmetric(vertical: 3), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: mine ? const Color(0xFF005C4B) : const Color(0xFF202C33), borderRadius: BorderRadius.circular(14)), child: Text((m['text'] ?? '').toString(), style: const TextStyle(fontSize: 16, color: Colors.white))));
});
})),
Row(children: [
Expanded(child: TextField(controller: msg, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(filled: true, fillColor: Color(0xFF202C33), hintStyle: TextStyle(color: Colors.white54), hintText: 'اكتب رسالتك هنا', border: OutlineInputBorder()))),
IconButton(onPressed: () async {
String t = msg.text.trim();
if (t.isEmpty) return;
msg.clear();
await FirebaseFirestore.instance.collection('shopChats').doc(chatId).set({'phones': [me, withPhone], 'last': t, 'time': FieldValue.serverTimestamp()}, SetOptions(merge: true));await FirebaseFirestore.instance.collection('shopChats').doc(chatId).collection('messages').add({'text': t, 'sender': me, 'time': FieldValue.serverTimestamp()});
sendPush(withPhone, '💬 رسالة جديدة', t);
}, icon: const Icon(Icons.send, color: Colors.blue, size: 30)),
]),
]),
)));
} void _showShopOrders(String shopPhone) {
  showDialog(
    context: context,
    builder: (c) {
      return AlertDialog(
        title: const Text('🧾 طلبات المحل'),
        content: SizedBox(
          width: double.maxFinite,
          height: 420,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .where('status', isEqualTo: 'waiting_shop')
                .snapshots(),
            builder: (c, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              var docs = snap.data!.docs.where((doc) {
                var d = doc.data() as Map<String, dynamic>;
                          var phones = (d['shopPhones'] as List?) ?? [];
          return phones.map((e) => '$e').contains(shopPhone) ||
              '${d['shopPhone'] ?? ''}' == shopPhone;
          
              }).toList();
         for (var doc in docs) { var dd = doc.data() as Map<String, dynamic>; var ts = dd['createdAt']; if (ts is Timestamp && DateTime.now().difference(ts.toDate()).inMinutes >= 15) { doc.reference.update({'status': 'cancelled_shop_timeout'}).then((_) => sendPush('${dd['customerPhone'] ?? ''}', '⌛ انلغى طلبك', 'المحل ما رد خلال 15 دقيقة، حاول من محل ثاني')); } } docs = docs.where((doc) { var ts = (doc.data() as Map<String, dynamic>)['createdAt']; return !(ts is Timestamp && DateTime.now().difference(ts.toDate()).inMinutes >= 15); }).toList();      if (docs.isEmpty) {
                return const Center(child: Text('ماكو طلبات جديدة'));
              }
              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (c, i) {
                  var d = docs[i].data() as Map<String, dynamic>;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('👤 ${d['customerName'] ?? d['custName'] ?? 'زبون'}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('📱 ${d['customerPhone'] ?? d['custPhone'] ?? ''}'),
                          const SizedBox(height: 6),
                          Text('${d['items'] ?? d['order'] ?? d['details'] ?? ''}'),
                          const SizedBox(height: 6),
                          Text('💰 المجموع: ${d['total'] ?? ''} دينار',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue),
                                  onPressed: () async {var sd = await FirebaseFirestore.instance.collection('shops').doc(shopPhone).get(); var su = sd.data()?['subUntil']; if (!(su is Timestamp && su.toDate().isAfter(DateTime.now()))) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اشتراك المحل منتهي، اشحن المحفظة وفعل الاشتراك اول'))); return; } 
                                    var phones = (d['shopPhones'] as List?)?.map((e) => '$e').toList() ?? [];
var approved = (d['approvedShops'] as List?)?.map((e) => '$e').toList() ?? [];
if (!approved.contains(shopPhone)) approved.add(shopPhone);
bool allApproved = phones.isEmpty || phones.every(approved.contains);
await docs[i].reference.update({'approvedShops': approved, if (allApproved) 'status': 'waiting'});
                                      
                              
                                    sendPush(
                                        '${d['customerPhone'] ?? d['custPhone'] ?? ''}',
                                        '✅ المحل وافق على طلبك',
                                        'جاري البحث عن كابتن');                        if (allApproved) {  var caps = await FirebaseFirestore.instance
                              .collection('captains')
                              .get();
                          for (var cap in caps.docs) {
                            var cd = cap.data();
                            if (cd['approved'] == true) {
                              sendPush(
                                  '${cd['phone'] ?? cd['capPhone'] ?? ''}',
                                  '🛒 طلب توصيل جديد',
                                  'طلب محل جاهز، افتح التطبيق');
                            }
                          }}
                                  },
                                  child: const Text('✅ موافقة',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red),
                                  onPressed: () async {
                                    await docs[i].reference.update({
                                      'status': 'rejected_by_shop',
                                    });
                                    sendPush(
                                        '${d['customerPhone'] ?? d['custPhone'] ?? ''}',
                                        '❌ المحل رفض الطلب',
                                        'حاول من محل ثاني');
                                  },
                                  child: const Text('❌ رفض',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إغلاق'),
          ),
        ],
      );
    },
  );
}void _showCall(String myPhone, String myName, String otherPhone,
    String otherName, bool isCaller) async {
  var ids = [myPhone, otherPhone]..sort();
  var callId = ids.join('_');
  var ref = FirebaseFirestore.instance.collection('calls').doc(callId);
  var pc = await createPeerConnection({
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'}
    ]
  });
  var stream = await navigator.mediaDevices
      .getUserMedia({'audio': true, 'video': false});
  for (var t in stream.getAudioTracks()) {
    await pc.addTrack(t, stream);
  }
  await Helper.setSpeakerphoneOn(true);
  pc.onIceCandidate = (c) {
    if (c.candidate != null) {
      ref.collection('candidates').add({
        'from': myPhone,
        'candidate': c.candidate,
        'sdpMid': c.sdpMid,
        'sdpMLineIndex': c.sdpMLineIndex,
      });
    }
  };
  var subs = [];
  subs.add(ref.collection('candidates').snapshots().listen((s) async {
    for (var ch in s.docChanges) {
      if (ch.type == DocumentChangeType.added) {
        var d = ch.doc.data() as Map<String, dynamic>;
        if (d['from'] != myPhone) {
          try {
            await pc.addCandidate(RTCIceCandidate(
                d['candidate'], d['sdpMid'], d['sdpMLineIndex']));
          } catch (_) {}
        }
      }
    }
  }));
  if (isCaller) {
    var offer = await pc.createOffer();
    await pc.setLocalDescription(offer);
    await ref.set({
      'caller': myPhone,
      'callerName': myName,
      'callee': otherPhone,
      'status': 'ringing',
      'offer': {'sdp': offer.sdp, 'type': offer.type},
      'time': FieldValue.serverTimestamp(),
    });
    sendPush(otherPhone, '📞 اتصال من $myName', 'افتح التطبيق للرد');
    subs.add(ref.snapshots().listen((s) async {
      var d = s.data();
      if (d != null && d['answer'] != null) {
        var desc = await pc.getRemoteDescription();
        if (desc == null) {
          await pc.setRemoteDescription(
              RTCSessionDescription(d['answer']['sdp'], d['answer']['type']));
        }
      }
    }));
  } else {
    var snap = await ref.get();
    var d = snap.data() as Map<String, dynamic>;
    await pc.setRemoteDescription(
        RTCSessionDescription(d['offer']['sdp'], d['offer']['type']));
    var answer = await pc.createAnswer();
    await pc.setLocalDescription(answer);
    await ref.update({
      'status': 'answered',
      'answer': {'sdp': answer.sdp, 'type': answer.type},
    });
  }
  if (!mounted) return;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (c) {
      return AlertDialog(
        title: Text('📞 $otherName'),
        content: Text(isCaller ? 'جاري الاتصال...' : 'متصل هسه'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              for (var s in subs) {
                await s.cancel();
              }
              for (var t in stream.getTracks()) {
                await t.stop();
              }
              await stream.dispose();
              await pc.close();
              await ref.update({'status': 'ended'});
              if (mounted) Navigator.pop(c);
            },
            child: const Text('🔴 إنهاء',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    },
  );
}
void _listenCalls(String myPhone, String myName) {
  bool showing = false;
  FirebaseFirestore.instance
      .collection('calls')
      .where('callee', isEqualTo: myPhone)
      
      .snapshots()
      .listen((snap) {
          var ringing =
          snap.docs.where((e) => e.data()['status'] == 'ringing').toList();
      if (ringing.isEmpty || showing || !mounted) return;
      var callDoc = ringing.first;
      var d = callDoc.data();
    showing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) {
        return AlertDialog(
          title: Text('📞 اتصال من ${d['callerName'] ?? ''}'),
          content: const Text('يتصل بيك هسه داخل التطبيق'),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                Navigator.pop(c);
                showing = false;
                _showCall(myPhone, myName, '${d['caller']}',
                    '${d['callerName'] ?? ''}', false);
              },
              child: const Text('✅ رد',
                  style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await callDoc.reference
                    .update({'status': 'rejected'});
                showing = false;
                if (mounted) Navigator.pop(c);
              },
              child: const Text('❌ رفض',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  });
}



  Future<void> _addProduct(String shopName) async {
    TextEditingController name = TextEditingController();
    TextEditingController price = 
      TextEditingController();
    TextEditingController variant = TextEditingController();
TextEditingController qty = TextEditingController();
String vLabel = shopName.contains('صيدل') ? 'الجرعة' : shopName.contains('بقال') || shopName.contains('خضار') || shopName.contains('لحوم') ? 'الوزن بالكيلو' : shopName.contains('ملابس') || shopName.contains('احذية') || shopName.contains('أحذية') ? 'المقاس' : 'العدد / النوع';
    String img = '';
    String vid = '';
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            return AlertDialog(
              title: Text('اضافة بضاعة - $shopName'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم البضاعة')),
                    TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر - من يمك انت')),
                    TextField(controller: variant, decoration: InputDecoration(labelText: vLabel)),
TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية الموجودة')),
                    const SizedBox(height: 10),
                    Text(img.isEmpty ? '⚠️ لازم صورة للبضاعة' : '✅ تم اختيار صورة'),
        ElevatedButton(onPressed: () async { final XFile? f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 400, imageQuality: 60); if (f != null) { var bytes = await f.readAsBytes(); setD(() => img = base64Encode(bytes)); } }, child: const Text('📸 اختار صورة')),            
                    const SizedBox(height: 8),
                    Text(vid.isEmpty ? '⚠️ لازم فيديو للبضاعة' : '✅ تم اختيار فيديو'),
                    ElevatedButton(onPressed: () async { final XFile? f = await ImagePicker().pickVideo(source: ImageSource.gallery); if (f != null) setD(() => vid = f.path); }, child: const Text('🎥 اختار فيديو')),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () async {
        
   if (img.isEmpty ) {                  
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لازم صورة + فيديو للبضاعة')));
                      return;
                    }
                  Navigator.pop(c); //  setState(() => products.add(Product(name: name.text.trim(), price: price.text.trim(), image: img, video: vid, shop: shopName, quantity: qty.text.trim(), variant: variant.text.trim())));
var prefs = await SharedPreferences.getInstance(); String myPhone = prefs.getString('myShopPhone') ?? ''; String myName = prefs.getString('myShopName') ?? '';
setState(() => products.add(Product(name: name.text.trim(), price: price.text.trim(), image: img, video: vid, shop: myPhone, quantity: qty.text.trim(), category: shopName, variant: variant.text.trim())));
FirebaseFirestore.instance.collection('products').add({'name': name.text.trim(), 'price': price.text.trim(), 'image': img, 'video': '', 'shop': myPhone, 'shopName': myName, 'category': shopName, 'quantity': qty.text.trim(), 'variant': variant.text.trim(), 'createdAt': FieldValue.serverTimestamp()});              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم اضافة البضاعة ✅'))); tts.setLanguage('ar'); tts.speak('تمت إضافة البضاعة بنجاح');
                  },
                  child: const Text('اضافة'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _showSectionPage(String sectionName) {
  setState(() => selectedSection = sectionName);
  Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
    appBar: AppBar(title: Text(sectionName)),
    body: Column(children: [
      Padding(padding: const EdgeInsets.all(10), child: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _checkShopThenAdd(sectionName), child: const Text('➕ اضف بضاعتك')))),
      Expanded(child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('shops').where('section', isEqualTo: sectionName).where('approved', isEqualTo: true).snapshots(),
        builder: (c, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          var docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('ماكو محلات بعد بهذا القسم\nصاحب المحل يسجل من زر اضف بضاعتك', textAlign: TextAlign.center));
          return ListView.builder(itemCount: docs.length, itemBuilder: (c, i) {
            var m = docs[i].data() as Map<String, dynamic>;
            String name = (m['name'] ?? '').toString();
            String phone = (m['phone'] ?? docs[i].id).toString();
            String address = (m['address'] ?? '').toString();
            return Card(child: ListTile(
              leading: const Icon(Icons.store, size: 40),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text('$address\n📞 $phone'),
              isThreeLine: true,
              trailing: sectionName.contains('حلاق') ? ElevatedButton(onPressed: () => _bookBarber(name, phone), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white), child: const Text('احجز')) : const Icon(Icons.arrow_forward_ios),
              onTap: () => _showShopPage(sectionName, name, phone, address),
            ));
          });
        },
      )),
    ]),
  )));
}

void _bookBarber(String shopName, String shopPhone) async {
  var prefs = await SharedPreferences.getInstance();
  String myPhone = prefs.getString('myPhone') ?? '';
  String myName = prefs.getString('myName') ?? 'زبون';
  if (!mounted) return;
  if (myPhone.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل زبون اول شي حتى تحجز'))); return; }
  var now = DateTime.now();
  var day = await showDatePicker(context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 14)));
  if (day == null || !mounted) return;
  var tm = await showTimePicker(context: context, initialTime: TimeOfDay.now());
  if (tm == null || !mounted) return;
  String date = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
  String time = '${tm.hour.toString().padLeft(2, '0')}:${tm.minute.toString().padLeft(2, '0')}';
  await FirebaseFirestore.instance.collection('bookings').add({'shopPhone': shopPhone, 'shopName': shopName, 'customerPhone': myPhone, 'customerName': myName, 'date': date, 'time': time, 'status': 'pending', 'createdAt': FieldValue.serverTimestamp()});
  sendPush(shopPhone, '✂️ حجز حلاقة جديد', '$myName حجز يوم $date ساعة $time');
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('انرسل حجزك لـ $shopName يوم $date ساعة $time، انتظر موافقته')));
}
void _showBookings() async {
  var prefs = await SharedPreferences.getInstance();
  String shopMe = prefs.getString('myShopPhone') ?? '';
  String custMe = prefs.getString('myPhone') ?? '';
  if (!mounted) return;
  if (shopMe.isEmpty && custMe.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل اول شي'))); return; }
  bool asShop = shopMe.isNotEmpty;
  Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(
    appBar: AppBar(title: const Text('✂️ حجوزات الحلاقة')),
    body: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('bookings').where(asShop ? 'shopPhone' : 'customerPhone', isEqualTo: asShop ? shopMe : custMe).snapshots(),
      builder: (c, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        var docs = snap.data!.docs.toList();
        if (docs.isEmpty) return const Center(child: Text('ماكو حجوزات بعد'));
        return ListView.builder(itemCount: docs.length, itemBuilder: (c, i) {
          var d = docs[i].data() as Map<String, dynamic>;
          String st = (d['status'] ?? 'pending').toString();
          String stTxt = st == 'approved' ? '✅ موافق' : st == 'rejected' ? '❌ مرفوض' : '⏳ بانتظار الموافقة';
          return Card(child: ListTile(
            leading: const Icon(Icons.content_cut, color: Color(0xFF4B0F8F), size: 36),
            title: Text(asShop ? '${d['customerName']} - ${d['customerPhone']}' : '${d['shopName']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('📅 ${d['date']}  🕐 ${d['time']}\n$stTxt'),
            isThreeLine: true,
            trailing: (asShop && st == 'pending') ? Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.check_circle, color: Colors.green, size: 32), onPressed: () { docs[i].reference.update({'status': 'approved'}); sendPush((d['customerPhone'] ?? '').toString(), '✅ الحلاق وافق على حجزك', 'يوم ${d['date']} ساعة ${d['time']}'); }),
              IconButton(icon: const Icon(Icons.cancel, color: Colors.red, size: 32), onPressed: () { docs[i].reference.update({'status': 'rejected'}); sendPush((d['customerPhone'] ?? '').toString(), '❌ الحلاق رفض الحجز', 'اختار وقت ثاني'); }),
            ]) : null,
          ));
        });
      },
    ),
  )));
}

void _offerPrice(String item, String askPrice, String shopName, String shopPhone) async {
  var prefs = await SharedPreferences.getInstance();
  String myPhone = prefs.getString('myPhone') ?? '';
  String myName = prefs.getString('myName') ?? 'زبون';
  if (!mounted) return;
  if (myPhone.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل زبون اول شي حتى تعرض سعر'))); return; }
  if (myPhone == shopPhone) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذا غرضك، ما تكدر تعرض سعر على نفسك'))); return; }
  TextEditingController ctrl = TextEditingController();
  showDialog(context: context, builder: (c) => AlertDialog(
    title: Text('💰 اعرض سعر على $item'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('السعر المطلوب: $askPrice دينار'),
      const SizedBox(height: 10),
      TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعرك بالدينار', border: OutlineInputBorder())),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: const Text('تراجع')),
      ElevatedButton(onPressed: () async {
        String offer = ctrl.text.trim();
        if (offer.isEmpty) return;
        await FirebaseFirestore.instance.collection('offers').add({'item': item, 'askPrice': askPrice, 'offer': offer, 'shopPhone': shopPhone, 'shopName': shopName, 'customerPhone': myPhone, 'customerName': myName, 'status': 'pending', 'createdAt': FieldValue.serverTimestamp()});
        sendPush(shopPhone, '💰 عرض سعر جديد', '$myName عرض $offer دينار على $item');
        if (c.mounted) Navigator.pop(c);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('انرسل عرضك $offer دينار، انتظر رد البائع')));
      }, child: const Text('ارسل العرض')),
    ],
  ));
}
void _showOffers() async {
  var prefs = await SharedPreferences.getInstance();
  String shopMe = prefs.getString('myShopPhone') ?? '';
  String custMe = prefs.getString('myPhone') ?? '';
  if (!mounted) return;
  if (shopMe.isEmpty && custMe.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل اول شي'))); return; }
  bool asShop = shopMe.isNotEmpty;
  Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(
    appBar: AppBar(title: const Text('💰 عروض المزادات')),
    body: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('offers').where(asShop ? 'shopPhone' : 'customerPhone', isEqualTo: asShop ? shopMe : custMe).snapshots(),
      builder: (c, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        var docs = snap.data!.docs.toList();
        if (docs.isEmpty) return const Center(child: Text('ماكو عروض بعد'));
        return ListView.builder(itemCount: docs.length, itemBuilder: (c, i) {
          var d = docs[i].data() as Map<String, dynamic>;
          String st = (d['status'] ?? 'pending').toString();
          String stTxt = st == 'approved' ? '✅ البائع وافق' : st == 'rejected' ? '❌ البائع رفض' : '⏳ بانتظار رد البائع';
          return Card(child: ListTile(
            leading: const Icon(Icons.gavel, color: Color(0xFF4B0F8F), size: 36),
            title: Text('${d['item']} - عرض ${d['offer']} دينار', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(asShop ? 'من ${d['customerName']} - ${d['customerPhone']}\nالمطلوب ${d['askPrice']} دينار\n$stTxt' : 'عند ${d['shopName']}\nالمطلوب ${d['askPrice']} دينار\n$stTxt'),
            isThreeLine: true,
            trailing: (asShop && st == 'pending') ? Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.check_circle, color: Colors.green, size: 32), onPressed: () { docs[i].reference.update({'status': 'approved'}); sendPush((d['customerPhone'] ?? '').toString(), '✅ البائع وافق على عرضك', '${d['item']} بـ ${d['offer']} دينار'); }),
              IconButton(icon: const Icon(Icons.cancel, color: Colors.red, size: 32), onPressed: () { docs[i].reference.update({'status': 'rejected'}); sendPush((d['customerPhone'] ?? '').toString(), '❌ البائع رفض عرضك', '${d['item']}، اعرض سعر ثاني'); }),
            ]) : null,
          ));
        });
      },
    ),
  )));
}
void _showCart() async {
var prefs0 = await SharedPreferences.getInstance();
TextEditingController addrCtrl = TextEditingController(text: prefs0.getString('myAddress') ?? '');
showDialog(context: context, builder: (c) => StatefulBuilder(builder: (c, setSt) {
int total = cart.fold<int>(0, (s, e) => s + (e['price'] as int) * (e['count'] as int));
int shops = cart.map((e) => e['shop']).toSet().length;
int fare = shops == 0 ? 0 : 1000 + (shops - 1) * 500;
return AlertDialog(title: const Text('🛒 السلة'), content: SizedBox(width: double.maxFinite, child: cart.isEmpty ? const Text('السلة فارغة') : SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
for (var e in cart) Row(children: [Expanded(child: Text('${e['name']}\n${e['section'].toString().contains('صيدل') ? 'الجرعة' : 'النوع'}: ${e['variant']}\n${e['price']} دينار × ${e['count']}')), IconButton(onPressed: () { setSt(() { e['count'] = (e['count'] as int) - 1; if (e['count'] < 1) cart.remove(e); }); }, icon: const Icon(Icons.remove_circle)), IconButton(onPressed: () { setSt(() => e['count'] = (e['count'] as int) + 1); }, icon: const Icon(Icons.add_circle))]),
const Divider(),
  TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'عنوانك بالتفصيل - المنطقة والشارع واقرب نقطة دالة')),
Text('المجموع: $total دينار'),
Text('التوصيل: $fare دينار'),
Text('الكلي: ${total + fare} دينار', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
]))),
actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('تراجع')), if (cart.isNotEmpty) ElevatedButton(onPressed: () async {
var prefs = await SharedPreferences.getInstance();
String myPhone = prefs.getString('myPhone') ?? '';
if (myPhone.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى التسجيل كزبون للتسوق'))); await tts.setLanguage('ar'); await tts.speak('يرجى التسجيل كزبون حتى تتمكن من التسوق'); return; }
String items = cart.map((e) => '${e['name']} (${e['section'].toString().contains('صيدل') ? 'الجرعة' : 'النوع'}: ${e['variant']}) × ${e['count']}').join('، ');
  if (addrCtrl.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب عنوانك بالتفصيل اول شي'))); return; }
await prefs.setString('myAddress', addrCtrl.text.trim());
var shopDoc = await FirebaseFirestore.instance.collection('shops').doc(cart.first['shop'].toString()).get();
var shopData = shopDoc.data() ?? {};
if (DateTime.now().millisecondsSinceEpoch - lastCartAt < 15000) return; lastCartAt = DateTime.now().millisecondsSinceEpoch; await FirebaseFirestore.instance.collection('orders').add({'type': 'توصيل', 'status': 'waiting_shop', 'items': items, 'cartItems': cart, 'total': total, 'fare': fare, 'customerPhone': myPhone, 'customerName': prefs.getString('myName') ?? 'زبون', 'shopPhones': cart.map((e) => e['shop']).toSet().toList(), 'shopName': cart.first['shopName'], 'lat': customerPos?.latitude, 'lng': customerPos?.longitude, 'from': '${cart.first['shopName']} - ${shopData['address'] ?? ''}', 'to': addrCtrl.text.trim(), 'customerAddress': addrCtrl.text.trim(), 'shopAddress': shopData['address'] ?? '', 'shopLat': shopData['shopLat'], 'shopLng': shopData['shopLng'], 'createdAt': FieldValue.serverTimestamp()});
for (var ph in cart.map((e) => e['shop'].toString()).toSet()) { sendPush(ph, '🛒 طلب جديد من السلة', items); }
cart.clear();
if (c.mounted) Navigator.pop(c);
if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك للمحل ✅')));
}, child: const Text('إتمام الطلب'))]);
}));
}
void _showShopPage(String sectionName, String name, String phone, String address) async {
  var prefs0 = await SharedPreferences.getInstance();
  bool isOwner = prefs0.getString('myShopPhone_$sectionName') == phone || (prefs0.getString('myShopPhone') == phone && prefs0.getString('myShopSection') == sectionName); if (isOwner) { await prefs0.setString('myShopPhone', phone); await prefs0.setString('myShopSection', sectionName); await prefs0.setString('myShopName', name); await prefs0.setString('myShopAddress', address); }
  if (!mounted) return;
  var list = products.where((p) => p.shop == phone && p.category == sectionName).toList();
  String vLabel = sectionName.contains('صيدل') ? 'الجرعة' : sectionName.contains('بقال') || sectionName.contains('مخضر') ? 'الوزن بالكيلو' : sectionName.contains('ملابس') ? 'المقاس' : 'النوع';
  Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
    appBar: AppBar(title: Text(name)),
    body: Column(children: [
      Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        Text('📍 $address'),
        Text('📞 $phone', style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
           ElevatedButton(onPressed: () => _showShopChat(name, phone), child: const Text('💬 محادثة داخل المحل')),
        if (isOwner) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () => _showShopOrders(phone), child: const Text('🧾 طلبات المحل')),        if (isOwner) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white), onPressed: () async {
          try {
            if (!await Geolocator.isLocationServiceEnabled()) {
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شغل GPS من تلفونك اول شي')));
              return;
            }
            var perm = await Geolocator.requestPermission();
            if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لازم تسمح للتطبيق يعرف موقعك')));
              return;
            }
            Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
            await FirebaseFirestore.instance.collection('shops').doc(phone).set({'shopLat': pos.latitude, 'shopLng': pos.longitude}, SetOptions(merge: true));
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('تم حفظ موقع المحل ✅')));
          } catch (e) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('ما انحفظ الموقع، حاول مرة ثانية')));
          }
        }, child: const Text('📍 حدد موقع المحل')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), onPressed: () async { var prefs = await SharedPreferences.getInstance(); String p = prefs.getString('myPhone') ?? prefs.getString('myCaptainPhone') ?? ''; String n = prefs.getString('myName') ?? prefs.getString('myCaptainName') ?? 'زبون'; if (p.isNotEmpty) _showCall(p, n, phone, name, true); }, child: const Text('📞 اتصال بالمحل')), 
 ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white), onPressed: () => _showCart(), child: const Text('🛒 السلة')),               ElevatedButton(onPressed: () => launchUrl(Uri.parse('tel:$phone')), child:Text('📞 اتصل برقم ${sectionName.contains('صيدل') ? 'الصيدليه' : sectionName.contains('مزاد') ? 'المزادات' : sectionName.contains('بقال') ? 'البقاله' : sectionName.replaceAll('قسم ', '').split('/').first.trim()} ')),
      ])),
      Expanded(child: list.isEmpty
        ? const Center(child: Text('ماكو بضاعة بعد بهذا المحل'))
        : GridView.builder(padding: const EdgeInsets.all(10), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.75), itemCount: list.length, itemBuilder: (c, i) {
            return Card(child: Column(children: [
              Expanded(child: list[i].image.isEmpty ? const Icon(Icons.image, size: 60) : (list[i].image.startsWith('http') ? Image.network(list[i].image, fit: BoxFit.cover, width: double.infinity) : Image.memory(base64Decode(list[i].image), fit: BoxFit.cover, width: double.infinity, errorBuilder: (c, e, s) => const Icon(Icons.image, size: 60)))),
              Text(list[i].name, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${list[i].price} دينار'),
              Text('$vLabel: ${list[i].variant} | الكمية: ${list[i].quantity}'),
              if (sectionName.contains('مزاد')) ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white), onPressed: () => _offerPrice(list[i].name, list[i].price, name, phone), child: const Text('💰 اعرض سعر')),
              if (!sectionName.contains('مزاد')) ElevatedButton(onPressed: () { var ex = cart.where((e) => e['name'] == list[i].name && e['shop'] == phone && e['variant'] == list[i].variant).toList(); if (ex.isNotEmpty) { ex.first['count'] = (ex.first['count'] as int) + 1; } else { cart.add({'name': list[i].name, 'price': int.tryParse(list[i].price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0, 'count': 1, 'variant': list[i].variant, 'shop': phone, 'shopName': name, 'section': sectionName}); } tts.setLanguage('ar'); tts.speak('تم إضافة ${list[i].name} الى سلة التسوق'); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('انضاف ${list[i].name} للسلة 🛒'))); }, child: const Text('+ اضافة')),
            ]));
          })),
    ]),
  )));
}
  Future<void> _showCaptainCard() async {
    var prefs = await SharedPreferences.getInstance();
    String phone = prefs.getString('myCaptainPhone') ?? '';
    if (!mounted) return;
    if (phone.isEmpty) {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: const Text('🪪 بطاقة الكابتن'),
        content: const Text('انت مو مسجل كابتن بعد بهذا الجهاز'),
        actions: [ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('تمام'))],
      ));
      return;
    }
    var doc = await FirebaseFirestore.instance.collection('captains').doc(phone).get();
    if (!mounted) return;
    if (!doc.exists) {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: const Text('🪪 بطاقة الكابتن'),
        content: const Text('تسجيلك ما موجود، سجل كابتن من جديد'),
        actions: [ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('تمام'))],
      ));
      return;
    }
    var d = doc.data() ?? {};
    String name = (d['name'] ?? '').toString();
    bool approved = d['approved'] == true;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('كابتنك - $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 40, child: Text('🧔', style: TextStyle(fontSize: 40))),
            const SizedBox(height: 8),
            Text(approved ? '✅ موافق عليك من الادارة' : '⏳ بانتظار موافقة الادارة',
                style: TextStyle(color: approved ? Colors.green : Colors.orange, fontWeight: FontWeight.bold)),
            Text('الاسم: $name'),
            Text('المركبة: ${d['vehicleType'] ?? ''} - ${d['vehicleColor'] ?? ''}'),
            Text('رقم المركبة: ${d['vehicleNumber'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('الهاتف: $phone'),
                     if ((d['penalty'] ?? '').toString().isNotEmpty) Text('العقوبة: ${d['penalty']}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),   Text('التقييم: ⭐ ${d['rating'] ?? 5.0}'),
          ],
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('تمام')),
        ],
      ),
    );
  }

  IconData _secIcon(String n) {
    if (n.contains('صيدليه')) return Icons.local_pharmacy;
    if (n.contains('مطاعم') || n.contains('مأكولات')) return Icons.restaurant;
    if (n.contains('ملابس')) return Icons.checkroom;
    if (n.contains('كوزمتك')) return Icons.face_retouching_natural;
    if (n.contains('انشائيه') || n.contains('صيانه')) return Icons.handyman;
    if (n.contains('بقاله')) return Icons.local_grocery_store;
    if (n.contains('حلاقه')) return Icons.content_cut;
    if (n.contains('غسل') || n.contains('غسيل')) return Icons.local_laundry_service;
    if (n.contains('غاز') || n.contains('بانزين')) return Icons.local_gas_station;
    if (n.contains('حلويات')) return Icons.cake;
    if (n.contains('العاب')) return Icons.toys;
    if (n.contains('مفروشات') || n.contains('اثاث') || n.contains('مزادات')) return Icons.chair;
    if (n.contains('موبايلات') || n.contains('الكترونيات')) return Icons.phone_android;
    if (n.contains('مخابز')) return Icons.bakery_dining;
    if (n.contains('مولات')) return Icons.storefront;
    if (n.contains('مكتبات')) return Icons.menu_book;
    if (n.contains('مهن')) return Icons.engineering;
    if (n.contains('سيارات')) return Icons.directions_car;
    return Icons.store;
  }
  Widget _mainBtn(String title, String sub, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(child: GestureDetector(onTap: onTap, child: Container(height: 92, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: Colors.white, size: 34), const SizedBox(height: 4), Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)), Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11))]))));
  }
  void _showAccountPage() {
    Widget row(IconData icon, String title, VoidCallback onTap) => Card(child: ListTile(leading: Icon(icon, color: const Color(0xFF4B0F8F)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap));
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: const Color(0xFFF6F4FB),
      appBar: AppBar(title: const Text('حسابي'), backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        row(Icons.person_add, 'تسجيل زبون', _registerCustomer),
        row(Icons.electric_rickshaw, 'تسجيل كابتن جديد', _registerCaptain),
        row(Icons.account_balance_wallet, 'محفظة الكابتن', _showWalletPage),
        row(Icons.badge, 'بطاقة الكابتن', _showCaptainCard),
        row(Icons.chat, 'رسائلي - صاحب المحل', _showShopInbox),
        row(Icons.content_cut, 'حجوزات الحلاقة', _showBookings),
        row(Icons.gavel, 'عروض المزادات', _showOffers),
        row(Icons.location_on, 'تتبع طلبي', openMapPage),
        row(Icons.call, 'اتصل بنا', () => launchUrl(Uri.parse('tel:$adminPhone'))),
        row(Icons.settings, 'الإدارة', _showAdminPanel),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ElevatedButton(onPressed: () => launchUrl(Uri.parse('tel:122')), style: ElevatedButton.styleFrom(backgroundColor: Colors.white), child: const Text('إسعاف 122', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(onPressed: () => launchUrl(Uri.parse('tel:104')), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4B0F8F)), child: const Text('نجدة 104', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(onPressed: () => launchUrl(Uri.parse('tel:115')), style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange), child: const Text('إطفائية 115', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
        ]),
      ]),
    )));
  }
  static const _community = [
    ['الحيوانات المفقودة والتبني', Icons.pets, Colors.pink],
    ['الرياضة والفعاليات', Icons.sports_soccer, Colors.green],
    ['المساعدات والتبرعات', Icons.favorite, Colors.red],
    ['إعلانات أهالي المنطقة', Icons.campaign, Colors.deepPurple],
    ['المفقودات والمعثرات', Icons.search, Colors.brown],
    ['الطوارئ والمناشدات', Icons.emergency, Colors.redAccent],
    ['العقارات والإيجارات', Icons.home_work, Colors.teal],
    ['الوظائف وفرص العمل', Icons.work, Colors.indigo],
    ['بيع وشراء المستعمل', Icons.recycling, Colors.blueGrey],
    ['المدارس والتعليم', Icons.school, Colors.blue],
    ['أخبار المنطقة', Icons.newspaper, Colors.orange],
    ['المناسبات', Icons.celebration, Colors.purple],
    ['خطوط نقل الطلاب', Icons.directions_bus, Colors.amber],
    ['أرقام مهمة', Icons.phone, Colors.cyan],
  ];
  List<String> _adFields(String title) {
    if (title == 'العقارات والإيجارات') return ['النوع: بيت/شقة/محل/أرض', 'للبيع لو للإيجار', 'المساحة بالمتر', 'عدد الغرف', 'العنوان'];
    if (title == 'الوظائف وفرص العمل') return ['مطلوب عامل لو أدور شغل', 'نوع الشغل', 'الراتب'];
    if (title == 'بيع وشراء المستعمل') return ['الحالة: جديد لو مستعمل'];
    if (title == 'خطوط نقل الطلاب') return ['منين لوين', 'المدرسة أو الجامعة', 'الأجرة بالشهر'];
    if (title == 'المدارس والتعليم') return ['مدرسة لو معهد لو مدرس خصوصي', 'المادة والمرحلة'];
    return [];
  }
  void _addCommunityAd(String title, {bool admin = false}) {
    var adTitle = TextEditingController(); var desc = TextEditingController(); var price = TextEditingController();
    var phone = TextEditingController(); var phone2 = TextEditingController(); String img = '';
    var extra = _adFields(title).map((e) => TextEditingController()).toList();
    showDialog(context: context, builder: (c) => StatefulBuilder(builder: (c, setD) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
      title: Text('أضف إعلان - $title'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: adTitle, decoration: const InputDecoration(labelText: 'عنوان الإعلان *')),
        TextField(controller: desc, maxLines: 3, decoration: const InputDecoration(labelText: 'الوصف')),
        ...List.generate(extra.length, (i) => TextField(controller: extra[i], decoration: InputDecoration(labelText: _adFields(title)[i]))),
        TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر - اختياري')),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم التلفون *')),
        TextField(controller: phone2, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم تلفون ثاني - اختياري')),
        const SizedBox(height: 10),
        Text(img.isEmpty ? 'الصورة اختيارية' : '✅ تم اختيار صورة'),
        ElevatedButton(onPressed: () async { final XFile? f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 400, imageQuality: 60); if (f != null) { var bytes = await f.readAsBytes(); setD(() => img = base64Encode(bytes)); } }, child: const Text('📸 اختار صورة')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('تراجع')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white), onPressed: () async {
          if (adTitle.text.trim().isEmpty || phone.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لازم عنوان ورقم تلفون'))); return; }
          var ex = <String>[];
          for (int i = 0; i < extra.length; i++) { if (extra[i].text.trim().isNotEmpty) ex.add('${_adFields(title)[i]}: ${extra[i].text.trim()}'); }
          await FirebaseFirestore.instance.collection('community_ads').add({'section': title, 'title': adTitle.text.trim(), 'desc': desc.text.trim(), 'extra': ex.join('\n'), 'price': price.text.trim(), 'phone': phone.text.trim(), 'phone2': phone2.text.trim(), 'image': img, 'approved': admin, 'createdAt': FieldValue.serverTimestamp()});
          if (!admin) sendPush(adminPhone, '📢 إعلان جديد', '$title ينتظر موافقتك');
          Navigator.pop(c);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: admin ? Colors.green : Colors.red, duration: const Duration(seconds: 6), content: Text(admin ? '✅ تم نشر الإعلان' : '⏳ تم إرسال إعلانك، بانتظار موافقة الادارة')));
        }, child: const Text('نشر')),
      ],
    ))));
  }
  Widget _adCard(Map<String, dynamic> m) {
    String img = (m['image'] ?? '').toString();
    return Card(child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (img.isNotEmpty) Image.memory(base64Decode(img), height: 180, width: double.infinity, fit: BoxFit.cover),
      Text((m['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      if ((m['desc'] ?? '').toString().isNotEmpty) Text(m['desc'].toString()),
      if ((m['extra'] ?? '').toString().isNotEmpty) Text(m['extra'].toString()),
      if ((m['price'] ?? '').toString().isNotEmpty) Text('السعر: ${m['price']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
      Text('📞 ${m['phone'] ?? ''}${(m['phone2'] ?? '').toString().isEmpty ? '' : ' | ${m['phone2']}'}'),
      Row(children: [
        Expanded(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () => launchUrl(Uri.parse('tel:${m['phone'] ?? ''}')), icon: const Icon(Icons.call), label: const Text('اتصال'))),
        const SizedBox(width: 8),
        Expanded(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white), onPressed: () => launchUrl(Uri.parse('https://wa.me/964${(m['phone'] ?? '').toString().replaceFirst(RegExp(r'^0'), '')}')), icon: const Icon(Icons.chat), label: const Text('واتساب'))),
      ]),
    ])));
  }
  void _showCommunityPage(String title) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white),
      floatingActionButton: title == 'أرقام مهمة' ? null : FloatingActionButton.extended(backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white, onPressed: () => _addCommunityAd(title), icon: const Icon(Icons.add), label: const Text('أضف إعلان')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('community_ads').where('section', isEqualTo: title).where('approved', isEqualTo: true).snapshots(),
        builder: (c, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Text('لا توجد إعلانات بعد', style: TextStyle(fontSize: 18)));
          return ListView(padding: const EdgeInsets.all(10), children: snap.data!.docs.map((d) => _adCard(d.data() as Map<String, dynamic>)).toList());
        },
      ),
    ))));
  }
  void _showMyOrdersPage() async {
    var prefs = await SharedPreferences.getInstance();
    String myPhone = prefs.getString('myPhone') ?? '';
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('طلباتي'), backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white),
      body: myPhone.isEmpty ? const Center(child: Text('سجل كزبون أولا حتى تشوف طلباتك', style: TextStyle(fontSize: 18))) : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').where('customerPhone', isEqualTo: myPhone).snapshots(),
        builder: (c, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Text('لا توجد طلبات بعد', style: TextStyle(fontSize: 18)));
          return ListView(children: snap.data!.docs.map((d) {
            var m = d.data() as Map<String, dynamic>;
            return Card(child: ListTile(title: Text((m['type'] ?? 'طلب').toString(), style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('الحالة: ${m['status'] ?? ''}')));
          }).toList());
        },
      ),
    ))));
  }

  void _addShopDialog() {
    showModalBottomSheet(context: context, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (c) => Directionality(textDirection: TextDirection.rtl, child: SizedBox(height: MediaQuery.of(c).size.height * 0.85, child: Column(children: [
      const SizedBox(height: 14),
      const Icon(Icons.add_business, color: Color(0xFF4B0F8F), size: 44),
      const Text('أضف محلك أو خدمتك', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF38086B))),
      const Text('اختار قسم محلك', style: TextStyle(color: Colors.grey, fontSize: 15)),
      const SizedBox(height: 10),
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: sections.length, itemBuilder: (c2, i) => Card(color: const Color(0xFFF3EEFC), child: ListTile(
        leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(sections[i]['image']!, width: 52, height: 52, fit: BoxFit.cover, errorBuilder: (a, b, d) => const Icon(Icons.store, color: Color(0xFF4B0F8F), size: 36))),
        title: Text(sections[i]['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.grey),
        onTap: () { Navigator.pop(c); _checkShopThenAdd(sections[i]['name']!); },
      )))),
      Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF3EEFC), foregroundColor: const Color(0xFF38086B)), onPressed: () => Navigator.pop(c), child: const Text('إلغاء')))),
    ]))));
  }
  void _showShopsMap() {
    LatLng center = customerPos ?? const LatLng(33.65, 44.17);
    Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('اكتشف أقرب المحلات على الخريطة'), backgroundColor: const Color(0xFF4B0F8F), foregroundColor: Colors.white),
      body: StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('shops').where('approved', isEqualTo: true).snapshots(), builder: (c, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        var withLoc = snap.data!.docs.where((d) { var m = d.data() as Map<String, dynamic>; return m['shopLat'] != null && m['shopLng'] != null; }).toList();
        int noLoc = snap.data!.docs.length - withLoc.length;
        return Column(children: [
          Expanded(child: FlutterMap(options: MapOptions(initialCenter: center, initialZoom: 14.0), children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
            MarkerLayer(markers: [
              if (customerPos != null) Marker(point: customerPos!, width: 50, height: 50, child: const Icon(Icons.my_location, color: Colors.blue, size: 36)),
              ...withLoc.map((doc) { var m = doc.data() as Map<String, dynamic>; return Marker(point: LatLng((m['shopLat'] as num).toDouble(), (m['shopLng'] as num).toDouble()), width: 90, height: 64, child: GestureDetector(onTap: () {
                showDialog(context: context, builder: (c2) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
                  title: Text((m['name'] ?? 'محل').toString()),
                  content: Text('${m['section'] ?? ''}\n📍 ${m['address'] ?? ''}\n📞 ${doc.id}'),
                  actions: [
                    ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), onPressed: () => launchUrl(Uri.parse('tel:${doc.id}')), child: const Text('اتصال')),
                    ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white), onPressed: () => launchUrl(Uri.parse('https://wa.me/964${doc.id.replaceFirst(RegExp(r'^0'), '')}')), child: const Text('واتساب')),
                    TextButton(onPressed: () => Navigator.pop(c2), child: const Text('إغلاق')),
                  ],
                )));
              }, child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.location_pin, color: Color(0xFF4B0F8F), size: 38), Container(padding: const EdgeInsets.symmetric(horizontal: 4), color: Colors.white, child: Text((m['name'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))]))); }),
            ]),
          ])),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), color: Colors.white, child: Text(withLoc.isEmpty ? 'ماكو محلات محددة موقعها بعد. صاحب المحل يضغط 📍 حدد موقع المحل من داخل محله حتى يطلع هنا' : 'المحلات على الخريطة: ${withLoc.length}${noLoc > 0 ? ' | وبعد $noLoc محل ما حدد موقعه' : ''} | اضغط على علامة المحل حتى تشوف رقمه', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))),
        ]);
      }),
    ))));
  }
  Widget _buildHome() {
    const purple = Color(0xFF4B0F8F);
    final colors = [Colors.teal, Colors.orange, Colors.pink, Colors.indigo, Colors.green, Colors.brown, Colors.blueGrey, Colors.deepPurple, Colors.redAccent, Colors.cyan, Colors.amber.shade800, Colors.lightGreen.shade700];
    return Directionality(textDirection: TextDirection.rtl, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(color: purple, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), child: Row(children: [
        const Icon(Icons.electric_rickshaw, color: Colors.amber, size: 40),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('تكتكي  TAKTY', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text('📍 سبع البور', style: TextStyle(color: Colors.white70, fontSize: 14)),
        ])),
        IconButton(onPressed: _showShopInbox, icon: const Icon(Icons.notifications, color: Colors.white, size: 30)),
      ])),
      Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network('https://raw.githubusercontent.com/rmwlood-sketch/taktaki/main/Meta_AI_banner_taktaki_20261228_185210.jpg', height: 170, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(height: 170, color: purple, alignment: Alignment.center, child: const Text('دليل منطقتنا\nسبع البور', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))))),
        const SizedBox(height: 12),
        TextField(textAlign: TextAlign.right, onSubmitted: (v) { for (var s in sections) { if (s['name']!.contains(v.trim())) { _showSectionPage(s['name']!); break; } } }, decoration: InputDecoration(hintText: 'ابحث عن محل، منتج، خدمة...', prefixIcon: const Icon(Icons.search, color: purple), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
        const SizedBox(height: 12),
        Row(children: [
          _mainBtn('اطلب تكتك', 'نقل 1000', Icons.electric_rickshaw, const Color(0xFFF9A825), _orderTaktak),
          const SizedBox(width: 8),
          _mainBtn('تسوق الآن', 'من محلات المنطقة', Icons.shopping_bag, const Color(0xFF4B0F8F), _showMarketPage),
          const SizedBox(width: 8),
          _mainBtn('تتبع طلبي', 'وين وصل طلبي', Icons.my_location, const Color(0xFFC62828), openMapPage),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          _mainBtn('اطلب كيا', 'حمل ونقل سريع', Icons.local_shipping, const Color(0xFF6D28D9), () => _orderVehicle('كيا')),
          const SizedBox(width: 8),
          _mainBtn('تكسي', 'تنقل داخل المنطقة', Icons.local_taxi, const Color(0xFF7C3AED), () => _orderVehicle('تكسي')),
          const SizedBox(width: 8),
          _mainBtn('نقل أثاث', 'لوري نقل آمن', Icons.chair, const Color(0xFF5B21B6), () => _orderVehicle('نقل أثاث')),
        ]),
        const SizedBox(height: 18),
        const Text('خدمات المجتمع', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF38086B))),
        const SizedBox(height: 10),
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: _community.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 12, childAspectRatio: 0.72), itemBuilder: (c, i) {
          var s = _community[i];
          return GestureDetector(onTap: () => _showCommunityPage(s[0] as String), child: Column(children: [
            Container(width: 62, height: 62, decoration: BoxDecoration(color: (s[2] as Color).withOpacity(0.15), borderRadius: BorderRadius.circular(18)), child: Icon(s[1] as IconData, color: s[2] as Color, size: 32)),
            const SizedBox(height: 5),
            Text(s[0] as String, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF263238))),
          ]));
        }),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: GestureDetector(onTap: _showShopsMap, child: Container(decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(16)), clipBehavior: Clip.antiAlias, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Image.network('https://tile.openstreetmap.de/14/10202/6564.png', height: 84, width: double.infinity, fit: BoxFit.cover, errorBuilder: (a, b, d) => Container(height: 84, color: const Color(0xFFC8E6C9), alignment: Alignment.center, child: const Icon(Icons.location_pin, color: Colors.red, size: 44))),
            const Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('اكتشف أقرب المحلات على الخريطة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), SizedBox(height: 6), Text('عرض الخريطة', style: TextStyle(fontSize: 13, color: Color(0xFF4B0F8F), fontWeight: FontWeight.bold))])),
          ])))),
          const SizedBox(width: 8),
          Expanded(child: GestureDetector(onTap: _addShopDialog, child: Container(decoration: BoxDecoration(color: const Color(0xFFEDE7F6), borderRadius: BorderRadius.circular(16)), clipBehavior: Clip.antiAlias, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Image.network('https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=200', height: 84, width: double.infinity, fit: BoxFit.cover, errorBuilder: (a, b, d) => Container(height: 84, color: const Color(0xFFD1C4E9), alignment: Alignment.center, child: const Icon(Icons.add_business, color: Color(0xFF4B0F8F), size: 44))),
            const Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('أضف محلك أو خدمتك', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), SizedBox(height: 6), Text('أضف الآن', style: TextStyle(fontSize: 13, color: Color(0xFF4B0F8F), fontWeight: FontWeight.bold))])),
          ])))),
        ]),
        const SizedBox(height: 16),
      ])),
    ])));
  }
void _showGuidePage() {
  Widget guideRow(String name, String type, String note) {
    return Card(
      color: const Color(0xFF551A9E),
      child: ListTile(
        title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(note.isEmpty ? type : '$type\n$note', style: const TextStyle(color: Colors.amber)),
        trailing: ElevatedButton(
          onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=' + Uri.encodeComponent('$name سبع البور'))),
          child: const Text('خريطة'),
        ),
      ),
    );
  }
  Widget guideSection(String title) {
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 20),
    Text(title, style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('guide').where('section', isEqualTo: title).snapshots(),
      builder: (c, snap) {
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return const Text('ماكو أماكن بعد', style: TextStyle(color: Colors.white70));
        }
        return Column(children: snap.data!.docs.map((d) {
          var m = d.data() as Map<String, dynamic>;
          String phone = (m['phone'] ?? '').toString();
          String note = (m['note'] ?? '').toString();
          if (phone.isNotEmpty) note = note.isEmpty ? phone : '$phone - $note';
          return guideRow((m['name'] ?? '').toString(), (m['type'] ?? '').toString(), note);
        }).toList());
      },
    ),
  ]);
  }
  Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
    backgroundColor: const Color(0xFF38086B),
    appBar: AppBar(title: const Text('دليل منطقتي'), backgroundColor: const Color(0xFF38086B), foregroundColor: Colors.white),
    body: ListView(padding: const EdgeInsets.all(12), children: [
      const Text('الصحة', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      guideRow('مستشفى سبع البور', 'مستشفى', ''),
      guideRow('مركز صحي سبع البور', 'مركز صحي', ''),
      guideRow('المستوصف', 'مستوصف', ''),
      guideRow('صيدلية غصن الصحة',
               'صيدلية', '07888232777 - 2 ظهرا الى 12 ليلا'),
      guideRow('صيدلية أرض الصحة', 'صيدلية', '9 صباحا الى 12 ليلا - 07728242307'),
const Text('المدارس', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('مدرسة سبع البور الابتدائية', 'ابتدائية', ''),
guideRow('مدرسة الصابرين الابتدائية موقع 1', 'ابتدائية', ''),
guideRow('مدرسة الصابرين الابتدائية موقع 2', 'ابتدائية', ''),
guideRow('مدرسة عاصم بن عمرو الابتدائية', 'ابتدائية', ''),
guideRow('مدرسة الشمس للبنات', 'ابتدائية', ''),
guideRow('مدرسة الأزهار للبنات', 'ابتدائية', ''),
guideRow('مدرسة المسعودي الابتدائية', 'ابتدائية', ''),
guideRow('مدرسة طه حسين الابتدائية', 'ابتدائية', ''),
guideRow('مدرسة بشائر العلم الأهلية المختلطة', 'ابتدائية', ''),
guideRow('مدرسة الكندي المختلطة', 'ابتدائية', ''),
guideRow('مدرسة نور الهدى للبنات', 'ابتدائية', ''),
guideRow('متوسطة الباقر للبنين', 'متوسطة', ''),
guideRow('مدرسة بلقيس ومدرسة الباقر للبنين', 'مدرسة', ''),
guideRow('إعدادية الحسين للبنين', 'إعدادية', ''),
guideRow('ثانوية أروى بنت عبد المطلب', 'ثانوية', ''),
guideRow('ثانوية الأنوار للبنات', 'ثانوية', ''),
const Text('المعاهد والروضات', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('معهد الجوادين', 'معهد', ''),
guideRow('معهد الجوادين لتعليم الخياطة', 'تعليم خياطة', ''),
guideRow('معهد البلسم', 'معهد', 'شارع بلقيس - 07727295848'),
guideRow('معهد القمة الخيري', 'معهد', ''),
guideRow('معهد الخوارزمي', 'معهد', 'شارع الألف'),
guideRow('معهد الهدئ للتدريب والتأهيل', 'تدريب وتأهيل', ''),
guideRow('روضة سدرة العصافير', 'روضة', ''),
const Text('الدوائر', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('مركز شرطة سبع البور', 'مركز شرطة', ''),
guideRow('دائرة بلدية سبع البور', 'بلدية', 'الأحد الى الخميس 8 صباحا الى 2:30 ظهرا'),
guideRow('مديرية بلدية التاجي', 'بلدية', 'الأحد الى الخميس 8 صباحا الى 3 ظهرا'),
guideSection('الحرفيين'),
const Text('تصليح سيارات', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('محطة محمد المالكي', 'غسل', ''),
guideRow('الأخوين الحجيمي', 'غسل', ''),
guideRow('ورشة صيانة إياد المهندس', 'تصليح', ''),
guideRow('ورشة ثائر القيسي', 'ورشة', 'شارع 60'),
guideRow('رائد ميزانية بلنص', 'ميزانية وبلنص', ''),
guideRow('ورشة أبو محمد الكهربائي', 'كهربائي', '07716282208'),
const Text('محطات وقود وغاز', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('محطة الكشاشي', 'محطة وقود', ''),
guideRow('محطة اليوسف', 'محطة وقود', ''),
guideRow('محطة الأحمدي', 'محطة وقود', ''),
guideRow('محطة التاجي الحكومية', 'محطة وقود', '07722236750'),
const Text('مساجد وحسينيات', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('جامع الرحمن', 'جامع', ''),
guideRow('جامع الرشيد', 'جامع', 'يحتاج تأكيد'),
guideRow('جامع وحسينية أهل البيت (ع)', 'جامع وحسينية', ''),
guideRow('حسينية أهل البيت', 'حسينية', ''),
guideRow('حسينية جعفر الطيار', 'حسينية', ''),
guideRow('حسينية أنوار الزهراء (ع)', 'حسينية', ''),
guideRow('حسينية العسكريين', 'حسينية', ''),
const Text('ملاعب وقاعات', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
guideRow('ملعب سبع البور النموذجي', 'ملعب', '07712708527'),
guideRow('ملعب الجوادين', 'سباعي', ''),
guideRow('ملعب صقور العراق', 'سباعي', ''),
guideRow('ملعب خماسي', 'خماسي', ''),
guideRow('القاعة الذهبية', 'قاعة رياضية', '8 صباحا الى 12 ليلا - 07716107663'),    ]),
  )));
}
  
  void _showMarketPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('🛒 سوق سبع البور الكبير'), backgroundColor: const Color(0xFF38086B), foregroundColor: Colors.white),
          body: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.1),
            itemCount: sections.length,
            itemBuilder: (c, i) {
              return GestureDetector(
                onTap: () => _showSectionPage(sections[i]['name']!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [const Color(0xFF4B0F8F), const Color(0xFF7C3AED)], begin: Alignment.topRight, end: Alignment.bottomLeft))),
                      Center(child: Icon(const [Icons.medical_services, Icons.restaurant, Icons.checkroom, Icons.woman, Icons.child_care, Icons.face_retouching_natural, Icons.construction, Icons.local_grocery_store, Icons.content_cut, Icons.local_car_wash, Icons.local_gas_station, Icons.cake, Icons.fastfood, Icons.toys, Icons.bed, Icons.gavel, Icons.phone_iphone, Icons.bakery_dining, Icons.storefront, Icons.menu_book, Icons.build, Icons.handyman, Icons.directions_car, Icons.water_drop, Icons.local_laundry_service, Icons.chair, Icons.devices][i % 27], color: Colors.white54, size: 64)),
                      Image.network(sections[i]['image']!, fit: BoxFit.cover, errorBuilder: (a, b, d) => const SizedBox.shrink()),
                      Container(color: Colors.black38),
                      Center(child: Padding(padding: const EdgeInsets.all(8), child: Text(sections[i]['name']!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)))),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFFF6F4FB),
      body: SafeArea(child: _buildHome()),
      bottomNavigationBar: Directionality(textDirection: TextDirection.rtl, child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4B0F8F),
        unselectedItemColor: Colors.grey,
        currentIndex: 2,
        onTap: (i) {
          if (i == 0) _showMyOrdersPage();
          if (i == 1) _showGuidePage();
          if (i == 3) _showShopInbox();
          if (i == 4) _showAccountPage();
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'طلباتي'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'دليل منطقتنا'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'المحادثات'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
        ],
      )),
    );
  }
}
Future<void> showOrderSoundOld() async {
  final plugin = FlutterLocalNotificationsPlugin();
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  await plugin.initialize(
    const InitializationSettings(android: androidInit),
  );
  await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  const androidDetails = AndroidNotificationDetails(
    'orders_channel_v3',
    'طلبات جديدة',
    channelDescription: 'صوت وصول طلب جديد للكابتن',
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
  
  );
  await plugin.show(
    999,
    'طلب جديد وصل!',
    'اكو زبون ينتظرك، افتح التطبيق',
    const NotificationDetails(android: androidDetails),
  );
}
final Set<String> _acceptedSounded = {};
Future<void> showOrderSoundvip() async {
  for (int i = 0; i < 3; i++) {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 700));
  }
}
Future<void> showOrderSound() async {
  try {
    final player = AudioPlayer();
    await player.setVolume(1.0);
    await player.play(UrlSource(
        'https://actions.google.com/sounds/v1/alarms/alarm_clock.ogg'));
  } catch (_) {}
  for (int i = 0; i < 3; i++) {
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 400));
  }
}
