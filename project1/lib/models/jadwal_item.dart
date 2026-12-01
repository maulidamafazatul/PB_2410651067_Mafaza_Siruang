// Model BAB 8: satu baris jadwal dari file JSON.
class JadwalItem {
  final int id;
  final String hari; // kemarin / hari_ini / besok
  final String ruang;
  final String jam;
  final String dosen;
  final String matkul;
  final bool terisi; // true = ruangan dipakai, false = kosong

  JadwalItem({
    required this.id,
    required this.hari,
    required this.ruang,
    required this.jam,
    required this.dosen,
    required this.matkul,
    required this.terisi,
  });

  // Mengubah satu objek JSON (Map) menjadi objek JadwalItem.
  factory JadwalItem.fromJson(Map<String, dynamic> json) {
    return JadwalItem(
      id: json['id'] ?? 0,
      hari: json['hari'] ?? 'hari_ini',
      ruang: json['ruang'] ?? '',
      jam: json['jam'] ?? '',
      dosen: json['dosen'] ?? '',
      matkul: json['matkul'] ?? '',
      terisi: json['terisi'] ?? true,
    );
  }
}