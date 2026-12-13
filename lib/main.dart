import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const TaktyApp());
}

class TaktyApp extends StatelessWidget {
  const TaktyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TAKTY',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class Item {
  final String name;
  final int price;
  final String emoji;
  int qty = 0;
  bool added = false;
  Item(this.name, this.price, this.emoji);
}

class ShopOwner {
  String ownerName;
  String shopName;
  String phone;
  String type;
  String area;
  bool approved;
  double rating;
  bool online;
  List<Item> myItems;
  ShopOwner(this.ownerName, this.shopName, this.phone, this.type, this.area,
      {this.approved = false, this.rating = 5.0, this.online = true, List<Item>? items})
      : myItems = items ?? [];
}

class OrderInfo {
  final String type;
  final String details;
  final int total;
  final String captain;
  OrderInfo(this.type, this.details, this.total, this.captain);
}

class CaptainInfo {
  final String name;
  final String phone;
  double rating;
  int complaints;
  String penalty;
  CaptainInfo(this.name, this.phone,
      {this.rating = 5.0, this.complaints = 0, this.penalty = 'لا يوجد'});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final ImagePicker _picker = ImagePicker();
  bool idUploaded = false;
  bool tuktukUploaded = false;
  bool personalUploaded = false;
  bool adminUnlocked = false;
  String adminPassword = 'شيبان القيسي';
  String selectedShopType = 'صيدلية';

  List<Item> cart = [];
  int get cartTotal => cart.fold(0, (s, e) => s + (e.price * e.qty));
  int get maswakFee => 2000;
  int get deliveryFee => 1500;
  int get grandTotal => cartTotal + maswakFee + deliveryFee;

  List<OrderInfo> allOrders = [
    OrderInfo('🚕 كروه', 'من السوداني الى المستشفى', 1000, 'كابتن احمد'),
    OrderInfo('🛒 مسواك', 'براسيتول + طماطة', 29500, 'كابتن علي'),
  ];

  List<CaptainInfo> captains = [
    CaptainInfo('كابتن احمد', '078xxxx', rating: 4.5, complaints: 0),
    CaptainInfo('كابتن علي', '078xxxx', rating: 2.5, complaints: 3, penalty: 'تنبيه'),
  ];

  List<Map<String, String>> pendingCaptains = [
    {'name': 'كابتن جديد - احمد', 'phone': '078xxxx', 'status': 'بانتظار الموافقة'}
  ];

  List<Map<String, String>> shopOrders = [
    {'section': 'صيدلية', 'customer': 'زبون محمد', 'text': 'اريد براسيتول', 'status': 'بانتظار رد الصيدلية'},
    {'section': 'بقالة', 'customer': 'زبون يوسف', 'text': 'اريد طماطة 2 كيلو', 'status': 'بانتظار رد الماركت'},
  ];

  List<String> chatMessages = [
    'الزبون: عندك براسيتول؟',
    'صاحب الصيدلية: اي موجود، سعره 1000',
  ];

  List<ShopOwner> shops = [
    ShopOwner('احمد', 'صيدلية النور', '07819809464', 'صيدلية', 'سبع البور',
        approved: true, rating: 4.8, online: true,
        items: [Item('براسيتول', 1000, '💊'), Item('شراب كحة', 3000, '🩹'), Item('فيتامين C', 5000, '💊')]),
    ShopOwner('علي', 'مول سبع البور', '07819809464', 'مول', 'سبع البور',
        approved: true, rating: 4.5, online: true,
        items: [Item('ملابس رجالية', 20000, '👕'), Item('حذاء', 25000, '👟')]),
    ShopOwner('محمد', 'بقالة البركة', '07819809464', 'بقالة', 'سبع البور',
        approved: true, rating: 4.9, online: true,
        items: [Item('رز كيلو', 2000, '🍚'), Item('زيت لتر', 3000, '🫙'), Item('خبز', 1000, '🍞')]),
    ShopOwner('يوسف', 'غاز سبع البور', '07819809464', 'غاز', 'سبع البور',
        approved: true, rating: 4.7, online: true,
        items: [Item('قنينة غاز', 8000, '🛢️'), Item('بنزين لتر', 1000, '⛽')]),
    ShopOwner('حسن', 'خضروات المدينة', '07819809464', 'خضروات', 'سبع البور',
        approved: true, rating: 4.6, online: true,
        items: [Item('طماطة كيلو', 1000, '🍅'), Item('خيار كيلو', 1000, '🥒'), Item('بصل كيلو', 1000, '🧅')]),
    ShopOwner('كرار', 'لحوم سبع البور', '07819809464', 'لحوم', 'سبع البور',
        approved: true, rating: 4.8, online: true,
        items: [Item('لحم غنم كيلو', 18000, '🥩'), Item('دجاج كامل', 8000, '🍗')]),
    ShopOwner('سيف', 'مطعم سبع البور', '07819809464', 'مطعم', 'سبع البور',
        approved: true, rating: 4.9, online: true,
        items: [
          Item('دجاج شوي على الفحم', 13000, '🍗'),
          Item('دجاج برياني', 13000, '🍛'),
          Item('كباب لحم شوي', 15000, '🥩'),
          Item('همبركر', 3000, '🍔'),
          Item('شاورما لحم', 2000, '🌯'),
          Item('شاورما دجاج', 1500, '🌯'),
        ]),
  ];

  Map<String, List<Item>> defaultItems = {
    'الصيدلية': [Item('براسيتول', 1000, '💊')],
    'الخضروات': [Item('طماطة كيلو', 1000, '🍅')],
    'البقالة': [Item('رز كيلو', 2000, '🍚')],
    'الغاز': [Item('قنينة غاز', 8000, '🛢️')],
    'المولات': [Item('ملابس رجالية', 20000, '👕')],
    'اللحوم': [Item('لحم غنم كيلو', 18000, '🥩')],
    'المطعم': [Item('دجاج شوي على الفحم', 13000, '🍗')],
  };

  Widget greenField(String label) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.green, width: 3),
          borderRadius: BorderRadius.circular(10),
        ),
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
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم رفع $title')));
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
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم رفع $title')));
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> call911() async {
    final uri = Uri.parse('tel:911');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> callShop(ShopOwner s) async {
    final uri = Uri.parse('tel:07819809464');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('اتصال بصاحب ${s.type} - ${s.shopName}')));
    }
  }

  Future<void> openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/9647819809464');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void addToCart(Item item) {
    setState(() {
      var f = cart.where((e) => e.name == item.name);
      if (f.isEmpty) {
        item.qty = 1;
        item.added = true;
        cart.add(item);
      } else {
        f.first.qty++;
        f.first.added = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الاضافة - ${item.name}')));
  }

  void showRatingDialog(String captainName) {
    int stars = 5;
    String reason = 'تأخر علي';
    showDialog(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (c2, setD) {
            return AlertDialog(
              title: Text('شلون كان الكابتن؟ $captainName'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return IconButton(
                        icon: Icon(i < stars ? Icons.star : Icons.star_border, color: Colors.amber, size: 32),
                        onPressed: () => setD(() => stars = i + 1),
                      );
                    }),
                  ),
                  const Text('اذا عندك شكوى اختار السبب:'),
                  DropdownButton<String>(
                    value: reason,
                    isExpanded: true,
                    items: ['تأخر علي', 'طلب فلوس زايدة', 'تصرف مو زين', 'ما وصل الطلب', 'غيره']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setD(() => reason = v!),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c), child: const Text('تخطي')),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(c);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم ارسال تقييمك $stars - شكوى: $reason')),
                    );
                  },
                  child: const Text('⚠️ تبليغ / شكوى'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void sendOrderToCaptain(bool isKroh) {
    showDialog(
      context: context,
      builder: (c) {
        return AlertDialog(
          title: Text(isKroh ? '🚕 طلب كروه جديد' : '🛒 طلب مسواك جديد'),
          content: Text(isKroh
              ? 'من: سبع البور - شارع السوداني\nالى: سبع البور - المستشفى\nالسعر: 1000'
              : 'المواد: ${cart.map((e) => e.name).join(' + ')}\nسعر المواد: $cartTotal\nاجرة المسواك: $maswakFee\nاجرة التوصيل: $deliveryFee\nالمجموع: $grandTotal - كاش'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('❌ رفض')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ تم قبول الطلب')));
              },
              child: const Text('✅ قبول'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(c);
                showRatingDialog('كابتن احمد');
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('⚠️ تبليغ / شكوى'),
            ),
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
            children: ['تنبيه اول مرة ⚠️', 'ايقاف يوم واحد ⛔', 'ايقاف اسبوع ⛔', 'حظر نهائي 🚫'].map((e) {
              return ListTile(
                title: Text(e),
                onTap: () {
                  setState(() => cap.penalty = e);
                  Navigator.pop(c);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void openMapPage() {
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
                    options: MapOptions(center: LatLng(33.45, 44.28), zoom: 14.0),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.taktaki',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(33.45, 44.28),
                            width: 60,
                            height: 60,
                            child: const Column(
                              children: [Icon(Icons.location_pin, color: Colors.blue, size: 40), Text('📍 انت هنا')],
                            ),
                          ),
                          Marker(
                            point: LatLng(33.46, 44.29),
                            width: 60,
                            height: 60,
                            child: const Column(
                              children: [Icon(Icons.motorcycle, color: Colors.amber, size: 40), Text('🛺 الكابتن هنا')],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('📍 تم تحديد موقعك تلقائيا بواسطة GPS'),
                      const Text('🛺 الكابتن قريب منك'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('❌ رفض'))),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(c);
                                sendOrderToCaptain(true);
                              },
                              child: const Text('✅ قبول'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(c);
                                showRatingDialog('كابتن احمد');
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              child: const Text('⚠️ شكوى'),
                            ),
                          ),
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
              onPressed: () {
                if (ctrl.text.trim() == adminPassword) {
                  Navigator.pop(c);
                  setState(() {
                    adminUnlocked = true;
                    _index = 5;
                  });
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
                    Expanded(
                      child: ListView(
                        children: chatMessages.map((m) {
                          return Card(child: Padding(padding: const EdgeInsets.all(8), child: Text(m)));
                        }).toList(),
                      ),
                    ),
                    TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اكتب رسالتك هنا...', border: OutlineInputBorder())),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c), child: const Text('اغلاق')),
                ElevatedButton(
                  onPressed: () {
                    if (ctrl.text.isNotEmpty) {
                      setD(() {
                        chatMessages.add('الزبون: ${ctrl.text}');
                        ctrl.clear();
                      });
                    }
                  },
                  child: const Text('ارسال'),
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
            backgroundColor: const Color(0xFF0B2A4A),
            appBar: AppBar(title: Text('قسم $section - سبع البور')),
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
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(color: Colors.blue[100], borderRadius: BorderRadius.circular(28)),
                                child: const Center(child: Text('🏪', style: TextStyle(fontSize: 28))),
                              ),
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
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                  onPressed: () => callShop(shop),
                                  child: const Text('📞 اتصل بصاحب المحل', style: TextStyle(color: Colors.white)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                  onPressed: () => openChat(shop),
                                  child: const Text('💬 راسل صاحب المحل', style: TextStyle(color: Colors.white)),
                                ),
                              ),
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
                      leading: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                        child: Center(child: Text(e.emoji, style: const TextStyle(fontSize: 30))),
                      ),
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
                const Text('او اكتب طلبك بكيفك هنا - بدون صور', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                greenField('اكتب طلبك هنا... مثال: اريد علاج للصداع'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال طلبك لقسم $section - صاحب المحل راح يرد عليك')));
                        },
                        child: const Text('✅ ارسل الطلب', style: TextStyle(color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        onPressed: () {
                          if (shop != null) callShop(shop);
                        },
                        child: const Text('📞 اتصل بصاحب المحل', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                if (cart.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('السلة: المواد $cartTotal + مسواك $maswakFee + توصيل $deliveryFee = المجموع $grandTotal',
                      textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)),
                    onPressed: () => sendOrderToCaptain(false),
                    child: const Text('🛒 اطلب الآن - كاش', style: TextStyle(color: Colors.black)),
                  ),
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
    if (_index == 0) {
      body = _buildNewHome();
    } else if (_index == 1) {
      body = _buildShopOwnerRegister();
    } else if (_index == 2) {
      body = _buildCaptain();
    } else if (_index == 3) {
      body = _buildCustomer();
    } else if (_index == 4) {
      body = _buildShopOwnerDashboard();
    } else if (_index == 5) {
      body = _buildAdmin();
    } else {
      body = _buildNewHome();
    }
    return Scaffold(
      backgroundColor: const Color(0xFF0B2A4A),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index > 3 ? 0 : _index,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0B2A4A),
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
            const Icon(Icons.notifications, color: Colors.white),
            const SizedBox(width: 8),
            const Text('تكتكي 🛺', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(border: Border.all(color: Colors.cyan), borderRadius: BorderRadius.circular(20)),
              child: const Row(
                children: [Text('العراق - سبع البور', style: TextStyle(color: Colors.white)), Icon(Icons.location_on, color: Colors.cyan)],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.cyan)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('اطلب تكتك', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const Text('احجز رحلتك الآن بسرعة وأمان', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: openMapPage,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                      child: const Text('اطلب الآن', style: TextStyle(color: Colors.white)),
                    ),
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
            decoration: BoxDecoration(color: Colors.teal[800], borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('سوق سبع البور الكبير', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const Text('تسوق كل احتياجاتك من السوق', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const Text('🛒🏪', style: TextStyle(fontSize: 40)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _sectionCard('قسم المولات', 'Malls & Shopping', '🏬', () => openSectionDetail('المولات', 'مول'))),
            const SizedBox(width: 10),
            Expanded(child: _sectionCard('قسم الصيدلية', 'Pharmacy & Medical', '💊', () => openSectionDetail('الصيدلية', 'صيدلية'))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _sectionCard('قسم محلات البقالة', 'Grocery & Supermarkets', '🛒', () => openSectionDetail('البقالة', 'بقالة'))),
            const SizedBox(width: 10),
            Expanded(child: _sectionCard('قسم الغاز والبنزين', 'Gas & Fuel Delivery', '⛽🛢️', () => openSectionDetail('الغاز', 'غاز'))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _sectionCard('قسم الخضروات', 'Vegetables', '🥦🍅', () => openSectionDetail('الخضروات', 'خضروات'))),
            const SizedBox(width: 10),
            Expanded(child: _sectionCard('قسم اللحوم', 'Meat', '🥩', () => openSectionDetail('اللحوم', 'لحوم'))),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _sectionCard('قسم المطعم', 'Food', '🍗', () => openSectionDetail('المطعم', 'مطعم'))),
            const SizedBox(width: 10),
            Expanded(child: _sectionCard('تسجيل كابتن', 'Captain', '🧑‍✈️', () => setState(() => _index = 2))),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => showRatingDialog('كابتن احمد'),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('تقييم الزبائن ⭐⭐⭐', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text('آراء وتقييمات العملاء', style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      const Text('👍', style: TextStyle(fontSize: 28)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: call911,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.red[900], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red)),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('طوارئ 911 🚨', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text('اتصال سريع للطوارئ', style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      const Icon(Icons.notifications, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: askAdminPassword,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.yellow)),
            child: const Row(
              children: [
                Icon(Icons.lock, color: Colors.yellow),
                SizedBox(width: 8),
                Expanded(child: Text('الادارة - مقفولة بكلمة سر', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                Icon(Icons.arrow_forward_ios, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => setState(() => _index = 1),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
            child: const Row(
              children: [
                Icon(Icons.store, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('تسجيل صاحب محل - مول / صيدلية / بقالة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                Icon(Icons.arrow_forward_ios, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => setState(() => _index = 3),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
            child: const Row(
              children: [
                Icon(Icons.person_add, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('تسجيل زبون جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                Icon(Icons.arrow_forward_ios, color: Colors.white),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionCard(String title, String sub, String emoji, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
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
        ListTile(
          title: Text('صورة الهوية ${idUploaded ? '✅' : ''}', style: const TextStyle(color: Colors.white)),
          trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('الهوية')),
        ),
        ListTile(
          title: Text('صورة التكتك ${tuktukUploaded ? '✅' : ''}', style: const TextStyle(color: Colors.white)),
          trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('التكتك')),
        ),
        ListTile(
          title: Text('صورة الشخصية ${personalUploaded ? '✅' : ''}', style: const TextStyle(color: Colors.white)),
          trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('الشخصية')),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلبك للادارة')));
          },
          child: const Text('✅ ارسل طلب التسجيل', style: TextStyle(color: Colors.black)),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => _showWallet(),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: const Text('🟡 شحن المحفظة', style: TextStyle(color: Colors.white)),
        ),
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
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيلك')));
          },
          child: const Text('✅ سجلني', style: TextStyle(color: Colors.black)),
        ),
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
        DropdownButton<String>(
          value: selectedShopType,
          dropdownColor: Colors.white,
          isExpanded: true,
          items: ['صيدلية', 'مول', 'بقالة', 'غاز', 'خضروات', 'لحوم', 'مطعم'].map((e) {
            String label = e;
            if (e == 'صيدلية') label = '💊 صاحب صيدلية';
            if (e == 'مول') label = '🏬 صاحب مول';
            if (e == 'بقالة') label = '🛒 صاحب بقالة / ماركت';
            if (e == 'غاز') label = '⛽ صاحب غاز وبنزين';
            if (e == 'خضروات') label = '🥦 صاحب خضروات';
            if (e == 'لحوم') label = '🥩 صاحب لحوم';
            if (e == 'مطعم') label = '🍗 صاحب مطعم';
            return DropdownMenuItem(value: e, child: Text(label));
          }).toList(),
          onChanged: (v) => setState(() => selectedShopType = v!),
        ),
        const SizedBox(height: 12),
        greenField('الاسم الكامل - صاحب المحل'),
        const SizedBox(height: 10),
        greenField('اسم المحل - مثلا صيدلية النور'),
        const SizedBox(height: 10),
        greenField('رقم الهاتف'),
        const SizedBox(height: 10),
        greenField('المنطقة - سبع البور'),
        const SizedBox(height: 10),
        ListTile(
          title: const Text('صورة المحل / صورة شخصية', style: TextStyle(color: Colors.white)),
          trailing: IconButton(icon: const Icon(Icons.upload, color: Colors.white), onPressed: () => pickImage('الشخصية')),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.all(16)),
          onPressed: () {
            setState(() {
              shops.add(ShopOwner('صاحب جديد', 'محل جديد - $selectedShopType', '078xxxx', selectedShopType, 'سبع البور', approved: false));
            });
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ارسال طلبك كصاحب $selectedShopType للادارة')));
          },
          child: Text('✅ سجلني كصاحب $selectedShopType', style: const TextStyle(color: Colors.black)),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => setState(() => _index = 4),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: const Text('📦 لوحة صاحب المحل - اضف موادك', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildShopOwnerDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('لوحة صاحب المحل', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Text('اضف مادة جديدة لمحلك:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        greenField('اسم المادة - مثلا براسيتول'),
        const SizedBox(height: 8),
        greenField('سعر المادة'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم اضافة المادة لمحلك - الزبون راح يشوفها')));
                },
                child: const Text('➕ اضف المادة'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(onPressed: () => pickImage('الشخصية'), child: const Text('🖼️ اضف صورة المادة')),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('طلبات الزبائن - رد عليهم:', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ...shopOrders.map((o) {
          return Card(
            child: ListTile(
              title: Text('${o['section']} - ${o['customer']}'),
              subtitle: Text('${o['text']}\nالحالة: ${o['status']}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () {
                      setState(() => o['status'] = 'متوفر ✅');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () {
                      setState(() => o['status'] = 'مو متوفر ❌');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.chat, color: Colors.blue),
                    onPressed: () {
                      if (shops.isNotEmpty) openChat(shops.first);
                    },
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
                leading: Container(
                  width: 48,
                  height: 32,
                  decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(6)),
                  child: const Center(child: Text('NEO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                ),
                title: const Text('الشحن عن طريق بطاقة نيو'),
                onTap: () {
                  Navigator.pop(c);
                  _showChargeForm('بطاقة نيو');
                },
              ),
              ListTile(
                leading: Container(
                  width: 48,
                  height: 32,
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                  child: const Center(child: Text('MC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                ),
                title: const Text('الشحن عن طريق بطاقة ماستر كارد'),
                onTap: () {
                  Navigator.pop(c);
                  _showChargeForm('بطاقة ماستر كارد');
                },
              ),
              const Text('الاشتراك الأسبوعي: 5000 دينار'),
              const Text('الاشتراك الشهري: 20000 دينار'),
              const Text('الرقم: 07819809464'),
              const Text('واتساب فقط'),
              ElevatedButton(onPressed: openWhatsApp, child: const Text('مراسلة عبر واتساب')),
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
            ElevatedButton(
              onPressed: () {
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الإرسال')));
              },
              child: const Text('✅ إرسال'),
            ),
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
                      Expanded(
                        child: Column(
                          children: [
                            Container(height: 80, color: Colors.grey[300], child: const Center(child: Text('👤\nالشخصية'))),
                            const Text('الشخصية'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          children: [
                            Container(height: 80, color: Colors.grey[300], child: const Center(child: Text('🪪\nالهوية'))),
                            const Text('الهوية'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          children: [
                            Container(height: 80, color: Colors.grey[300], child: const Center(child: Text('🛺\nالتكتك'))),
                            const Text('التكتك'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          onPressed: () {
                            setState(() => cap['status'] = 'تمت الموافقة ✅');
                          },
                          child: const Text('✅ موافقة', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () {
                            setState(() => cap['status'] = 'تم الرفض ❌');
                          },
                          child: const Text('❌ رفض', style: TextStyle(color: Colors.white)),
                        ),
                      ),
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
        Row(
          children: [
            Expanded(child: _statCard('كروه', '${allOrders.where((e) => e.type.contains('كروه')).length}')),
            Expanded(child: _statCard('مسواك', '${allOrders.where((e) => e.type.contains('مسواك')).length}')),
          ],
        ),
        _pendingCaptainsWidget(),
        const SizedBox(height: 16),
        const Text('طلبات اصحاب المحلات - وافق عليهم', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
        ...shopOrders.map((o) {
          return Card(child: ListTile(title: Text('${o['section']} - ${o['customer']}'), subtitle: Text('${o['text']}\nالحالة: ${o['status']}')));
        }),
        ...captains.map((c) {
          return Card(
            child: ListTile(
              title: Text('${c.name} - ⭐ ${c.rating}'),
              subtitle: Text('شكاوي: ${c.complaints} - عقوبة: ${c.penalty}'),
              trailing: ElevatedButton(onPressed: () => applyPenalty(c), child: const Text('عقوبة')),
            ),
          );
        }),
      ],
    );
  }

  Widget _statCard(String title, String value) {
    return Card(
      color: Colors.yellow[100],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
