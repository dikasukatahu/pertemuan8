import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class ApiService {
  // NIM: 190
  static const int nimN = 190;

  static int get baseUserId => 1000 + nimN;

  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String fileName = 'users.json';
  static const String webStorageKey = 'users_json';

  static Future<String> getJsonFilePath() async {
    if (kIsWeb) {
      return 'Browser LocalStorage (Web Chrome)\nKey: "$webStorageKey"';
    }
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  static Future<io.File?> _getLocalFile() async {
    if (kIsWeb) return null;
    final directory = await getApplicationDocumentsDirectory();
    return io.File('${directory.path}/$fileName');
  }

  static Future<List<Map<String, dynamic>>> _fetchInitialData() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded
              .map(
                (item) =>
                    User.fromJson(Map<String, dynamic>.from(item)).toJson(),
              )
              .toList();
        }
      }
    } catch (_) {
      // Gunakan fallback lokal jika offline / CORS
    }
    return _defaultUsers;
  }

  static Future<List<User>> _readJsonData() async {
    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        try {
          final List<dynamic> list = jsonDecode(cachedJson);
          return list
              .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        } catch (_) {}
      }

      final initialRaw = await _fetchInitialData();
      await prefs.setString(webStorageKey, jsonEncode(initialRaw));
      return initialRaw.map((e) => User.fromJson(e)).toList();
    }

    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final contents = await file.readAsString();
        if (contents.trim().isNotEmpty) {
          final List<dynamic> list = jsonDecode(contents);
          return list
              .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }

      final initialRaw = await _fetchInitialData();
      if (file != null) {
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(initialRaw),
        );
      }
      return initialRaw.map((e) => User.fromJson(e)).toList();
    } catch (_) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final List<dynamic> list = jsonDecode(cachedJson);
        return list
            .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return _defaultUsers.map((e) => User.fromJson(e)).toList();
    }
  }

  static Future<void> _writeJsonData(List<User> users) async {
    final rawList = users.map((u) => u.toJson()).toList();
    final jsonString = const JsonEncoder.withIndent('  ').convert(rawList);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(webStorageKey, jsonString);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null) {
          await file.writeAsString(jsonString);
        }
      } catch (e) {
        debugPrint('Gagal menulis file lokal User: $e');
      }
    }
  }

  // GET: Mengambil semua User
  static Future<List<User>> getUsers() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return await _readJsonData();
  }

  // GET: Mengambil detail User berdasarkan ID
  static Future<User> getUser(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final users = await _readJsonData();

    try {
      return users.firstWhere((u) => u.id == id);
    } catch (_) {
      throw Exception('Data User dengan ID $id tidak ditemukan');
    }
  }

  // POST: Menambahkan User baru dengan ID berdasarkan NIM (1000 + N)
  static Future<User> createUser(
    String name,
    String email, {
    String city = 'Indonesia',
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonData();

    int newId = baseUserId;
    final nimBasedIds = users
        .map((u) => u.id)
        .where((id) => id >= baseUserId)
        .toList();

    if (nimBasedIds.isNotEmpty) {
      nimBasedIds.sort();
      newId = nimBasedIds.last + 1;
    }

    final newUser = User(id: newId, name: name, email: email, city: city);

    users.add(newUser);
    await _writeJsonData(users);

    return newUser;
  }

  // PUT: Memperbarui nama dan email User
  static Future<User> updateUser(int id, String name, String email) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonData();

    final index = users.indexWhere((u) => u.id == id);
    if (index == -1) {
      throw Exception('Gagal memperbarui User: ID $id tidak ditemukan');
    }

    final existing = users[index];
    final updatedUser = User(
      id: existing.id,
      name: name,
      email: email,
      city: existing.city,
    );

    users[index] = updatedUser;
    await _writeJsonData(users);

    return updatedUser;
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks " - Flutter Developer"
  static Future<User> patchUser(int id, [String? newName]) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonData();

    final index = users.indexWhere((u) => u.id == id);
    if (index == -1) {
      throw Exception('Gagal mengubah nama User: ID $id tidak ditemukan');
    }

    final existing = users[index];
    final baseName = (newName != null && newName.trim().isNotEmpty)
        ? newName.trim()
        : existing.name;

    const suffix = ' - Flutter Developer';
    final updatedName = baseName.endsWith(suffix)
        ? baseName
        : '$baseName$suffix';

    final patchedUser = User(
      id: existing.id,
      name: updatedName,
      email: existing.email,
      city: existing.city,
    );

    users[index] = patchedUser;
    await _writeJsonData(users);

    return patchedUser;
  }

  // DELETE: Menghapus User berdasarkan ID
  static Future<bool> deleteUser(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final users = await _readJsonData();

    final index = users.indexWhere((u) => u.id == id);
    if (index == -1) {
      return false;
    }

    users.removeAt(index);
    await _writeJsonData(users);

    return true;
  }

  // Reset data User ke default awal
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(webStorageKey);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null && await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    final defaultList = _defaultUsers.map((e) => User.fromJson(e)).toList();
    await _writeJsonData(defaultList);
  }

  static final List<Map<String, dynamic>> _defaultUsers = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'email': 'Sincere@april.biz',
      'city': 'Gwenborough',
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'email': 'Shanna@melissa.tv',
      'city': 'Wisokyburgh',
    },
    {
      'id': 3,
      'name': 'Clementine Bauch',
      'email': 'Nathan@yesenia.net',
      'city': 'McKenziehaven',
    },
    {
      'id': 4,
      'name': 'Patricia Lebsack',
      'email': 'Julianne.OConner@kory.org',
      'city': 'South Elvis',
    },
    {
      'id': 5,
      'name': 'Chelsey Dietrich',
      'email': 'Lucio_Hettinger@annie.ca',
      'city': 'Roscoeview',
    },
    {
      'id': 6,
      'name': 'Mrs. Dennis Schulist',
      'email': 'Karley_Dach@jasper.info',
      'city': 'South Christy',
    },
  ];
}
