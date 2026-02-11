import 'package:flutter/material.dart';
import 'models.dart';
import 'storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main.dart'; 
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final TextEditingController _searchController = TextEditingController();
  
  
  String? _selectedDate; 
  String? _selectedMonth; 
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

 
  List<String> _getUniqueCategories(List<Pengaduan> allData) {
    final categories = allData.map((p) => p.kategori).toSet().toList();
    return categories..sort();
  }

  
  List<String> _getUniqueDates(List<Pengaduan> allData) {
    final dates = allData
        .map((p) => p.tanggal.toString().split(' ')[0])
        .toSet()
        .toList();
    return dates..sort((a, b) => b.compareTo(a));
  }

  
  List<String> _getUniqueMonths(List<Pengaduan> allData) {
    final months = allData
        .map((p) => p.tanggal.toString().substring(0, 7))
        .toSet()
        .toList();
    return months..sort((a, b) => b.compareTo(a));
  }

 
  Future<void> _generateAndPrintPDF(List<Pengaduan> filteredData) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(30),
        header: (context) {
          return pw.Column(
            children: [
              pw.Text(
                'Laporan Data Pengaduan Siswa',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Tanggal Laporan: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),
            ],
          );
        },
        build: (context) {
          return [
            pw.Table(
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FlexColumnWidth(2.5),
                3: const pw.FlexColumnWidth(2),
                4: const pw.FlexColumnWidth(2),
                5: const pw.FlexColumnWidth(1.5),
              },
              children: [
              
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.grey400,
                  ),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('Kode Unik', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('Nama', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('Kategori', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('Tanggal', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('Status', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text('Prioritas', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                  ],
                ),
                
                ...filteredData.map((item) {
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(item.kodeUnik, style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(item.nama, style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(item.kategori, style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(
                          DateFormat('dd-MM-yyyy').format(item.tanggal),
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(item.status, style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(item.prioritas, style: const pw.TextStyle(fontSize: 9)),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Total Laporan: ${filteredData.length}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADMIN DASHBOARD', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Cari Kode Unik...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: StreamBuilder<List<Pengaduan>>(
                        stream: StorageService.streamPengaduan(),
                        builder: (context, snapshot) {
                          final allData = snapshot.data ?? [];
                          
                          
                          final filteredForExport = allData.where((p) {
                            final matchesSearch = p.kodeUnik.toLowerCase().contains(_searchController.text.toLowerCase());
                            final matchesDate = _selectedDate == null || 
                                p.tanggal.toString().split(' ')[0] == _selectedDate;
                            final matchesMonth = _selectedMonth == null ||
                                p.tanggal.toString().substring(0, 7) == _selectedMonth;
                            final matchesCategory = _selectedCategory == null ||
                                p.kategori == _selectedCategory;
                            return matchesSearch && matchesDate && matchesMonth && matchesCategory;
                          }).toList();
                          
                          return ElevatedButton.icon(
                            onPressed: filteredForExport.isEmpty
                                ? null
                                : () => _generateAndPrintPDF(filteredForExport),
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('Export PDF'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD700),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          
          
          Expanded(
            child: StreamBuilder<List<Pengaduan>>(
              stream: StorageService.streamPengaduan(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allData = snapshot.data ?? [];
                
                
                final filteredData = allData.where((p) {
                  
                  final matchesSearch = p.kodeUnik.toLowerCase().contains(_searchController.text.toLowerCase());
                  
                  
                  final matchesDate = _selectedDate == null || 
                      p.tanggal.toString().split(' ')[0] == _selectedDate;
                  
                  
                  final matchesMonth = _selectedMonth == null ||
                      p.tanggal.toString().substring(0, 7) == _selectedMonth;
                  
                  
                  final matchesCategory = _selectedCategory == null ||
                      p.kategori == _selectedCategory;
                  
                  return matchesSearch && matchesDate && matchesMonth && matchesCategory;
                }).toList();

                
                return Column(
                  children: [
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedDate,
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Semua Tanggal'),
                                ),
                                ..._getUniqueDates(allData).map((date) => DropdownMenuItem(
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
                                ..._getUniqueMonths(allData).map((month) => DropdownMenuItem(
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
                                ..._getUniqueCategories(allData).map((category) => DropdownMenuItem(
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
                    ),
                    const SizedBox(height: 12),
                    
                    
                    Expanded(
                      child: filteredData.isEmpty
                          ? const Center(child: Text("Tidak ada laporan ditemukan."))
                          : ListView.builder(
                              itemCount: filteredData.length,
                              itemBuilder: (context, index) {
                                final item = filteredData[index];
                                return _buildAdminCard(item);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminCard(Pengaduan pengaduan) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(backgroundColor: const Color(0xFFFFD700), child: const Icon(Icons.description, color: Colors.black87)),
        title: Text(pengaduan.kodeUnik, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${pengaduan.nama} • ${pengaduan.tanggal.toString().split(' ')[0]}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showActionDialog(pengaduan),
      ),
    );
  }

  void _showActionDialog(Pengaduan pengaduan) {
    final controller = TextEditingController(text: pengaduan.tanggapan);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Update Laporan: ${pengaduan.kodeUnik}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Beri Tanggapan:"),
            TextField(controller: controller, maxLines: 3),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => _updateStatus(pengaduan.kodeUnik, 'Sedang Diproses', controller.text),
            child: const Text("Proses"),
          ),
          ElevatedButton(
            onPressed: () => _updateStatus(pengaduan.kodeUnik, 'Selesai', controller.text),
            child: const Text("Selesaikan"),
          ),
        ],
      ),
    );
  }

  void _updateStatus(String kode, String status, String tanggapan) async {
    await StorageService.updateStatus(kode, status, tanggapan);
    if (!mounted) return;
    Navigator.pop(context);
  }
}