import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/coffee_image.dart';
import 'demo_auth.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  UserRole _selectedRole = UserRole.buyer;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.coffee,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.coffee_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'KopiKita Coffee',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          return SingleChildScrollView(
            padding: EdgeInsets.all(wide ? 36 : 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: wide
                    ? Row(
                        children: [
                          Expanded(child: _welcomePanel()),
                          const SizedBox(width: 48),
                          SizedBox(width: 430, child: _loginCard()),
                        ],
                      )
                    : _loginCard(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _welcomePanel() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 590,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CoffeeImage(
              imageUrl: 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?auto=format&fit=crop&w=1400&q=85',
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.coffeeDark.withValues(alpha: 0.88),
                    AppTheme.coffeeDark.withValues(alpha: 0.18),
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(38),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    color: Color(0xFFE0B68A),
                    size: 44,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Secangkir hangat, rasa yang selalu terasa seperti pulang.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Masuk dan nikmati momen favoritmu bersama KopiKita.',
                    style: TextStyle(
                      color: Color(0xFFF2E9DF),
                      fontFamily: 'Arial',
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loginCard() {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFECE5DB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selamat datang kembali',
                style: TextStyle(
                  color: AppTheme.coffeeDark,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Masuk untuk melanjutkan cerita ngopimu.',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontFamily: 'Arial',
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Masuk sebagai',
                style: TextStyle(
                  color: AppTheme.coffeeDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      key: const ValueKey('role-buyer'),
                      label: const Center(child: Text('Pembeli')),
                      selected: _selectedRole == UserRole.buyer,
                      onSelected: (_) =>
                          setState(() => _selectedRole = UserRole.buyer),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      key: const ValueKey('role-seller'),
                      label: const Center(child: Text('Penjual')),
                      selected: _selectedRole == UserRole.seller,
                      onSelected: (_) =>
                          setState(() => _selectedRole = UserRole.seller),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'nama@email.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Kata sandi',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kata sandi wajib diisi';
                  }
                  if (value.length < 6) {
                    return 'Kata sandi minimal 6 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                      value: _rememberMe,
                      onChanged: (value) =>
                          setState(() => _rememberMe = value ?? false),
                      title: const Text(
                        'Ingat saya',
                        style: TextStyle(
                          color: AppTheme.muted,
                          fontFamily: 'Arial',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _showForgotPasswordMessage,
                    child: const Text(
                      'Lupa kata sandi?',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Masuk'),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Belum punya akun?',
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontFamily: 'Arial',
                        fontSize: 12,
                      ),
                    ),
                    TextButton(
                      onPressed: _openRegister,
                      child: const Text('Daftar sekarang'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'Akun demo ${_selectedRole.label}: '
                  '${_selectedRole == UserRole.buyer ? DemoAuth.buyerEmail : DemoAuth.sellerEmail}'
                  ' / ${DemoAuth.demoPassword}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontFamily: 'Arial',
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final atIndex = email.indexOf('@');
    if (atIndex <= 0 ||
        atIndex == email.length - 1 ||
        !email.substring(atIndex + 1).contains('.')) {
      return 'Masukkan alamat email yang valid';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final account = DemoAuth.signIn(
      _emailController.text,
      _passwordController.text,
      _selectedRole,
    );
    if (account == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Email atau kata sandi tidak cocok untuk role ${_selectedRole.label}.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pop(account);
  }

  Future<void> _openRegister() async {
    final account = await Navigator.of(context).push<DemoAccount>(
      MaterialPageRoute<DemoAccount>(
        builder: (context) => RegisterScreen(initialRole: _selectedRole),
      ),
    );
    if (!mounted || account == null) return;
    _emailController.text = account.email;
    setState(() => _selectedRole = account.role);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pendaftaran berhasil. Silakan masuk dengan akun baru.'),
      ),
    );
  }

  void _showForgotPasswordMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur pemulihan kata sandi belum tersedia di demo ini.'),
      ),
    );
  }
}
