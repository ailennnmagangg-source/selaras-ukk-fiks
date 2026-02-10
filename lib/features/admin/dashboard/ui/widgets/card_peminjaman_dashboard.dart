import 'package:flutter/material.dart';
import 'package:selaras_backend/core/constants/app_colors.dart';

class TransactionCard extends StatefulWidget {
  // Widget ini menerima satu bungkus data 'Map' dari database Supabase
  final Map<String, dynamic> data;

  const TransactionCard({super.key, required this.data});

  @override
  State<TransactionCard> createState() => _TransactionCardState();
}

class _TransactionCardState extends State<TransactionCard> {
  // 1. VARIABEL STATUS: Untuk menyimpan kondisi kartu (true = terbuka, false = tertutup)
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // 2. MENGAMBIL DATA DETAIL: Karena satu transaksi bisa punya banyak barang
    final details = widget.data['detail_peminjaman'] as List;

    // 3. FUNGSI .fold: Cara cerdas menjumlahkan angka di dalam List.
    // Kita mulai dari 0, lalu tambahkan setiap 'jumlah_pinjam' yang ada.
    int totalBarang = details.fold(0, (sum, item) => sum + (item['jumlah_pinjam'] as int));
    
    // 4. FORMAT TANGGAL: Memotong string tanggal dari '2026-02-10T08:00' menjadi '2026-02-10' saja.
    String tanggal = widget.data['tgl_pengambilan'].toString().split('T')[0];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24), // Membuat sudut kotak sangat bulat (modern)
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05), // Bayangan sangat tipis agar elegan
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 5. LISTTILE: Bagian utama yang selalu terlihat
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            leading: const CircleAvatar(
              backgroundColor: AppColors.lightBlueBg,
              child: Icon(Icons.person, color: AppColors.primaryBlue),
            ),
            title: Text(
              // Ambil nama peminjam dari hasil gabungan (join) tabel users
              widget.data['users']?['nama_users'] ?? "Peminjam Tidak Dikenal", 
              style: const TextStyle(
                fontWeight: FontWeight.bold, 
                color: AppColors.textPrimary,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                // Label Tanggal dengan kotak biru muda di belakangnya
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.lightBlueBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(tanggal, style: const TextStyle(fontSize: 11, color: AppColors.primaryBlue)),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Dipinjam $totalBarang", // Menampilkan total gabungan barang
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                // Ikon panah yang berubah arah tergantung status isExpanded
                Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppColors.primaryBlue),
              ],
            ),
            // 6. ONTAP: Saat diklik, status isExpanded akan dibalik (true jadi false, vice versa)
            onTap: () => setState(() => isExpanded = !isExpanded),
          ),
          
          // 7. KONDISI IF: Bagian ini hanya akan "digambar" oleh Flutter jika isExpanded bernilai true
          if (isExpanded)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                // Memberi garis pembatas tipis di bagian atas detail
                border: Border(top: BorderSide(color: AppColors.scaffoldBg, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Alat", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 10),
                  // Menggunakan SPREAD OPERATOR (...) untuk mengeluarkan semua item alat
                  ...details.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item['alat']['nama_alat'], 
                            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          Text("${item['jumlah_pinjam']} unit", 
                            style: const TextStyle(color: AppColors.textPrimary)),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
        ],
      ),
    );
  }
}