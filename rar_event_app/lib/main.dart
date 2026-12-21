import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'booking_flow_page.dart';
import 'models_eo.dart';

void main() {
  runApp(const RarEventApp());
}

class RarEventApp extends StatelessWidget {
  const RarEventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'R.A.R Production',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF121212)),
        scaffoldBackgroundColor: const Color(0xFFF7F4EC),
        useMaterial3: true,
      ),
      home: const RarShell(),
    );
  }
}

class RarShell extends StatefulWidget {
  const RarShell({super.key});

  @override
  State<RarShell> createState() => _RarShellState();
}

class _RarShellState extends State<RarShell> {
  static const _cream = Color(0xFFF7F4EC);
  static const _dark = Color(0xFF121212);
  static const _gold = Color(0xFFF5C443);

  int _nav = 0; // 0: Beranda, 1: Pesanan, 2: Galeri, 3: Profil
  String _kategori = 'Pernikahan';
  String _tabRiwayat = 'Mendatang';

  String _namaUser = 'Aisha Putri';
  String _emailUser = 'aisha.putri@email.com';
  String _hpUser = '+62 812-3456-7890';

  final List<PaketAcara> _paketList = const [
    PaketAcara(
      id: 'intim',
      kategori: 'Pernikahan',
      nama: 'Pernikahan Intim',
      ringkasan: 'Dekorasi upacara, duo akustik, dan dokumentasi hangat.',
      harga: 28000000,
      kapasitas: 80,
      durasiJam: 6,
      favorit: false,
      fasilitas: [
        'Dekorasi upacara & latar bunga',
        'Duo akustik + tata suara',
        'Dokumentasi foto 4 jam',
      ],
    ),
    PaketAcara(
      id: 'unggulan',
      kategori: 'Pernikahan',
      nama: 'Pernikahan Unggulan',
      ringkasan: 'Untuk momen sekali seumur hidup bersama orang-orang terkasih.',
      harga: 48000000,
      kapasitas: 150,
      durasiJam: 8,
      favorit: true,
      fasilitas: [
        'Dekorasi & bunga — Gerbang upacara, panggung resepsi & bunga meja',
        'Band langsung & produksi — Band 5 personel, tata suara 5.000W & cahaya',
        'Foto & video sinematik — 2 fotografer, 1 videografer & hasil suntingan',
        'Tim acara khusus Anda — 1 perencana, 1 koordinator & 6 kru',
      ],
    ),
    PaketAcara(
      id: 'konser',
      kategori: 'Konser',
      nama: 'Produksi Panggung Komunitas',
      ringkasan: 'Tata suara, pencahayaan panggung, dan manajemen alur penonton.',
      harga: 35000000,
      kapasitas: 300,
      durasiJam: 6,
      favorit: true,
      fasilitas: ['FOH sound system', 'Lighting panggung & kru', 'Koordinator rundown'],
    ),
    PaketAcara(
      id: 'gathering',
      kategori: 'Lainnya',
      nama: 'Paket Kebersamaan',
      ringkasan: 'Cocok untuk gathering perusahaan, ulang tahun, dan reuni.',
      harga: 18000000,
      kapasitas: 100,
      durasiJam: 5,
      favorit: false,
      fasilitas: ['MC & hiburan akustik', 'Dekorasi meja & backdrop', 'Dokumentasi acara'],
    ),
  ];

  List<PesananEvent> _pesananList = [
    const PesananEvent(
      kode: 'RAR-26082',
      paketNama: 'Paket Kebersamaan',
      namaAcara: 'Kebersamaan Tim 2026',
      tanggal: '12 Sep 2026',
      waktu: '18:00 WIB',
      jumlahTamu: 100,
      lokasi: 'The Gaia Hotel, Bandung',
      totalBiaya: 18000000,
      statusPembayaran: 'Lunas',
      tahapAcara: 'Selesai',
    ),
    const PesananEvent(
      kode: 'RAR-26118',
      paketNama: 'Pernikahan Unggulan',
      namaAcara: 'Aisha & Rizky · Pernikahan',
      tanggal: '21 Nov 2026',
      waktu: '16:00 WIB',
      jumlahTamu: 150,
      lokasi: 'The Green Forest, Bandung',
      totalBiaya: 48000000,
      statusPembayaran: 'Menunggu verifikasi pembayaran',
      tahapAcara: 'Mendatang',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  File _file() => File('${Directory.systemTemp.path}/rar_eo_mvp.json');

  Future<void> _muat() async {
    try {
      final f = _file();
      if (!await f.exists()) return;
      final raw = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      setState(() {
        _namaUser = (raw['nama'] ?? _namaUser).toString();
        _emailUser = (raw['email'] ?? _emailUser).toString();
        _hpUser = (raw['hp'] ?? _hpUser).toString();
        if (raw['pesanan'] is List) {
          _pesananList = (raw['pesanan'] as List)
              .map((e) => PesananEvent.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      });
    } catch (_) {}
  }

  Future<void> _simpan() async {
    try {
      await _file().writeAsString(jsonEncode({
        'nama': _namaUser,
        'email': _emailUser,
        'hp': _hpUser,
        'pesanan': _pesananList.map((e) => e.toJson()).toList(),
      }));
    } catch (_) {}
  }

  void _bukaBooking(PaketAcara paket) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFlowPage(
          paket: paket,
          namaCustomer: _namaUser,
          onPesananDibuat: (baru) async {
            setState(() {
              _pesananList.removeWhere((p) => p.kode == baru.kode);
              _pesananList.insert(0, baru);
              _nav = 1;
              _tabRiwayat = 'Mendatang';
            });
            await _simpan();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _berandaTab(),
      _pesananTab(),
      _galeriTab(),
      _profilTab(),
    ];

    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(child: pages[_nav]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _nav,
        backgroundColor: _dark,
        indicatorColor: _gold.withValues(alpha: 0.2),
        onDestinationSelected: (i) => setState(() => _nav = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined, color: Colors.white70), selectedIcon: Icon(Icons.home, color: _gold), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined, color: Colors.white70), selectedIcon: Icon(Icons.calendar_today, color: _gold), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.photo_library_outlined, color: Colors.white70), selectedIcon: Icon(Icons.photo_library, color: _gold), label: 'Galeri'),
          NavigationDestination(icon: Icon(Icons.person_outline, color: Colors.white70), selectedIcon: Icon(Icons.person, color: _gold), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _berandaTab() {
    final upcoming = _pesananList.where((p) => p.tahapAcara == 'Mendatang').toList();
    final filtered = _paketList.where((p) => p.kategori == _kategori).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('R.A.R PRODUCTION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                  CircleAvatar(radius: 16, backgroundColor: _gold, child: Text('AP', style: TextStyle(color: _dark, fontWeight: FontWeight.w800, fontSize: 12))),
                ],
              ),
              const SizedBox(height: 18),
              const Text('BANDUNG & SEKITARNYA / PRODUKSI ACARA', style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Momen Anda.\nDedikasi kami.', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.15)),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _dark),
                onPressed: () => setState(() => _kategori = 'Pernikahan'),
                child: const Text('Cari layanan & paket', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Selamat pagi, $_namaUser.', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const Text('Mari ciptakan cerita yang tak terlupakan.', style: TextStyle(color: Colors.black54)),
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('ACARA ANDA MENDATANG', style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w700)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFFDE68A), borderRadius: BorderRadius.circular(999)),
                      child: const Text('Ditinjau', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(upcoming.first.namaAcara, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                Text('${upcoming.first.tanggal} · ${upcoming.first.lokasi}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text('Paket acara', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Row(
          children: ['Pernikahan', 'Konser', 'Lainnya'].map((k) {
            final aktif = _kategori == k;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(k),
                selected: aktif,
                selectedColor: _dark,
                labelStyle: TextStyle(color: aktif ? Colors.white : Colors.black87, fontWeight: FontWeight.w700),
                onSelected: (_) => setState(() => _kategori = k),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        ...filtered.map((p) {
          final isDark = p.favorit;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? _dark : Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.favorit)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFFDE68A), borderRadius: BorderRadius.circular(999)),
                    child: const Text('PAKET FAVORIT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                Text(p.nama, style: TextStyle(color: isDark ? Colors.white : _dark, fontSize: 20, fontWeight: FontWeight.w800)),
                Text('Maks. ${p.kapasitas} tamu · ${p.durasiJam} jam', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 12)),
                const SizedBox(height: 8),
                Text(formatRupiah(p.harga), style: TextStyle(color: isDark ? _gold : _dark, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                ...p.fasilitas.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('✓  $f', style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? _gold : _dark,
                      side: BorderSide(color: isDark ? _gold : Colors.black26),
                    ),
                    onPressed: () => _bukaBooking(p),
                    child: const Text('Lihat paket & pesan'),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _pesananTab() {
    final list = _pesananList.where((p) => p.tahapAcara == _tabRiwayat).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Riwayat pesanan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const Text('Kumpulan momen istimewa Anda', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 14),
        Row(
          children: ['Mendatang', 'Selesai'].map((t) {
            final aktif = _tabRiwayat == t;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(t),
                selected: aktif,
                selectedColor: _dark,
                labelStyle: TextStyle(color: aktif ? Colors.white : Colors.black87, fontWeight: FontWeight.w700),
                onSelected: (_) => setState(() => _tabRiwayat = t),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Padding(padding: EdgeInsets.all(24), child: Text('Belum ada pesanan pada tab ini.'))
        else
          ...list.map(
            (p) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.kode, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      Chip(label: Text(p.tahapAcara), visualDensity: VisualDensity.compact),
                    ],
                  ),
                  Text(p.namaAcara, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('${p.tanggal} · ${p.lokasi}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatRupiah(p.totalBiaya), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(p.statusPembayaran, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _galeriTab() {
    final items = [
      ('Pernikahan Outdoor', 'Dekorasi & panggung resepsi'),
      ('Konser Komunitas', 'Tata suara & pencahayaan'),
      ('Corporate Gathering', 'Dokumentasi & rundown'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Galeri karya', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        ...items.map(
          (it) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(it.$1, style: const TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(it.$2, style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _profilTab() {
    final selesai = _pesananList.where((p) => p.tahapAcara == 'Selesai').length;
    final datang = _pesananList.where((p) => p.tahapAcara == 'Mendatang').length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Profil saya', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              const CircleAvatar(radius: 40, backgroundColor: _dark, child: Icon(Icons.person, color: _gold, size: 40)),
              const SizedBox(height: 10),
              Text(_namaUser, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const Chip(label: Text('Anggota sejak Juni 2026')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(20)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat('${_pesananList.length}', 'Pesanan'),
              _stat('$selesai', 'Acara selesai'),
              _stat('$datang', 'Mendatang'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _infoCard('Nama lengkap', _namaUser),
        _infoCard('Alamat email', _emailUser),
        _infoCard('Nomor ponsel', _hpUser),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _dark, foregroundColor: _gold),
          onPressed: _editProfil,
          child: const Text('Ubah informasi pribadi'),
        ),
      ],
    );
  }

  Widget _stat(String val, String label) => Column(
        children: [
          Text(val, style: const TextStyle(color: _gold, fontSize: 20, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      );

  Widget _infoCard(String label, String val) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Text(val, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Future<void> _editProfil() async {
    final cNama = TextEditingController(text: _namaUser);
    final cEmail = TextEditingController(text: _emailUser);
    final cHp = TextEditingController(text: _hpUser);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: cNama, decoration: const InputDecoration(labelText: 'Nama lengkap')),
            TextField(controller: cEmail, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: cHp, decoration: const InputDecoration(labelText: 'Nomor ponsel')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _namaUser = cNama.text.trim().isEmpty ? _namaUser : cNama.text.trim();
      _emailUser = cEmail.text.trim().isEmpty ? _emailUser : cEmail.text.trim();
      _hpUser = cHp.text.trim().isEmpty ? _hpUser : cHp.text.trim();
    });
    await _simpan();
  }
}