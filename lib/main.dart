import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تكتكي',
      home: RegisterPage(),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  TextEditingController nameCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController tuktukCtrl = TextEditingController();
  String userType = 'زبون';
  XFile? pickedImage;
  ImagePicker picker = ImagePicker();

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (c) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('اخذ صورة بالكاميرا'),
              onTap: () async {
                Navigator.pop(context);
                XFile? img = await picker.pickImage(source: ImageSource.camera);
                if (img != null) {
                  setState(() {
                    pickedImage = img;
                  });
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.photo),
              title: Text('اختار من الاستوديو'),
              onTap: () async {
                Navigator.pop(context);
                XFile? img = await picker.pickImage(source: ImageSource.gallery);
                if (img != null) {
                  setState(() {
                    pickedImage = img;
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> saveAndGo() async {
    if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) {
      showMsg('اكتب اسمك ورقمك');
      return;
    }
    if (pickedImage == null) {
      showMsg('اختار صورتك اول');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', nameCtrl.text);
    await prefs.setString('phone', phoneCtrl.text);
    await prefs.setString('type', userType);
    await prefs.setString('photo', pickedImage!.path);
    await prefs.setString('tuktuk', tuktukCtrl.text);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (c) => HomePage(
          name: nameCtrl.text,
          phone: phoneCtrl.text,
          type: userType,
          photoPath: pickedImage!.path,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 40),
            Text(
              'تكتكي',
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
            ),
            Text('تكسي تكتك بغداد - سبع البور'),
            SizedBox(height: 20),
            GestureDetector(
              onTap: pickImage,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: pickedImage != null ? FileImage(File(pickedImage!.path)) : null,
                    child: pickedImage == null
                        ? Icon(Icons.person, size: 70, color: Colors.white)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.amber,
                      child: Icon(Icons.camera_alt, color: Colors.black, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text('دوس على الصورة حتى تختار صورتك', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 20),
            Text(
              'انت شنو؟',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: userType == 'زبون' ? Colors.amber : Colors.grey[300],
                    ),
                    onPressed: () {
                      setState(() {
                        userType = 'زبون';
                      });
                    },
                    child: Text('زبون', style: TextStyle(fontSize: 20, color: Colors.black)),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: userType == 'سائق' ? Colors.amber : Colors.grey[300],
                    ),
                    onPressed: () {
                      setState(() {
                        userType = 'سائق';
                      });
                    },
                    child: Text('سائق', style: TextStyle(fontSize: 20, color: Colors.black)),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'اسمك الكامل',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            SizedBox(height: 15),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'رقم الموبايل',
                hintText: '07xxxxxxxxx',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            SizedBox(height: 15),
            if (userType == 'سائق')
              Column(
                children: [
                  TextField(
                    controller: tuktukCtrl,
                    decoration: InputDecoration(
                      labelText: 'رقم التكتك',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.local_taxi),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text('السائق: راح توصلك طلبات الزبائن', style: TextStyle(color: Colors.grey)),
                ],
              ),
            if (userType == 'زبون')
              Text('الزبون: راح تطلب تكتك، وتشوف السائق جاي عليك', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                onPressed: saveAndGo,
                child: Text(
                  'سجل دخول - $userType',
                  style: TextStyle(fontSize: 22, color: Colors.black),
                ),
              ),
            ),
            SizedBox(height: 15),
            Text('بالتسجيل، انت توافق على شروط تكتكي', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String name;
  final String phone;
  final String type;
  final String photoPath;
  const HomePage({super.key, required this.name, required this.phone, required this.type, required this.photoPath});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String status = 'تكتك متوفر الان';
  LatLng customerPos = LatLng(33.48, 44.28);
  LatLng driverPos = LatLng(33.49, 44.29);
  Timer? driverTimer;
  MapController mapCtrl = MapController();
  bool isRequesting = false;

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> getMyLocation() async {
    bool service = await Geolocator.isLocationServiceEnabled();
    if (!service) {
      showMsg('شغل GPS من التلفون');
      return;
    }
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    Position pos = await Geolocator.getCurrentPosition();
    setState(() {
      customerPos = LatLng(pos.latitude, pos.longitude);
      driverPos = LatLng(pos.latitude + 0.01, pos.longitude + 0.01);
    });
    mapCtrl.move(customerPos, 15);
    showMsg('هذا مكانك الحقيقي');
  }

  void startDriverMoving() {
    driverTimer?.cancel();
    setState(() {
      isRequesting = true;
      status = 'السائق جاي عليك بالطريق...';
    });
    driverTimer = Timer.periodic(Duration(seconds: 2), (t) {
      setState(() {
        double newLat = driverPos.latitude + (customerPos.latitude - driverPos.latitude) * 0.2;
        double newLng = driverPos.longitude + (customerPos.longitude - driverPos.longitude) * 0.2;
        driverPos = LatLng(newLat, newLng);
        double dist = Distance().as(LengthUnit.Meter, driverPos, customerPos);
        if (dist < 50) {
          status = 'وصل السائق يمك';
          showMsg('وصل السائق يمك');
          t.cancel();
          isRequesting = false;
        } else {
          status = 'السائق جاي عليك - باقي ${dist.toInt()} متر';
        }
      });
    });
  }

  @override
  void dispose() {
    driverTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDriver = widget.type == 'سائق';
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 40),
            CircleAvatar(
              radius: 35,
              backgroundImage: FileImage(File(widget.photoPath)),
            ),
            SizedBox(height: 5),
            Text('تكتكي', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            Text('اهلا ${widget.name} - انت ${widget.type}'),
            Text('${widget.phone}'),
            Text('سبع البور + 15 كم'),
            SizedBox(height: 10),
            SizedBox(
              height: 300,
              child: FlutterMap(
                mapController: mapCtrl,
                options: MapOptions(initialCenter: customerPos, initialZoom: 13),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.taktaki',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: customerPos,
                        width: 60,
                        height: 60,
                        child: Column(
                          children: [
                            Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                            Text('انت', style: TextStyle(fontWeight: FontWeight.bold, backgroundColor: Colors.white)),
                          ],
                        ),
                      ),
                      Marker(
                        point: driverPos,
                        width: 60,
                        height: 60,
                        child: Column(
                          children: [
                            Icon(Icons.local_taxi, color: Colors.amber, size: 40),
                            Text('السائق', style: TextStyle(fontWeight: FontWeight.bold, backgroundColor: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(status, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(isDriver ? 'انت سائق - انتظرك طلب جديد' : 'ازرق = انت - اصفر = السائق'),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: getMyLocation,
                  child: Text('جيب مكاني الحقيقي - GPS'),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: TextField(decoration: InputDecoration(labelText: 'من | نقطة الانطلاق', border: OutlineInputBorder())),
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: TextField(decoration: InputDecoration(labelText: 'الى | الوجهة', border: OutlineInputBorder())),
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: isDriver ? Colors.green : Colors.amber),
                  onPressed: () {
                    if (isDriver) {
                      setState(() {
                        status = 'انت متاح الان - بانتظار طلب';
                      });
                      showMsg('انت متاح الان كسائق');
                      return;
                    }
                    if (isRequesting) {
                      showMsg('السائق جاي عليك هسه');
                      return;
                    }
                    startDriverMoving();
                    showMsg('جاري البحث عن اقرب سائق...');
                  },
                  child: Text(
                    isDriver ? 'انا متاح - استقبل طلبات' : 'اطلب التكتك - 1500 دينار',
                    style: TextStyle(fontSize: 20, color: Colors.black),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(onPressed: () { showMsg('تم نسخ رابط التطبيق'); }, child: Text('مشاركة')),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () {
                        setState(() {
                          status = 'تم ارسال تنبيه 911';
                        });
                        showMsg('تم ارسال موقعك الى 911');
                      },
                      child: Text('911 طوارئ', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(onPressed: () { showMsg('الرئيسية'); }, child: Text('الرئيسية')),
                TextButton(onPressed: () { showMsg('رحلاتي'); }, child: Text('رحلاتي')),
                TextButton(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.clear();
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => RegisterPage()));
                  },
                  child: Text('تسجيل خروج'),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
