import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'items';

  // Create a new item
  Future<String> createItem(ItemModel item) async {
    try {
      DocumentReference docRef = await _db.collection(_collection).add(item.toJson());
      return docRef.id;
    } catch (e) {
      print('Error creating item: $e');
      throw e;
    }
  }

  // Read all items for a specific user
  Stream<List<ItemModel>> getItems(String userId) {
    return _db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ItemModel.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  // Read a single item by ID
  Future<ItemModel?> getItem(String itemId) async {
    try {
      DocumentSnapshot doc = await _db.collection(_collection).doc(itemId).get();
      if (doc.exists) {
        return ItemModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting item: $e');
      throw e;
    }
  }

  // Update an existing item
  Future<void> updateItem(String itemId, ItemModel item) async {
    try {
      await _db.collection(_collection).doc(itemId).update({
        'title': item.title,
        'description': item.description,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      print('Error updating item: $e');
      throw e;
    }
  }

  // Delete an item
  Future<void> deleteItem(String itemId) async {
    try {
      await _db.collection(_collection).doc(itemId).delete();
    } catch (e) {
      print('Error deleting item: $e');
      throw e;
    }
  }

  // Delete all items for a user (useful when deleting account)
  Future<void> deleteAllUserItems(String userId) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      WriteBatch batch = _db.batch();
      for (DocumentSnapshot doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error deleting user items: $e');
      throw e;
    }
  }

  // Search items by title
  Stream<List<ItemModel>> searchItems(String userId, String searchTerm) {
    return _db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('title')
        .startAt([searchTerm])
        .endAt([searchTerm + '\uf8ff'])
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ItemModel.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get items count for a user
  Future<int> getItemsCount(String userId) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      print('Error getting items count: $e');
      return 0;
    }
  }
}