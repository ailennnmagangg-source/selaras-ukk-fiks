import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:selaras_backend/core/constants/app_colors.dart'; 

class AlatPieChart extends StatefulWidget {
  // Data dikirim dari Dashboard (hasil dari fungsi getMostBorrowedAlat)
  final List<Map<String, dynamic>> data;

  const AlatPieChart({super.key, required this.data});

  @override
  State<AlatPieChart> createState() => _AlatPieChartState();
}

class _AlatPieChartState extends State<AlatPieChart> {
  // Variabel untuk melacak bagian grafik mana yang sedang disentuh/diklik user
  int touchedIndex = -1; 

  @override
  Widget build(BuildContext context) {
    // FUNGSI .fold: Untuk menjumlahkan semua 'value' di dalam list data.
    // Ini digunakan untuk menampilkan angka total di tengah-tengah lingkaran.
    int totalDefault = widget.data.fold(0, (sum, item) => sum + (item['value'] as int));

    // DAFTAR WARNA: Kita siapkan palet warna biru agar grafik terlihat cantik.
    // % chartColors.length digunakan nanti agar jika data > 6, warnanya tidak error (kembali ke awal).
    List<Color> chartColors = [
      AppColors.primaryBlue,
      AppColors.secondaryBlue,
      const Color(0xFF64B5F6),
      const Color(0xFF90CAF9),
      const Color(0xFFBBDEFB),
      AppColors.abumuda, 
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32), // Membuat sudut kotak jadi bulat halus
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
          // 1. JUDUL GRAFIK
          const Text(
            "Alat yang sering dipinjam",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20), 

          // 2. BAGIAN UTAMA GRAFIK (PIE CHART)
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center, // Agar teks total tepat berada di tengah lingkaran
              children: [
                PieChart(
                  PieChartData(
                    // Logika ketika grafik disentuh
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          // Jika user berhenti menyentuh, set indeks ke -1 (reset)
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            touchedIndex = -1;
                            return;
                          }
                          // Simpan indeks bagian yang sedang disentuh
                          touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    sectionsSpace: 4,      // Jarak antar potongan kue
                    centerSpaceRadius: 75, // Membuat lubang di tengah (jadi bentuk donat)
                    sections: List.generate(widget.data.length, (i) {
                      final isTouched = i == touchedIndex;
                      // Jika disentuh, bagian tersebut akan sedikit lebih tebal (radius lebih besar)
                      final radius = isTouched ? 25.0 : 18.0; 

                      return PieChartSectionData(
                        color: chartColors[i % chartColors.length],
                        value: widget.data[i]['value'].toDouble(),
                        radius: radius,
                        showTitle: false, // Kita sembunyikan angka di dalam potongan kue agar rapi
                      );
                    }),
                  ),
                ),

                // 3. TEKS DI TENGAH LINGKARAN
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      // LOGIKA DINAMIS: Jika tidak ada yang diklik, tampilkan total.
                      // Jika ada yang diklik, tampilkan angka milik alat tersebut.
                      touchedIndex == -1
                          ? "$totalDefault" 
                          : "${widget.data[touchedIndex]['value']}", 
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      // Keterangan teks di bawah angka (Nama Alat atau kata "Total")
                      touchedIndex == -1 ? "Total Dipinjam" : widget.data[touchedIndex]['name'],
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // 4. LEGEND / KETERANGAN WARNA
          // Wrap digunakan agar jika daftar alat terlalu panjang, otomatis pindah ke baris bawah.
          Wrap(
            spacing: 15,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(widget.data.length, (i) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Titik warna kecil (Circle)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: chartColors[i % chartColors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Nama Alat
                  Text(
                    widget.data[i]['name'], 
                    style: const TextStyle(color: Colors.grey, fontSize: 12)
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}