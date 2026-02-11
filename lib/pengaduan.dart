import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models.dart';
import 'storage_service.dart';

class PengaduanPage extends StatefulWidget {
  final Function(Pengaduan)? onPengaduanSubmit;
  final String? namaSiswa;

  const PengaduanPage({super.key, this.onPengaduanSubmit, this.namaSiswa});

  @override
  _PengaduanPageState createState() => _PengaduanPageState();
}

class _PengaduanPageState extends State<PengaduanPage> {
  final _nisController = TextEditingController();
  final _emailController = TextEditingController();
  final _noHpController = TextEditingController();
  final _deskripsiController = TextEditingController();

  
  String _kategoriPilihan = 'Kerusakan Fisik';
  String _lokasiPilihan = 'Ruang Kelas';
  String _prioritasPilihan = 'Sedang';

  final List<String> kategoriList = ['Kerusakan Fisik', 'Lingkungan', 'Fasilitas', 'Lainnya'];
  final List<String> prioritasList = ['Rendah', 'Sedang', 'Tinggi', 'Darurat'];

  bool _isValidNIS(String nis) {
    if (nis.isEmpty) return false;
    if (nis.length != 4) return false;
    if (!RegExp(r'^[0-9]+$').hasMatch(nis)) return false;
    return true;
  }

  void _submitPengaduan() async {
    
    if (!_isValidNIS(_nisController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("NIS harus berisi tepat 4 angka!"), backgroundColor: Colors.red),
      );
      return;
    }

    if ((widget.namaSiswa == null || widget.namaSiswa!.isEmpty) || _deskripsiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama dan Isi Laporan wajib diisi!"), backgroundColor: Colors.red),
      );
      return;
    }

    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

   
    final pengaduanBaru = Pengaduan(
      kodeUnik: Pengaduan.generateKodeUnik(),
      nama: widget.namaSiswa ?? '',
      nis: _nisController.text,
      email: _emailController.text,
      noHp: _noHpController.text,
      kategori: _kategoriPilihan,
      lokasi: _lokasiPilihan,
      prioritas: _prioritasPilihan,
      deskripsi: _deskripsiController.text,
      tanggal: DateTime.now(),
      status: 'Menunggu',
    );

    try {
      
      await StorageService.savePengaduan(pengaduanBaru);

      if (!mounted) return;
      Navigator.pop(context); 
      
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Laporan Terkirim!"),
          content: Text("KODE UNIK: ${pengaduanBaru.kodeUnik}\n\nSimpan kode ini untuk melacak laporan Anda."),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: pengaduanBaru.kodeUnik));
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Kode ${pengaduanBaru.kodeUnik} disalin'), backgroundColor: Colors.green),
                );
              },
              icon: const Icon(Icons.copy, color: Colors.black87),
              label: const Text("Salin Kode", style: TextStyle(color: Colors.black87)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
               
                _emailController.clear();
                _noHpController.clear();
                _deskripsiController.clear();
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFFFFD700),
                          child: const Icon(Icons.school, color: Colors.black87, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Form Pengaduan Sekolah', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('Pelapor: ${widget.namaSiswa ?? '-'}', style: const TextStyle(color: Colors.black54)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    
                    Row(
                      children: [
                        SizedBox(width: 180, child: _buildNISTextField(_nisController, "NIS", Icons.badge)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(_emailController, "Email", Icons.email, keyboardType: TextInputType.emailAddress)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        SizedBox(width: 180, child: _buildTextField(_noHpController, "No. HP", Icons.phone, keyboardType: TextInputType.phone)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _kategoriPilihan,
                            decoration: const InputDecoration(labelText: 'Kategori'),
                            items: kategoriList.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (val) => setState(() => _kategoriPilihan = val!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _lokasiPilihan,
                            decoration: const InputDecoration(labelText: 'Lokasi'),
                            items: ['Ruang Kelas', 'Toilet', 'Koridor', 'Lainnya'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (val) => setState(() => _lokasiPilihan = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Text('Detail Laporan', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _deskripsiController,
                      maxLines: 6,
                      decoration: InputDecoration(
                        hintText: "Jelaskan masalah secara detail...",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: _submitPengaduan,
                              icon: const Icon(Icons.send),
                              label: const Text("KIRIM LAPORAN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  
  Widget _buildNISTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }
}