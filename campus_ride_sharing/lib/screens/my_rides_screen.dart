import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/ride_service.dart';
import '../widgets/common_widgets.dart';
import 'booking_requests_screen.dart';

class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({super.key});

  static final FirestoreService _firestoreService = FirestoreService();

  static const Color navy = Color(0xFF172B4D);
  static const Color blue = Color(0xFF356AE6);
  static const Color background = Color(0xFFF4F6FA);

  Ride _createRide(String id, Map<String, dynamic> data) {
    return Ride(
      id: id,
      driverName: data['driverName'] ?? 'Unknown Driver',
      driverEmail: data['driverEmail'] ?? '',
      pickup: data['pickup'] ?? 'Unknown',
      destination: data['destination'] ?? 'Unknown',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      seats: ((data['availableSeats'] ?? data['seats'] ?? 0) as num).toInt(),
      contribution: ((data['contribution'] ?? 0) as num).toInt(),
      vehicle: data['vehicle'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to view your rides'),
        ),
      );
    }

    final isDriver = user.role.toLowerCase() == 'driver';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Rides',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body:
          isDriver ? _buildOfferedRides(user.uid) : _buildBookedRides(user.uid),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  // ================= OFFERED RIDES =================

  Widget _buildOfferedRides(String driverId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestoreService.getDriverRides(driverId),
      builder: (context, rideSnapshot) {
        if (rideSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (rideSnapshot.hasError) {
          return const EmptyMessage('Unable to load offered rides.');
        }

        final rideDocs = rideSnapshot.data?.docs ?? [];

        if (rideDocs.isEmpty) {
          return _emptyState(
            icon: Icons.directions_car_outlined,
            title: 'No Offered Rides',
            subtitle: 'Rides you offer will appear here.',
          );
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _firestoreService.getDriverBookings(driverId),
          builder: (context, bookingSnapshot) {
            if (bookingSnapshot.hasError) {
              return const EmptyMessage('Unable to load booking requests.');
            }

            final bookings = bookingSnapshot.data?.docs ?? [];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                _sectionHeading(
                  'Your Offered Rides',
                  '${rideDocs.length} rides',
                ),
                const SizedBox(height: 14),
                ...rideDocs.map((rideDoc) {
                  final data = rideDoc.data();
                  final ride = _createRide(rideDoc.id, data);

                  final requestCount = bookings.where((booking) {
                    final bookingData = booking.data();

                    return bookingData['rideId'] == rideDoc.id &&
                        bookingData['status'] == 'pending';
                  }).length;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RideCard(
                          ride: ride,
                          extra: _buildRequestBadge(
                            context,
                            requestCount,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: _buildDeleteButton(
                            context,
                            ride.id,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }

  // ================= BOOKED RIDES =================

  Widget _buildBookedRides(String passengerId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestoreService.getPassengerBookings(passengerId),
      builder: (context, bookingSnapshot) {
        if (bookingSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (bookingSnapshot.hasError) {
          return const EmptyMessage('Unable to load booked rides.');
        }

        final bookingDocs = bookingSnapshot.data?.docs ?? [];

        if (bookingDocs.isEmpty) {
          return _emptyState(
            icon: Icons.event_seat_outlined,
            title: 'No Booked Rides',
            subtitle: 'Rides you book will appear here.',
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            _sectionHeading(
              'Your Booked Rides',
              '${bookingDocs.length} bookings',
            ),
            const SizedBox(height: 14),
            ...bookingDocs.map((bookingDoc) {
              final bookingData = bookingDoc.data();
              final rideId = bookingData['rideId'] ?? '';
              final status = bookingData['status'] ?? 'pending';

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: _firestoreService.getRideById(rideId),
                builder: (context, rideSnapshot) {
                  if (rideSnapshot.connectionState == ConnectionState.waiting) {
                    return const Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  if (!rideSnapshot.hasData || !rideSnapshot.data!.exists) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ride information is no longer available.',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            StatusText(_formatStatus(status)),
                          ],
                        ),
                      ),
                    );
                  }

                  final rideData = rideSnapshot.data!.data()!;
                  final ride = _createRide(rideId, rideData);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: RideCard(
                      ride: ride,
                      extra: StatusText(_formatStatus(status)),
                    ),
                  );
                },
              );
            }),
          ],
        );
      },
    );
  }

  // ================= DELETE RIDE =================

  Widget _buildDeleteButton(BuildContext context, String rideId) {
    return OutlinedButton.icon(
      onPressed: () => _deleteRide(context, rideId),
      icon: const Icon(Icons.delete_outline, size: 19),
      label: const Text('Delete Ride'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red.shade700,
        side: BorderSide(color: Colors.red.shade200),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 9,
        ),
      ),
    );
  }

  Future<void> _deleteRide(BuildContext context, String rideId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Ride?'),
          content: const Text(
            'Are you sure you want to delete this ride?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) {
      return;
    }

    try {
      await _firestoreService.deleteRide(rideId);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ride deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ================= REQUEST BADGE =================

  Widget _buildRequestBadge(BuildContext context, int count) {
    return Material(
      color: blue.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BookingRequestsScreen(),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.people_alt_outlined,
                color: blue,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  count == 1 ? '1 Pending Request' : '$count Pending Requests',
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: blue,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= COMMON UI =================

  Widget _sectionHeading(String title, String count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: blue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            count,
            style: const TextStyle(
              color: blue,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 85,
              width: 85,
              decoration: BoxDecoration(
                color: blue.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: blue,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatStatus(String status) {
    if (status.isEmpty) return 'Pending';

    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }
}
