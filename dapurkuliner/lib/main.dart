import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/menu_repository.dart';
import 'data/repositories/review_repository.dart';
import 'data/repositories/user_repository.dart';
import 'ui/auth/auth_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: SupabaseConfig.supabaseAnonKey,
  );
  runApp(const DapurKulinerApp());
}

class DapurKulinerApp extends StatelessWidget {
  const DapurKulinerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthRepository>(
          create: (_) => AuthRepository(),
        ),
        ChangeNotifierProvider<MenuRepository>(
          create: (_) => MenuRepository(),
        ),
        ChangeNotifierProvider<ReviewRepository>(
          create: (_) => ReviewRepository()..loadReviews(),
        ),
        ChangeNotifierProvider<UserRepository>(
          create: (context) => UserRepository(
            onProfileChanged: (profile) =>
                context.read<AuthRepository>().syncProfileToAccount(profile),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Dapur Kuliner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        home: const AuthScreen(),
      ),
    );
  }
}
