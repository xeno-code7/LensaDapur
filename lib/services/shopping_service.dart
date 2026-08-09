import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/app_provider.dart';

class ShoppingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ShoppingItem>> getShoppingListStream(String userId) {
    return _db
        .collection('shopping_list')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ShoppingItem.fromFirestore(doc)).toList();
    });
  }

  Future<void> addShoppingItem(String userId, String name, String amount) async {
    await _db.collection('shopping_list').add({
      'userId': userId,
      'name': name,
      'amount': amount,
      'isBought': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleShoppingItem(String docId, bool isBought) async {
    await _db.collection('shopping_list').doc(docId).update({
      'isBought': isBought,
    });
  }

  Future<void> deleteShoppingItem(String docId) async {
    await _db.collection('shopping_list').doc(docId).delete();
  }
}
