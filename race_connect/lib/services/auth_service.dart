import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:race_connect/services/storage_service.dart';

class AuthService {
  
  final FirebaseAuth _auth = FirebaseAuth.instance;

  
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static bool isInitialize = false;

  
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  User? get currenUser => _auth.currentUser;

  
  
  
  Future<UserCredential?> registroConEmailYContrasena({
    
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      
      if (e.code == 'email-already-in-use') {
        throw Exception('Este email ya está registrado');
      } else if (e.code == 'invalid-email') {
        throw Exception('El Email no es válido');
      }
      throw Exception('Error al registrar Usuario: ${e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  
  
  
  Future<UserCredential?> iniciarSesion({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      
      if (e.code == 'user-not-found') {
        throw Exception('Usuario no encontrado');
      } else if (e.code == 'wrong-password') {
        throw Exception('Contraseña Incorrecta');
      }
      throw Exception('Error al loguear Usuario: ${e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  
  
  
  Future<void> cerrarSesion() async {
    try {
      StorageService.deleteAll();
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      throw Exception('Error al cerrar la sesion: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}