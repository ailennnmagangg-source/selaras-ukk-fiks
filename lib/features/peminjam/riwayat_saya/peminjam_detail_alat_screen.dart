import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeminjamDetailAlatScreen extends StatelessWidget {
  final int idPinjam;

  const PeminjamDetailAlatScreen({super.key, required this.idPinjam});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      appBar: AppBar(
        title: const Text("Alat Dipinjam", 
          style: TextStyle(color: Color(0xFF2D4379), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2D4379)),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder(
        // Query untuk join tabel detail_peminjaman dengan tabel alat
        future: supabase
            .from('detail_peminjaman')
            .select('jumlah_pinjam, alat(nama_alat, foto_url, kategori(nama_kategori))')
            .eq('id_pinjam', idPinjam),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final details = snapshot.data as List<dynamic>;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: details.length,
            itemBuilder: (context, index) {
              final item = details[index];
              final alat = item['alat'];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: const Border(left: BorderSide(color: Color(0xFF5AB9D5), width: 4)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
                ),
                child: Row(
                  children: [
                    // Foto Alat
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        alat['foto_url'] ?? '',
                        width: 60, height: 60, fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(
                          width: 60, height: 60, color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    // Info Alat
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(alat['nama_alat'], 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D4379))),
                          Text(alat['kategori']['nama_kategori'], 
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    // Jumlah Pinjam
                    Text("Dipinjam ${item['jumlah_pinjam']}", 
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}