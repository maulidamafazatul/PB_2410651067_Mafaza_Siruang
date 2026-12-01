import 'package:flutter/material.dart';

import '../data/peminjaman_data.dart';
import '../models/jadwal_item.dart';
import '../models/peminjaman.dart';
import '../models/user_session.dart';
import '../services/jadwal_api_service.dart';
import '../services/jadwal_service.dart';
import '../theme/app_colors.dart';
import '../widgets/info_card.dart';
import '../widgets/login_required_dialog.dart';
import '../widgets/page_header.dart';
import '../widgets/unmuh_header.dart';
import 'form_pengajuan_screen.dart';

// Pilihan sumber data jadwal.
enum DataSource { api, local }

// BAB 8: jadwal dari REST API (GitHub) atau Local JSON (assets/data/jadwal.json),
// dengan loading, error (Coba Lagi), dan empty state.
class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  // 0 = Kemaren, 1 = Hari ini, 2 = Besok, 3 = tanggal pilihan sendiri
  int _selectedDay = 1;
  String _query = '';
  String? _tanggalPilihan;
  DataSource _source = DataSource.local;
  late Future<List<JadwalItem>> _future;

  final List<String> _labels = const ['Kemaren', 'Hari ini', 'Besok'];
  final List<String> _hariKey = const ['kemarin', 'hari_ini', 'besok'];

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  // Memilih service sesuai sumber data yang dipilih.
  Future<List<JadwalItem>> _fetch() {
    if (_source == DataSource.api) {
      return JadwalApiService().fetchJadwal();
    }
    return JadwalService().loadJadwal();
  }

  // Dipanggil tombol "Coba Lagi".
  void _reload() {
    setState(() {
      _future = _fetch();
    });
  }

  // Menyaring data sesuai hari yang dipilih dan kata kunci pencarian.
  List<JadwalItem> _filter(List<JadwalItem> semua) {
    if (_selectedDay > 2) return []; // tanggal pilihan: belum ada datanya
    final key = _hariKey[_selectedDay];
    final q = _query.trim().toLowerCase();
    return semua.where((j) {
      if (j.hari != key) return false;
      if (q.isEmpty) return true;
      return '${j.ruang} ${j.dosen} ${j.matkul}'.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
    );
    if (hasil == null) return;
    setState(() {
      _selectedDay = 3;
      _tanggalPilihan =
          '${hasil.day.toString().padLeft(2, '0')}-'
          '${hasil.month.toString().padLeft(2, '0')}-${hasil.year}';
    });
  }

  // Tanda plus pada ruangan kosong membuka form pengajuan.
  // Tamu harus login dulu.
  Future<void> _ajukan() async {
    if (!UserSession.isLoggedIn) {
      showLoginRequiredDialog(context);
      return;
    }
    final hasil = await Navigator.push<Peminjaman>(
      context,
      MaterialPageRoute(builder: (context) => const FormPengajuanScreen()),
    );
    if (hasil == null || !mounted) return;
    PeminjamanData.simpan(hasil);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pengajuan "${hasil.kegiatan}" terkirim. Lihat di tab Pengajuan.',
        ),
      ),
    );
  }

  Widget _chip(String label, int index) {
    final aktif = _selectedDay == index;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: aktif ? Colors.white : Colors.black,
        ),
      ),
      selected: aktif,
      showCheckmark: false,
      selectedColor: AppColors.orange,
      backgroundColor: const Color(0xFFEDEDED),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      onSelected: (_) {
        setState(() {
          _selectedDay = index;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const UnmuhHeader(),
        PageHeader(
          title: 'Jadwal Ruangan',
          searchHint: 'cari ruangan',
          onSearchChanged: (value) {
            setState(() {
              _query = value;
            });
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: SegmentedButton<DataSource>(
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(
                value: DataSource.api,
                label: Text('REST API'),
                icon: Icon(Icons.cloud_outlined),
              ),
              ButtonSegment(
                value: DataSource.local,
                label: Text('Local JSON'),
                icon: Icon(Icons.folder_outlined),
              ),
            ],
            selected: {_source},
            onSelectionChanged: (selection) {
              setState(() {
                _source = selection.first;
                _future = _fetch();
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              for (int i = 0; i < _labels.length; i++) _chip(_labels[i], i),
              ActionChip(
                avatar: Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: _selectedDay == 3 ? Colors.white : Colors.black,
                ),
                label: Text(
                  _tanggalPilihan ?? 'pilih',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _selectedDay == 3 ? Colors.white : Colors.black,
                  ),
                ),
                backgroundColor: _selectedDay == 3
                    ? AppColors.orange
                    : const Color(0xFFEDEDED),
                side: BorderSide.none,
                shape: const StadiumBorder(),
                onPressed: _pilihTanggal,
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<JadwalItem>>(
            future: _future,
            builder: (context, snapshot) {
              // 1. Loading state
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Memuat jadwal...'),
                    ],
                  ),
                );
              }

              // 2. Error state
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Jadwal gagal dimuat.'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _reload,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                );
              }

              // 3. Empty state
              final data = _filter(snapshot.data ?? []);
              if (data.isEmpty) {
                return const Center(
                  child: Text('Belum ada jadwal untuk pilihan ini.'),
                );
              }

              // 4. Data state
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final j = data[index];
                  return InfoCard(
                    title: '${j.ruang} · ${j.jam}',
                    subtitle: '${j.dosen} · ${j.matkul}',
                    trailing: j.terisi
                        ? const Icon(Icons.check, color: AppColors.navy)
                        : IconButton(
                            icon: const Icon(Icons.add, color: AppColors.navy),
                            tooltip: 'Ajukan peminjaman',
                            onPressed: _ajukan,
                          ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}