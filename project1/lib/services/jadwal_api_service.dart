import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/jadwal_item.dart';

// Service BAB 8 (REST API / mock API): mengambil jadwal lewat internet.
// Data berupa file jadwal.json yang disimpan di GitHub dan diakses lewat alamat Raw.
class JadwalApiService {
  // GANTI dengan alamat Raw file jadwal.json di GitHub-mu.
  // Cara mengambilnya: buka file di GitHub, klik tombol "Raw", salin alamatnya.
  static const String url =
      'https://raw.githubusercontent.com/maulidamafazatul/PB_2410651067_Mafaza_Siruang/4ff0d00db6abf0dfcd2110bf4f462a412f699731/project1/assets/data/jadwal.json';
      
  Future<List<JadwalItem>> fetchJadwal() async {
    try {
      // GET request, dibatasi 10 detik supaya tidak menunggu tanpa kepastian.
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      // Status 200 artinya server berhasil membalas.
      if (response.statusCode == 200) {
        // utf8.decode supaya tanda seperti "–" terbaca benar.
        final decodedData = jsonDecode(utf8.decode(response.bodyBytes));

        if (decodedData is List) {
          return decodedData.map((item) {
            return JadwalItem.fromJson(item);
          }).toList();
        } else {
          throw Exception('Format data tidak sesuai. Response bukan List.');
        }
      } else {
        throw Exception('Server mengembalikan status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal memuat jadwal. Periksa koneksi atau alamat API.');
    }
  }
}