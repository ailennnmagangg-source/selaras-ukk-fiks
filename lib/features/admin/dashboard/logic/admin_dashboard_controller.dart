import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardController {
  // Hubungkan ke database Supabase
  final _supabase = Supabase.instance.client;

  // 1. FUNGSI UNTUK MENGHITUNG TOTAL DENDA
  Future<double> getTotalDendaBulanIni() async {
    try {
      final sekarang = DateTime.now();
      // Ambil tanggal 1 di bulan yang sedang berjalan (Contoh: 1 Feb 2026)
      final awalBulan = DateTime(sekarang.year, sekarang.month, 1);

      // Ambil data dari tabel 'denda'
      final response = await _supabase
          .from('denda') 
          .select('total_denda') // Ambil nilai uang dendanya
          // gte (Greater Than or Equal): Ambil yang tanggalnya lebih dari atau sama dengan awal bulan
          .gte('created_at', awalBulan.toIso8601String()); 

      // Jika data kosong, kembalikan 0
      if (response == null || (response as List).isEmpty) {
        return 0.0;
      }

      double total = 0;
      for (var item in response) {
        final dendaRaw = item['total_denda'];
        if (dendaRaw != null) {
          // Jumlahkan semua denda yang ditemukan ke dalam variabel total
          total += (dendaRaw as num).toDouble();
        }
      }

      return total;
    } catch (e) {
      debugPrint("Error Total Denda: $e");
      return 0.0;
    }
  }

  // 2. FUNGSI UNTUK DAFTAR TRANSAKSI (DENGAN FILTER)
  Future<List<Map<String, dynamic>>> getRecentTransactions({String filter = 'Semua'}) async {
    try {
      DateTime now = DateTime.now();
      DateTime? startDate; // Variabel penampung batas tanggal

      // LOGIKA FILTER: Menentukan batas bawah tanggal pengambilan
      if (filter == 'Minggu ini') {
        startDate = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
      } else if (filter == 'Bulan ini') {
        startDate = DateTime(now.year, now.month, 1);
      } else if (filter == 'Hari ini') {
        startDate = DateTime(now.year, now.month, now.day);
      } else {
        startDate = null; // Jika pilih 'Semua', tidak ada batas waktu
      }

      // Ambil data dari tabel 'peminjaman' dengan join ke 'users' dan 'detail_peminjaman'
      var query = _supabase
          .from('peminjaman')
          .select('''
            id_pinjam,
            tgl_pengambilan,
            status_transaksi,
            users:peminjam_id (nama_users),
            detail_peminjaman (
              jumlah_pinjam,
              alat (nama_alat, foto_url)
            )
          ''');

      // Jika admin memilih filter selain 'Semua', tambahkan syarat tanggal
      if (startDate != null) {
        query = query.gte('tgl_pengambilan', startDate.toIso8601String());
      }

      // Urutkan dari yang terbaru (Descending)
      final response = await query.order('tgl_pengambilan', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("Error: $e");
      return [];
    }
  }

  // 3. FUNGSI UNTUK DATA PIE CHART (ALAT TERBANYAK DIPINJAM)
  Future<List<Map<String, dynamic>>> getMostBorrowedAlat() async {
    try {
      // Ambil ID Alat dan Nama Alat dari tabel detail_peminjaman
      final List<dynamic> response = await _supabase
          .from('detail_peminjaman')
          .select('id_alat, alat(nama_alat)');

      if (response.isEmpty) return [];

      // LANGKAH 1: Kelompokkan & Hitung (Contoh: "Kabel" muncul 3 kali di database)
      Map<String, int> counts = {};
      for (var item in response) {
        final alatData = item['alat'] as Map<String, dynamic>?;
        if (alatData != null) {
          String name = alatData['nama_alat'] ?? 'Tanpa Nama';
          counts[name] = (counts[name] ?? 0) + 1; // Ditambah 1 setiap kali nama alat muncul
        }
      }

      // LANGKAH 2: Urutkan dari yang angkanya paling besar ke kecil
      var sortedEntries = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // LANGKAH 3: Ambil 5 Besar (Top 5)
      List<Map<String, dynamic>> finalData = [];
      int sisanya = 0;

      for (int i = 0; i < sortedEntries.length; i++) {
        if (i < 5) {
          finalData.add({
            'name': sortedEntries[i].key,
            'value': sortedEntries[i].value,
          });
        } else {
          // Alat ke-6 ke bawah masuk ke tabungan 'sisanya'
          sisanya += sortedEntries[i].value;
        }
      }

      // LANGKAH 4: Masukkan tabungan tadi ke kategori "Lainnya" di chart
      if (sisanya > 0) {
        finalData.add({
          'name': 'Lainnya',
          'value': sisanya,
        });
      }

      return finalData;
    } catch (e) {
      debugPrint("Error fetching chart data: $e");
      return [];
    }
  }
}