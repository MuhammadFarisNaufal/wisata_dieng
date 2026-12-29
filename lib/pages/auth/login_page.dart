import 'package:flutter/material.dart';
import '../../core/models/user_model.dart';
import '../../core/services/supabase_service.dart';
import '../admin/admin_home_page.dart';
import '../pengelola/pengelola_home_page.dart';

class LoginPage extends StatefulWidget {
  final bool isOverlay;
  const LoginPage({super.key, this.isOverlay = true});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = SupabaseService();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Regex validasi format email standar (contoh: user@gmail.com)
  final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  bool _isRegister = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage; // Error ditampilkan LANGSUNG di dalam overlay

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Hapus pesan error sebelumnya
    setState(() => _errorMessage = null);

    // Validasi Regex & kolom kosong HANYA dijalankan saat tombol ditekan
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final nama = _namaController.text.trim();

    setState(() => _isLoading = true);
    try {
      UserModel? user;
      if (_isRegister) {
        user = await _service.registerWisatawan(
          nama: nama,
          email: email,
          password: password,
        );
      } else {
        user = await _service.login(email, password);
      }

      if (!mounted) return;

      if (user == null) {
        setState(() {
          _errorMessage = 'Email atau password salah. Silakan cek kembali.';
        });
        return;
      }

      // Jika dibuka sebagai overlay di atas KatalogPage, kirim balik user & tutup modal
      if (widget.isOverlay) {
        Navigator.pop(context, user);
        return;
      }

      // Jika dibuka sebagai halaman penuh
      if (user.role == 'admin_pokdarwis') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminHomePage(user: user!)),
        );
      } else if (user.role == 'pengelola_usaha') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PengelolaHomePage(user: user!)),
        );
      } else {
        Navigator.pop(context, user);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan: $e';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.disabled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isOverlay)
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              Text(
                _isRegister ? 'Daftar Akun Wisatawan' : 'Masuk ke Akun',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B4332),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _isRegister
                    ? 'Buat akun untuk melanjutkan pemesanan tiket'
                    : 'Silakan masuk untuk melanjutkan pemesanan / akses pengelola',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Banner error yang muncul DI DEPAN (langsung di dalam overlay)
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (_isRegister) ...[
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama lengkap wajib diisi.';
                    }
                    if (value.trim().length < 3) {
                      return 'Nama minimal 3 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'contoh@gmail.com',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email wajib diisi.';
                  }
                  if (!_emailRegex.hasMatch(value.trim())) {
                    return 'Format email tidak valid (contoh: user@gmail.com).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password wajib diisi.';
                  }
                  if (value.length < 6) {
                    return 'Password minimal 6 karakter.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4332),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(_isRegister ? 'Daftar & Lanjutkan' : 'Masuk'),
              ),
              const SizedBox(height: 8),

              TextButton(
                onPressed: () {
                  setState(() {
                    _isRegister = !_isRegister;
                    _errorMessage = null;
                    _formKey.currentState?.reset();
                  });
                },
                child: Text(
                  _isRegister
                      ? 'Sudah punya akun? Masuk di sini'
                      : 'Belum punya akun? Daftar wisatawan',
                  style: const TextStyle(color: Color(0xFF1B4332)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}