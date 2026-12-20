import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/notes_provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _busy = false;
  bool _obscurePassword = true;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_nameController.text.trim().isEmpty ||
        _usernameController.text.trim().isEmpty) {
      setState(() {
        _errorText = 'Nama dan nama pengguna wajib diisi.';
      });
      return;
    }

    if (_passwordController.text.length < 8) {
      setState(() {
        _errorText = 'Kata sandi minimal 8 karakter.';
      });
      return;
    }

    setState(() {
      _errorText = null;
      _busy = true;
    });

    final auth = context.read<AuthProvider>();
    final favorites = context.read<FavoriteProvider>();
    final notes = context.read<NotesProvider>();

    final success = await auth.signUp(
      _nameController.text,
      _usernameController.text,
      _passwordController.text,
    );
    if (!mounted) return;

    if (!success) {
      setState(() {
        _busy = false;
        _errorText = 'Nama pengguna sudah terdaftar';
      });
      return;
    }

    final username = auth.currentUsername!;
    await favorites.load(username);
    await notes.load(username);
    if (!mounted) return;

    Navigator.popUntil(
      context,
      (route) =>
          route.settings.name != '/signin' && route.settings.name != '/signup',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat akun')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama lengkap',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameController,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Nama pengguna',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi (minimal 8 karakter)',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _busy ? null : _signUp,
                  child: Text(_busy ? 'Memproses…' : 'Daftar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
