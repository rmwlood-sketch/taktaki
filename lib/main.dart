import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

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
  String? driverPhotoPath;
  String? tuktukPhotoPath;
  final ImagePicker picker = ImagePicker();

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> pickDriverPhoto() async {
    final XFile? img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        driverPhotoPath = img.path;
      });
      showMsg('تم رفع صورتك');
    }
  }

  Future<void> pickTuktukPhoto() async {
    final XFile? img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        tuktukPhotoPath = img.path;
      });
      showMsg('تم رفع صورة التكتك');
    }
  }

  void goToCode() async {
    if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) {
      showMsg('اكتب اسمك ورقمك');
      return;
    }
    if (userType == 'سائق' && tuktukCtrl.text.isEmpty) {
      showMsg('اكتب رقم التكتك');
      return;
    }
    if (userType == 'سائق' && driverPhotoPath == null) {
      showMsg('السائق لازم يرفع صورته');
      return;
    }
    if (userType == 'سائق') {
      String msg = 'مرحبا، اريد التسجيل كابتن في تطبيق تكتكي\nالاسم: ${nameCtrl.text}\nالرقم: ${phoneCtrl.text}\nرقم التكتك: ${tuktukCtrl.text}';
      String url = 'https://wa.me/9647892333849?text=${Uri.encodeComponent(msg)}';
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        showMsg('ما كدرت افتح الواتساب');
      }
      return;
    }
    goToHome();
  }

  void goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (c) => HomePage(
          name: nameCtrl.text,
          phone: phoneCtrl.text,
          type: userType,
          driverPhotoPath: driverPhotoPath,
          tuktukPhotoPath: tuktukPhotoPath,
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
                  if (userType == 'زبون')
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.amber,
                          child: Text(
                            nameCtrl.text.isEmpty ? 'ت' : nameCtrl.text[0],
                            style: TextStyle(fontSize: 35, color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text('الزبون بدون صورة - خصوصية', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  if (userType == 'سائق')
                    Column(
                      children: [
                        GestureDetector(
                          onTap: pickDriverPhoto,
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.amber,
                            backgroundImage: driverPhotoPath != null ? FileImage(File(driverPhotoPath!)) : null,
                            child: driverPhotoPath == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.camera_alt, size: 30, color: Colors.black),
                                      Text('صورتك', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text('دوس على الدائرة حتى ترفع صورتك', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        SizedBox(height: 10),
                        GestureDetector(
                          onTap: pickTuktukPhoto,
                          child: Container(
                            width: double.infinity,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                              image: tuktukPhotoPath != null
                                  ? DecorationImage(image: FileImage(File(tuktukPhotoPath!)), fit: BoxFit.cover)
                                  : null,
                            ),
                            child: tuktukPhotoPath == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.local_taxi, size: 30),
                                      Text('دوس هنا حتى ترفع صورة التكتك'),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                      ],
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
                      hintText: '07819806494',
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
                        Text('السائق: لازم يرفع صورته وصورة التكتك', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  if (userType == 'زبون')
                    Text('الزبون: بدون صورة - السائق ما يشوف صورتك', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                      onPressed: goToCode,
                      child: Text(
                        userType == 'سائق' ? 'سجل كابتن عبر واتساب' : 'دخول كزبون - بدون كود',
                        style: TextStyle(fontSize: 20, color: Colors.black),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    userType == 'سائق' ? 'السائق: راح يحولك واتساب، مثل بلي، وترسل طلب التسجيل' : 'الزبون: تدخل مباشرة للخريطة، بدون كود',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                    textAlign: TextAlign.center,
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
  final String? driverPhotoPath;
  final String? tuktukPhotoPath;
  const HomePage({super.key, required this.name, required this.phone, required this.type, this.driverPhotoPath, this.tuktukPhotoPath});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  LatLng center = LatLng(33.4300, 44.3000);
  LatLng? dest;
  double price = 0;
  String priceText = 'اختار مكان الوصول على الخريطة';
  TextEditingController destCtrl = TextEditingController();

  double calcDistance(LatLng a, LatLng b) {
    double R = 6371;
    double dLat = (b.latitude - a.latitude) * 3.14159 / 180;
    double dLng = (b.longitude - a.longitude) * 3.14159 / 180;
    double x = dLat * dLat + (3.14159 / 180 * a.latitude).abs() * dLng * dLng;
    double d = 2 * R * 3.14159 / 180 * 0.5;
    double dist = 0;
    double latDiff = (b.latitude - a.latitude).abs() * 111;
    double lngDiff = (b.longitude - a.longitude).abs() * 111;
    dist = (latDiff * latDiff + lngDiff * lngDiff);
    dist = dist > 0 ? (dist) : 0;
    return dist;
  }

  void onTapMap(LatLng p) {
    setState(() {
      dest = p;
      double dist = calcDistance(center, p);
      double km = dist / 10;
      if (km <= 15) {
        price = 1500;
        priceText = 'داخل سبع البور - السعر: 1500 دينار';
      } else {
        double extra = ((km - 15) / 2) * 500;
        price = 2500 + extra;
        priceText = 'خارج سبع البور - السعر: ${price.toInt()} دينار - المسافة: ${km.toStringAsFixed(1)} كم';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تكتكي - ${widget.name}'),
        backgroundColor: Colors.amber,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 13,
                onTap: (tap, p) => onTapMap(p),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: center,
                      width: 60,
                      height: 60,
                      child: Icon(Icons.location_on, size: 50, color: Colors.red),
                    ),
                    if (dest != null)
                      Marker(
                        point: dest!,
                        width: 60,
                        height: 60,
                        child: Icon(Icons.flag, size: 50, color: Colors.green),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(15),
              child: Column(
                children: [
                  Text('مرحبا ${widget.name}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('نوع الحساب: ${widget.type} - رقمك: ${widget.phone}', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 10),
                  TextField(
                    controller: destCtrl,
                    decoration: InputDecoration(
                      labelText: 'وين تريد تروح؟ اكتب العنوان',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(10)),
                    child: Text(priceText, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  ),
                  SizedBox(height: 10),
                  Text('دوس على الخريطة حتى تختار مكان الوصول - داخل سبع البور 1500، خارجها 2500 + 500 لكل 2 كم', style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                  SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                      onPressed: () {
                        if (dest == null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('اختار مكان الوصول على الخريطة اولاً')));
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم طلب التكتك - السائق جايك - السعر: ${price.toInt()} دينار')));
                      },
                      child: Text('اطلب تكتك الآن - ${price.toInt()} دينار', style: TextStyle(fontSize: 20, color: Colors.black)),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () async {
                        String msg = 'مرحبا، اريد تكتك من تكتكي - الاسم: ${widget.name} - الرقم: ${widget.phone} - الوجهة: ${destCtrl.text} - السعر: ${price.toInt()}';
                        String url = 'https://wa.me/9647892333849?text=${Uri.encodeComponent(msg)}';
                        final Uri uri = Uri.parse(url);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Text('اطلب عبر واتساب', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
