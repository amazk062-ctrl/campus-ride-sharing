// One ride offered by a driver.
class Ride {
  Ride({
    required this.id,
    required this.driverName,
    required this.driverEmail,
    required this.pickup,
    required this.destination,
    required this.date,
    required this.time,
    required this.seats,
    required this.contribution,
    required this.vehicle,
  });

  final String id;
  final String driverName;
  final String driverEmail;
  final String pickup;
  final String destination;
  final String date;
  final String time;
  int seats; // Available seats
  final int contribution; // PKR per seat
  final String vehicle;
}
