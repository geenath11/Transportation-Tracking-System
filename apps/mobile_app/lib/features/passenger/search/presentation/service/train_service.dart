
import 'package:cloud_firestore/cloud_firestore.dart';

class TrainService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> searchTrains({
    required String fromStation,
    required String toStation,
  }) async {
    final snapshot = await _firestore
        .collection('trainRoutes')
        .where('startStation', isEqualTo: fromStation)
        .where('endStation', isEqualTo: toStation)
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return {
        ...data,
        'routeId': doc.id,
      };
    }).toList();
  }
}
