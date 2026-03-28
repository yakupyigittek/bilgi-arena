import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/theme_service.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeService()..load(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = context.watch<ThemeService>();
    return MaterialApp(
      title: 'Bilgi Arena',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeService.mode,
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          // Kullanıcı giriş yapmış, profil verisinin varlığını kontrol et
          return UserDataSetupWrapper(user: snapshot.data!);
        } else {
          // Kullanıcı giriş yapmamış, giriş ekranına yönlendir
          return const LoginScreen();
        }
      },
    );
  }
}

/// Kullanıcı profil verisinin Firestore'da var olduğundan emin olan bir widget.
/// Eğer veri yoksa oluşturur, varsa doğrudan ana ekrana yönlendirir.
class UserDataSetupWrapper extends StatefulWidget {
  final User user;

  const UserDataSetupWrapper({super.key, required this.user});

  @override
  State<UserDataSetupWrapper> createState() => _UserDataSetupWrapperState();
}

class _UserDataSetupWrapperState extends State<UserDataSetupWrapper> {
  late final Future<void> _setupFuture;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    // Firestore'da kullanıcı belgesi yoksa oluştur.
    _setupFuture = _ensureUserDataExists();
  }

  Future<void> _ensureUserDataExists() async {
    try {
      final userDoc = await _userService.getUserData(widget.user.uid);
      if (userDoc == null) {
        // Belge yok, varsayılan bilgilerle oluştur.
        await _userService.saveUserData(
          uid: widget.user.uid,
          email: widget.user.email ?? 'email-yok@example.com',
          ad: widget.user.displayName ?? 'Kullanıcı',
          soyad: '', // Soyad için varsayılan değer
        );
      }
    } catch (e) {
      // Hata durumunda en azından loglama yapabilirsiniz.
      // print("Kullanıcı verisi kontrolü başarısız: $e");
      // Bu hata, kullanıcının ilerlemesini engellememeli.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _setupFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        // Kontrol tamamlandı, ana ekrana yönlendir.
        return const HomeScreen();
      },
    );
  }
}
