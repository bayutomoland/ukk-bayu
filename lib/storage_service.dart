import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';

class StorageService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'pengaduan';

  
  static Future<void> savePengaduan(Pengaduan pengaduan) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(pengaduan.kodeUnik)
          .set(pengaduan.toJson());
    } catch (e) {
      rethrow;
    }
  }

 
  static Stream<List<Pengaduan>> streamPengaduan() {
    return _firestore
        .collection(_collection)
        .orderBy('tanggal', descending: true)
        .snapshots()
        .map((snapshot) {
      final List<Pengaduan> list = [];
      for (var doc in snapshot.docs) {
        try {
          final data = doc.data();
          // ensure map contains kodeUnik (fallback to doc.id)
          if (!data.containsKey('kodeUnik')) {
            data['kodeUnik'] = doc.id;
          }
          list.add(Pengaduan.fromJson(Map<String, dynamic>.from(data)));
        } catch (e, st) {
          // Log and skip malformed document instead of failing the whole stream
          print('Error parsing pengaduan ${doc.id}: $e\n$st');
          continue;
        }
      }
      return list;
    });
  }

  
  static Future<void> updateStatus(String kodeUnik, String status, String? tanggapan) async {
    try {
      await _firestore.collection(_collection).doc(kodeUnik).update({
        'status': status,
        'tanggapan': tanggapan,
      });
    } catch (e) {
      print('Gagal update status: $e');
    }
  }

  
  static Future<void> deletePengaduan(String kodeUnik) async {
    try {
      await _firestore.collection(_collection).doc(kodeUnik).delete();
    } catch (e) {
      print('Gagal menghapus data: $e');
      rethrow;
    }
  }
}