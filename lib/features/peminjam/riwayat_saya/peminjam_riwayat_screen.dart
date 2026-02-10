import 'package:flutter/material.dart';
import 'package:selaras_backend/features/peminjam/riwayat_saya/peminjam_detail_alat_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class PeminjamRiwayatScreen extends StatefulWidget {
  const PeminjamRiwayatScreen({super.key});

  @override
  State<PeminjamRiwayatScreen> createState() => _PeminjamRiwayatScreenState();
}

class _PeminjamRiwayatScreenState extends State<PeminjamRiwayatScreen> {
  final supabase = Supabase.instance.client;

  // Stream untuk mengambil data peminjaman secara realtime
  Stream<List<Map<String, dynamic>>> _getRiwayatStream() {
    final userId = supabase.auth.currentUser?.id;
    return supabase
        .from('peminjaman')
        .stream(primaryKey: ['id_pinjam'])
        .eq('peminjam_id', userId ?? '')
        .order('tgl_pengambilan', ascending: false);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FBFF),
        appBar: AppBar(
          title: const Text("Riwayat", style: TextStyle(color: Color(0xFF2D4379), fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Color(0xFF5AB9D5),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF5AB9D5),
            tabs: [
              Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.access_time, size: 18), SizedBox(width: 8), Text("Status Peminjaman")])),
              Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.assignment_outlined, size: 18), SizedBox(width: 8), Text("Riwayat Peminjaman")])),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildStatusList(true), // Tab Status (Aktif)
            _buildStatusList(false), // Tab Riwayat (Selesai/Ditolak)
          ],
        ),
      ),
    );
  }

  Widget _buildStatusList(bool isStatusAktif) {
  return StreamBuilder<List<Map<String, dynamic>>>(
    stream: _getRiwayatStream(),
    builder: (context, snapshot) {
      if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      
      final allData = snapshot.data!;
      
      // Definisikan status yang ingin ditampilkan di tab Status Peminjaman
      const statusAktifDaftar = ['menunggu persetujuan', 'dipinjam', 'terlambat'];

      final filteredData = isStatusAktif 
        // Tab 1: Hanya status yang ada di daftar statusAktifDaftar
        ? allData.where((e) => statusAktifDaftar.contains(e['status_transaksi'])).toList()
        // Tab 2: Selain dari status aktif (misal: Selesai, Ditolak, Dibatalkan)
        : allData.where((e) => !statusAktifDaftar.contains(e['status_transaksi'])).toList();

      if (filteredData.isEmpty) {
        return Center(
          child: Text(
            isStatusAktif ? "Tidak ada peminjaman aktif" : "Belum ada riwayat selesai",
            style: const TextStyle(color: Colors.grey),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: filteredData.length,
        itemBuilder: (context, index) {
          return _buildRiwayatCard(filteredData[index]);
        },
      );
    },
  );
}

  Widget _buildRiwayatCard(Map<String, dynamic> data) {
  // Samakan case status dengan statusAktifDaftar (lowercase)
  String status = data['status_transaksi']?.toString().toLowerCase() ?? 'menunggu persetujuan';
  
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFF5AB9D5), size: 20),
            const SizedBox(width: 8),
            _buildStatusBadge(status),
          ],
        ),
        const Divider(height: 24),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildDateColumn("Pengambilan", data['tgl_pengambilan']),
            _buildDateColumn("Tenggat", data['tenggat']),
            
            // PERBAIKAN DI SINI: Navigasi dipindahkan ke tombol yang benar
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PeminjamDetailAlatScreen(
                      idPinjam: data['id_pinjam'], 
                    ),
                  ),
                );
              },
              child: const Text(
                "Detail Alat", 
                style: TextStyle(color: Colors.orange, fontSize: 12, decoration: TextDecoration.underline),
              ),
            )
          ],
        ),
        
        // Logika Tombol Ajukan Pengembalian (Hanya muncul jika sudah dipinjam)
        if (status == 'dipinjam' || status == 'terlambat') ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton( // Gunakan ElevatedButton agar beda dengan Detail Alat
              onPressed: () {
                // Tambahkan navigasi ke halaman pengembalian di sini nanti
                print("Ajukan Pengembalian diklik");
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5AB9D5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Ajukan Pengembalian", style: TextStyle(color: Colors.white)),
            ),
          )
        ]
      ],
    ),
  );
}

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'dipinjam': color = Colors.green; break;
      case 'terlambat': color = Colors.red; break;
      default: color = Colors.grey; // Menunggu Persetujuan
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDateColumn(String label, String? dateStr) {
    DateTime? date = dateStr != null ? DateTime.parse(dateStr) : null;
    String formattedDate = date != null ? DateFormat('dd MMM yyyy | HH:mm').format(date) : '-';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        const SizedBox(height: 4),
        Text(formattedDate, style: const TextStyle(color: Color(0xFF2D4379), fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}