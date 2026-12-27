import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/common_widgets.dart';

class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key});

  @override
  State<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends State<OfferRideScreen> {
  final _formKey = GlobalKey<FormState>();

  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _seatsController = TextEditingController();
  final _contributionController = TextEditingController();
  final _vehicleController = TextEditingController();

  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = false;
  bool _isFreeRide = true;

  static const Color navy = Color(0xFF142D4E);
  static const Color blue = Color(0xFF2864A5);
  static const Color background = Color(0xFFF4F6FA);
  static const Color grey = Color(0xFF78869A);
  static const Color green = Color(0xFF159B83);

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _seatsController.dispose();
    _contributionController.dispose();
    _vehicleController.dispose();
    super.dispose();
  }

  // ================= SELECT DATE =================

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: blue,
              onPrimary: Colors.white,
              onSurface: navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _dateController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  // ================= SELECT TIME =================

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: blue,
              onPrimary: Colors.white,
              onSurface: navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _timeController.text = picked.format(context);
      });
    }
  }

  // ================= CUSTOM TEXT FIELD =================

  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: navy,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          validator: validator ?? validateRequired,
          style: const TextStyle(
            color: navy,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFADB6C3),
              fontSize: 12,
            ),
            prefixIcon: Icon(icon, color: blue, size: 21),
            suffixIcon: readOnly
                ? const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: grey,
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFF8FAFD),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  // ================= SECTION HEADING =================

  Widget _buildSectionHeading({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: blue, size: 22),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: grey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= CONTRIBUTION OPTIONS =================

  Widget _buildContributionOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Expanded(
      child: InkWell(
        onTap: _isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.08)
                : const Color(0xFFF8FAFD),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? color : const Color(0xFFE5EAF1),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  color: selected ? color : navy,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: grey,
                  fontSize: 10,
                ),
              ),
              if (selected) ...[
                const SizedBox(height: 7),
                Icon(Icons.check_circle, color: color, size: 17),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContributionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contribution Type',
          style: TextStyle(
            color: navy,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            _buildContributionOption(
              title: 'Free Ride',
              subtitle: 'No contribution',
              icon: Icons.volunteer_activism_outlined,
              selected: _isFreeRide,
              color: green,
              onTap: () {
                setState(() {
                  _isFreeRide = true;
                  _contributionController.clear();
                });
              },
            ),
            const SizedBox(width: 12),
            _buildContributionOption(
              title: 'Paid Ride',
              subtitle: 'Set per seat amount',
              icon: Icons.payments_outlined,
              selected: !_isFreeRide,
              color: blue,
              onTap: () {
                setState(() {
                  _isFreeRide = false;
                });
              },
            ),
          ],
        ),
        if (!_isFreeRide) ...[
          const SizedBox(height: 17),
          _buildField(
            label: 'Contribution per Seat (PKR)',
            hint: 'Enter contribution amount',
            icon: Icons.currency_exchange_rounded,
            controller: _contributionController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter contribution';
              }

              final amount = double.tryParse(value.trim());

              if (amount == null || amount <= 0) {
                return 'Enter an amount greater than 0';
              }

              return null;
            },
          ),
        ],
      ],
    );
  }

  // ================= POST RIDE =================

  Future<void> _postRide() async {
    if (!_formKey.currentState!.validate()) return;

    final user = AuthService.currentUser;

    if (user == null || user.uid.isEmpty) {
      showMessage(context, 'Please login first.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final contribution =
          _isFreeRide ? 0.0 : double.parse(_contributionController.text.trim());

      await _firestoreService.addRide(
        driverId: user.uid,
        driverName: user.name,
        driverEmail: user.email,
        driverGender: user.gender,
        pickup: _pickupController.text.trim(),
        destination: _destinationController.text.trim(),
        date: _dateController.text,
        time: _timeController.text,
        seats: int.parse(_seatsController.text.trim()),
        contribution: contribution,
        vehicle: _vehicleController.text.trim(),
      );

      if (!mounted) return;

      showMessage(context, 'Ride posted successfully!');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      showMessage(context, 'Failed to post ride: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.add_road_rounded, color: navy, size: 24),
            SizedBox(width: 9),
            Text(
              'Offer a Ride',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 25),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP BANNER

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF142D4E),
                        Color(0xFF2864A5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Share Your Journey',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'Offer available seats and help fellow students travel.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(
                        Icons.directions_car_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // FORM CARD

                Container(
                  padding: const EdgeInsets.all(17),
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
                      _buildSectionHeading(
                        title: 'Route Information',
                        subtitle: 'Where will your journey start and end?',
                        icon: Icons.route_rounded,
                      ),

                      const SizedBox(height: 20),

                      _buildField(
                        label: 'Pickup Location',
                        hint: 'Enter pickup location',
                        icon: Icons.my_location_rounded,
                        controller: _pickupController,
                      ),

                      const SizedBox(height: 16),

                      _buildField(
                        label: 'Destination',
                        hint: 'Enter destination',
                        icon: Icons.location_on_rounded,
                        controller: _destinationController,
                      ),

                      const SizedBox(height: 23),
                      const Divider(color: Color(0xFFE5EAF1)),
                      const SizedBox(height: 17),

                      _buildSectionHeading(
                        title: 'Journey Schedule',
                        subtitle: 'Select your travel date and time',
                        icon: Icons.calendar_month_rounded,
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: _buildField(
                              label: 'Travel Date',
                              hint: 'Select date',
                              icon: Icons.calendar_today_rounded,
                              controller: _dateController,
                              readOnly: true,
                              onTap: _pickDate,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildField(
                              label: 'Travel Time',
                              hint: 'Select time',
                              icon: Icons.access_time_rounded,
                              controller: _timeController,
                              readOnly: true,
                              onTap: _pickTime,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 23),
                      const Divider(color: Color(0xFFE5EAF1)),
                      const SizedBox(height: 17),

                      _buildSectionHeading(
                        title: 'Ride Details',
                        subtitle: 'Provide seats and vehicle information',
                        icon: Icons.directions_car_rounded,
                      ),

                      const SizedBox(height: 20),

                      _buildField(
                        label: 'Available Seats',
                        hint: 'Enter number of seats',
                        icon: Icons.event_seat_rounded,
                        controller: _seatsController,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter available seats';
                          }

                          final seats = int.tryParse(value.trim());

                          if (seats == null || seats <= 0) {
                            return 'Enter a valid number of seats';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // CONTRIBUTION OPTIONS

                      _buildContributionSection(),

                      const SizedBox(height: 20),

                      _buildField(
                        label: 'Vehicle Details',
                        hint: 'e.g. Suzuki Cultus, White',
                        icon: Icons.directions_car_filled_rounded,
                        controller: _vehicleController,
                      ),

                      const SizedBox(height: 24),

                      // POST BUTTON

                      SizedBox(
                        width: double.infinity,
                        height: 53,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _postRide,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: blue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                blue.withValues(alpha: 0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_road_rounded, size: 20),
                                    SizedBox(width: 9),
                                    Text(
                                      'Post Ride',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                const Center(
                  child: Text(
                    'Make your campus journey easier together.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: grey,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
