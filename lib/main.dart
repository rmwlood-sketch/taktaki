import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  const TaktakiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تكتكي',
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String status = 'تكتك متوفر الان';

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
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
            SizedBox(height: 40),
            Text(
              'تكتكي',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('تكسي تكتك بغداد'),
            Text('سبع البور + 15 كم'),
            SizedBox(height: 10),
            SizedBox(
              height: 300,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(33.48, 44.28),
                  initialZoom: 13,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.taktaki',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(33.485, 44.285),
                        child: Icon(
                          Icons.local_hospital,
                          color: Colors.red,
                          size: 35,
                        ),
                      ),
                      Marker(
                        point: LatLng(33.48, 44.28),
                        child: Icon(
                          Icons.store,
                          color: Colors.blue,
                          size: 35,
                        ),
                      ),
                      Marker(
                        point: LatLng(33.482, 44.282),
                        child: Icon(
                          Icons.mosque,
                          color: Colors.green,
                          size: 35,
                        ),
                      ),
                      Marker(
                        point: LatLng(33.478, 44.275),
                        child: Icon(
                          Icons.route,
                          color: Colors.orange,
                          size: 35,
                        ),
                      ),
                      Marker(
                        point: LatLng(33.476, 44.27),
                        child: Icon(
                          Icons.route,
                          color: Colors.purple,
                          size: 35,
                        ),
                      ),
                      Marker(
                        point: LatLng(33.484, 44.278),
                        child: Icon(
                          Icons.school,
                          color: Colors.brown,
                          size: 35,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(
              status,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('مستشفى - سوق - جامع - شارع رئيسي'),
            Text('مستشفى سبع البور - سوق سبع البور'),
            Text('جامع سبع البور الكبير - شارع السوداني'),
            Text('3 مركبات متاحة - 5-7 دقائق'),
            SizedBox(height: 10),
            Text(
              'حدد موقعك',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('الى اين تريد ان تذهب؟'),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.all(10),
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'من | نقطة الانطلاق',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(10),
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'الى | الوجهة',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      status = 'جاري البحث عن اقرب سائق...';
                    });
                    showMsg(
                      'جاري البحث عن اقرب سائق...',
                    );
                  },
                  child: Text(
                    'اطلب التكتك - 1500 دينار',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          status = 'تم تسجيلك كسائق';
                        });
                        showMsg('تم تسجيلك كسائق');
                      },
                      child: Text('سائق'),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          status = 'تم تسجيلك كعميل';
                        });
                        showMsg('تم تسجيلك كعميل');
                      },
                      child: Text('عميل'),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          status = 'تم تسجيلك كزبون';
                        });
                        showMsg('تم تسجيلك كزبون');
                      },
                      child: Text('زبون'),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          status = 'انت متاح الان';
                        });
                        showMsg('انت متاح الان');
                      },
                      child: Text('انا متاح'),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      onPressed: () {
                        showMsg('تم نسخ رابط التطبيق');
                      },
                      child: Text('مشاركة'),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          status = 'تم ارسال تنبيه 911';
                        });
                        showMsg(
                          'تم ارسال موقعك الى 911',
                        );
                      },
                      child: Text(
                        '911 طوارئ',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    showMsg('الرئيسية');
                  },
                  child: Text('الرئيسية'),
                ),
                TextButton(
                  onPressed: () {
                    showMsg('رحلاتي');
                  },
                  child: Text('رحلاتي'),
                ),
                TextButton(
                  onPressed: () {
                    showMsg('حسابي');
                  },
                  child: Text('حسابي'),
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
