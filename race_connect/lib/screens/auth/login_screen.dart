import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:race_connect/screens/auth/forgot_password_screen.dart';
import 'package:race_connect/screens/club/club_screen.dart';
import 'package:race_connect/screens/home/home_screen.dart';
import 'package:race_connect/services/storage_service.dart';
import 'package:race_connect/services/auth_service.dart';
import 'package:race_connect/widgets/core/colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _pass2Ctrl  = TextEditingController();
  final _authService = AuthService();

  bool _isLogin      = true;
  bool _obscurePass  = true;
  bool _obscurePass2 = true;
  bool _remember     = true;
  bool _loading      = false;
  String? _errorMsg;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nombreCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  
  void _goHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _goClub() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ClubScreen()),
    );
  }

  
  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _errorMsg = null; });

    try {
      UserCredential? credential = await _authService.iniciarSesion(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted){
        StorageService.write('uid',credential!.user!.uid);
        _goHome();
      } 
    } catch (e) {
      setState(() => _errorMsg = _parseError(e.toString()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  
  Future<void> _submitRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _errorMsg = null; });

    try {
      UserCredential? credential = await _authService.registroConEmailYContrasena(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted){
        StorageService.write('uid',credential!.user!.uid);
        _goClub();
      }
    } catch (e) {
      setState(() => _errorMsg = _parseError(e.toString()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  
  void _submit() => _isLogin ? _submitLogin() : _submitRegister();

  
  String _parseError(String raw) {
    if (raw.contains('email-already-in-use') || raw.contains('ya está registrado')) {
      return 'Este email ya está registrado';
    }
    if (raw.contains('user-not-found') || raw.contains('no encontrado')) {
      return 'No existe una cuenta con este email';
    }
    if (raw.contains('wrong-password') || raw.contains('Incorrecta')) {
      return 'Contraseña incorrecta';
    }
    if (raw.contains('invalid-email') || raw.contains('válido')) {
      return 'El formato del email no es válido';
    }
    if (raw.contains('network')) {
      return 'Error de conexión. Comprueba tu internet';
    }
    return 'Ha ocurrido un error. Inténtalo de nuevo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RCColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                _buildLogo(),
                const SizedBox(height: 32),
                _buildCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  
  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 68, height: 68,
          decoration: BoxDecoration(
            color: RCColors.redDark,
            shape: BoxShape.circle,
            border: Border.all(color: RCColors.cardBorder, width: 2),
          ),
          child: const Icon(Icons.speed_rounded, color: Colors.white, size: 36),
        ),
        const SizedBox(height: 14),
        const Text(
          'Race Connect',
          style: TextStyle(
            color: RCColors.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tu plataforma de gestión de carreras',
          style: TextStyle(color: RCColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  
  Widget _buildCard() {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabs(),
            const SizedBox(height: 22),

            
            if (_errorMsg != null) ...[
              _buildErrorBanner(_errorMsg!),
              const SizedBox(height: 14),
            ],

            _buildFields(),
            const SizedBox(height: 20),
            _buildSubmitButton(),
            const SizedBox(height: 18),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  
  Widget _buildErrorBanner(String msg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: RCColors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: RCColors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: RCColors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(msg,
                style: const TextStyle(color: RCColors.red, fontSize: 13)),
          ),
          GestureDetector(
            onTap: () => setState(() => _errorMsg = null),
            child: const Icon(Icons.close_rounded,
                color: RCColors.red, size: 16),
          ),
        ],
      ),
    );
  }

  
  Widget _buildTabs() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: Row(
        children: [
          _Tab(
            label: 'Iniciar Sesión',
            active: _isLogin,
            onTap: () => setState(() {
              _isLogin = true;
              _errorMsg = null;
              _formKey.currentState?.reset();
            }),
          ),
          _Tab(
            label: 'Registrarse',
            active: !_isLogin,
            onTap: () => setState(() {
              _isLogin = false;
              _errorMsg = null;
              _formKey.currentState?.reset();
            }),
          ),
        ],
      ),
    );
  }

  
  Widget _buildFields() {
    return Column(
      children: [
        
        if (!_isLogin) ...[
          _buildField(
            label: 'Nombre completo',
            controller: _nombreCtrl,
            hint: 'Carlos Sainz',
            icon: Icons.person_outline_rounded,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'El nombre es obligatorio' : null,
          ),
          const SizedBox(height: 14),
        ],

        
        _buildField(
          label: 'Email',
          controller: _emailCtrl,
          hint: 'tu@gmail.com',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'El email es obligatorio';
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
              return 'Introduce un email válido';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        
        _buildField(
          label: 'Contraseña',
          controller: _passCtrl,
          hint: '••••••••••',
          icon: Icons.lock_outline_rounded,
          obscure: _obscurePass,
          onToggleObscure: () =>
              setState(() => _obscurePass = !_obscurePass),
          validator: (v) {
            if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
            if (!_isLogin && v.length < 6) {
              return 'Mínimo 6 caracteres';
            }
            return null;
          },
        ),

        
        if (!_isLogin) ...[
          const SizedBox(height: 14),
          _buildField(
            label: 'Confirmar contraseña',
            controller: _pass2Ctrl,
            hint: '••••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: _obscurePass2,
            onToggleObscure: () =>
                setState(() => _obscurePass2 = !_obscurePass2),
            validator: (v) => v != _passCtrl.text
                ? 'Las contraseñas no coinciden' : null,
          ),
        ],

        
        if (_isLogin) ...[
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 20, height: 20,
                    child: Checkbox(
                      value: _remember,
                      onChanged: (v) =>
                          setState(() => _remember = v ?? false),
                      activeColor: RCColors.red,
                      side: const BorderSide(color: RCColors.cardBorder),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Recordarme',
                      style: TextStyle(
                          color: RCColors.textPrimary, fontSize: 13)),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ForgotPasswordScreen(),
                    ),
                  );
                },
                child: const Text('¿Olvidaste tu contraseña?',
                    style: TextStyle(
                        color: RCColors.textSecondary, fontSize: 12)),
              ),
            ],
          ),
        ],
      ],
    );
  }

  
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: RCColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          
          onChanged: (_) { if (_errorMsg != null) setState(() => _errorMsg = null); },
          style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                color: RCColors.textSecondary, fontSize: 14),
            prefixIcon: Icon(icon, color: RCColors.textSecondary, size: 20),
            suffixIcon: onToggleObscure != null
                ? IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: RCColors.textSecondary,
                      size: 18,
                    ),
                    onPressed: onToggleObscure,
                  )
                : null,
            filled: true,
            fillColor: RCColors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red),
            ),
            errorStyle: const TextStyle(color: RCColors.red, fontSize: 11),
          ),
        ),
      ],
    );
  }

  
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _loading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: RCColors.red,
          foregroundColor: Colors.white,
          disabledBackgroundColor: RCColors.redDark,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
            : Text(
                _isLogin ? 'Iniciar Sesión' : 'Crear Cuenta',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}


class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: active ? RCColors.red : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            boxShadow: active
                ? const [BoxShadow(color: RCColors.redGlow, blurRadius: 8)]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : RCColors.textSecondary,
                fontSize: 13,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}