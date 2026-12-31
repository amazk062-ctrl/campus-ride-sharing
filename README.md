**Campus Ride Sharing System** 

A Flutter-based mobile application that connects university students who need transportation with student drivers travelling on similar routes. The system provides a convenient platform for offering rides, searching available rides, and managing seat booking requests.

**Project Overview**
The Campus Ride Sharing System aims to make university transportation easier and more accessible by allowing verified university students to share rides. Drivers can publish their available rides, while passengers can search for suitable rides and request seats.

**Features**

Authentication

User registration and login.

Email and password authentication.

Google Sign-In.

Student profile creation.

Driver and Passenger roles.

Driver Features

Offer a ride with pickup and destination details.

Set travel date and time.

Specify available seats and contribution.

Add vehicle details.

View offered rides.

View passenger booking requests.

Accept or reject booking requests.

Delete eligible rides.

Passenger Features

Search available rides.

View ride details and driver information.

Request seats in available rides.

View booking history.

Track booking status (Pending, Accepted, Rejected).

Profile Management

View and update profile information.

View ride-related information.

Logout securely.

Technology Stack

Technology

Purpose

Flutter

Mobile application development

Dart

Programming language

Firebase Authentication

User authentication

Cloud Firestore

Database management

Google Sign-In

Google authentication

Android Studio / VS Code

Development environment

**System Architecture**

The application follows a service-based architecture:

Presentation Layer: Flutter screens and reusable widgets.

Service Layer: AuthService and FirestoreService.

Backend Layer: Firebase Authentication and Cloud Firestore.

**Database Structure**

The application uses Cloud Firestore with three main collections:

users: Stores user profile information, gender, and role.

rides: Stores ride details, driver information, available seats, and contribution.

bookings: Stores passenger booking requests and their statuses.

## Project Structure

```text
campus-ride-sharing/
│
└── campus_ride_sharing/
    │
    ├── android/
    │
    ├── assets/
    │
    ├── lib/
    │   │
    │   ├── firebase_options.dart
    │   ├── main.dart
    │   │
    │   ├── routes/
    │   │   └── app_routes.dart
    │   │
    │   ├── screens/
    │   │   ├── booking_requests_screen.dart
    │   │   ├── home_screen.dart
    │   │   ├── login_screen.dart
    │   │   ├── my_rides_screen.dart
    │   │   ├── offer_ride_screen.dart
    │   │   ├── profile_screen.dart
    │   │   ├── register_screen.dart
    │   │   ├── ride_details_screen.dart
    │   │   ├── search_rides_screen.dart
    │   │   └── splash_screen.dart
    │   │
    │   ├── services/
    │   │   ├── auth_service.dart
    │   │   ├── firestore_service.dart
    │   │   └── ride_service.dart
    │   │
    │   ├── theme/
    │   │   └── app_theme.dart
    │   │
    │   └── widgets/
    │       └── common_widgets.dart
    │
    ├── test/
    │
    ├── pubspec.yaml
    ├── pubspec.lock
    └── README.md
```
**Installation and Setup**

Prerequisites

Flutter SDK

Dart SDK

Android Studio or Visual Studio Code

**Firebase account**

Android Emulator or physical Android device

1. Clone Repository

git clone https://github.com/amazk062-ctrl/campus-ride-sharing.git

2. Open Project Directory

cd campus-ride-sharing/campus_ride_sharing

3. Install Dependencies

flutter pub get

4. Firebase Configuration

The project uses Firebase Authentication and Cloud Firestore.

To configure Firebase for your own environment:

Create a Firebase project.

Register your Android application using the correct package name.

Configure Firebase Authentication.

Enable Email/Password and Google Sign-In providers.

Create a Cloud Firestore database.

Configure the Firebase options for your application.

5. Run Application

flutter run

To run on Chrome:

flutter run -d chrome

**Booking Workflow**

Passenger searches for available rides.

Passenger selects a suitable ride.

Passenger submits a seat booking request.

Driver receives the booking request.

Driver accepts or rejects the request.

The system updates the booking status.

If accepted, the available seat count is updated.

**Future Enhancements**

Real-time location tracking.

In-app messaging between drivers and passengers.

Push notifications.

Emergency SOS functionality.

Advanced ride filtering.

Women-only ride options.

**Project Information**

Project Name: Campus Ride Sharing System
Platform: Flutter Android Application
Backend: Firebase
Database: Cloud Firestore

License

This project is developed for academic purposes.
