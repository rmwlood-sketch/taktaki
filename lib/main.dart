import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_core/firebase_core.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TaktyApp());
}

class TaktyApp extends StatelessWidget {
  const TaktyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'TAKTY', home: const HomePage());
  }
}

class Item {
  final String name; final int price; final String emoji; int qty = 0; bool added = false;
  Item(this.name, this.price, this.emoji);
}

class ShopOwner {
  String ownerName; String shopName; String phone; String type; String area; bool approved; double rating; bool online; List<Item> myItems;
  ShopOwner(this.ownerName, this.shopName, this.phone, this.type, this.area, {this.approved = false, this.rating = 5.0, this.online = true, List<Item>? items}) : myItems = items ?? [];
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
  String selectedPaymentMethod = 'الدفع عند الاستلام';
  int _index = 0;
  final ImagePicker _picker = ImagePicker();
  bool idUploaded = false; bool tuktukUploaded = false; bool personalUploaded = false;
  bool adminUnlocked = false; String adminPassword = 'شيبان القيسي';
  String selectedShopType = 'صيدلية';
  final TextEditingController itemNameCtrl = TextEditingController();
  final TextEditingController itemPriceCtrl = TextEditingController();
  String selectedEmoji = '💊';
  List<Item> cart = [];
  int get cartTotal => cart.fold(0, (s, e) => s + (e.price * e.qty));
  int get maswakFee => 1000;
  int get deliveryFee => 0;
int get grandTotal => cartTotal + maswakFee;
  List<String> allNotifications = ['👋 اهلا بيك بتكتكي - سبع البور'];
  List<String> adminNotifications = [];
  List<OrderInfo> allOrders = [OrderInfo('🚕 كروه', 'من السوداني الى المستشفى', 1000, 'كابتن احمد')];
  List<CaptainInfo> captains = [CaptainInfo('كابتن احمد', '078xxxx', rating: 4.5), CaptainInfo('كابتن علي', '078xxxx', rating: 2.5, complaints: 3, penalty: 'تنبيه')];
  List<Map<String, String>> pendingCaptains = [
    {'name': 'كابتن جديد - احمد', 'phone': '078xxxx', 'status': 'بانتظار الموافقة'}
  ];
  List<Map<String, String>> shopOrders = [
    {'section': 'صيدلية', 'customer': 'زبون محمد', 'text': 'اريد براسيتول', 'status': 'بانتظار رد الصيدلية'},
    {'section': 'بقالة', 'customer': 'زبون يوسف', 'text': 'اريد طماطة 2 كيلو', 'status': 'بانتظار رد الماركت'},
  ];
  List<String> chatMessages = ['الزبون: عندك براسيتول؟', 'صاحب الصيدلية: اي موجود، سعره 1000'];
  LatLng? customerPos;
  LatLng? captainPos;

  List<ShopOwner> shops = [
    ShopOwner('احمد', 'صيدلية النور', '07819809464', 'صيدلية', 'سبع البور', approved: true, rating: 4.8, online: true, items: [Item('براسيتول', 1000, '💊'), Item('شراب كحة', 3000, '🩹')]),
    ShopOwner('علي', 'مول سبع البور', '07819809464', 'مول', 'سبع البور', approved: true, rating: 4.5, online: true, items: [Item('رز كيلو', 2000, '🍚'), Item('شكر كيلو', 1500, '🍚'), Item('زيت لتر', 3000, '🫙'), Item('حلويات مشكلة', 5000, '🍬'), Item('شوكولاتة', 2000, '🍫'), Item('بيبسي', 1000, '🥤'), Item('عصير برتقال', 1500, '🧃'), Item('شيبس', 1000, '🍿'), Item('بسكويت', 1000, '🍪'), Item('حليب', 2000, '🥛')]),
    ShopOwner('محمد', 'بقالة البركة', '07819809464', 'بقالة', 'سبع البور', approved: true, rating: 4.9, online: true, items: [Item('طماطة كيلو', 1000, '🍅'), Item('خيار كيلو', 1000, '🥒'), Item('باذنجان كيلو', 1000, '🍆'), Item('بطاطا كيلو', 1500, '🥔'), Item('بصل كيلو', 1000, '🧅'), Item('تفاح كيلو', 3000, '🍎'), Item('موز كيلو', 2500, '🍌'), Item('برتقال كيلو', 2000, '🍊'), Item('عنب كيلو', 3000, '🍇')]),
    ShopOwner('يوسف', 'غاز سبع البور', '07819809464', 'غاز', 'سبع البور', approved: true, rating: 4.7, online: true, items: [Item('قنينة غاز', 8000, '🛢️'), Item('بنزين دبة', 15000, '⛽')]),
    ShopOwner('حسن', 'خضروات المدينة', '07819809464', 'خضروات', 'سبع البور', approved: true, rating: 4.6, online: true, items: [Item('طماطة كيلو', 1000, '🍅'), Item('خيار كيلو', 1000, '🥒'), Item('باذنجان كيلو', 1000, '🍆'), Item('بطاطا كيلو', 1500, '🥔')]),
    ShopOwner('كرار', 'لحوم سبع البور', '07819809464', 'لحوم', 'سبع البور', approved: true, rating: 4.8, online: true, items: [Item('لحم غنم كيلو', 18000, '🥩'), Item('لحم عجل كيلو', 15000, '🥩'), Item('دجاج كيلو', 5000, '🍗')]),
    ShopOwner('سيف', 'مطعم سبع البور', '07819809464', 'مطعم', 'سبع البور', approved: true, rating: 4.9, online: true, items: [Item('دجاج شوي على الفحم', 13000, '🍗'), Item('تشريب دجاج', 13000, '🍗'), Item('كباب لحم شوي', 15000, '🥩'), Item('كباب دجاج شوي', 14000, '🍗'), Item('همبركر', 3000, '🍔'), Item('شاورما لحم', 2000, '🌯'), Item('شاورما دجاج', 1500, '🌯')]),
  ];

  Map<String, List<Item>> defaultItems = {
    'الصيدلية': [Item('براسيتول', 1000, '💊')],
    'الخضروات': [Item('طماطة كيلو', 1000, '🍅')],
    'البقالة': [Item('طماطة كيلو', 1000, '🍅')],
    'الغاز': [Item('قنينة غاز', 8000, '🛢️')],
    'المولات': [Item('رز كيلو', 2000, '🍚')],
    'اللحوم': [Item('لحم غنم كيلو', 18000, '🥩')],
    'المطعم': [Item('دجاج شوي على الفحم', 13000, '🍗')],
  };

  Widget greenField(String label, {TextEditingController? ctrl, TextInputType? type}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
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
      builder: (c) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('افتح الكاميرا'),
              onTap: () async {
                Navigator.pop(c);
                await _picker.pickImage(source: ImageSource.camera);
                setState(() {
                  if (title == 'الهوية') idUploaded = true;
                  if (title == 'التكتك') tuktukUploaded = true;
                  if (title == 'الشخصية') personalUploaded = true;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('افتح الاستوديو'),
              onTap: () async {
                Navigator.pop(c);
                await _picker.pickImage(source: ImageSource.gallery);
                setState(() {
                  if (title == 'الهوية') idUploaded = true;
                  if (title == 'التكتك') tuktukUploaded = true;
                  if (title == 'الشخصية') personalUploaded = true;
                });
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> call911() async {
    final uri = Uri.parse('tel:911');
    if (await canLaunchUrl(uri)) { await launchUrl(uri); }
  }

  Future<void> callShop(ShopOwner s) async {
    final uri = Uri.parse('tel:07819809464');
    if (await canLaunchUrl(uri)) { await launchUrl(uri); }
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الاضافة - ${item.name}')));
  }

  void showRatingDialog(String captainName) {
    int stars = 5;
    String reason = 'تأخر علي';
    String pressedBtn = '';
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            return AlertDialog(
              backgroundColor: Colors.black,
              title: Text('شلون كان الكابتن؟ $captainName', style: const TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        return IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: Icon(i < stars ? Icons.star : Icons.star_border, color: Colors.amber, size: 28),
                          onPressed: () => setD(() => stars = i + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    const Text('اذا عندك شكوى اختار السبب:', style: TextStyle(color: Colors.white)),
                    DropdownButton<String>(
                      value: reason,
                      dropdownColor: Colors.black,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white),
                      items: ['تأخر علي', 'طلب فلوس زايدة', 'تصرف مو زين', 'ما وصل الطلب', 'غيره'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(color: Colors.white)))).toList(),
                      onChanged: (v) => setD(() => reason = v!),
                    ),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pressedBtn == 'skip' ? Colors.green : Colors.grey[800]),
                  onPressed: () { setD(() => pressedBtn = 'skip'); Future.delayed(const Duration(milliseconds: 200), () { Navigator.pop(c); }); },
                  child: const Text('تخطي', style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pressedBtn == 'send' ? Colors.green : Colors.orange),
                  onPressed: () { setD(() => pressedBtn = 'send'); Future.delayed(const Duration(milliseconds: 200), () { Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال تقييمك $stars - شكوى: $reason'))); }); },
                  child: const Text('⚠️ تبليغ / شكوى', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void sendOrderToShop(String section, ShopOwner? shop) {
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text('🛒 طلب جديد لقسم $section'),
          content: Text('المواد: ${cart.map((e) => e.name).join(' + ')}\nالمجموع: $grandTotal - كاش\nراح يوصل لصاحب المحل اول شي'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('الغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال طلبك لصاحب $section - انتظره يوافق')));
                Future.delayed(const Duration(seconds: 1), () { if (!mounted) return; sendOrderToCaptain(false); });
              },
              child: const Text('✅ ارسل لصاحب المحل', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void sendOrderToCaptain(bool isKroh) {
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            String pressed = '';
            return AlertDialog(
              backgroundColor: Colors.black,
              title: Text(isKroh ? '🚕 طلب كروه جديد' : '🛒 طلب مسواك جديد', style: const TextStyle(color: Colors.white)),
              content: Text(isKroh ? 'من: سبع البور - شارع السوداني\nالى: سبع البور - المستشفى\nالسعر: 1000' : 'المواد: ${cart.map((e) => e.name).join(' + ')}\nسعر المواد: $cartTotal\nاجرة المسواك: $maswakFee\nاجرة التوصيل: $deliveryFee\nالمجموع: $grandTotal - كاش\nصاحب المحل جهز الطلب ✅', style: const TextStyle(color: Colors.white)),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pressed == 'reject' ? Colors.green : Colors.red),
                  onPressed: () { setD(() => pressed = 'reject'); Future.delayed(const Duration(milliseconds: 200), () { Navigator.pop(c); }); },
                  child: const Text('❌ رفض', style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: () { setD(() => pressed = 'accept'); Future.delayed(const Duration(milliseconds: 200), () { Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ تم قبول الطلب من الكابتن'))); }); },
                  child: const Text('✅ قبول', style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pressed == 'complaint' ? Colors.green : Colors.orange),
                  onPressed: () { setD(() => pressed = 'complaint'); Future.delayed(const Duration(milliseconds: 200), () { Navigator.pop(c); showRatingDialog('كابتن احمد'); }); },
                  child: const Text('⚠️ شكوى', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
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
                      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.taktaki'),
                      MarkerLayer(markers: [
                        Marker(point: myPos, width: 50, height: 50, child: const Icon(Icons.location_pin, color: Colors.blue, size: 40)),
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
                          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(c), child: const Text('❌ رفض', style: TextStyle(color: Colors.white, fontSize: 13)))),
                          const SizedBox(width: 6),
                          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { Navigator.pop(c); sendOrderToCaptain(true); }, child: const Text('✅ قبول', style: TextStyle(color: Colors.white, fontSize: 13)))),
                          const SizedBox(width: 6),
                          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: () { Navigator.pop(c); showRatingDialog('كابتن احمد'); }, child: const Text('⚠️ شكوى', style: TextStyle(color: Colors.white, fontSize: 13)))),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void askAdminPassword() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: const Text('🔒 الادارة - ادخل كلمة السر'),
          content: TextField(controller: ctrl, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة سر الادارة', border: OutlineInputBorder())),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('الغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                if (ctrl.text.trim() == adminPassword) { Navigator.pop(c); setState(() { adminUnlocked = true; _index = 5; }); } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('كلمة السر غلط'))); }
              },
              child: const Text('دخول', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void openChat(ShopOwner shop) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            return AlertDialog(
              title: Text('💬 محادثة مع ${shop.shopName}'),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: Column(
                  children: [
                    Expanded(child: ListView(children: chatMessages.map((m) => Card(child: Padding(padding: const EdgeInsets.all(8), child: Text(m)))).toList())),
                    TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اكتب رسالتك هنا...', border: OutlineInputBorder())),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c), child: const Text('اغلاق')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: () { if (ctrl.text.isNotEmpty) { setD(() { chatMessages.add('الزبون: ${ctrl.text}'); ctrl.clear(); }); } },
                  child: const Text('ارسال', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void openSectionDetail(String section, String shopType) {
    List<ShopOwner> matched = shops.where((s) => s.type == shopType && s.approved).toList();
    ShopOwner? shop = matched.isNotEmpty ? matched.first : null;
    List<Item> items = shop != null ? shop.myItems : (defaultItems[section] ?? []);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (c) {
          return Scaffold(
            backgroundColor: const Color(0xFF1A0B2E),
            appBar: AppBar(backgroundColor: const Color(0xFF1A0B2E), title: Text('قسم $section - سبع البور', style: const TextStyle(color: Colors.white))),
            body: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (shop != null)
                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.blue[100], borderRadius: BorderRadius.circular(28)), child: const Center(child: Text('🏪', style: TextStyle(fontSize: 28)))),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(shop.shopName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    Text('👨‍💼 صاحب المحل: ${shop.ownerName}'),
                                    Text('⭐ تقييمه: ${shop.rating} - ${shop.online ? '🟢 متواجد الآن' : '🔴 مغلق الآن'}'),
                                    Text('📍 ${shop.area}'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () => callShop(shop), child: const Text('📞 اتصل بصاحب المحل', style: TextStyle(color: Colors.white)))),
                              const SizedBox(width: 8),
                              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), onPressed: () => openChat(shop), child: const Text('💬 راسل صاحب المحل', style: TextStyle(color: Colors.white)))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Text('قسم $section', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...items.map((e) {
                  return Card(
                    child: ListTile(
                      leading: Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)), child: Center(child: Text(e.emoji, style: const TextStyle(fontSize: 30)))),
                      title: Text(e.name),
                      subtitle: Text('السعر: ${e.price}'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: e.added ? Colors.red : Colors.deepPurple),
                        onPressed: () => addToCart(e),
                        child: Text(e.added ? '🔴 + إضافة' : '+ إضافة', style: const TextStyle(color: Colors.white)),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                const Text('او اكتب طلبك بكيفك هنا', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                greenField('اكتب طلبك هنا...'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow), onPressed: () => sendOrderToShop(section, shop), child: const Text('✅ ارسل الطلب لصاحب المحل', style: TextStyle(color: Colors.black)))),
                    const SizedBox(width: 8),
                    Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { if (shop != null) callShop(shop); }, child: const Text('📞 اتصل', style: TextStyle(color: Colors.white)))),
                  ],
                ),
                if (cart.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('السلة: $cartTotal + مسواك $maswakFee + توصيل $deliveryFee = $grandTotal', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () => sendOrderToShop(section, shop), child: const Text('🛒 اطلب الآن - كاش', style: TextStyle(color: Colors.black))),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_index == 0) { body = _buildNewHome(); } else if (_index == 1) { body = _buildShopOwnerRegister(); } else if (_index == 2) { body = _buildCaptain(); } else if (_index == 3) { body = _buildCustomer(); } else if (_index == 4) { body = _buildShopOwnerDashboard(); } else if (_index == 5) { body = _buildAdmin(); } else if (_index == 6) { body = _buildNotifications(); } else { body = _buildNewHome(); }
    return Scaffold(
      backgroundColor: const Color(0xFF1A0B2E),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index > 3 ? 0 : _index,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1A0B2E),
        selectedItemColor: Colors.cyan,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب'),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: 'العروض'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'طلباتي'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
        ],
      ),
    );
  }

  Widget _buildNewHome() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Stack(
              children: [
                const Icon(Icons.notifications, color: Colors.white, size: 28),
                if (allNotifications.length > 1)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(padding: const EdgeInsets.all(3), decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle), child: Text('${allNotifications.length - 1}', style: const TextStyle(color: Colors.white, fontSize: 10))),
                  ),
              ],
            ),
            InkWell(onTap: () => setState(() => _index = 6), child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.notifications_active, color: Colors.yellow, size: 22))),
            const SizedBox(width: 4),
            const Text('تكتكي 🛺', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(border: Border.all(color: Colors.orange), borderRadius: BorderRadius.circular(20)), child: const Row(children: [Text('العراق - سبع البور', style: TextStyle(color: Colors.white)), Icon(Icons.location_on, color: Colors.orange)])),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE65C5C), Color(0xFF8E44AD), Color(0xFF2E1A5E)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.orangeAccent)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('اطلب تكتك', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const Text('احجز رحلتك الآن بسرعة وأمان', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 10),
                    ElevatedButton(onPressed: openMapPage, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), child: const Text('اطلب الآن', style: TextStyle(color: Colors.white))),
                  ],
                ),
              ),
              const Text('🛺', style: TextStyle(fontSize: 70)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => openSectionDetail('البقالة', 'بقالة'),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1ABC9C), Color(0xFF8E44AD), Color(0xFFE67E22)], begin: Alignment.centerLeft, end: Alignment.centerRight), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('سوق سبع البور الكبير', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), const Text('تسوق كل احتياجاتك من السوق', style: TextStyle(color: Colors.white70))])),
                const Text('🛒🏪', style: TextStyle(fontSize: 40)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: _sectionCard('قسم المولات', 'Malls & Shopping', '🏬', () => openSectionDetail('المولات', 'مول'))), const SizedBox(width: 10), Expanded(child: _sectionCard('قسم الصيدلية', 'Pharmacy & Medical', '💊', () => openSectionDetail('الصيدلية', 'صيدلية')))]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: _sectionCard('قسم محلات البقالة', 'Grocery & Supermarkets', '🛒', () => openSectionDetail('البقالة', 'بقالة'))), const SizedBox(width: 10), Expanded(child: _sectionCard('قسم الغاز والبنزين', 'Gas & Fuel Delivery', '⛽🛢️', () => openSectionDetail('الغاز', 'غاز')))]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: _sectionCard('قسم الخضروات', 'Vegetables', '🥦🍅', () => openSectionDetail('الخضروات', 'خضروات'))), const SizedBox(width: 10), Expanded(child: _sectionCard('قسم اللحوم', 'Meat', '🥩', () => openSectionDetail('اللحوم', 'لحوم')))]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: _sectionCard('قسم المطعم', 'Food', '🍗', () => openSectionDetail('المطعم', 'مطعم'))), const SizedBox(width: 10), Expanded(child: _sectionCard('تسجيل كابتن', 'Captain', '🧑‍✈️', () => setState(() => _index = 2)))]),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => showRatingDialog('كابتن احمد'),
                child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)), child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('تقييم الزبائن ⭐⭐⭐', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('آراء وتقييمات العملاء', style: TextStyle(color: Colors.white70))])), const Text('👍', style: TextStyle(fontSize: 28))])),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: call911,
                child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red[900], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red)), child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('طوارئ 911 🚨', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('اتصال سريع للطوارئ', style: TextStyle(color: Colors.white70))])), const Icon(Icons.notifications, color: Colors.white)])),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(onTap: askAdminPassword, child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.yellow)), child: const Row(children: [Icon(Icons.lock, color: Colors.yellow), SizedBox(width: 8), Expanded(child: Text('الادارة - مقفولة بكلمة سر', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))), Icon(Icons.arrow_forward_ios, color: Colors.white)]))),
        const SizedBox(height: 8),
        InkWell(onTap: () => setState(() => _index = 1), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.store, color: Colors.white), SizedBox(width: 8), Expanded(child: Text('تسجيل صاحب محل - مول / صيدلية / بقالة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))), Icon(Icons.arrow_forward_ios, color: Colors.white)]))),
      ],
    );
  }

  Widget _sectionCard(String title, String sub, String emoji, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF2E1A5E), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(emoji, style: const TextStyle(fontSize: 36)), const SizedBox(height: 6), Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12))]),
      ),
    );
  }

  Widget _buildNotifications() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('🔔 الاشعارات', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...allNotifications.map((n) => Card(child: ListTile(leading: const Icon(Icons.notifications, color: Colors.orange), title: Text(n)))),
      ],
    );
  }

  Widget _buildCaptain() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('سجل ككابتن', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        greenField('الاسم الكامل'),
        const SizedBox(height: 10),
        greenField('رقم الهاتف'),
        const SizedBox(height: 10),
        greenField('رقم التكتك / اللوحة'),
        const SizedBox(height: 10),
        ListTile(title: Text('صورة الهوية ${idUploaded ? '✅' : ''}', style: const TextStyle(color: Colors.white)), trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('الهوية'))),
        ListTile(title: Text('صورة التكتك ${tuktukUploaded ? '✅' : ''}', style: const TextStyle(color: Colors.white)), trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('التكتك'))),
        ListTile(title: Text('صورة الشخصية ${personalUploaded ? '✅' : ''}', style: const TextStyle(color: Colors.white)), trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('الشخصية'))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك للادارة'))); }, child: const Text('✅ ارسل طلب التسجيل', style: TextStyle(color: Colors.black))),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: () => _showWallet(), style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: const Text('🟡 شحن المحفظة', style: TextStyle(color: Colors.white))),
      ],
    );
  }

  Widget _buildCustomer() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('سجل كزبون', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        greenField('الاسم الكامل'),
        const SizedBox(height: 10),
        greenField('رقم الهاتف'),
        const SizedBox(height: 10),
        greenField('المنطقة - سبع البور'),
        const SizedBox(height: 16),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)), onPressed: () { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك'))); }, child: const Text('✅ سجلني', style: TextStyle(color: Colors.black))),
      ],
    );
  }

  Widget _buildShopOwnerRegister() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('سجل كصاحب محل', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Text('انت شنو؟ اختار نوع محلك:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        DropdownButton<String>(value: selectedShopType, dropdownColor: Colors.white, isExpanded: true, items: ['صيدلية', 'مول', 'بقالة', 'غاز', 'خضروات', 'لحوم', 'مطعم'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => selectedShopType = v!)),
        const SizedBox(height: 12),
        greenField('الاسم الكامل - صاحب المحل'),
        const SizedBox(height: 10),
        greenField('اسم المحل - مثلا صيدلية النور'),
        const SizedBox(height: 10),
        greenField('رقم الهاتف'),
        const SizedBox(height: 10),
        greenField('المنطقة - سبع البور'),
        const SizedBox(height: 10),
        ListTile(title: const Text('صورة المحل / صورة شخصية', style: TextStyle(color: Colors.white)), trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('الشخصية'))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)),
          onPressed: () {
            setState(() { shops.add(ShopOwner('صاحب جديد', 'محل جديد - $selectedShopType', '078xxxx', selectedShopType, 'سبع البور', approved: false)); });
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال طلبك كصاحب $selectedShopType للادارة')));
          },
          child: Text('✅ سجلني كصاحب $selectedShopType', style: const TextStyle(color: Colors.black)),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: () => setState(() => _index = 4), style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: const Text('📦 لوحة صاحب المحل - اضف موادك', style: TextStyle(color: Colors.white))),
      ],
    );
  }

  Widget _buildShopOwnerDashboard() {
    ShopOwner myShop = shops.first;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('لوحة صاحب المحل', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: () => _showWallet(), style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(14)), child: const Text('🟡 شحن المحفظة - اشتراك اسبوعي 5000 / شهري 20000', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
        const SizedBox(height: 12),
        const Text('اضف مادة جديدة لمحلك:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        greenField('اسم المادة - مثلا براسيتول', ctrl: itemNameCtrl),
        const SizedBox(height: 8),
        greenField('سعر المادة', ctrl: itemPriceCtrl, type: TextInputType.number),
        const SizedBox(height: 8),
        const Text('اختار صورة المادة:', style: TextStyle(color: Colors.white)),
        Row(children: ['💊', '🍅', '🥒', '🍚', '🍞', '🥩', '🍗', '🛢️', '👕', '🧴', '🍬', '🥤'].map((e) => GestureDetector(onTap: () => setState(() => selectedEmoji = e), child: Container(margin: const EdgeInsets.all(4), padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: selectedEmoji == e ? Colors.yellow : Colors.white24, borderRadius: BorderRadius.circular(10)), child: Text(e, style: const TextStyle(fontSize: 24))))).toList()),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  if (itemNameCtrl.text.trim().isEmpty || itemPriceCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب اسم المادة وسعرها اول شي')));
                    return;
                  }
                  int price = int.tryParse(itemPriceCtrl.text.trim()) ?? 0;
                  String newName = itemNameCtrl.text.trim();
                  setState(() {
                    myShop.myItems.add(Item(newName, price, selectedEmoji));
                    allNotifications.insert(0, '🛒 ${myShop.shopName} ضاف مادة جديدة: $newName - $price دينار، دوس هنا وشوفها');
                    adminNotifications.insert(0, '📢 ${myShop.shopName} ضاف مادة جديدة: $newName - $price');
                    itemNameCtrl.clear();
                    itemPriceCtrl.clear();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اضافة $newName - وصل اشعار لكل الزبائن ✅')));
                },
                child: const Text('➕ اضف المادة', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(onPressed: () => pickImage('الشخصية'), child: const Text('🖼️ اضف صورة المادة'))),
          ],
        ),
        const SizedBox(height: 16),
        const Text('موادك الحالية - الزبون يشوفها:', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ...myShop.myItems.map((it) {
          return Card(
            child: ListTile(
              leading: Text(it.emoji, style: const TextStyle(fontSize: 28)),
              title: Text(it.name),
              subtitle: Text('السعر: ${it.price}'),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => myShop.myItems.remove(it))),
            ),
          );
        }),
        const SizedBox(height: 16),
        const Text('طلبات الزبائن - رد عليهم:', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ...shopOrders.map((o) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${o['section']} - ${o['customer']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${o['text']}'),
                  Text('الحالة: ${o['status']}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { setState(() => o['status'] = 'متوفر ✅ - راح يروح للكابتن'); sendOrderToCaptain(false); }, child: const Text('✅ متوفر', style: TextStyle(color: Colors.white, fontSize: 12)))),
                      const SizedBox(width: 6),
                      Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { setState(() => o['status'] = 'مو متوفر ❌'); }, child: const Text('❌ مو متوفر', style: TextStyle(color: Colors.white, fontSize: 12)))),
                      const SizedBox(width: 6),
                      Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), onPressed: () { if (shops.isNotEmpty) openChat(shops.first); }, child: const Text('💬 محادثة', style: TextStyle(color: Colors.white, fontSize: 12)))),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showWallet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) {
        return Padding(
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
              const Text('الاشتراك الأسبوعي: 5000 دينار'),
              const Text('الاشتراك الشهري: 20000 دينار'),
              const SizedBox(height: 8),
              InkWell(
                onTap: openWhatsApp,
                child: const Row(
                  children: [
                    Icon(Icons.call, color: Colors.green),
                    SizedBox(width: 8),
                    Expanded(child: Text('رقم موظف الحسابات: 07819809464 - دوس هنا للواتساب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue, decoration: TextDecoration.underline))),
                  ],
                ),
              ),
              const Text('واتساب فقط'),
              const SizedBox(height: 8),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: openWhatsApp, child: const Text('مراسلة عبر واتساب', style: TextStyle(color: Colors.white))),
            ],
          ),
        );
      },
    );
  }

  void _showChargeForm(String method) {
    final amt = TextEditingController();
    final trans = TextEditingController();
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text('الشحن عن طريق $method'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('قم بالتحويل إلى حساب الإدارة'),
              TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'أدخل المبلغ الذي قمت بتحويله', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: trans, decoration: const InputDecoration(labelText: 'أدخل رقم الحوالة', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الإرسال'))); }, child: const Text('✅ إرسال', style: TextStyle(color: Colors.white))),
          ],
        );
      },
    );
  }

  Widget _pendingCaptainsWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('طلبات كباتن جديدة', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ...pendingCaptains.map((cap) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  ListTile(title: Text('${cap['name']} - ${cap['phone']}'), subtitle: Text('الحالة: ${cap['status']}')),
                  Row(
                    children: [
                      Expanded(child: Container(height: 70, color: Colors.grey[300], child: const Center(child: Text('👤 الشخصية')))),
                      const SizedBox(width: 6),
                      Expanded(child: Container(height: 70, color: Colors.grey[300], child: const Center(child: Text('🪪 الهوية')))),
                      const SizedBox(width: 6),
                      Expanded(child: Container(height: 70, color: Colors.grey[300], child: const Center(child: Text('🛺 التكتك')))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { setState(() => cap['status'] = 'تمت الموافقة ✅'); }, child: const Text('✅ موافقة', style: TextStyle(color: Colors.white)))),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { setState(() => cap['status'] = 'تم الرفض ❌'); }, child: const Text('❌ رفض', style: TextStyle(color: Colors.white)))),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAdmin() {
    if (!adminUnlocked) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 60, color: Colors.white),
            const Text('الادارة مقفولة', style: TextStyle(color: Colors.white, fontSize: 22)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: askAdminPassword, child: const Text('🔒 ادخل كلمة السر')),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('الادارة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Text('🔔 اشعارات الادارة - مواد جديدة:', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ...adminNotifications.map((n) => Card(color: Colors.yellow[100], child: ListTile(title: Text(n)))),
        Row(children: [Expanded(child: _statCard('كروه', '${allOrders.where((e) => e.type.contains('كروه')).length}')), Expanded(child: _statCard('مسواك', '${allOrders.where((e) => e.type.contains('مسواك')).length}'))]),
        _pendingCaptainsWidget(),
        const SizedBox(height: 16),
        const Text('طلبات اصحاب المحلات', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ...shops.map((s) {
          return Card(
            child: ListTile(
              title: Text('${s.shopName} - صاحب ${s.type} - ${s.ownerName}'),
              subtitle: Text('الحالة: ${s.approved ? 'تمت الموافقة ✅' : 'بانتظار الموافقة ⏳'} - ⭐ ${s.rating}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => setState(() => s.approved = true)),
                  IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => setState(() => s.approved = false)),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        const Text('طلبات الاقسام', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ...shopOrders.map((o) => Card(child: ListTile(title: Text('${o['section']} - ${o['customer']}'), subtitle: Text('${o['text']}\nالحالة: ${o['status']}')))),
        ...captains.map((c) => Card(child: ListTile(title: Text('${c.name} - ⭐ ${c.rating}'), subtitle: Text('شكاوي: ${c.complaints} - عقوبة: ${c.penalty}'), trailing: ElevatedButton(onPressed: () => applyPenalty(c), child: const Text('عقوبة'))))),
      ],
    );
  }

  Widget _statCard(String title, String value) {
    return Card(color: Colors.yellow[100], child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), Text(title, textAlign: TextAlign.center)])));
  }
}
