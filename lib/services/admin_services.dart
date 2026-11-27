import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_model.dart';
import 'api_services.dart';

class AdminService {
  // Mengambil nilai N dari ApiService agar sinkron (2000 + N)
  static int get baseAdminId => 2000 + ApiService.nimN;

  static const String fileName = 'admins.json';
  static const String webStorageKey = 'admins_json';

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

  static List<Admin> _buildDefaultAdmins() {
    final startId = baseAdminId;
    return [
      Admin(
        id: startId,
        name: 'Ahmad Fauzi',
        email: 'ahmad.admin@company.com',
        department: 'IT Infrastructure',
      ),
      Admin(
        id: startId + 1,
        name: 'Siti Rahmawati',
        email: 'siti.admin@company.com',
        department: 'Human Resources',
      ),
      Admin(
        id: startId + 2,
        name: 'Budi Santoso',
        email: 'budi.admin@company.com',
        department: 'Operations',
      ),
      Admin(
        id: startId + 3,
        name: 'Dewi Lestari',
        email: 'dewi.admin@company.com',
        department: 'Finance & Audit',
      ),
    ];
  }

  static Future<List<Admin>> _readJsonData() async {
    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        try {
          final List<dynamic> list = jsonDecode(cachedJson);
          return list
              .map((e) => Admin.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        } catch (_) {}
      }

      final defaults = _buildDefaultAdmins();
      await _writeJsonData(defaults);
      return defaults;
    }

    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final contents = await file.readAsString();
        if (contents.trim().isNotEmpty) {
          final List<dynamic> list = jsonDecode(contents);
          return list
              .map((e) => Admin.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }

      final defaults = _buildDefaultAdmins();
      await _writeJsonData(defaults);
      return defaults;
    } catch (_) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final List<dynamic> list = jsonDecode(cachedJson);
        return list
            .map((e) => Admin.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return _buildDefaultAdmins();
    }
  }

  static Future<void> _writeJsonData(List<Admin> admins) async {
    final rawList = admins.map((a) => a.toJson()).toList();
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
        debugPrint('Gagal menulis file lokal Admin: $e');
      }
    }
  }

  // GET: Mengambil seluruh data Admin
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return await _readJsonData();
  }

  // GET: Mengambil satu data Admin berdasarkan ID
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final admins = await _readJsonData();

    try {
      return admins.firstWhere((a) => a.id == id);
    } catch (_) {
      throw Exception('Data Admin dengan ID $id tidak ditemukan');
    }
  }

  // DELETE: Menghapus data Admin berdasarkan ID
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final admins = await _readJsonData();

    final index = admins.indexWhere((a) => a.id == id);
    if (index == -1) {
      return false;
    }

    admins.removeAt(index);
    await _writeJsonData(admins);

    return true;
  }

  // Reset data Admin ke default awal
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

    await _writeJsonData(_buildDefaultAdmins());
  }
}