import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:common/common.dart';

class Utils {
  static final Utils _instance = Utils._internal();

  factory Utils() {
    return _instance;
  }

  Utils._internal() {
    // init
  }

  Future<void> checkForNewVersion(BuildContext context, String app) async {
    final rc = FirebaseRemoteConfig.instance;

    await rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(
          seconds: 0,
        ), // keep for production: Duration(hours: 6)
      ),
    );

    await rc.setDefaults({
      "${app}_trigger_update": false,
      "${app}_version": "0.0.0",
      "${app}_version_suffix": 0,
    });
    await rc.fetchAndActivate();

    final info = await PackageInfo.fromPlatform();
    int curver = int.parse(info.buildNumber);
    String newverStr = rc.getString("${app}_version_suffix");
    int newver = int.tryParse(newverStr) ?? 0;
    if (newver > curver) {
      String newverName = rc.getString("${app}_version");

      String msg = "New version available: $newverName";
      if (kIsWeb) {
        msg += "\n\nKindly press the browser refresh button to update";
      } else {
        msg += "\n\nPlease contact admin for new version";
      }

      Widgets().showMessage(context, msg);
    }
  }

  T convertRawToDatatype<T>(
    Map raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    Map<String, dynamic> map = Map<String, dynamic>.from(raw);
    return fromJson(map);
  }

  Map<String, dynamic> convertRawToJson(dynamic raw) {
    if (raw is Map) {
      Map<String, dynamic> map = Map<String, dynamic>.from(raw);
      return map;
    } else {
      throw Exception("Raw data is not a Map");
    }
  }

  DateTime convertDbKeyToTimestamp(String dbkey) {
    String datetimeElem = dbkey.replaceAll("^", ".");
    return DateTime.parse(datetimeElem);
  }

  Future<void> fetchUserBasics() async {
    final String? u = await SP().read('userbasics');
    if (u != null) {
      _userbasics = UserBasics.fromJson(jsonDecode(u));
    } else {
      _userbasics = null;
    }
  }

  Future<UserBasics?> fetchOrGetUserBasics() async {
    if (_userbasics == null) {
      await fetchUserBasics();
    }
    return _userbasics;
  }

  UserBasics? _userbasics;

  String getUsername() {
    return _userbasics?.name ?? "";
  }

  UserBasics? getUserBasics() {
    return _userbasics;
  }

  void resetUserBasics() {
    _userbasics = null;
  }

  Future<void> setUserBasics(UserBasics userbasics) async {
    _userbasics = userbasics;
    await SP().write('userbasics', jsonEncode(userbasics.toJson()));
  }

  final List<Color> darkColors = [
    Colors.lightGreen,
    Colors.redAccent,
    Colors.blueAccent,
    Colors.purpleAccent,
    Colors.pinkAccent,
    Colors.deepPurpleAccent,
    Colors.lightBlueAccent,
    Colors.indigoAccent,
    Colors.brown,
    Colors.blueGrey,
    Colors.grey,
    Colors.deepOrange,
    Colors.teal,
    Colors.cyan,
    Colors.orange,
  ];

  final List<Color> lightColors = [
    Colors.greenAccent,
    Colors.lightBlueAccent,
    Colors.lightGreenAccent,
    Colors.amberAccent,
    Colors.tealAccent,
    const Color.fromARGB(255, 153, 249, 249),
    Colors.limeAccent,
    Color.fromARGB(255, 255, 169, 169),
    const Color.fromARGB(255, 248, 139, 175),
    Color.fromARGB(255, 235, 124, 255),
  ];

  Color getRandomDarkColor() {
    final random = Random();
    return darkColors[random.nextInt(darkColors.length)];
  }

  Color getRandomLightColor() {
    return lightColors[DateTime.now().millisecond % lightColors.length];
  }

  String formatIndianCurrency(int amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    final number = int.parse(
      amount.toString().replaceAll(RegExp(r'[^\d]'), ''),
    );
    return formatter.format(number);
  }

  void printType(dynamic value) {
    print("${value.runtimeType}: $value");
  }

  Future<void> sendNotification({
    required String fcmToken,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    final response = await http.post(
      Uri.parse("https://sendnotification-26lx7cfwtq-uc.a.run.app"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': fcmToken,
        'title': title,
        'body': body,
        'data': data,
      }),
    );

    if (response.statusCode != 200) {
      print('Notification failed: ${response.body}');
    }
  }

  Future<void> sendNotificationToTopic({
    required String topic,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    final response = await http.post(
      Uri.parse("https://sendtopicnotification-26lx7cfwtq-uc.a.run.app"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'topic': topic,
        'title': title,
        'body': body,
        'data': data,
      }),
    );

    if (response.statusCode != 200) {
      print('Failed to send notification: ${response.body}');
    }
  }

  Future<void> sendWhatsAppMessage(String phoneNumber, String message) async {
    final url = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Toaster().error('Could not launch WhatsApp');
    }
  }

  String convertTimestampToDbKey(DateTime timestamp) {
    return timestamp.toIso8601String().replaceAll(".", "^");
  }

  bool isDateWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }
}
