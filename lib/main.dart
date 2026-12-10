import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
  bool isSending = false;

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

  String formatPhone(String raw) {
    String p = raw.trim().replaceAll(' ', '');
    if (p.startsWith('0')) p = p.substring(1);
    if (p.startsWith('+964')) return p;
    if (p.startsWith('964')) return '+$p';
    return '+964$p';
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
    setState(() {
      isSending = true;
    });
    String fullPhone = formatPhone(phoneCtrl.text);
    showMsg('جاري ارسال SMS الى $fullPhone ...');
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: fullPhone,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        if (!mounted) return;
        setState(() {
          isSending = false;
        });
        goToHome();
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!mounted) return;
        setState(() {
          isSending = false;
        });
        showMsg('فشل ارسال SMS: ${e.message}');
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!mounted) return;
        setState(() {
          isSending = false;
        });
        showMsg('تم ارسال الكود SMS على $fullPhone');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (c) => CodePage(
              name: nameCtrl.text,
              phone: fullPhone,
              type: userType,
              tuktuk: tuktukCtrl.text,
              verificationId: verificationId,
              driverPhotoPath: driverPhotoPath,
              tuktukPhotoPath: tuktukPhotoPath,
            ),
          ),
        );
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
      timeout: Duration(seconds: 60),
    );
  }

  void goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (c) => HomePage(
          name: nameCtrl.text,
          phone: formatPhone(phoneCtrl.text),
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
                      onPressed: isSending ? null : goToCode,
                      child: Text(
                        isSending ? 'جاري ارسال SMS...' : 'ارسل الكود SMS - $userType',
                        style: TextStyle(fontSize: 20, color: Colors.black),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text('الكود راح يجي SMS على السيم كارت، مو بالشاشة', style: TextStyle(color: Colors.grey, fontSize: 12)),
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
  final String verificationId;
  final String? driverPhotoPath;
  final String? tuktukPhotoPath;
  const CodePage({super.key, required this.name, required this.phone, required this.type, required this.tuktuk, required this.verificationId, this.driverPhotoPath, this.tuktukPhotoPath});
  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  TextEditingController codeCtrl = TextEditingController();
  bool isChecking = false;

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void checkCode() async {
    if (codeCtrl.text.length < 6) {
      showMsg('اكتب الكود 6 ارقام اللي اجاك SMS');
      return;
    }
    setState(() {
      isChecking = true;
    });
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: codeCtrl.text.trim(),
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!mounted) return;
      showMsg('تم التأكيد، اهلا بيك ${widget.name}');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (c) => HomePage(
            name: widget.name,
            phone: widget.phone,
            type: widget.type,
            driverPhotoPath: widget.driverPhotoPath,
            tuktukPhotoPath: widget.tuktukPhotoPath,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isChecking = false;
      });
      showMsg('الكود غلط، تأكد من SMS وحاول مرة ثانية');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تأكيد الرقم'), backgroundColor: Colors.amber),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Text('دزينا الكود SMS على', style: TextStyle(fontSize: 18)),
            SizedBox(height: 5),
            Text(widget.phone, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('افتح الرسائل بالتلفون، واكتب الكود هنا', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 25),
            TextField(
              controller: codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, letterSpacing: 10),
              decoration: InputDecoration(
                labelText: 'الكود 6 ارقام',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                onPressed: isChecking ? null : checkCode,
                child: Text(isChecking ? 'جاري التأكيد...' : 'تأكيد ودخول', style: TextStyle(fontSize: 20, color: Colors.black)),
              ),
            ),
            SizedBox(height: 15),
            Text('اذا ما اجاك الكود، انتظر دقيقة، وتأكد من الشبكة', style: TextStyle(color: Colors.grey)),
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
  LatLng? pickedPoint;
  int price = 1500;
  double distanceKm = 0;
  bool inside = true;

  LatLng sabaaCenter = LatLng(33.4300, 44.3000);

  void calcPrice(LatLng p) {
    final Distance dist = Distance();
    double km = dist.as(LengthUnit.Kilometer, sabaaCenter, p);
    setState(() {
      pickedPoint = p;
      distanceKm = km;
      if (km <= 15) {
        inside = true;
        price = 1500;
      } else {
        inside = false;
        double extra = km - 15;
        int blocks = (extra / 2).ceil();
        price = 2500 + (blocks * 500);
      }
    });
  }

  void orderNow() {
    if (pickedPoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('دوس على الخريطة، وين تريد تروح؟')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم طلب التكتك، السعر $price دينار، السائق جايك')));
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (c) => RegisterPage()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تكتكي - اهلا ${widget.name}'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(onPressed: logout, icon: Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            color: Colors.amber[100],
            child: Row(
              children: [
                if (widget.type == 'سائق' && widget.driverPhotoPath != null)
                  CircleAvatar(radius: 25, backgroundImage: FileImage(File(widget.driverPhotoPath!))),
                if (widget.type == 'سائق' && widget.driverPhotoPath == null)
                  CircleAvatar(radius: 25, child: Icon(Icons.person)),
                if (widget.type == 'زبون')
                  CircleAvatar(radius: 25, child: Text(widget.name.isEmpty ? 'ت' : widget.name[0])),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.name} - ${widget.type}', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(widget.phone, style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 13,
                onTap: (tapPos, point) {
                  calcPrice(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: sabaaCenter,
                      width: 60,
                      height: 60,
                      child: Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                    if (pickedPoint != null)
                      Marker(
                        point: pickedPoint!,
                        width: 60,
                        height: 60,
                        child: Icon(Icons.flag, color: Colors.green, size: 40),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(15),
            color: Colors.white,
            child: Column(
              children: [
                Text(
                  pickedPoint == null ? 'دوس على الخريطة، وين تريد تروح؟' : inside ? 'داخل سبع البور - ثابت' : 'خارج سبع البور - ${distanceKm.toStringAsFixed(1)} كم',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text('السعر: $price دينار', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                SizedBox(height: 5),
                Text('داخل سبع البور 1500 ثابت | خارج 2500 + 500 كل 2 كم - GPS يحسب، مو انت', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
                SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                    onPressed: orderNow,
                    child: Text('اطلب تكتك - $price دينار', style: TextStyle(fontSize: 20, color: Colors.black)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  class CodePage extends StatefulWidget {
  final String name;
  final String phone;
  final String type;
  final String tuktuk;
  final String verificationId;
  final String? driverPhotoPath;
  final String? tuktukPhotoPath;
  const CodePage({super.key, required this.name, required this.phone, required this.type, required this.tuktuk, required this.verificationId, this.driverPhotoPath, this.tuktukPhotoPath});
  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  TextEditingController codeCtrl = TextEditingController();
  bool isChecking = false;

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void checkCode() async {
    if (codeCtrl.text.length < 6) {
      showMsg('اكتب الكود 6 ارقام اللي اجاك SMS');
      return;
    }
    setState(() {
      isChecking = true;
    });
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: codeCtrl.text.trim(),
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!mounted) return;
      showMsg('تم التأكيد، اهلا بيك ${widget.name}');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (c) => HomePage(
            name: widget.name,
            phone: widget.phone,
            type: widget.type,
            driverPhotoPath: widget.driverPhotoPath,
            tuktukPhotoPath: widget.tuktukPhotoPath,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isChecking = false;
      });
      showMsg('الكود غلط، تأكد من SMS وحاول مرة ثانية');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تأكيد الرقم'), backgroundColor: Colors.amber),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Text('دزينا الكود SMS على', style: TextStyle(fontSize: 18)),
            SizedBox(height: 5),
            Text(widget.phone, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('افتح الرسائل بالتلفون، واكتب الكود هنا', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 25),
            TextField(
              controller: codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, letterSpacing: 10),
              decoration: InputDecoration(
                labelText: 'الكود 6 ارقام',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                onPressed: isChecking ? null : checkCode,
                child: Text(isChecking ? 'جاري التأكيد...' : 'تأكيد ودخول', style: TextStyle(fontSize: 20, color: Colors.black)),
              ),
            ),
            SizedBox(height: 15),
            Text('اذا ما اجاك الكود، انتظر دقيقة، وتأكد من الشبكة', style: TextStyle(color: Colors.grey)),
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
  LatLng? pickedPoint;
  int price = 1500;
  double distanceKm = 0;
  bool inside = true;

  LatLng sabaaCenter = LatLng(33.4300, 44.3000);

  void calcPrice(LatLng p) {
    final Distance dist = Distance();
    double km = dist.as(LengthUnit.Kilometer, sabaaCenter, p);
    setState(() {
      pickedPoint = p;
      distanceKm = km;
      if (km <= 15) {
        inside = true;
        price = 1500;
      } else {
        inside = false;
        double extra = km - 15;
        int blocks = (extra / 2).ceil();
        price = 2500 + (blocks * 500);
      }
    });
  }

  void orderNow() {
    if (pickedPoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('دوس على الخريطة، وين تريد تروح؟')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم طلب التكتك، السعر $price دينار، السائق جايك')));
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (c) => RegisterPage()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تكتكي - اهلا ${widget.name}'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(onPressed: logout, icon: Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            color: Colors.amber[100],
            child: Row(
              children: [
                if (widget.type == 'سائق' && widget.driverPhotoPath != null)
                  CircleAvatar(radius: 25, backgroundImage: FileImage(File(widget.driverPhotoPath!))),
                if (widget.type == 'سائق' && widget.driverPhotoPath == null)
                  CircleAvatar(radius: 25, child: Icon(Icons.person)),
                if (widget.type == 'زبون')
                  CircleAvatar(radius: 25, child: Text(widget.name.isEmpty ? 'ت' : widget.name[0])),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.name} - ${widget.type}', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(widget.phone, style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 13,
                onTap: (tapPos, point) {
                  calcPrice(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: sabaaCenter,
                      width: 60,
                      height: 60,
                      child: Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                    if (pickedPoint != null)
                      Marker(
                        point: pickedPoint!,
                        width: 60,
                        height: 60,
                        child: Icon(Icons.flag, color: Colors.green, size: 40),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(15),
            color: Colors.white,
            child: Column(
              children: [
                Text(
                  pickedPoint == null ? 'دوس على الخريطة، وين تريد تروح؟' : inside ? 'داخل سبع البور - ثابت' : 'خارج سبع البور - ${distanceKm.toStringAsFixed(1)} كم',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text('السعر: $price دينار', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                SizedBox(height: 5),
                Text('داخل سبع البور 1500 ثابت | خارج 2500 + 500 كل 2 كم - GPS يحسب، مو انت', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
                SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                    onPressed: orderNow,
                    child: Text('اطلب تكتك - $price دينار', style: TextStyle(fontSize: 20, color: Colors.black)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
  }    
