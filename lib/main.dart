// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/appointment_provider.dart';
import 'screens/home_screen.dart';
import 'screens/signin_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/add_appointment_screen.dart';
import 'screens/appointment_details_screen.dart';
import 'screens/doctors_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()..bootstrapDoctors()),
      ],
      child: MaterialApp(
        title: 'Patient Appointment App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          brightness: Brightness.dark,
        ),

        // important
        home: const AuthGate(),

        // make sure you DO NOT set initialRoute anywhere
        routes: {
          '/signin': (_) => const SignInScreen(),
          '/otp': (_) => const OtpScreen(),
          '/home': (_) => const HomeScreen(),
          '/add': (_) => const AddAppointmentScreen(),
          '/details': (_) => const AppointmentDetailsScreen(appointmentId: '',),
          '/doctors': (_) => const DoctorsScreen(),
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authed = context.watch<AuthProvider>().isAuthenticated;
    return authed ? const HomeScreen() : const SignInScreen();
  }
}
