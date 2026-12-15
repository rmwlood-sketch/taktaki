import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  runApp(const TaktakiApp());
}

class Product {
  String name; String price; String image; String video; String shop;
  Product({required this.name, required this.price, required this.image, required this.video, required this.shop});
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
      theme: ThemeData(primarySwatch: Colors.orange, fontFamily: 'Cairo'),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  String adminPassword = 'شيبان القيسي';
  String adminPhone = '07819809464';
  double walletBalance = 0;
  List<Map<String, dynamic>> customers = [];
  List<CaptainInfo> captains = [
    CaptainInfo(name: 'كابتن احمد', phone: '07800000001', vehicleType: 'تكتك', vehicleNumber: '12345', vehicleColor: 'احمر', photo: ''),
    CaptainInfo(name: 'كابتن علي', phone: '07800000002', vehicleType: 'دراجة', vehicleNumber: '67890', vehicleColor: 'اسود', photo: ''),
  ];
  List<Map<String, dynamic>> orders = [];
  List<Product> products = [];
  List<Map<String, String>> myChats = [];
  LatLng? customerPos;
  LatLng? captainPos;
  String selectedSection = '';

  List<Map<String, String>> sections = [
    {'name': 'بقالة وخضرة', 'image': 'https://images.unsplash.com/photo-1542838132-92c7b3f7a1e6?w=400'},
    {'name': 'صيدلية', 'image': 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=400'},
    {'name': 'مطعم واكلات جاهزة', 'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400'},
    {'name': 'لحوم ودجاج', 'image': 'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=400'},
    {'name': 'فواكه', 'image': 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400'},
    {'name': 'حلويات', 'image': 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=400'},
    {'name': 'مشروبات غازية', 'image': 'https://images.unsplash.com/photo-1629203851122-3726ecdf080e?w=400'},
    {'name': 'غاز وبانزين ودهن', 'image': 'https://images.unsplash.com/photo-1527018601619-a508a2be00cd?w=400'},
    {'name': 'ملابس شتوية وصيفية', 'image': 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400'},
    {'name': 'مواد بناء', 'image': 'https://images.unsplash.com/photo-1503387762-592deb58ef4e?w=400'},
    {'name': 'موبايلات واكسسوارات', 'image': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400'},
    {'name': 'منظفات', 'image': 'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=400'},
    {'name': 'مخابز وصمون', 'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400'},
    {'name': 'اسواق', 'image': 'https://images.unsplash.com/photo-1578916171728-46686eac8d58?w=400'},
    {'name': 'قرطاسية', 'image': 'https://images.unsplash.com/photo-1456735190827-d1262f71b8a3?w=400'},
    {'name': 'عطور ومكياج', 'image': 'https://images.unsplash.com/photo-1592945403244-b3fbafd7f539?w=400'},
    {'name': 'احذية', 'image': 'https://images.unsplash.com/photo-154229102
