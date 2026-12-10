import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/error_message.dart';
import '../utils/validators.dart';

/// Layar masuk / daftar. Setelah berhasil, AuthGate otomatis membuka beranda.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _modeDaftar = false;
  bool _sembunyi = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _jalankan(Future<void> Function() aksi) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    try {
      await aksi();
      // Berhasil: AuthGate mengganti layar ini, tidak perlu navigasi manual.
    } catch (e) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _kirim() {
    if (!_formKey.currentState!.validate()) return;
    _jalankan(() => _modeDaftar
        ? AuthService.daftar(_email.text, _password.text)
        : AuthService.masuk(_email.text, _password.text));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.event_note, size: 64, color: cs.primary),
                    const SizedBox(height: 8),
                    Text('DeadlineX',
                        textAlign: TextAlign.center,
                        style: text.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      _modeDaftar
                          ? 'Buat akun baru'
                          : 'Masuk untuk melihat tugas Anda',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: _sembunyi,
                      textInputAction: _modeDaftar
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onFieldSubmitted: (_) {
                        if (!_modeDaftar && !_loading) _kirim();
                      },
                      decoration: InputDecoration(
                        labelText: 'Kata sandi',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _sembunyi ? 'Tampilkan' : 'Sembunyikan',
                          icon: Icon(_sembunyi
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _sembunyi = !_sembunyi),
                        ),
                      ),
                      validator: Validators.password,
                    ),
                    if (_modeDaftar) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirm,
                        obscureText: _sembunyi,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Ulangi kata sandi',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (v) => v != _password.text
                            ? 'Kata sandi tidak sama'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _loading ? null : _kirim,
                      child: _loading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child:
                        CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => setState(() {
                        _modeDaftar = !_modeDaftar;
                        _confirm.clear();
                        _formKey.currentState?.reset();
                      }),
                      child: Text(_modeDaftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar'),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('atau'),
                        ),
                        Expanded(child: Divider()),
                      ]),
                    ),
                    OutlinedButton.icon(
                      onPressed:
                      _loading ? null : () => _jalankan(AuthService.masukTamu),
                      icon: const Icon(Icons.person_outline),
                      label: const Text('Masuk sebagai tamu'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Data tamu hanya tersimpan di perangkat ini dan bisa '
                          'hilang jika aplikasi dihapus.',
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
