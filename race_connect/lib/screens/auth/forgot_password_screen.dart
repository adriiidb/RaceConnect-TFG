import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:race_connect/services/auth_service.dart';
import 'package:race_connect/widgets/core/colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  bool    _loading  = false;
  bool    _sent     = false;  
  String? _errorMsg;

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      await _authService.sendPasswordResetEmail(
        _emailCtrl.text,
      );

      if (mounted) {
        setState(() {
          _sent = true;
          _loading = false;
        });
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMsg = _parseError(e.code);
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _errorMsg = 'Ha ocurrido un error. Inténtalo de nuevo.';
        _loading = false;
      });
    }
  }

  String _parseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe ninguna cuenta con este email';
      case 'invalid-email':
        return 'El formato del email no es válido';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo';
      case 'network-request-failed':
        return 'Error de conexión. Comprueba tu internet';
      default:
        return 'Ha ocurrido un error. Inténtalo de nuevo';
    }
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
                _sent ? _buildSuccessCard() : _buildFormCard(),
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
        const Text('Race Connect',
            style: TextStyle(
                color: RCColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3)),
        const SizedBox(height: 4),
        const Text('Tu plataforma de gestión de carreras',
            style: TextStyle(color: RCColors.textSecondary, fontSize: 13)),
      ],
    );
  }

  
  Widget _buildFormCard() {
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

            
            Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: RCColors.red,
                    borderRadius: BorderRadius.circular(9)),
                child: const Icon(Icons.lock_reset_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recuperar contraseña',
                      style: TextStyle(color: RCColors.textPrimary,
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  Text('Te enviaremos un enlace a tu email',
                      style: TextStyle(
                          color: RCColors.textSecondary, fontSize: 12)),
                ],
              ),
            ]),
            const SizedBox(height: 22),

            
            if (_errorMsg != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: RCColors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: RCColors.red.withOpacity(0.3)),
                ),
                child: Row(children: [
                  const Icon(Icons.error_outline_rounded,
                      color: RCColors.red, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMsg!,
                      style: const TextStyle(
                          color: RCColors.red, fontSize: 13))),
                  GestureDetector(
                    onTap: () => setState(() => _errorMsg = null),
                    child: const Icon(Icons.close_rounded,
                        color: RCColors.red, size: 16),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
            ],

            
            const Text('EMAIL',
                style: TextStyle(
                    color: RCColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) {
                if (_errorMsg != null) setState(() => _errorMsg = null);
              },
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'El email es obligatorio';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                  return 'Introduce un email válido';
                }
                return null;
              },
              style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'tu@gmail.com',
                hintStyle: const TextStyle(
                    color: RCColors.textSecondary, fontSize: 14),
                prefixIcon: const Icon(Icons.email_outlined,
                    color: RCColors.textSecondary, size: 20),
                filled: true,
                fillColor: RCColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RCColors.cardBorder)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RCColors.cardBorder)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RCColors.red)),
                errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RCColors.red)),
                focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RCColors.red)),
                errorStyle: const TextStyle(color: RCColors.red, fontSize: 11),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Recibirás un enlace para restablecer tu contraseña.',
              style: TextStyle(color: RCColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 22),

            
            SizedBox(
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
                    : const Text('Enviar enlace de recuperación',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 16),

            
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded,
                        color: RCColors.textSecondary, size: 16),
                    SizedBox(width: 6),
                    Text('Volver al inicio de sesión',
                        style: TextStyle(
                            color: RCColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildSuccessCard() {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: Column(
        children: [
          
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: RCColors.green.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: RCColors.green.withOpacity(0.3)),
            ),
            child: const Icon(Icons.mark_email_read_rounded,
                color: RCColors.green, size: 32),
          ),
          const SizedBox(height: 18),

          const Text('¡Email enviado!',
              style: TextStyle(
                  color: RCColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),

          Text(
            'Hemos enviado un enlace de recuperación a:\n${_emailCtrl.text.trim()}',
            style: const TextStyle(
                color: RCColors.textSecondary,
                fontSize: 13,
                height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Revisa tu bandeja de entrada y sigue las instrucciones. Si no lo ves, revisa también el spam.',
            style: TextStyle(
                color: RCColors.textSecondary,
                fontSize: 12,
                height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          
          Container(height: 1, color: RCColors.cardBorder),
          const SizedBox(height: 20),

          
          GestureDetector(
            onTap: () => setState(() { _sent = false; _emailCtrl.clear(); }),
            child: const Text('¿No lo has recibido? Intentar con otro email',
                style: TextStyle(
                    color: RCColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 14),

          
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: RCColors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              child: const Text('Volver al inicio de sesión',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}