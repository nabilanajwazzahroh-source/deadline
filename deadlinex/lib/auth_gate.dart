import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'controllers/task_controller.dart';
import 'repositories/firestore_task_repository.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';

/// Alur: Splash → (belum masuk) Login / (sudah masuk) Beranda.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  /// Splash tampil minimal 2 detik.
  late final Future<void> _splash =
  Future<void>.delayed(const Duration(milliseconds: 2200));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _splash,
      builder: (context, splash) {
        if (splash.connectionState != ConnectionState.done) {
          return const SplashScreen();
        }
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }
            final user = snap.data;
            if (user == null) return const LoginScreen();
            return _PemilikController(key: ValueKey(user.uid), uid: user.uid);
          },
        );
      },
    );
  }
}

/// Membuat dan membuang [TaskController] sesuai siklus hidup layar.
class _PemilikController extends StatefulWidget {
  const _PemilikController({super.key, required this.uid});

  final String uid;

  @override
  State<_PemilikController> createState() => _PemilikControllerState();
}

class _PemilikControllerState extends State<_PemilikController> {
  late final TaskController _controller =
  TaskController(FirestoreTaskRepository(widget.uid));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HomeScreen(controller: _controller);
}
