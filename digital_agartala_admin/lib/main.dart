import 'package:common/common.dart';
import 'package:digital_agartala_admin/add_inventory.dart';
import 'package:digital_agartala_admin/home.dart';
import 'package:digital_agartala_admin/theme.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digital Agartala',
      theme: DigitalAgartalaAdminTheme.light,
      home: Builder(
        builder: (context) {
          return LoginPage(
            startPosition: 200,
            wallpaper: Image.asset(
              "assets/images/banner.png",
              package: "common",
            ),
            callbackLoginSuccess: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomePage(title: "Inventory"),
                ),
                (route) => false,
              );
            },
          );

          // return AddInventoryPage(
          //   title: "test",
          //   barcode: "8901030631009",
          // ); // 8901030631009, 8901088068734, 8901058017793
        },
      ),
    );
  }
}
