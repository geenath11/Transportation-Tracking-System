
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/ticket_model.dart';
import '../model/train_ticket_model.dart';

class TicketService {
  TicketService._();

  static final TicketService instance = TicketService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tickets =>
      _firestore.collection('tickets');

  // =========================================================
  // BUS TICKET
  // =========================================================

  Future<void> createTicket(TicketModel ticket) async {
    await _tickets.doc(ticket.ticketId).set({
      ...ticket.toMap(),
      'transportType': 'bus',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<TicketModel?> getTicket(String ticketId) async {
    final document = await _tickets.doc(ticketId).get();

    if (!document.exists) {
      return null;
    }

    final data = document.data()!;

    // Do not parse a train ticket as a bus ticket.
    // Missing transportType is treated as an older bus record.
    if (data['transportType'] == 'train') {
      return null;
    }

    return TicketModel.fromMap(data);
  }

  // =========================================================
  // TRAIN TICKET
  // =========================================================

  Future<void> createTrainTicket(TrainTicketModel ticket) async {
    await _tickets.doc(ticket.ticketId).set({
      ...ticket.toMap(),
      'transportType': 'train',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<TrainTicketModel?> getTrainTicket(String ticketId) async {
    final document = await _tickets.doc(ticketId).get();

    if (!document.exists) {
      return null;
    }

    final data = document.data()!;

    if (data['transportType'] != 'train') {
      return null;
    }

    return TrainTicketModel.fromMap(data);
  }

  // =========================================================
  // COMMON TICKET LOOKUP
  // =========================================================

  /// Returns the raw ticket data regardless of transport type.
  ///
  /// Use this in the conductor QR validation flow to identify
  /// whether the scanned reference belongs to a bus or train.
  Future<Map<String, dynamic>?> getTicketData(
      String ticketId,
      ) async {
    final document = await _tickets.doc(ticketId).get();

    if (!document.exists) {
      return null;
    }

    final data = document.data()!;

    return {
      ...data,
      'ticketId': data['ticketId'] ?? document.id,
      // Older ticket records are treated as bus tickets.
      'transportType': data['transportType'] ?? 'bus',
    };
  }

  // =========================================================
  // COMMON QR TICKET STATUS
  // =========================================================

  Future<void> markTicketAsUsed(String ticketId) async {
    await _tickets.doc(ticketId).update({
      'ticketStatus': 'used',
      'usedAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // BUS TICKETS BY USER
  // =========================================================

  Stream<List<TicketModel>> getUserTickets(String userId) {
    return _tickets
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) {
        // Keep old records compatible.
        return doc.data()['transportType'] != 'train';
      })
          .map((doc) => TicketModel.fromMap(doc.data()))
          .toList();
    });
  }

  // =========================================================
  // TRAIN TICKETS BY USER
  // =========================================================

  Stream<List<TrainTicketModel>> getUserTrainTickets(
      String userId,
      ) {
    return _tickets
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) {
        return doc.data()['transportType'] == 'train';
      })
          .map((doc) => TrainTicketModel.fromMap(doc.data()))
          .toList();
    });
  }

  // =========================================================
  // COMMON QR TICKET VALIDATION
  // =========================================================

  Future<Map<String, dynamic>> validateAndUseTicket(
      String ticketId,
      ) async {
    final reference = _tickets.doc(ticketId);

    return _firestore.runTransaction<Map<String, dynamic>>(
          (transaction) async {
        final document = await transaction.get(reference);

        if (!document.exists) {
          return {
            'success': false,
            'message': 'Ticket not found.',
          };
        }

        final data = document.data();

        if (data == null) {
          return {
            'success': false,
            'message': 'Invalid ticket data.',
          };
        }

        final paymentStatus =
        data['paymentStatus']?.toString();

        final ticketStatus =
        data['ticketStatus']?.toString();

        if (paymentStatus != 'paid') {
          return {
            'success': false,
            'message': 'Ticket payment is not confirmed.',
          };
        }

        if (ticketStatus != 'valid') {
          return {
            'success': false,
            'message': 'Ticket has already been used or is invalid.',
          };
        }

        final transportType =
            data['transportType']?.toString() ?? 'bus';

        transaction.update(reference, {
          'ticketStatus': 'used',
          'usedAt': FieldValue.serverTimestamp(),
        });

        return {
          'success': true,
          'message': 'Ticket successfully validated.',
          'transportType': transportType,
          'ticket': {
            ...data,
            'ticketId': data['ticketId'] ?? document.id,
            'transportType': transportType,
          },
        };
      },
    );
  }
}
