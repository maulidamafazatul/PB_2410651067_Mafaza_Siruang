import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/jadwal_item.dart';

// Service BAB 8: membaca jadwal dari file JSON di dalam project (tanpa internet).
class JadwalService {
  Future<List<JadwalItem>> loadJadwal() async {
    try {
      // Membaca isi file sebagai teks.
      final String response =
          await rootBundle.loadString('assets/data/jadwal.json');

      // Mengubah teks JSON menjadi List.
      final decodedData = jsonDecode(response);

      if (decodedData is List) {
        return decodedData.map((item) {
          return JadwalItem.fromJson(item);
        }).toList();
      } else {
        throw Exception('Format jadwal.json tidak sesuai. Data bukan List.');
      }
    } catch (e) {
      throw Exception('Gagal membaca jadwal. Periksa path atau format file.');
    }
  }
}