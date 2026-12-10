import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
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

  void goToCode() {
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
  final String? driverPhotoPath;
  final String? tuktukPhotoPath;
  const CodePage({super.key, required this.name, required this.phone, required this.type, required this.tuktuk, required this.correctCode, this.driverPhotoPath, this.tuktukPhotoPath});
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
      if (widget.driverPhotoPath != null) await prefs.setString('driverPhoto', widget.driverPhotoPath!);
      if (widget.tuktukPhotoPath != null) await prefs.setString('tuktukPhoto', widget.tuktukPhotoPath!);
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
                       
