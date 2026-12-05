import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/menu_repository.dart';
import 'data/repositories/user_repository.dart';
import 'ui/auth/auth_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DapurKulinerApp());
}

class DapurKulinerApp extends StatelessWidget {
  const DapurKulinerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MenuRepository>(
          create: (_) => MenuRepository(),
        ),
        ChangeNotifierProvider<UserRepository>(
          create: (_) => UserRepository()..loadProfile(),
        ),
      ],
      child: MaterialApp(
        title: 'Dapur Kuliner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthScreen(),
      ),
    );
  }
}
