import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_mode/kiosk_mode.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Force landscape orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await enableKioskMode(); // enable at app start
  runApp(const RootWidgetPage());
}

Future<void> enableKioskMode() async {
  try {
    await startKioskMode();
  } catch (e) {
    debugPrint("Error enabling kiosk mode: $e");
  }
}

Future<void> disableKioskMode() async {
  try {
    await stopKioskMode();
  } catch (e) {
    debugPrint("Error disabling kiosk mode: $e");
  }
}

class RootWidgetPage extends StatelessWidget {
  const RootWidgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _inputCode = "";

  void _onKeyInput(String value) {
    _inputCode += value;
    if (_inputCode.length > 5) {
      _inputCode = _inputCode.substring(_inputCode.length - 5);
    }

    if (_inputCode == "12345") {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AdminPage()),
      );
      _inputCode = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      autofocus: true,
      focusNode: FocusNode(),
      onKey: (event) {
        if (event is RawKeyDownEvent) {
          final key = event.logicalKey.keyLabel;
          if (key.isNotEmpty && int.tryParse(key) != null) {
            _onKeyInput(key);
          }
        }
      },
      child: Scaffold(
        body: const Center(
          child: Text(
            "This is Home Screen\n(Kiosk Mode Enabled)",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Page")),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await disableKioskMode();
            Navigator.pop(context);
          },
          child: const Text("Disable Kiosk Mode"),
        ),
      ),
    );
  }
}
