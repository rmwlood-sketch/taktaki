import 'package:flutter/material.dart';

void main() {
  runApp(TaktakiApp());
}

class TaktakiApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MainPage());
  }
}

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int page = 0;
  String result = "اضغط اطلب";

  List<Driver> drivers = [
    Driver("hassen", 500, true),
    Driver("mohammed", 200, true),
    Driver("Ahmed", 800, true),
  ];

  void order() {
    Driver? nearest;
    for (int i = 0; i < drivers.length; i++) {
      if (drivers[i].isAvailable == true) {
        if (nearest == null || drivers[i].distance < nearest.distance) {
          nearest = drivers[i];
        }
      }
    }
    setState(() {
      result = "تم اختيار: ${nearest?.name}\nالسعر: 1500\nالسايق ياخذ: 1250";
      if (nearest != null) nearest.isAvailable = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("تكتكي")),
      body: page == 0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(result, textAlign: TextAlign.center, style: TextStyle(fontSize: 20)),
                  SizedBox(height: 20),
                  ElevatedButton(onPressed: order, child: Text("اطلب تكتك")),
                ],
              ),
            )
          : ListView.builder(
              itemCount: drivers.length,
              itemBuilder: (context, i) {
                return ListTile(
                  title: Text(drivers[i].name),
                  subtitle: Text(drivers[i].isAvailable ? "متاح" : "مشغول"),
                  trailing: Switch(
                    value: drivers[i].isAvailable,
                    onChanged: (v) {
                      setState(() {
                        drivers[i].isAvailable = v;
                      });
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: page,
        onTap: (v) {
          setState(() {
            page = v;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "زبون"),
          BottomNavigationBarItem(icon: Icon(Icons.drive_eta), label: "سايق"),
        ],
      ),
    );
  }
}

class Driver {
  String name;
  int distance;
  bool isAvailable;
  Driver(this.name, this.distance, this.isAvailable);
}
