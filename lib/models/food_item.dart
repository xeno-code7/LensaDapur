import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

enum StorageLocation { kulkas, freezer, pantry }

class FoodItem {
  final String id;
  final String name;
  final String category; // Sayur, Daging, Buah, Bumbu, Susu & Olahan, dll
  final double quantity;
  final String unit; // kg, gram, pcs, liter, botol
  final DateTime expireDate;
  final DateTime addedDate;
  final StorageLocation location;
  final String? imageUrl;
  final String? iconName;

  FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.expireDate,
    DateTime? addedDate,
    required this.location,
    this.imageUrl,
    this.iconName,
  }) : addedDate = addedDate ?? DateTime.now();

  int get daysUntilExpiry {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(expireDate.year, expireDate.month, expireDate.day);
    return target.difference(today).inDays;
  }

  bool get isExpired => daysUntilExpiry < 0;
  bool get isExpiringSoon => daysUntilExpiry >= 0 && daysUntilExpiry <= 3;
  bool get isFresh => daysUntilExpiry > 3;

  String get expiryStatusText {
    if (daysUntilExpiry < 0) {
      return 'Kadaluarsa ${daysUntilExpiry.abs()} hari lalu';
    } else if (daysUntilExpiry == 0) {
      return 'Kadaluarsa hari ini!';
    } else if (daysUntilExpiry == 1) {
      return 'H-1 Kadaluarsa';
    } else {
      return 'H-$daysUntilExpiry Kadaluarsa';
    }
  }

  String get formattedAddedDate {
    return DateFormat('dd MMM yyyy').format(addedDate);
  }

  Map<String, dynamic> toFirestore(String userId) {
    return {
      'userId': userId,
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'expireDate': Timestamp.fromDate(expireDate),
      'addedDate': Timestamp.fromDate(addedDate),
      'location': location.name,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory FoodItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return FoodItem(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Sayur',
      quantity: (data['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: data['unit'] ?? 'pcs',
      expireDate: (data['expireDate'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 5)),
      addedDate: (data['addedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      location: _parseLocation(data['location'] ?? 'kulkas'),
      imageUrl: data['imageUrl'],
    );
  }

  static StorageLocation _parseLocation(String loc) {
    switch (loc.toLowerCase()) {
      case 'freezer':
        return StorageLocation.freezer;
      case 'pantry':
        return StorageLocation.pantry;
      default:
        return StorageLocation.kulkas;
    }
  }
}
