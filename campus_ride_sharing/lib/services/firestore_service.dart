import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Current logged-in user's ID
  String get _currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // ================= RIDES =================

  // Add a new ride
  Future<String?> addRide({
    required String driverId,
    required String driverName,
    required String driverEmail,
    required String driverGender,
    required String pickup,
    required String destination,
    required String date,
    required String time,
    required int seats,
    required double contribution,
    required String vehicle,
  }) async {
    try {
      final rideRef = await _db.collection('rides').add({
        'driverId': driverId,
        'driverName': driverName,
        'driverEmail': driverEmail,
        'driverGender': driverGender,
        'pickup': pickup.trim(),
        'destination': destination.trim(),
        'date': date,
        'time': time,
        'seats': seats,
        'availableSeats': seats,
        'contribution': contribution,
        'vehicle': vehicle.trim(),
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return rideRef.id;
    } on FirebaseException catch (e) {
      throw Exception('Could not add ride: ${e.message}');
    }
  }

  // Get all active rides
  Stream<QuerySnapshot<Map<String, dynamic>>> getAvailableRides() {
    return _db
        .collection('rides')
        .where('status', isEqualTo: 'active')
        .snapshots();
  }

  // Get rides offered by a particular driver
  Stream<QuerySnapshot<Map<String, dynamic>>> getDriverRides(
    String driverId,
  ) {
    return _db
        .collection('rides')
        .where('driverId', isEqualTo: driverId)
        .snapshots();
  }

  // Get a single ride
  Future<DocumentSnapshot<Map<String, dynamic>>> getRideById(
    String rideId,
  ) async {
    return _db.collection('rides').doc(rideId).get();
  }

  // Delete a ride
  Future<void> deleteRide(String rideId) async {
    try {
      if (_currentUserId.isEmpty) {
        throw Exception('Please login first.');
      }

      // Get bookings belonging to the current driver.
      final bookings = await _db
          .collection('bookings')
          .where('driverId', isEqualTo: _currentUserId)
          .get();

      final hasBookings = bookings.docs.any(
        (booking) => booking.data()['rideId'] == rideId,
      );

      if (hasBookings) {
        throw Exception(
          'This ride has booking requests and cannot be deleted.',
        );
      }

      // Delete the ride.
      await _db.collection('rides').doc(rideId).delete();
    } on FirebaseException catch (e) {
      throw Exception('Could not delete ride: ${e.message}');
    }
  }

  // ================= BOOKINGS =================

  // Create a booking request
  Future<String?> createBooking({
    required String rideId,
    required String passengerId,
    required String passengerName,
    required String passengerEmail,
    required String driverId,
    required int seats,
  }) async {
    try {
      if (seats <= 0) {
        throw Exception('Invalid number of seats.');
      }

      if (passengerId == driverId) {
        throw Exception('You cannot book your own ride.');
      }

      // Unique ID for each passenger and ride combination.
      final bookingId = '${rideId}_$passengerId';

      final bookingRef = _db.collection('bookings').doc(bookingId);

      await bookingRef.set({
        'rideId': rideId,
        'passengerId': passengerId,
        'passengerName': passengerName,
        'passengerEmail': passengerEmail,
        'driverId': driverId,
        'seats': seats,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return bookingRef.id;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception(
          'You have already requested this ride or permission was denied.',
        );
      }

      throw Exception('Could not create booking: ${e.message}');
    }
  }

  // Get booking requests for a driver
  Stream<QuerySnapshot<Map<String, dynamic>>> getDriverBookings(
    String driverId,
  ) {
    return _db
        .collection('bookings')
        .where('driverId', isEqualTo: driverId)
        .snapshots();
  }

  // Get bookings made by a passenger
  Stream<QuerySnapshot<Map<String, dynamic>>> getPassengerBookings(
    String passengerId,
  ) {
    return _db
        .collection('bookings')
        .where('passengerId', isEqualTo: passengerId)
        .snapshots();
  }

  // Update booking status
  Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    final newStatus = status.toLowerCase();

    if (newStatus != 'accepted' && newStatus != 'rejected') {
      throw Exception('Invalid booking status.');
    }

    final bookingRef = _db.collection('bookings').doc(bookingId);

    await _db.runTransaction((transaction) async {
      // First read booking document.
      final bookingSnapshot = await transaction.get(bookingRef);

      if (!bookingSnapshot.exists) {
        throw Exception('Booking not found.');
      }

      final bookingData = bookingSnapshot.data()!;

      // Only pending bookings can be updated.
      if (bookingData['status'] != 'pending') {
        throw Exception('This booking has already been processed.');
      }

      // Accept booking: check and update available seats.
      if (newStatus == 'accepted') {
        final rideId = bookingData['rideId'] as String;
        final rideRef = _db.collection('rides').doc(rideId);

        final rideSnapshot = await transaction.get(rideRef);

        if (!rideSnapshot.exists) {
          throw Exception('Ride not found.');
        }

        final rideData = rideSnapshot.data()!;

        if (rideData['status'] != 'active') {
          throw Exception('This ride is no longer active.');
        }

        final availableSeats =
            ((rideData['availableSeats'] ?? rideData['seats'] ?? 0) as num)
                .toInt();

        final requestedSeats = ((bookingData['seats'] ?? 1) as num).toInt();

        if (requestedSeats <= 0 || availableSeats < requestedSeats) {
          throw Exception('Not enough seats available.');
        }

        final remainingSeats = availableSeats - requestedSeats;

        transaction.update(rideRef, {
          'availableSeats': remainingSeats,
          if (remainingSeats == 0) 'status': 'full',
        });
      }

      // Update booking status.
      transaction.update(bookingRef, {
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
