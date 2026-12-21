import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models_eo.dart';

class BookingFlowPage extends StatefulWidget {
  final PaketAcara paket;
  final String namaCustomer;
  final ValueChanged<PesananEvent> onPesananDibuat;

  const BookingFlowPage({
    super.key,
    required this.paket,
    required this.namaCustomer,
    required this.onPesananDibuat,
  });

  @override
  State<BookingFlowPage> createState() => _BookingFlowPageState();
}

class _BookingFlowPageState extends State<BookingFlowPage> {
  static const _cream = Color(0xFFF7F4EC);
  static const _dark = Color(0xFF121212);
  static const _gold = Color(0xFFF5C443);

  int _step = 0; // 0: Detail Paket, 1: Form Booking, 2: Pembayaran, 3: Status Pesanan
  late final TextEditingController _namaAcaraCtrl;
  late final TextEditingController _tanggalCtrl;
  late final TextEditingController _waktuCtrl;
  late final TextEditingController _tamuCtrl;
  late final TextEditingController _lokasiCtrl;
  final TextEditingController _catatanCtrl = TextEditingController();
  late PesananEvent _pesananAktif;

  @override
  void initState() {
    super.initState();
    _namaAcaraCtrl = TextEditingController(text: '${widget.namaCustomer} · ${widget.paket.kategori}');
    _tanggalCtrl = TextEditingController(text: '21 November 2026');
    _waktuCtrl = TextEditingController(text: '16:00 WIB');
    _tamuCtrl = TextEditingController(text: '${widget.paket.kapasitas}');
    _lokasiCtrl = TextEditingController(text: 'The Green Forest, Bandung');
    _pesananAktif = _buildPesanan('Menunggu verifikasi pembayaran');
  }

  @override
  void dispose() {
    _namaAcaraCtrl.dispose();
    _tanggalCtrl.dispose();
    _waktuCtrl.dispose();
    _tamuCtrl.dispose();
    _lokasiCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  PesananEvent _buildPesanan(String statusBayar) {
    final tamu = int.tryParse(_tamuCtrl.text.trim()) ?? widget.paket.kapasitas;
    return PesananEvent(
      kode: 'RAR-26118',
      paketNama: widget.paket.nama,
      namaAcara: _namaAcaraCtrl.text.trim().isEmpty ? widget.paket.nama : _namaAcaraCtrl.text.trim(),
      tanggal: _tanggalCtrl.text.trim().isEmpty ? '21 Nov 2026' : _tanggalCtrl.text.trim(),
      waktu: _waktuCtrl.text.trim().isEmpty ? '16:00 WIB' : _waktuCtrl.text.trim(),
      jumlahTamu: tamu,
      lokasi: _lokasiCtrl.text.trim().isEmpty ? 'Bandung' : _lokasiCtrl.text.trim(),
      totalBiaya: widget.paket.harga,
      statusPembayaran: statusBayar,
      tahapAcara: 'Mendatang',
      catatan: _catatanCtrl.text.trim(),
    );
  }

  void _konfirmasiDp() {
    final pesanan = _buildPesanan('Menunggu verifikasi pembayaran');
    setState(() {
      _pesananAktif = pesanan;
      _step = 3;
    });
    widget.onPesananDibuat(pesanan);
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Detail paket', 'Pemesanan acara', 'Pembayaran', 'Status pesanan'];
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        surfaceTintColor: _cream,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titles[_step], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            Text(
              _step == 0 ? '${widget.paket.kategori} / ${widget.paket.nama}' : 'Pesanan ${_pesananAktif.kode}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
      body: _step == 0
          ? _buildDetailPaket()
          : _step == 1
              ? _buildFormBooking()
              : _step == 2
                  ? _buildPembayaran()
                  : _buildStatusPesanan(),
    );
  }

  Widget _buildDetailPaket() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          height: 190,
          decoration: BoxDecoration(
            color: _dark,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFDE68A), borderRadius: BorderRadius.circular(999)),
                child: const Text('PALING DISUKAI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              Text(widget.paket.nama, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              Text(formatRupiah(widget.paket.harga), style: const TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(widget.paket.ringkasan, style: const TextStyle(color: Colors.black87)),
        const SizedBox(height: 8),
        Text('${widget.paket.kapasitas} tamu  •  ${widget.paket.durasiJam} jam', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 18),
        const Text('Layanan lengkap', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...widget.paket.fasilitas.map(
          (f) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: _dark),
                const SizedBox(width: 12),
                Expanded(child: Text(f, style: const TextStyle(fontWeight: FontWeight.w600))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _dark, foregroundColor: _gold, minimumSize: const Size.fromHeight(50)),
          onPressed: () => setState(() => _step = 1),
          child: const Text('Lanjut ke Pemesanan Acara', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _buildFormBooking() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('01 Detail', style: TextStyle(fontWeight: FontWeight.w800)),
            Text('02 Pembayaran', style: TextStyle(color: Colors.black45)),
            Text('03 Konfirmasi', style: TextStyle(color: Colors.black45)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PAKET ANDA', style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(widget.paket.nama, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              Text('${widget.paket.kapasitas} tamu · ${widget.paket.durasiJam} jam', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 10),
              Text(formatRupiah(widget.paket.harga), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _field('Nama acara', _namaAcaraCtrl),
        _field('Tanggal acara', _tanggalCtrl),
        Row(
          children: [
            Expanded(child: _field('Waktu mulai', _waktuCtrl)),
            const SizedBox(width: 10),
            Expanded(child: _field('Jumlah tamu', _tamuCtrl, keyboard: TextInputType.number)),
          ],
        ),
        _field('Lokasi acara', _lokasiCtrl),
        _field('Permintaan khusus (opsional)', _catatanCtrl),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _dark, foregroundColor: _gold, minimumSize: const Size.fromHeight(50)),
          onPressed: () {
            setState(() {
              _pesananAktif = _buildPesanan('Menunggu verifikasi pembayaran');
              _step = 2;
            });
          },
          child: const Text('Lanjut ke Pembayaran (DP 50%)', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _buildPembayaran() {
    final dp = (widget.paket.harga * 0.5).round();
    final sisa = widget.paket.harga - dp;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.paket.nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text('${_pesananAktif.namaAcara} · ${_pesananAktif.tanggal}', style: const TextStyle(color: Colors.black54)),
              const Divider(height: 24),
              _rowBiaya('Total paket', formatRupiah(widget.paket.harga)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFFDE68A), borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Bayar sekarang · DP 50%', style: TextStyle(fontWeight: FontWeight.w700)),
                    Text(formatRupiah(dp), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text('Sisa ${formatRupiah(sisa)} dibayarkan menjelang hari H.', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Transfer bank', style: TextStyle(color: Colors.white70)),
                  Text('BCA', style: TextStyle(color: _gold, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('123 456 7890', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  IconButton(
                    icon: const Icon(Icons.copy, color: _gold),
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: '1234567890'));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor rekening disalin')));
                    },
                  ),
                ],
              ),
              const Text('R.A.R Production · Rekening contoh', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _dark, foregroundColor: _gold, minimumSize: const Size.fromHeight(50)),
          onPressed: _konfirmasiDp,
          child: const Text('Konfirmasi Bukti DP & Ajukan Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _buildStatusPesanan() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(22)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.hourglass_top, color: _gold, size: 32),
              const SizedBox(height: 12),
              const Text('Momen Anda dimulai.', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                'Bukti uang muka Anda telah diterima. Tim kami sedang meninjaunya.',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFFDE68A), borderRadius: BorderRadius.circular(999)),
                child: Text(_pesananAktif.statusPembayaran, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_pesananAktif.namaAcara, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _rowBiaya('Paket', _pesananAktif.paketNama),
              _rowBiaya('Tanggal acara', '${_pesananAktif.tanggal} · ${_pesananAktif.waktu}'),
              _rowBiaya('Lokasi', _pesananAktif.lokasi),
              _rowBiaya('Jumlah tamu', '${_pesananAktif.jumlahTamu} tamu'),
              _rowBiaya('Total', formatRupiah(_pesananAktif.totalBiaya)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _dark, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
          onPressed: () => Navigator.pop(context),
          child: const Text('Kembali ke Aplikasi'),
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController ctrl, {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _rowBiaya(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: Colors.black54)),
          Flexible(child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}