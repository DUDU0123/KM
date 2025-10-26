import 'package:kiosk_test_app/utils/app_imports.dart';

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
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Force landscape orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemUiMode.immersive;
  await enableKioskMode(); // enable at app start
  runApp(const RootWidgetPage());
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () async {
              await disableKioskMode();
            },
            child: const Text("Disable Kiosk Mode"),
          ),
        ],
      ),
    );
  }
}
