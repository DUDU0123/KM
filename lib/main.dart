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

  // Hide system UI
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Enable kiosk mode at app start
  await enableKioskMode();

  // Request battery optimization exemption
  await requestBatteryOptimization();

  runApp(const RootWidgetPage());
}

Future<void> enableKioskMode() async {
  try {
    await startKioskMode();
    debugPrint("✅ Kiosk mode enabled successfully");
  } catch (e) {
    debugPrint("❌ Error enabling kiosk mode: $e");
  }
}

Future<void> disableKioskMode() async {
  try {
    await stopKioskMode();
    debugPrint("✅ Kiosk mode disabled successfully");
  } catch (e) {
    debugPrint("❌ Error disabling kiosk mode: $e");
  }
}

Future<void> requestBatteryOptimization() async {
  try {
    const platform = MethodChannel('com.example.kiosk/battery');
    await platform.invokeMethod('requestBatteryOptimization');
  } catch (e) {
    debugPrint("⚠️ Error requesting battery optimization: $e");
  }
}

class RootWidgetPage extends StatelessWidget {
  const RootWidgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _isKioskEnabled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ensureKioskMode();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _ensureKioskMode();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  Future<void> _ensureKioskMode() async {
    if (_isKioskEnabled) {
      await enableKioskMode();
    }
  }

  Future<void> _toggleKioskMode() async {
    if (_isKioskEnabled) {
      await disableKioskMode();
      setState(() => _isKioskEnabled = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kiosk mode disabled')),
        );
      }
    } else {
      await enableKioskMode();
      setState(() => _isKioskEnabled = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kiosk mode enabled')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiosk Mode App'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isKioskEnabled ? Icons.lock : Icons.lock_open,
              size: 100,
              color: _isKioskEnabled ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 30),
            Text(
              _isKioskEnabled ? 'Kiosk Mode: ACTIVE' : 'Kiosk Mode: INACTIVE',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: _toggleKioskMode,
              child: Text(_isKioskEnabled ? 'Disable Kiosk Mode' : 'Enable Kiosk Mode'),
            ),
          ],
        ),
      ),
    );
  }
}
