import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrFullscreen extends StatefulWidget {
  final String rawValue;

  const QrFullscreen({super.key, required this.rawValue});

  @override
  State<QrFullscreen> createState() => _QrFullscreenState();
}

class _QrFullscreenState extends State<QrFullscreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: QrImageView(
              data: widget.rawValue,
              version: QrVersions.auto,
              backgroundColor: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
