import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/common_widgets.dart';

class BookingRequestsScreen extends StatefulWidget {
  const BookingRequestsScreen({super.key});

  @override
  State<BookingRequestsScreen> createState() => _BookingRequestsScreenState();
}

class _BookingRequestsScreenState extends State<BookingRequestsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  String? _updatingBookingId;

  static const Color navy = Color(0xFF172B4D);
  static const Color blue = Color(0xFF356AE6);
  static const Color background = Color(0xFFF4F6FA);

  Future<void> _updateBooking(String bookingId, String status) async {
    if (_updatingBookingId != null) return;

    setState(() {
      _updatingBookingId = bookingId;
    });

    try {
      await _firestoreService.updateBookingStatus(
        bookingId: bookingId,
        status: status,
      );

      if (!mounted) return;

      showMessage(
        context,
        status == 'accepted'
            ? 'Booking accepted successfully.'
            : 'Booking rejected successfully.',
      );
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Failed to update booking: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingBookingId = null;
        });
      }
    }
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [navy, Color(0xFF294B83)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage Booking Requests',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Review student requests and manage your ride bookings.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final normalized = status.toLowerCase();

    Color color;
    IconData icon;
    String label;

    switch (normalized) {
      case 'accepted':
        color = Colors.green;
        icon = Icons.check_circle_outline;
        label = 'Accepted';
        break;
      case 'rejected':
        color = Colors.red;
        icon = Icons.cancel_outlined;
        label = 'Rejected';
        break;
      default:
        color = Colors.orange;
        icon = Icons.access_time;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F6FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: blue, size: 19),
            const SizedBox(height: 7),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoute(String pickup, String destination) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const Icon(
                Icons.circle,
                color: Colors.green,
                size: 13,
              ),
              Container(
                height: 30,
                width: 2,
                color: Colors.grey.shade300,
              ),
              const Icon(
                Icons.location_on,
                color: Colors.red,
                size: 17,
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PICKUP LOCATION',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  pickup,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'DESTINATION',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  destination,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard({
    required String bookingId,
    required String passengerName,
    required String passengerEmail,
    required String pickup,
    required String destination,
    required String date,
    required String time,
    required int seats,
    required String status,
  }) {
    final isUpdating = _updatingBookingId == bookingId;
    final isPending = status.toLowerCase() == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8ECF3),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: blue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: blue,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      passengerName,
                      style: const TextStyle(
                        fontSize: 15,
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (passengerEmail.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        passengerEmail,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              _buildStatusBadge(status),
            ],
          ),
          const SizedBox(height: 17),
          const Text(
            'RIDE INFORMATION',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          _buildRoute(pickup, destination),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoItem(
                icon: Icons.calendar_month_outlined,
                title: 'Date',
                value: date.isEmpty ? 'N/A' : date,
              ),
              const SizedBox(width: 9),
              _buildInfoItem(
                icon: Icons.access_time,
                title: 'Departure',
                value: time.isEmpty ? 'N/A' : time,
              ),
              const SizedBox(width: 9),
              _buildInfoItem(
                icon: Icons.event_seat_outlined,
                title: 'Seats',
                value: seats.toString(),
              ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: 17),
            const Divider(height: 1),
            const SizedBox(height: 14),
            const Text(
              'Respond to this request',
              style: TextStyle(
                color: navy,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isUpdating
                        ? null
                        : () => _updateBooking(
                              bookingId,
                              'rejected',
                            ),
                    icon: const Icon(
                      Icons.close,
                      size: 17,
                    ),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(0, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isUpdating
                        ? null
                        : () => _updateBooking(
                              bookingId,
                              'accepted',
                            ),
                    icon: isUpdating
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.check,
                            size: 18,
                          ),
                    label: Text(
                      isUpdating ? 'Updating' : 'Accept',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  status.toLowerCase() == 'accepted'
                      ? Icons.check_circle
                      : Icons.info_outline,
                  color: status.toLowerCase() == 'accepted'
                      ? Colors.green
                      : Colors.red,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    status.toLowerCase() == 'accepted'
                        ? 'This booking has been accepted.'
                        : 'This booking has been rejected.',
                    style: TextStyle(
                      color: status.toLowerCase() == 'accepted'
                          ? Colors.green
                          : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: blue.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none,
                color: blue,
                size: 43,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Booking Requests Yet',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'When students request seats on your rides, '
              'their requests will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Booking Requests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: StreamBuilder(
              stream: _firestoreService.getDriverBookings(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: blue),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading requests: ${snapshot.error}',
                    ),
                  );
                }

                final requests = snapshot.data?.docs ?? [];

                if (requests.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final booking = requests[index];
                    final data = booking.data();

                    final bookingId = booking.id;
                    final rideId = data['rideId'] ?? '';
                    final passengerName = data['passengerName'] ?? 'Student';
                    final passengerEmail = data['passengerEmail'] ?? '';
                    final status = data['status'] ?? 'pending';
                    final seats = (data['seats'] ?? 1) as int;

                    return FutureBuilder(
                      future: _firestoreService.getRideById(rideId),
                      builder: (context, rideSnapshot) {
                        if (rideSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: blue,
                              ),
                            ),
                          );
                        }

                        final rideData = rideSnapshot.data?.data();

                        final pickup = rideData?['pickup'] ?? 'Unknown';
                        final destination =
                            rideData?['destination'] ?? 'Unknown';
                        final date = rideData?['date'] ?? '';
                        final time = rideData?['time'] ?? '';

                        return _buildRequestCard(
                          bookingId: bookingId,
                          passengerName: passengerName,
                          passengerEmail: passengerEmail,
                          pickup: pickup,
                          destination: destination,
                          date: date,
                          time: time,
                          seats: seats,
                          status: status,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
