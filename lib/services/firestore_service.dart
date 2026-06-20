import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference tasks = FirebaseFirestore.instance.collection(
    'tasks',
  );

  Future<String> addTask({
    required String mataKuliah,
    required String judul,
    required String deskripsi,
    required String deadline,
    required String jam,
    required String prioritas,
    String status = 'Belum Dikerjakan',
  }) async {
    final docRef = await tasks.add({
      'mataKuliah': mataKuliah,
      'judul': judul,
      'deskripsi': deskripsi,
      'deadline': deadline,
      'jam': jam,
      'prioritas': prioritas,
      'status': status,
    });

    // Simpan docId ke dalam dokumen Firestore
    await docRef.update({
      'docId': docRef.id,
    });

    return docRef.id;
  }

  /// Update status tugas saja, tanpa mengubah field lain.
  /// Berguna nanti untuk ganti status cepat dari Home Page atau Detail Page,
  /// tanpa harus membuka halaman Edit penuh.
  Future<void> updateStatus(String docId, String newStatus) async {
    await tasks.doc(docId).update({'status': newStatus});
  }
}
