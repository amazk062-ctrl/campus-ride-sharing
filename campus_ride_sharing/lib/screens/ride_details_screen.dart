import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/ride_service.dart';
import '../widgets/common_widgets.dart';

class RideDetailsScreen extends StatefulWidget {
  const RideDetailsScreen({super.key, required this.ride});

  final Ride ride;

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = false;

  static const Color navy = Color(0xFF142D4E);
  static const Color blue = Color(0xFF2864A5);
  static const Color background = Color(0xFFF4F6FA);
  static const Color grey = Color(0xFF78869A);

  // ================= REQUEST SEAT =================

  Future<void> _requestSeat() async {
    final user = AuthService.currentUser;

    if (user == null) {
      showMessage(context, 'Please login first.');
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final rideSnapshot = await _firestoreService.getRideById(widget.ride.id);

      if (!rideSnapshot.exists || rideSnapshot.data() == null) {
        throw Exception('This ride is no longer available.');
      }

      final rideData = rideSnapshot.data()!;
      final driverId = (rideData['driverId'] ?? '').toString();

      if (driverId == user.uid) {
        if (mounted) {
          showMessage(context, 'You cannot book your own ride.');
        }
        return;
      }

      final availableSeats =
          ((rideData['availableSeats'] ?? rideData['seats'] ?? 0) as num)
              .toInt();

      if (availableSeats < 1 || rideData['status'] != 'active') {
        if (mounted) {
          showMessage(context, 'No seats are available.');
        }
        return;
      }

      if (driverId.isEmpty) {
        throw Exception('Driver information is missing.');
      }

      await _firestoreService.createBooking(
        rideId: widget.ride.id,
        passengerId: user.uid,
        passengerName: user.name,
        passengerEmail: user.email,
        driverId: driverId,
        seats: 1,
      );

      if (!mounted) return;

      showMessage(
        context,
        'Seat requested. Wait for the driver to reply.',
      );
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Failed to request seat: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ================= SECTION HEADING =================

  Widget _sectionHeading(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: blue, size: 20),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: navy,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ================= ROUTE CARD =================

  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FC),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.route_rounded,
                  color: blue,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'Journey Route',
                  style: TextStyle(
                    color: navy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Text(
                'RIDE ROUTE',
                style: TextStyle(
                  color: grey,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _routePoint(
            icon: Icons.circle,
            color: const Color(0xFF159B83),
            label: 'PICKUP LOCATION',
            value: widget.ride.pickup,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Container(
              height: 27,
              width: 2,
              color: const Color(0xFFDCE3ED),
            ),
          ),
          _routePoint(
            icon: Icons.location_on_rounded,
            color: Colors.redAccent,
            label: 'DESTINATION',
            value: widget.ride.destination,
          ),
        ],
      ),
    );
  }

  Widget _routePoint({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: grey,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: navy,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= DRIVER CARD =================

  Widget _buildDriverCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: blue,
              size: 30,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR DRIVER',
                  style: TextStyle(
                    color: grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.ride.driverName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.ride.vehicle.isEmpty
                      ? 'Student Driver'
                      : widget.ride.vehicle,
                  style: const TextStyle(
                    color: grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_user_outlined,
            color: blue,
            size: 23,
          ),
        ],
      ),
    );
  }

  // ================= JOURNEY DETAILS =================

  Widget _buildJourneyDetails() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _detailItem(
                  Icons.calendar_month_rounded,
                  'Date',
                  widget.ride.date,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _detailItem(
                  Icons.access_time_rounded,
                  'Departure Time',
                  widget.ride.time,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _detailItem(
                  Icons.event_seat_rounded,
                  'Available Seats',
                  widget.ride.seats.toString(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _detailItem(
                  Icons.payments_outlined,
                  'Contribution',
                  widget.ride.contribution == 0
                      ? 'Free Ride'
                      : 'PKR ${widget.ride.contribution}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailItem(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: blue, size: 21),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: grey,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  color: navy,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Ride Details',
          style: TextStyle(
            color: navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: navy),
      ),
      body: StreamBuilder(
        stream: _firestoreService.getPassengerBookings(user.uid),
        builder: (context, snapshot) {
          final bookings = snapshot.data?.docs ?? [];

          final alreadyRequested = bookings.any((booking) {
            final data = booking.data();
            return data['rideId'] == ride.id;
          });

          final isOwnRide = ride.driverEmail == user.email;
          final isChecking =
              snapshot.connectionState == ConnectionState.waiting;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildRouteCard(),
              const SizedBox(height: 16),
              _sectionHeading(
                'Driver Information',
                Icons.person_outline_rounded,
              ),
              const SizedBox(height: 11),
              _buildDriverCard(),
              const SizedBox(height: 22),
              _sectionHeading(
                'Journey Details',
                Icons.info_outline_rounded,
              ),
              const SizedBox(height: 11),
              _buildJourneyDetails(),
              const SizedBox(height: 22),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed:
                      _isLoading || isChecking || alreadyRequested || isOwnRide
                          ? null
                          : _requestSeat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    disabledBackgroundColor: const Color(0xFFCBD5E1),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading || isChecking
                      ? const SizedBox(
                          height: 21,
                          width: 21,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isOwnRide
                                  ? Icons.directions_car_rounded
                                  : alreadyRequested
                                      ? Icons.check_circle_outline
                                      : Icons.event_seat_rounded,
                              size: 20,
                            ),
                            const SizedBox(width: 9),
                            Text(
                              isOwnRide
                                  ? 'Your Own Ride'
                                  : alreadyRequested
                                      ? 'Request Sent'
                                      : 'Request Seat',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Your booking will be confirmed by the driver.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: grey,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          );
        },
      ),
    );
  }
}
