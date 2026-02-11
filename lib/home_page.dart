import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pengaduan.dart';
import 'histori.dart';
import 'models.dart';
import 'storage_service.dart';
import 'main.dart';

class HomePage extends StatelessWidget {
  final String? studentName;
  const HomePage({super.key, this.studentName});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard Siswa', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.edit_note), text: 'Buat Laporan'),
              Tab(icon: Icon(Icons.history), text: 'Histori'),
            ],
          ),
        ),
        
        body: StreamBuilder<List<Pengaduan>>(
          stream: StorageService.streamPengaduan(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final dataLaporan = snapshot.data ?? [];
            return TabBarView(
                children: [
                PengaduanPage(namaSiswa: studentName), 
                HistoriPage(daftarPengaduan: dataLaporan), 
              ],
            );
          },
        ),
      ),
    );
  }
}