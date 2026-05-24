import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/qr_entry.dart';
import 'screens/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(QrEntryAdapter());
  await Hive.openBox<QrEntry>('qr_entries');
  runApp(const QrWalletApp());
}

class QrWalletApp extends StatelessWidget {
  const QrWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const HomeShell(),
    );
  }
}
