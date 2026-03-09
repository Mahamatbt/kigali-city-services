import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/listing.dart';
import 'firebase_auth_service.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(FirebaseFirestore.instance);
});

// Stream of all listings (Directory Page)
final allListingsProvider = StreamProvider<List<Listing>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.getAllListings();
});

// Stream of listings for the specific authenticated user (My Listings Page)
final myListingsProvider = StreamProvider<List<Listing>>((ref) {
  final user = ref.watch(authProvider).value;
  if (user == null) {
    return Stream.value([]);
  }
  final service = ref.watch(firestoreServiceProvider);
  return service.getListingsByUser(user.uid);
});

class FirestoreService {
  final FirebaseFirestore _firestore;
  
  FirestoreService(this._firestore);

  // Reference to listings collection
  CollectionReference get _listings => _firestore.collection('listings');

  // Read: Stream all listings
  Stream<List<Listing>> getAllListings() {
    return _listings
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Listing.fromFirestore(doc))
            .toList());
  }

  // Read: Stream specific user listings
  Stream<List<Listing>> getListingsByUser(String uid) {
    return _listings
        .where('createdBy', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Listing.fromFirestore(doc))
            .toList());
  }

  // Create: Add new listing
  Future<void> createListing(Listing listing) async {
    await _listings.add(listing.toFirestore());
  }

  // Update: Modify existing listing
  Future<void> updateListing(Listing listing) async {
    await _listings.doc(listing.id).update(listing.toFirestore());
  }

  // Delete: Remove listing
  Future<void> deleteListing(String id) async {
    await _listings.doc(id).delete();
  }
}
