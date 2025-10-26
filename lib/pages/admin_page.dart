import 'package:flutter/material.dart';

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
            // await disableKioskMode();
            if (onDisableKiosk != null) onDisableKiosk!();
            Navigator.pop(context);
          },
          child: const Text("Disable Kiosk Mode"),
        ),
      ),
    );
  }
}