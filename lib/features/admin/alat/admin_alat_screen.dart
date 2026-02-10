import 'package:flutter/material.dart';
import 'package:selaras_backend/features/admin/alat/widgets/alat_card_widget.dart';
import 'package:selaras_backend/features/admin/alat/logic/alat_controller.dart';
import 'package:selaras_backend/features/shared/widgets/navigation/admin_nav.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_colors.dart';
import 'edit_alat_screen.dart';
import 'tambah_alat_screen.dart';
import 'tambah_kategori_screen.dart';

class AdminAlatScreen extends StatefulWidget {
  const AdminAlatScreen({super.key});

  @override
  State<AdminAlatScreen> createState() => _AdminAlatScreenState();
}

class _AdminAlatScreenState extends State<AdminAlatScreen> {
  // Inisialisasi Controller agar UI bisa memanggil fungsi database (ambil/hapus data)
  final AlatController _controller = AlatController();
  final supabase = Supabase.instance.client;
  
  // State untuk menyimpan pilihan user saat ini (default: Semua alat & Pencarian kosong)
  String selectedKategori = "Semua";
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    // 1. POP SCOPE: Fitur untuk "menahan" user agar tidak langsung keluar aplikasi 
    // saat menekan tombol back fisik di HP. Kita arahkan mereka ke Shell Utama.
    return PopScope(
      canPop: false, 
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminMainShell()),
        );
      },
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // 2. HEADER: Berisi tombol kembali buatan sendiri dan judul halaman
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primaryBlue),
                    onPressed: () {
                      // Kembali ke Shell Utama agar Bottom Navigation Bar muncul lagi
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminMainShell()),
                      );
                    },
                  ),
                  const Expanded(
                    child: Text(
                      "Manajemen Alat", 
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)
                    ),
                  ),
                  const SizedBox(width: 48), // Padding agar teks judul benar-benar di tengah
                ],
              ),
            ),

            // 3. WIDGET SEARCH: Kotak input untuk mencari nama alat
            _buildSearchBar(),

            // 4. WIDGET KATEGORI: Menampilkan daftar kategori dari database (Kamera, Mixer, dll)
            _buildCategorySection(),

            // 5. DAFTAR ALAT (GRID): Menggunakan FutureBuilder untuk mengambil data alat secara asinkron
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                // Memanggil fungsi di controller dengan membawa parameter pencarian & kategori
                future: _controller.fetchAlat(query: searchQuery, kategori: selectedKategori),
                builder: (context, snapshot) {
                  // Munculkan loading jika data masih dijalan
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  // Jika data kosong atau tidak ditemukan
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("Alat tidak ditemukan"));
                  }

                  final listAlat = snapshot.data!;

                  // Menampilkan data dalam bentuk kotak-kotak (Grid)
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 kolom ke samping
                      childAspectRatio: 0.72, // Perbandingan lebar & tinggi kotak
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: listAlat.length,
                    itemBuilder: (context, index) {
                      final item = listAlat[index];
                      // Memakai widget AlatCard untuk setiap item alat
                      return AlatCardWidget(
                        data: item,
                        onEdit: () async {
                          // Jika tombol edit diklik, buka layar Edit
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => EditAlatScreen(alatData: item)),
                          );
                          // Jika setelah edit user kembali dan membawa status 'true', refresh halaman
                          if (result == true) setState(() {});
                        },
                        onDelete: () => _showDeleteDialog(item),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 6. FLOATING BUTTON: Tombol bulat "+" di pojok bawah untuk tambah alat baru
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0, right: 10.0), 
        child: FloatingActionButton(
          onPressed: () async {
            final refresh = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TambahAlatScreen()),
            );
            // Refresh daftar jika ada alat baru yang berhasil disimpan
            if (refresh == true) setState(() {});
          },
          backgroundColor: AppColors.primaryBlue,
          shape: const CircleBorder(), 
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      )
    ),
    );
  }

  // FUNGSI PEMBANTU: Membuat tampilan kotak pencarian
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.primaryBlue, width: 1.5), 
        ),
        child: TextField(
          // Setiap kali ngetik, variabel searchQuery berubah dan UI di-refresh (setState)
          onChanged: (value) => setState(() => searchQuery = value),
          decoration: const InputDecoration(
            hintText: "Cari alat...",
            prefixIcon: Icon(Icons.search, color: Color(0xFF4FA8C5)),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // FUNGSI PEMBANTU: Mengambil kategori secara real-time dari Supabase menggunakan StreamBuilder
  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 20, bottom: 10),
          child: Text("Kategori", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ),
        StreamBuilder<List<Map<String, dynamic>>>(
          // Mendengarkan perubahan di tabel 'kategori' secara live
          stream: supabase.from('kategori').stream(primaryKey: ['id_kategori']).order('nama_kategori'),
          builder: (context, snapshot) {
            final categoriesFromDb = snapshot.data ?? [];
            // Gabungkan kategori "Semua" buatan sendiri dengan data dari database
            List<String> displayCategories = ["Semua", ...categoriesFromDb.map((e) => e['nama_kategori'].toString())];

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Tombol mungil untuk tambah kategori baru
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TambahKategoriPage())),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
                      child: const Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Membuat tombol kategori satu per satu
                  ...displayCategories.map((kat) {
                    bool isSelected = selectedKategori == kat;
                    return GestureDetector(
                      onTap: () => setState(() => selectedKategori = kat),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryBlue : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? AppColors.primaryBlue : Colors.grey.shade300),
                        ),
                        child: Text(
                          kat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // FUNGSI PEMBANTU: Menampilkan pesan konfirmasi sebelum hapus data
  void _showDeleteDialog(Map<String, dynamic> alat) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Hapus Alat"),
        content: Text("Yakin ingin menghapus ${alat['nama_alat']}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context); // Tutup dialog dulu
              await _controller.deleteAlat(alat['id_alat']); // Panggil fungsi hapus
              setState(() {}); // Segarkan tampilan agar alat yang dihapus hilang dari list
            }, 
            child: const Text("Hapus", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );
  }
}