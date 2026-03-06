import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/services/session_service.dart';

class StartSessionScreen extends StatefulWidget {
  final String lectureId;

  const StartSessionScreen({super.key, required this.lectureId});

  @override
  State<StartSessionScreen> createState() =>
      _StartSessionScreenState();
}

class _StartSessionScreenState extends State<StartSessionScreen> {
  String? sessionId;

  @override
  void initState() {
    super.initState();
    createSession();
  }

  Future<void> createSession() async {
    final id =
        await SessionService().startSession(widget.lectureId);
    setState(() {
      sessionId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Session QR")),
      body: Center(
        child: sessionId == null
            ? const CircularProgressIndicator()
            : QrImageView(
                data: sessionId!,
                size: 250,
              ),
      ),
    );
  }
}