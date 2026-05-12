# Attendance Management System

## Overview

The Attendance Management System is a Flutter and Firebase-based mobile application designed to digitize and automate classroom attendance management for institutions. The system enables lecturers to create live lecture sessions using dynamically generated QR codes, while students scan the QR codes to register attendance securely and in real time.

The project integrates authentication, geolocation verification, timetable scheduling, session management, and cloud-based data storage to provide an efficient, scalable, and modern attendance solution.

---

# Features

## Authentication & User Management

* Firebase Authentication integration
* Role-based access:

  * Admin
  * Lecturer
  * Student
* First-time password change enforcement
* Secure login and session handling

---

## Lecturer Features

* Lecturer dashboard with analytics
* Start and end lecture sessions
* Dynamic QR code generation
* Auto-refreshing QR codes every 10 seconds
* Timetable-based lecture session launching
* Session history tracking
* Attendance monitoring per session
* Live session status management

---

## Student Features

* QR code scanning for attendance
* Automatic attendance registration
* Duplicate attendance prevention
* Session validation
* Real-time attendance confirmation

---

## Timetable System

* Internal timetable management
* Day-based lecture scheduling
* Course and room assignment
* Lecturer-specific timetable retrieval
* One-click session launch from timetable

---

## Notification System

* Push notification integration
* Timetable notification support
* Lecture session alerts
* Student attendance notifications

---

# Technologies Used

## Frontend

* Flutter
* Dart

## Backend & Cloud Services

* Firebase Authentication
* Cloud Firestore
* Firebase Cloud Messaging

## Packages & Libraries

* qr_flutter
* mobile_scanner / qr scanner package
* geolocator
* uuid
* cloud_firestore
* firebase_auth
* awesome_notifications

---

# System Architecture

## Collections Used in Firestore

* users
* sessions
* attendance
* timetables
* lectures

---

# Security Features

* Firestore security rules
* Role-based authorization
* Session ownership validation
* Active session enforcement
* Authentication-based access control

---

# Key Functionalities

## QR Attendance Workflow

1. Lecturer starts lecture session
2. System generates unique rotating QR code
3. Student scans QR code
4. QR token is validated
5. Attendance is recorded in Firestore
6. Duplicate attendance is prevented

---

## Timetable Workflow

1. Admin/Lecturer creates timetable entries
2. Lecturer dashboard displays today's schedule
3. Lecturer launches lecture directly from timetable
4. Session automatically stores room and course details

---

# Challenges Solved During Development

* Firebase authentication session switching
* Firestore permission handling
* Active session conflicts
* Dynamic QR rotation
* Real-time attendance synchronization
* Password update and reauthentication handling
* Notification delivery configuration
* Timetable integration with sessions

---

# Future Improvements

* Cloud Functions for secure user creation
* Advanced analytics dashboard
* Attendance export to PDF/Excel
* Biometric verification
* Face recognition attendance
* Multi-campus support
* Web admin dashboard
* AI-powered attendance insights

---

# Installation Guide

## Prerequisites

* Flutter SDK
* Firebase Project
* Android Studio / VS Code
* Android Emulator or Physical Device

---

## Setup Steps

### 1. Clone Repository

```bash
git clone <repository_url>
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

* Add `google-services.json`
* Enable:

  * Firebase Authentication
  * Cloud Firestore
  * Firebase Cloud Messaging

### 4. Run Application

```bash
flutter run
```

---

# Firestore Rules

The system uses custom Firestore security rules to:

* restrict unauthorized access,
* enforce role-based permissions,
* secure attendance records,
* and validate session ownership.

---

# Author

Developed as an academic and practical mobile application project for smart classroom attendance automation using Flutter and Firebase.

---

# Conclusion

The Attendance Management System successfully demonstrates the implementation of a modern mobile-based attendance solution using real-time cloud technologies, secure authentication, QR verification, and timetable-driven lecture management. The project improves efficiency, reduces manual attendance processes, and provides a scalable foundation for future educational systems.
