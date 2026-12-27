import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  static const Color navy = Color(0xFF142D4E);
  static const Color blue = Color(0xFF2864A5);
  static const Color background = Color(0xFFF4F6FA);
  static const Color grey = Color(0xFF78869A);

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
  }

  void _offerRide(AppUser user) {
    if (user.role != 'Driver') {
      showMessage(
        context,
        'Only drivers can offer rides.',
      );
      return;
    }

    _open(AppRoutes.offerRide);
  }

  // ================= WELCOME HEADER =================

  Widget _buildWelcomeHeader(AppUser user) {
    final firstName = user.name.trim().isEmpty
        ? 'Student'
        : user.name.trim().split(' ').first;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF142D4E),
            Color(0xFF2864A5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 23,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WELCOME BACK',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      firstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.role,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Your campus journey\nstarts here.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Share your ride. Save your journey.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Icon(
                Icons.school_outlined,
                color: Colors.white70,
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                'Campus Ride Sharing',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= QUICK ACTION CARD =================

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double height = 105,
  }) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: BoxConstraints(
              minHeight: height,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 15,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFE5EAF1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: navy,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: grey,
                          fontSize: 10,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: color,
                  size: 13,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= ACTIVITY STAT CARD =================

  Widget _buildStatCard({
    required String title,
    required String count,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color lightColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE5EAF1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 65,
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    count,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: grey,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PENDING REQUEST CARD =================

  Widget _buildPendingCard(int pendingCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF5E6C9),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D5),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.pending_actions_rounded,
              color: Color(0xFFE29A25),
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pending Requests',
                  style: TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Waiting for your response',
                  style: TextStyle(
                    color: grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            pendingCount.toString(),
            style: const TextStyle(
              color: Color(0xFFE29A25),
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ================= MANAGE RIDES CARD =================

  Widget _buildManageCard({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
    required Color color,
    required Color lightColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE5EAF1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: color,
                    size: 15,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= DASHBOARD =================

  Widget _buildDashboard(AppUser user) {
    return StreamBuilder(
      stream: user.role == 'Driver'
          ? _firestoreService.getDriverRides(user.uid)
          : const Stream.empty(),
      builder: (context, rideSnapshot) {
        return StreamBuilder(
          stream: user.role == 'Passenger'
              ? _firestoreService.getPassengerBookings(user.uid)
              : const Stream.empty(),
          builder: (context, bookingSnapshot) {
            return StreamBuilder(
              stream: user.role == 'Driver'
                  ? _firestoreService.getDriverBookings(user.uid)
                  : const Stream.empty(),
              builder: (context, requestSnapshot) {
                // ================= LOADING =================

                final isLoading = user.role == 'Driver'
                    ? rideSnapshot.connectionState == ConnectionState.waiting ||
                        requestSnapshot.connectionState ==
                            ConnectionState.waiting
                    : bookingSnapshot.connectionState ==
                        ConnectionState.waiting;

                if (isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // ================= COUNTS =================

                final offeredCount = rideSnapshot.data?.docs.length ?? 0;

                final bookedCount = bookingSnapshot.data?.docs.length ?? 0;

                final pendingCount = requestSnapshot.data?.docs
                        .where((booking) =>
                            (booking.data()['status'] ?? '')
                                .toString()
                                .toLowerCase() ==
                            'pending')
                        .length ??
                    0;

                // ================= ERROR HANDLING =================

                final hasError = user.role == 'Driver'
                    ? rideSnapshot.hasError || requestSnapshot.hasError
                    : bookingSnapshot.hasError;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    18,
                    18,
                    18,
                    25,
                  ),
                  children: [
                    _buildWelcomeHeader(user),
                    const SizedBox(height: 26),
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        color: navy,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'What would you like to do today?',
                      style: TextStyle(
                        color: grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        if (user.role == 'Driver') ...[
                          _buildActionCard(
                            title: 'Offer Ride',
                            subtitle: 'Share your journey',
                            icon: Icons.add_road_rounded,
                            color: blue,
                            onTap: () => _offerRide(user),
                          ),
                          const SizedBox(width: 12),
                        ],
                        _buildActionCard(
                          title: 'Find Ride',
                          subtitle: 'Explore available rides',
                          icon: Icons.search_rounded,
                          color: const Color(0xFF159B83),
                          onTap: () => _open(AppRoutes.search),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Your Activity',
                      style: TextStyle(
                        color: navy,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Keep track of your ride activity',
                      style: TextStyle(
                        color: grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        _buildStatCard(
                          title: 'Offered',
                          count: offeredCount.toString(),
                          subtitle: 'Rides created',
                          icon: Icons.directions_car_rounded,
                          color: blue,
                          lightColor: const Color(0xFFEAF2FC),
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          title: 'Booked',
                          count: bookedCount.toString(),
                          subtitle: 'Your bookings',
                          icon: Icons.event_seat_rounded,
                          color: const Color(0xFF159B83),
                          lightColor: const Color(0xFFE5F6F1),
                        ),
                      ],
                    ),
                    if (user.role == 'Driver') ...[
                      const SizedBox(height: 12),
                      _buildPendingCard(pendingCount),
                    ],
                    const SizedBox(height: 28),
                    const Text(
                      'Manage Your Rides',
                      style: TextStyle(
                        color: navy,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Access and manage your ride information',
                      style: TextStyle(
                        color: grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildManageCard(
                      title: 'My Rides',
                      subtitle: 'View offered and booked rides',
                      value: 'View All',
                      icon: Icons.directions_car_filled_rounded,
                      color: blue,
                      lightColor: const Color(0xFFEAF2FC),
                      onTap: () => _open(AppRoutes.myRides),
                    ),
                    if (user.role == 'Driver') ...[
                      const SizedBox(height: 12),
                      _buildManageCard(
                        title: 'Booking Requests',
                        subtitle: 'Manage passenger requests',
                        value: '$pendingCount Pending',
                        icon: Icons.assignment_rounded,
                        color: const Color(0xFFE29A25),
                        lightColor: const Color(0xFFFFF4DF),
                        onTap: () => _open(AppRoutes.bookingRequests),
                      ),
                    ],
                    if (hasError) ...[
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEEE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Could not load some dashboard information.',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 25),
                    const Center(
                      child: Text(
                        'Campus Ride Sharing',
                        style: TextStyle(
                          color: grey,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser!;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(
              Icons.directions_car_filled_rounded,
              color: navy,
              size: 25,
            ),
            SizedBox(width: 9),
            Text(
              'Campus Ride',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: SafeArea(
        child: _buildDashboard(user),
      ),
    );
  }
}
