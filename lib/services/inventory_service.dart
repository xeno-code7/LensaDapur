import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';

class InventoryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of Inventory items for current user in Cloud Firestore
  Stream<List<FoodItem>> getInventoryStream(String userId) {
    return _db
        .collection('inventory')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FoodItem.fromFirestore(doc)).toList();
    });
  }

  // Add Item to Firestore using item.id as document ID
  Future<void> addFoodItem(String userId, FoodItem item) async {
    await _db.collection('inventory').doc(item.id).set(
      item.toFirestore(userId),
      SetOptions(merge: true),
    );
  }

  // Update Item in Firestore
  Future<void> updateFoodItem(String userId, String docId, FoodItem item) async {
    await _db.collection('inventory').doc(docId).set(
      item.toFirestore(userId),
      SetOptions(merge: true),
    );
  }

  // Delete Item from Firestore
  Future<void> removeFoodItem(String docId) async {
    await _db.collection('inventory').doc(docId).delete();
  }
}
