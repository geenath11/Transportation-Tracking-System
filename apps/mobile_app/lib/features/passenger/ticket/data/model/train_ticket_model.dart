
class TrainTicketModel {
  // Ticket identification
  final String ticketId;
  final String userId;

  // Passenger information
  final String passengerName;
  final String passengerPhone;

  // Transport information
  final String transportType;
  final String ticketType;

  // Train information
  final String routeId;
  final String trainName;
  final String trainNumber;
  final String trainClass;

  // Journey information
  final String from;
  final String to;
  final String date;
  final String departureTime;
  final String arrivalTime;

  // Passenger quantity
  final int passengerCount;

  // Fare information
  final double farePerPassenger;
  final double totalPrice;

  // Fare verification
  final String fareVerificationStatus;
  final String fareSourceNote;

  // Ticket status
  final String paymentStatus;
  final String ticketStatus;

  TrainTicketModel({
    required this.ticketId,
    required this.userId,
    required this.passengerName,
    required this.passengerPhone,

    this.transportType = 'train',
    this.ticketType = 'ordinary_unreserved',

    required this.routeId,
    required this.trainName,
    this.trainNumber = '',
    required this.trainClass,

    required this.from,
    required this.to,
    required this.date,
    required this.departureTime,
    required this.arrivalTime,

    required this.passengerCount,

    required this.farePerPassenger,
    required this.totalPrice,

    this.fareVerificationStatus = 'provisional',
    this.fareSourceNote = '',

    required this.paymentStatus,
    required this.ticketStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'ticketId': ticketId,
      'userId': userId,

      'passengerName': passengerName,
      'passengerPhone': passengerPhone,

      'transportType': transportType,
      'ticketType': ticketType,

      'routeId': routeId,
      'trainName': trainName,
      'trainNumber': trainNumber,
      'trainClass': trainClass,

      'from': from,
      'to': to,
      'date': date,
      'departureTime': departureTime,
      'arrivalTime': arrivalTime,

      'passengerCount': passengerCount,

      'farePerPassenger': farePerPassenger,
      'totalPrice': totalPrice,

      'fareVerificationStatus': fareVerificationStatus,
      'fareSourceNote': fareSourceNote,

      'paymentStatus': paymentStatus,
      'ticketStatus': ticketStatus,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory TrainTicketModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return TrainTicketModel(
      ticketId: map['ticketId']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',

      passengerName: map['passengerName']?.toString() ?? '',
      passengerPhone: map['passengerPhone']?.toString() ?? '',

      transportType:
      map['transportType']?.toString() ?? 'train',

      ticketType:
      map['ticketType']?.toString() ?? 'ordinary_unreserved',

      routeId: map['routeId']?.toString() ?? '',
      trainName: map['trainName']?.toString() ?? '',
      trainNumber: map['trainNumber']?.toString() ?? '',
      trainClass: map['trainClass']?.toString() ?? '',

      from: map['from']?.toString() ?? '',
      to: map['to']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      departureTime: map['departureTime']?.toString() ?? '',
      arrivalTime: map['arrivalTime']?.toString() ?? '',

      passengerCount: _toInt(map['passengerCount']),

      farePerPassenger: _toDouble(map['farePerPassenger']),
      totalPrice: _toDouble(map['totalPrice']),

      fareVerificationStatus:
      map['fareVerificationStatus']?.toString() ?? 'provisional',

      fareSourceNote:
      map['fareSourceNote']?.toString() ?? '',

      paymentStatus: map['paymentStatus']?.toString() ?? '',
      ticketStatus: map['ticketStatus']?.toString() ?? '',
    );
  }
}
