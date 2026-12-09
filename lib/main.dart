import 'package:flutter/material.dart';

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
            Text('بغداد - Baghdad'),
            SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                'https://cdn.pixabay.com/photo/2017/08/06/00/24/tuk-tuk-2587782_1280.jpg',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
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
            Text('الوجهات الاخيرة'),
            Text('بغداد مول - الكاظمية'),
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
                        showMsg(
                          'انت متاح الان - راح توصلك الطلبات',
                        );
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
                        showMsg('تم نسخ رابط التطبيق للمشاركة');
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
                          status = 'تم ارسال تنبيه طوارئ 911';
                        });
                        showMsg(
                          'تم ارسال موقعك الى 911 والى الادمن',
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
                    showMsg('رحلاتي - لا توجد رحلات بعد');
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
