import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/cage_model.dart';

class CageRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String farmId) =>
      _firestore
          .collection(AppConstants.farmsCollection)
          .doc(farmId)
          .collection(AppConstants.cagesCollection);

  Future<String> addCage(CageModel cage) async {
    final doc = await _collection(cage.farmId).add(cage.toMap());
    return doc.id;
  }

  Future<void> updateCage(CageModel cage) async {
    await _collection(cage.farmId)
        .doc(cage.id)
        .set({...cage.toMap(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }

  Future<void> deleteCage(String farmId, String cageId) async {
    await _collection(farmId).doc(cageId).delete();
  }

  Stream<List<CageModel>> cagesStream(String farmId) {
    return _collection(farmId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => CageModel.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => a.cageNumber.compareTo(b.cageNumber));
      return list;
    });
  }
}
