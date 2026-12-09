import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void goToCode() {
    if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) {
      showMsg('اكتب اسمك ورقمك');
      return;
    }
    if (userType == 'سائق' && tuktukCtrl.text.isEmpty) {
      showMsg('اكتب رقم التكتك');
      return;
    }
    String code = (1000 + Random().nextInt(9000)).toString();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (c) => CodePage(
          name: nameCtrl.text,
          phone: phoneCtrl.text,
          type: userType,
          tuktuk: tuktukCtrl.text,
          correctCode: code,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(
              'Meta_AI_AQP5p7eLtF1fZySJJft25_TglSF-kMmbauDRfZ7P20JEV96sItrXSjufaRXaINrRo41ekJLdqrStr3uKxkjTwsUx_20261210_015758.jpg',
              width: double.infinity,
              height: 260,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('تكتي في سبع البور', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 15),
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.amber,
                    child: Text(
                      nameCtrl.text.isEmpty ? 'ت' : nameCtrl.text[0],
                      style: TextStyle(fontSize: 35, color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(height: 15),
                  Text('انت شنو؟', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
                    onChanged: (v) {
                      setState(() {});
                    },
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
                        Text('السائق: راح يجيك كود على رقمك', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  if (userType == 'زبون')
                    Text('الزبون: راح يجيك كود على رقمك', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                      onPressed: goToCode,
                      child: Text('ارسل الكود - $userType', style: TextStyle(fontSize: 22, color: Colors.black)),
                    ),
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

class CodePage extends StatefulWidget {
  final String name;
  final String phone;
  final String type;
  final String tuktuk;
  final String correctCode;
  const CodePage({super.key, required this.name, required this.phone, required this.type, required this.tuktuk, required this.correctCode});
  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  TextEditingController codeCtrl = TextEditingController();

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> checkCode() async {
    if (codeCtrl.text == widget.correctCode) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('name', widget.name);
      await prefs.setString('phone', widget.phone);
      await prefs.setString('type', widget.type);
      await prefs.setString('tuktuk', widget.tuktuk);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (c) => HomePage(
            name: widget.name,
            phone: widget.phone,
            type: widget.type,
          ),
        ),
      );
    } else {
      showMsg('الكود غلط - جرب مرة ثانية');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(
              'Meta_AI_AQP5p7eLtF1fZySJJft25_TglSF-kMmbauDRfZ7P20JEV96sItrXSjufaRXaINrRo41ekJLdqrStr3uKxkjTwsUx_20261210_015758.jpg',
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.sms, size: 60, color: Colors.amber),
                  SizedBox(height: 15),
                  Text('دزينا كود على رقمك', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('${widget.phone}', style: TextStyle(fontSize: 18)),
                  Text('انت ${widget.type} - ${widget.name}', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.amber[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text('الكود مالك للتجربة:', style: TextStyle(color: Colors.grey)),
                        Text(widget.correctCode, style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, letterSpacing: 5)),
                        Text('هسه يطلع هنا للتجربة، بعدين يجي SMS حقيقي', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, letterSpacing: 10, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: 'اكتب الكود - 4 ارقام',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                      onPressed: checkCode,
                      child: Text('تأكيد الكود', style: TextStyle(fontSize: 22, color: Colors.black)),
                    ),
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

class HomePage extends StatefulWidget {
  final String name;
  final String phone;
  final String type;
  const HomePage({super.key, required this.name, required this.phone, required this.type});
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
            Image.asset(
              'Meta_AI_AQP5p7eLtF1fZySJJft25_TglSF-kMmbauDRfZ7P20JEV96sItrXSjufaRXaINrRo41ekJLdqrStr3uKxkjTwsUx_20261210_015758.jpg',
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 10),
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.amber,
              child: Text(widget.name.isEmpty ? 'ت' : widget.name[0], style: TextStyle(fontSize: 28, color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 5),
            Text('اهلا ${widget.name} - انت ${widget.type} - تم التأكيد ✅'),
            Text('${widget.phone}'),
            Text('سبع البور + 15 كم'),
            SizedBox(height: 5),
            Text('دوس على الخريطة حتى تحدد مكانك', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 10),
            SizedBox(
              height: 280,
              child: FlutterMap(
                mapController: mapCtrl,
                options: MapOptions(
                  initialCenter: customerPos,
                  initialZoom: 13,
                  onTap: (tapPos, latlng) {
                    setState(() {
                      customerPos = latlng;
                      driverPos = LatLng(latlng.latitude + 0.01, latlng.longitude + 0.01);
                    });
                    showMsg('هذا مكانك الجديد');
                  },
                ),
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
            SizedBox(height: 10),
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
