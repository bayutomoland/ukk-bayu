import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class Pengaduan {
  final String kodeUnik;
  final String nama;
  final String nis;
  final String email;
  final String noHp;
  final String kategori;
  final String lokasi;
  final String prioritas;
  final String deskripsi;
  final DateTime tanggal;
  String status; 
  String? tanggapan; 

  Pengaduan({
    required this.kodeUnik,
    required this.nama,
    required this.nis,
    required this.email,
    required this.noHp,
    required this.kategori,
    required this.lokasi,
    required this.prioritas,
    required this.deskripsi,
    required this.tanggal,
    this.status = 'belum dikerjakan',
    this.tanggapan, 
  });


  static String generateKodeUnik() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    String result = '';
    for (int i = 0; i < 12; i++) {
      result += chars[random.nextInt(chars.length)];
      if (i == 3 || i == 7) result += '-';
    }
    return result;
  }

  
  Map<String, dynamic> toJson() {
    return {
      'kodeUnik': kodeUnik,
      'nama': nama,
      'nis': nis,
      'email': email,
      'noHp': noHp,
      'kategori': kategori,
      'lokasi': lokasi,
      'prioritas': prioritas,
      'deskripsi': deskripsi,
      'tanggal': Timestamp.fromDate(tanggal),
      'status': status,
      'tanggapan': tanggapan, 
    };
  }

  
  factory Pengaduan.fromJson(Map<String, dynamic> json) {
    final dynamic t = json['tanggal'];
    DateTime parsedTanggal;
    if (t is Timestamp) {
      parsedTanggal = t.toDate();
    } else if (t is String) {
      parsedTanggal = DateTime.tryParse(t) ?? DateTime.now();
    } else if (t is int) {
      parsedTanggal = DateTime.fromMillisecondsSinceEpoch(t);
    } else {
      parsedTanggal = DateTime.now();
    }

    return Pengaduan(
      kodeUnik: json['kodeUnik'] as String,
      nama: json['nama'] as String,
      nis: json['nis'] as String,
      email: json['email'] as String,
      noHp: json['noHp'] as String,
      kategori: json['kategori'] as String,
      lokasi: json['lokasi'] as String,
      prioritas: json['prioritas'] as String,
      deskripsi: json['deskripsi'] as String,
      tanggal: parsedTanggal,
      status: json['status'] as String? ?? 'belum dikerjakan',
      tanggapan: json['tanggapan'] as String?, 
    );
  }
}