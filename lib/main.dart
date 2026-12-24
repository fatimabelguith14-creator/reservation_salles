import 'package:intl/date_symbol_data_local.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_reservation_repository.dart';
import 'repositories/firestore_venue_repository.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/reservation_view_model.dart';
import 'view_models/venue_view_model.dart';
import 'views/auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    
    options: DefaultFirebaseOptions.currentPlatform,
  );
    await initializeDateFormatting('fr_FR');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(FirebaseAuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ReservationViewModel(FirestoreReservationRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => VenueViewModel(FirestoreVenueRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'Salles de fête Sousse',
        debugShowCheckedModeBanner: false,
        scrollBehavior: AppScrollBehavior(),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: const AuthGate(),
      ),
    );
  }
}

/// Autorise le glissement à la souris (utile pour tester sur le web).
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}