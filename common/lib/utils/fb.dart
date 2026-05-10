import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

import 'toaster.dart';

class FB {
  static final FB _instance = FB._internal();

  factory FB() {
    return _instance;
  }

  FB._internal() {
    // init
  }

  Future<void> listenForChange(String path, FBCallbacks callbacks) async {
    final dbRef = FirebaseDatabase.instance.ref(path);

    // Check if the path exists
    try {
      await dbRef.get();
    } catch (e) {
      Toaster().error("Database path doesn't exist or no access");
      return;
    }

    List<StreamSubscription<DatabaseEvent>> listeners = [];

    // Get initial snapshot first to know what already exists
    final initialSnapshot = await dbRef.get();
    final Set<String> initialKeys = {};

    if (initialSnapshot.exists && initialSnapshot.value != null) {
      final data = initialSnapshot.value as Map<dynamic, dynamic>;
      initialKeys.addAll(data.keys.map((k) => k.toString()));
    }

    var listener = dbRef.onChildAdded.listen((event) {
      // Only trigger callback for children added AFTER initial load
      if (!initialKeys.contains(event.snapshot.key)) {
        callbacks.add(event.snapshot.value);
      }
    });
    listeners.add(listener);

    listener = dbRef.onChildChanged.listen((event) {
      callbacks.edit();
    });
    listeners.add(listener);

    listener = dbRef.onChildRemoved.listen((event) {
      callbacks.delete(event.snapshot.value);
    });
    listeners.add(listener);

    if (callbacks.getListeners != null) {
      callbacks.getListeners!(listeners);
    }
  }

  Future<void> listenForChangeInList(String path, FBCallbacks callbacks) async {
    final dbRef = FirebaseDatabase.instance.ref(path);

    // Check if the path exists
    try {
      await dbRef.get();
    } catch (e) {
      Toaster().error("Database path doesn't exist or no access");
      return;
    }

    List<StreamSubscription<DatabaseEvent>> listeners = [];

    // Get initial snapshot first to know what already exists in the list
    final initialSnapshot = await dbRef.get();
    final Set<String> initialKeys = {};

    if (initialSnapshot.exists && initialSnapshot.value != null) {
      if (initialSnapshot.value is List) {
        final data = List<dynamic>.from(initialSnapshot.value as List);
        for (int index = 0; index < data.length; index++) {
          if (data[index] != null) {
            initialKeys.add(index.toString());
          }
        }
      }
    }

    var listener = dbRef.onChildAdded.listen((event) {
      // Only trigger callback for items added AFTER initial load
      if (!initialKeys.contains(event.snapshot.key)) {
        callbacks.add(event.snapshot.value);
      }
    });
    listeners.add(listener);

    listener = dbRef.onChildChanged.listen((event) {
      callbacks.edit();
    });
    listeners.add(listener);

    listener = dbRef.onChildRemoved.listen((event) {
      callbacks.delete(event.snapshot.value);
    });
    listeners.add(listener);

    if (callbacks.getListeners != null) {
      callbacks.getListeners!(listeners);
    }
  }

  Future<void> deleteValue({required String path}) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);
      await dbref.remove();
    } catch (e) {
      Toaster().error("Error deleting data: $e");
    }
  }

  Future<void> editJson({
    required String path,
    required Map<String, dynamic> json,
  }) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);
      await dbref.update(json);
    } catch (e) {
      Toaster().error("Error updating data: $e");
    }
  }

  Future<bool> pathExists(String path) async {
    try {
      dynamic snapshot = await FirebaseDatabase.instance.ref(path).get();
      return snapshot.value == null ? false : true;
    } catch (e) {
      return false;
    }
  }

  Future<dynamic> getValue({required String path}) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);
      DataSnapshot snapshot = await dbref.get();
      return snapshot.value;
    } catch (e) {
      Toaster().error("Error getting data: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>> getValuesByDateRange({
    required String path,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);

      // Format the start and end dates to match the database key format
      String startDateStr = DateFormat("yyyy-MM-dd").format(startDate);
      String endDateStr =
          endDate != null
              ? DateFormat("yyyy-MM-dd").format(endDate)
              : startDateStr;

      // Create a query to filter by the date range
      Query query = dbref.orderByKey().startAt(startDateStr);
      if (endDate != null) {
        query = query.endAt(endDateStr);
      }

      DataSnapshot snapshot = await query.get();

      if (snapshot.value is Map) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      } else {
        return {};
      }
    } catch (e) {
      Toaster().error("Error getting data by date range: $e");
      return {};
    }
  }

  Future<Map<String, dynamic>> getJson({
    required String path,
    bool? silent,
  }) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);
      DataSnapshot snapshot = await dbref.get();
      return Map<String, dynamic>.from(snapshot.value as Map);
    } catch (e) {
      if (silent == null || !silent) {
        Toaster().error("Error getting data: $e");
      }
      return {};
    }
  }

  Future<Map<String, dynamic>> getJsonByDateRange({
    required String path,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);

      // Format the start and end dates to match the database key format
      String startDateStr = DateFormat("yyyy-MM-dd").format(startDate);
      String endDateStr =
          endDate != null
              ? DateFormat("yyyy-MM-dd").format(endDate)
              : startDateStr;

      // Create a query to filter by the date range
      Query query = dbref.orderByKey().startAt(startDateStr);
      if (endDate != null) {
        query = query.endAt(endDateStr);
      }

      DataSnapshot snapshot = await query.get();

      if (snapshot.value is Map) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      } else {
        return {};
      }
    } catch (e) {
      Toaster().error("Error getting data by date range: $e");
      return {};
    }
  }

  Future<Map<String, dynamic>> getJsonForFirstDateInRange({
    required String path,
    required DateTime startDate,
    required DateTime endDate,
    bool silent = false,
  }) async {
    final dbRef = FirebaseDatabase.instance.ref(path);
    String startDateStr = DateFormat("yyyy-MM-dd").format(startDate);
    String endDateStr = DateFormat("yyyy-MM-dd").format(endDate);

    final q = dbRef
        .orderByKey()
        .startAt(startDateStr)
        .endAt(endDateStr)
        .limitToFirst(1);

    final snapshot = await q.get();
    if (!snapshot.exists) {
      if (!silent) {
        Toaster().error("No data found in the specified date range");
      }
      return {};
    }

    // snapshot.value may be a map with a single entry
    final map = Map<String, dynamic>.from(snapshot.value as Map);
    final firstKey = map.keys.first;
    return map[firstKey] != null
        ? Map<String, dynamic>.from(map[firstKey])
        : {};
  }

  Future<Map<String, dynamic>> getJsonForLastDateInRange({
    required String path,
    required DateTime startDate,
    required DateTime endDate,
    bool silent = false,
  }) async {
    final dbRef = FirebaseDatabase.instance.ref(path);
    String startDateStr = DateFormat("yyyy-MM-dd").format(startDate);
    String endDateStr = DateFormat("yyyy-MM-dd").format(endDate);

    final q = dbRef
        .orderByKey()
        .startAt(startDateStr)
        .endAt(endDateStr)
        .limitToLast(1);

    final snapshot = await q.get();
    if (!snapshot.exists) {
      if (!silent) {
        Toaster().error("No data found in the specified date range");
      }
      return {};
    }

    // snapshot.value may be a map with a single entry
    final map = Map<String, dynamic>.from(snapshot.value as Map);
    final lastKey = map.keys.first;
    return map[lastKey] != null ? Map<String, dynamic>.from(map[lastKey]) : {};
  }

  Future<void> setMultipleJson(Map<String, dynamic> jsons) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref();
      await dbref.update(jsons);
    } catch (e) {
      Toaster().error("Error setting data: $e");
    }
  }

  Future<void> setValue({required String path, required dynamic value}) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);
      await dbref.set(value);
    } catch (e) {
      Toaster().error("Error setting data: $e");
    }
  }

  Future<void> setJson({
    required String path,
    required Map<String, dynamic> json,
  }) async {
    try {
      DatabaseReference dbref = FirebaseDatabase.instance.ref(path);
      await dbref.set(json);
    } catch (e) {
      Toaster().error("Error setting data: $e");
    }
  }
}

class FBCallbacks {
  void Function(dynamic data) add;
  void Function() edit; // full refresh required on edit
  void Function(dynamic data) delete;
  void Function(List<StreamSubscription<DatabaseEvent>>)? getListeners;

  FBCallbacks({
    required this.add,
    required this.edit,
    required this.delete,
    this.getListeners,
  });
}
