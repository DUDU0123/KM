import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_test_app/pages/admin_page.dart';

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
      child: Scaffold(
        body: Column(
          children: [
            ElevatedButton(
        onPressed: () async {
          // await disableKioskMode();
          setState(() {
              isKioskMode = false; // Allow back button
            });
        },
        child: const Text("Disable Kiosk Mode"),
      ),
      Center(
          child: Text(
            "This is Home Screen\n(Kiosk Mode Enabled)",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ),
          ],
        ),
      ),
    );
  }
}
