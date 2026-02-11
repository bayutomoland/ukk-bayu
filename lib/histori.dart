import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models.dart';
import 'storage_service.dart'; // Tambahkan import ini

class HistoriPage extends StatefulWidget {
  final List<Pengaduan> daftarPengaduan;

  const HistoriPage({
    super.key,
    required this.daftarPengaduan,
  });

  @override
  State<HistoriPage> createState() => _HistoriPageState();
}

class _HistoriPageState extends State<HistoriPage> {
  final TextEditingController _searchController = TextEditingController();
  
  // Filter variables
  String? _selectedDate; // Format: YYYY-MM-DD
  String? _selectedMonth; // Format: YYYY-MM
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Get unique categories from data
  List<String> _getUniqueCategories() {
    final categories = widget.daftarPengaduan.map((p) => p.kategori).toSet().toList();
    return categories..sort();
  }

  // Get unique dates from data
  List<String> _getUniqueDates() {
    final dates = widget.daftarPengaduan
        .map((p) => p.tanggal.toString().split(' ')[0])
        .toSet()
        .toList();
    return dates..sort((a, b) => b.compareTo(a));
  }

  // Get unique months from data
  List<String> _getUniqueMonths() {
    final months = widget.daftarPengaduan
        .map((p) => p.tanggal.toString().substring(0, 7))
        .toSet()
        .toList();
    return months..sort((a, b) => b.compareTo(a));
  }

  // Fungsi Hapus yang sudah terhubung ke Firestore
  void _hapusPengaduan(String kodeUnik) async {
    try {
      await StorageService.deletePengaduan(kodeUnik);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Laporan berhasil dihapus"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menghapus: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter pencarian berdasarkan kode unik, kategori, tanggal, dan bulan
    final query = _searchController.text.toLowerCase();
    List<Pengaduan> filteredData = widget.daftarPengaduan.where((p) {
      // Search by code
      final matchesSearch = p.kodeUnik.toLowerCase().contains(query);
      
      // Filter by date
      final matchesDate = _selectedDate == null || 
          p.tanggal.toString().split(' ')[0] == _selectedDate;
      
      // Filter by month
      final matchesMonth = _selectedMonth == null ||
          p.tanggal.toString().substring(0, 7) == _selectedMonth;
      
      // Filter by category
      final matchesCategory = _selectedCategory == null ||
          p.kategori == _selectedCategory;
      
      return matchesSearch && matchesDate && matchesMonth && matchesCategory;
    }).toList();

    return Column(
      children: [
        // Bar Pencarian dan Filter
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari Kode Unik (Contoh: ABCD-1234)',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              // Filter Row
              Row(
                children: [
                  // Filter by Date
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedDate,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Semua Tanggal'),
                        ),
                        ..._getUniqueDates().map((date) => DropdownMenuItem(
                          value: date,
                          child: Text(date),
                        )),
                      ],
                      onChanged: (value) => setState(() => _selectedDate = value),
                      decoration: InputDecoration(
                        labelText: 'Tanggal',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                 
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedMonth,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Semua Bulan'),
                        ),
                        ..._getUniqueMonths().map((month) => DropdownMenuItem(
                          value: month,
                          child: Text(month),
                        )),
                      ],
                      onChanged: (value) => setState(() => _selectedMonth = value),
                      decoration: InputDecoration(
                        labelText: 'Bulan',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                 
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Semua Kategori'),
                        ),
                        ..._getUniqueCategories().map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        )),
                      ],
                      onChanged: (value) => setState(() => _selectedCategory = value),
                      decoration: InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
       
        Expanded(
          child: filteredData.isEmpty
              ? const Center(child: Text("Tidak ada riwayat pengaduan."))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredData.length,
                  itemBuilder: (context, index) {
                    final item = filteredData[index];
                    return _buildPengaduanCard(item);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPengaduanCard(Pengaduan pengaduan) {
    Color statusColor = pengaduan.status.toLowerCase() == 'selesai' ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFFFD700),
          child: const Icon(Icons.description, color: Colors.black87),
        ),
        title: Row(
          children: [
            Expanded(child: Text(pengaduan.kodeUnik, style: const TextStyle(fontWeight: FontWeight.bold))),
            Chip(
              label: Text(pengaduan.status, style: const TextStyle(color: Colors.white)),
              backgroundColor: statusColor,
            ),
          ],
        ),
        subtitle: Text('${pengaduan.nama} • ${pengaduan.tanggal.toString().split(' ')[0]}', style: const TextStyle(color: Colors.black54)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                Row(
                  children: [
                    Expanded(child: Text("Kategori: ${pengaduan.kategori}")),
                    Text("Lokasi: ${pengaduan.lokasi}", style: const TextStyle(color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text("Isi Laporan:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(pengaduan.deskripsi),
                if (pengaduan.tanggapan != null) ...[
                  const SizedBox(height: 12),
                  const Text("Tanggapan Admin:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 6),
                  Text(pengaduan.tanggapan!),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _hapusPengaduan(pengaduan.kodeUnik),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text("Hapus", style: TextStyle(color: Colors.red)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: pengaduan.kodeUnik));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Kode ${pengaduan.kodeUnik} disalin'), backgroundColor: Colors.green),
                        );
                      },
                      icon: const Icon(Icons.copy, color: Colors.black87),
                      label: const Text("Salin Kode", style: TextStyle(color: Colors.black87)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.black12),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

//tes