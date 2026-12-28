import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/vaulty_provider.dart';
import 'screens/main_shell.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = VaultyProvider();
  await store.load();
  runApp(ChangeNotifierProvider.value(value: store, child: const VaultyApp()));
}

class VaultyApp extends StatelessWidget {
  const VaultyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.watch<VaultyProvider>().darkMode;
    return MaterialApp(
      title: 'Vaulty',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const MainShell(),
    );
  }
}
