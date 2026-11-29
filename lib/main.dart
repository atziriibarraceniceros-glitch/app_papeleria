import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants/colors.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/create_product_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lxjvnitqqamunnawykjm.supabase.co',
    anonKey: 'sb_publishable_lETzfMvlg17Kbs26ssJ0VQ_LBYRlbnd',
  );

  runApp(const PapelnovaApp());
}

class PapelnovaApp extends StatelessWidget {
  const PapelnovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PAPELNOVA POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: PastelColors.background,
        fontFamily: 'Roboto',
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const MainNavigationScreen(),
        '/create_product': (context) => const CreateProductScreen(),
      },
    );
  }
}