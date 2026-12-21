class PaketAcara {
  final String id;
  final String kategori; // Pernikahan | Konser | Lainnya
  final String nama;
  final String ringkasan;
  final int harga;
  final int kapasitas;
  final int durasiJam;
  final bool favorit;
  final List<String> fasilitas;

  const PaketAcara({
    required this.id,
    required this.kategori,
    required this.nama,
    required this.ringkasan,
    required this.harga,
    required this.kapasitas,
    required this.durasiJam,
    required this.favorit,
    required this.fasilitas,
  });
}

class PesananEvent {
  final String kode;
  final String paketNama;
  final String namaAcara;
  final String tanggal;
  final String waktu;
  final int jumlahTamu;
  final String lokasi;
  final int totalBiaya;
  final String statusPembayaran; // Menunggu verifikasi pembayaran | Lunas
  final String tahapAcara; // Mendatang | Selesai
  final String catatan;

  const PesananEvent({
    required this.kode,
    required this.paketNama,
    required this.namaAcara,
    required this.tanggal,
    required this.waktu,
    required this.jumlahTamu,
    required this.lokasi,
    required this.totalBiaya,
    required this.statusPembayaran,
    required this.tahapAcara,
    this.catatan = '',
  });

  Map<String, dynamic> toJson() => {
        'kode': kode,
        'paketNama': paketNama,
        'namaAcara': namaAcara,
        'tanggal': tanggal,
        'waktu': waktu,
        'jumlahTamu': jumlahTamu,
        'lokasi': lokasi,
        'totalBiaya': totalBiaya,
        'statusPembayaran': statusPembayaran,
        'tahapAcara': tahapAcara,
        'catatan': catatan,
      };

  factory PesananEvent.fromJson(Map<String, dynamic> j) => PesananEvent(
        kode: (j['kode'] ?? 'RAR-26118').toString(),
        paketNama: (j['paketNama'] ?? 'Pernikahan Unggulan').toString(),
        namaAcara: (j['namaAcara'] ?? '').toString(),
        tanggal: (j['tanggal'] ?? '').toString(),
        waktu: (j['waktu'] ?? '16:00 WIB').toString(),
        jumlahTamu: (j['jumlahTamu'] as num?)?.toInt() ?? 150,
        lokasi: (j['lokasi'] ?? '').toString(),
        totalBiaya: (j['totalBiaya'] as num?)?.toInt() ?? 48000000,
        statusPembayaran: (j['statusPembayaran'] ?? 'Menunggu verifikasi pembayaran').toString(),
        tahapAcara: (j['tahapAcara'] ?? 'Mendatang').toString(),
        catatan: (j['catatan'] ?? '').toString(),
      );
}

String formatRupiah(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp${buf.toString()}';
}