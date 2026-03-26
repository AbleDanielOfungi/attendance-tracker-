// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import '../../core/services/session_service.dart';

// class QRScanScreen extends StatefulWidget {
//   const QRScanScreen({super.key});

//   @override
//   State<QRScanScreen> createState() => _QRScanScreenState();
// }

// class _QRScanScreenState extends State<QRScanScreen> {
//   bool isProcessing = false;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Scan QR")),
//       body: MobileScanner(
//         onDetect: (BarcodeCapture capture) {
//           if (isProcessing) return;

//           final barcode = capture.barcodes.first;
//           final sessionId = barcode.rawValue;

//           if (sessionId != null) {
//             isProcessing = true;
//             _processAttendance(sessionId);
//           }
//         },
//       ),
//     );
//   }

//   Future<void> _processAttendance(String sessionId) async {
//     try {
//       await SessionService()
//           .validateAndMarkAttendance(sessionId);

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Attendance Marked")),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(e.toString())),
//         );
//       }
//     }

//     isProcessing = false;
//   }
// }
