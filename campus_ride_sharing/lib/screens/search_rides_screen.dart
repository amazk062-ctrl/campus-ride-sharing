import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/ride_service.dart';
import '../widgets/common_widgets.dart';
import 'ride_details_screen.dart';

class SearchRidesScreen extends StatefulWidget {
  const SearchRidesScreen({super.key});

  @override
  State<SearchRidesScreen> createState() => _SearchRidesScreenState();
}

class _SearchRidesScreenState extends State<SearchRidesScreen> {
  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();

  final FirestoreService _firestoreService = FirestoreService();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _availableRidesStream;

  String _selectedGender = 'All Drivers';

  static const Color navy = Color(0xFF142D4E);
  static const Color blue = Color(0xFF2864A5);
  static const Color background = Color(0xFFF4F6FA);
  static const Color grey = Color(0xFF78869A);

  @override
  void initState() {
    super.initState();

    // Initialize Firestore stream only once.
    _availableRidesStream = _firestoreService.getAvailableRides();
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  // ================= OPEN RIDE DETAILS =================

  Future<void> _openDetails(Ride ride) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RideDetailsScreen(ride: ride),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  // ================= CLEAR FILTERS =================

  void _clearFilters() {
    setState(() {
      _pickupController.clear();
      _destinationController.clear();
      _selectedGender = 'All Drivers';
    });
  }

  // ================= GENDER FILTER =================

  bool _matchesGender(Map<String, dynamic> data) {
    if (_selectedGender == 'All Drivers') {
      return true;
    }

    final driverGender = (data['driverGender'] ?? '').toString().toLowerCase();

    if (_selectedGender == 'Male Drivers') {
      return driverGender == 'male';
    }

    if (_selectedGender == 'Female Drivers') {
      return driverGender == 'female';
    }

    return true;
  }

  // ================= SEARCH FIELD =================

  Widget _buildSearchField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      onChanged: (value) {
        setState(() {});
      },
      style: const TextStyle(
        color: navy,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          color: grey,
          fontSize: 12,
        ),
        hintStyle: const TextStyle(
          color: Color(0xFFADB6C3),
          fontSize: 12,
        ),
        prefixIcon: Icon(
          icon,
          color: blue,
          size: 21,
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFD),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE5EAF1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE5EAF1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: blue,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ================= SEARCH FILTER CARD =================

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5EAF1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: blue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search Filters',
                      style: TextStyle(
                        color: navy,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Find a ride that matches your route',
                      style: TextStyle(
                        color: grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _clearFilters,
                style: TextButton.styleFrom(
                  foregroundColor: blue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                  ),
                ),
                child: const Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildSearchField(
            label: 'Pickup Location',
            hint: 'Enter your pickup location',
            icon: Icons.my_location_rounded,
            controller: _pickupController,
          ),
          const SizedBox(height: 10),
          _buildSearchField(
            label: 'Destination',
            hint: 'Where do you want to go?',
            icon: Icons.location_on_rounded,
            controller: _destinationController,
          ),
          const SizedBox(height: 12),
          const Text(
            'Driver Gender Preference',
            style: TextStyle(
              color: navy,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            initialValue: _selectedGender,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.people_alt_outlined,
                color: blue,
                size: 21,
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFD),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: Color(0xFFE5EAF1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: Color(0xFFE5EAF1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: blue,
                  width: 1.5,
                ),
              ),
            ),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: navy,
            ),
            style: const TextStyle(
              color: navy,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            items: const [
              DropdownMenuItem(
                value: 'All Drivers',
                child: Text('All Drivers'),
              ),
              DropdownMenuItem(
                value: 'Male Drivers',
                child: Text('Male Drivers'),
              ),
              DropdownMenuItem(
                value: 'Female Drivers',
                child: Text('Female Drivers'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedGender = value;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  // ================= SECTION TITLE =================

  Widget _buildResultsHeading(int count) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Rides',
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Choose a ride for your journey',
                style: TextStyle(
                  color: grey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count ${count == 1 ? 'Ride' : 'Rides'}',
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

  // ================= EMPTY STATE =================

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FC),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: blue,
              size: 42,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No Rides Found',
            style: TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Try changing your pickup, destination\nor gender filters.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: grey,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: _clearFilters,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Clear Filters'),
            style: OutlinedButton.styleFrom(
              foregroundColor: blue,
              side: const BorderSide(color: blue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= MAIN SCREEN =================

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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: navy,
              size: 25,
            ),
            SizedBox(width: 9),
            Text(
              'Find a Ride',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(
        currentIndex: 1,
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _availableRidesStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: blue,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Error loading rides:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }

            final documents = snapshot.data?.docs ?? [];

            final rides = documents.where((doc) {
              final data = doc.data();

              final pickup = (data['pickup'] ?? '').toString().toLowerCase();

              final destination =
                  (data['destination'] ?? '').toString().toLowerCase();

              final availableSeats =
                  ((data['availableSeats'] ?? data['seats'] ?? 0) as num)
                      .toInt();

              final matchesPickup = pickup.contains(
                _pickupController.text.trim().toLowerCase(),
              );

              final matchesDestination = destination.contains(
                _destinationController.text.trim().toLowerCase(),
              );

              final matchesDriver = data['driverId'] != user.uid;

              final matchesSeats = availableSeats > 0;

              final matchesGender = _matchesGender(data);

              return matchesPickup &&
                  matchesDestination &&
                  matchesDriver &&
                  matchesSeats &&
                  matchesGender;
            }).map((doc) {
              final data = doc.data();

              return Ride(
                id: doc.id,
                driverName: data['driverName'] ?? 'Campus Driver',
                driverEmail: data['driverEmail'] ?? '',
                pickup: data['pickup'] ?? '',
                destination: data['destination'] ?? '',
                date: data['date'] ?? '',
                time: data['time'] ?? '',
                seats: ((data['availableSeats'] ?? data['seats'] ?? 0) as num)
                    .toInt(),
                contribution: ((data['contribution'] ?? 0) as num).toInt(),
                vehicle: data['vehicle'] ?? '',
              );
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                20,
              ),
              children: [
                _buildFilterCard(),
                const SizedBox(height: 18),
                _buildResultsHeading(rides.length),
                const SizedBox(height: 12),
                if (rides.isEmpty)
                  _buildEmptyState()
                else
                  ...rides.map(
                    (ride) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: RideCard(
                        ride: ride,
                        onTap: () => _openDetails(ride),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
