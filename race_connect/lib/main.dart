import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/firebase_options.dart';
import 'package:race_connect/providers/campeonatos_provider.dart';
import 'package:race_connect/providers/carreras_provider.dart';
import 'package:race_connect/providers/circuitos_provider.dart';
import 'package:race_connect/providers/coches_provider.dart';
import 'package:race_connect/providers/jugador_provider.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => JugadoresProvider()..loadPlayers(),
        ),
        ChangeNotifierProvider(
          create: (_) => CircuitosProvider()..loadCircuitos(),
        ),
        ChangeNotifierProvider(
          create: (_) => CochesProvider()..loadCoches(),
        ),
        ChangeNotifierProvider(
          create: (_) => CarrerasProvider()..loadCarreras(),
        ),
        ChangeNotifierProvider(
          create: (_) => CampeonatosProvider()..loadCampeonatos(),
        ),
      ],
      child: const MainApp(),
    ),
  );

  SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
  ]);
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Race Connect',
      debugShowCheckedModeBanner: false,
      theme: RCTheme.theme,
      home:  AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        
        if (snapshot.hasData) {
          return HomeScreen();
        }

        
        return LoginScreen();
      },
    );
  }
}


