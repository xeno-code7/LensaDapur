import 'package:cloud_firestore/cloud_firestore.dart';

class WasteLog {
  final String id;
  final String foodName;
  final String actionDescription;
  final double moneySaved;
  final DateTime date;

  WasteLog({
    required this.id,
    required this.foodName,
    required this.actionDescription,
    required this.moneySaved,
    required this.date,
  });

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return '$diff Hari lalu';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'foodName': foodName,
      'actionDescription': actionDescription,
      'moneySaved': moneySaved,
      'date': Timestamp.fromDate(date),
    };
  }

  factory WasteLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return WasteLog(
      id: doc.id,
      foodName: data['foodName'] ?? '',
      actionDescription: data['actionDescription'] ?? '',
      moneySaved: (data['moneySaved'] as num?)?.toDouble() ?? 0.0,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
