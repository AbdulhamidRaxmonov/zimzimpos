import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'providers/table_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const ZimZimWorkerApp());
}

class ZimZimWorkerApp extends StatelessWidget {
  const ZimZimWorkerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WorkerAuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => WorkerOrderProvider()),
        ChangeNotifierProvider(create: (_) => WaiterTableProvider()),
      ],
      child: MaterialApp(
        title: 'ZimZim Worker',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: Consumer<WorkerAuthProvider>(
          builder: (_, auth, __) {
            if (!auth.isInit) return const _LoadingScreen();
            return auth.isLoggedIn ? const MainShell() : const LoginScreen();
          },
        ),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text('ZimZim Worker', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
