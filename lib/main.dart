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
  String inputCode = "";
   bool isKioskMode = true;

  void _onKeyInput(String value) {
    inputCode += value;
    if (inputCode.length > 5) {
      inputCode = inputCode.substring(inputCode.length - 5);
    }

    if (inputCode == "12345") {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AdminPage(
          onDisableKiosk: () {
              setState(() {
                isKioskMode = false; // Allow back button
              });
            },
        )),
      );
      inputCode = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      autofocus: true,
      focusNode: FocusNode(),
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          final key = event.logicalKey.keyLabel;
          if (key.isNotEmpty && int.tryParse(key) != null) {
            _onKeyInput(key);
          }
        }
      },
      child: WillPopScope(
        onWillPop: () async {
          // Disable back button when kiosk mode is enabled
          return !isKioskMode;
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
      ),
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key, this.onDisableKiosk});
  final VoidCallback? onDisableKiosk;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Page"), automaticallyImplyLeading: false,),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await disableKioskMode();
            if (onDisableKiosk != null) onDisableKiosk!();
            Navigator.pop(context);
          },
          child: const Text("Disable Kiosk Mode"),
        ),
      ),
    );
  }
}
