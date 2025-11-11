import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; 
import 'firebase_options.dart'; 
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:ecommerce_app/screens/animated_splash.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// Jewelry & Watches Store color palette
const Color kRichBlack = Color(0xFF0B0B0C);
const Color kGold = Color(0xFFD4AF37);
const Color kSilver = Color(0xFFC0C0C0);
const Color kOffWhite = Color(0xFFF8F4F0);


void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Create the provider instance first, initialize its auth listener
  // before we hand it to the widget tree. This prevents a startup
  // deadlock where the provider listens to auth changes too early.
  final CartProvider cartProvider = CartProvider();
  await cartProvider.initializeAuthListener();

  runApp(
    ChangeNotifierProvider.value(
      value: cartProvider,
      child: const MyApp(),
    ),
  );

  // Remove the native splash once the app widget is running
  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aurora Jewelry & Watches',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kGold,
          brightness: Brightness.light,
          primary: kGold,
          onPrimary: Colors.black,
          secondary: kSilver,
          background: kOffWhite,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: kOffWhite,
        // Apply Montserrat font globally for a modern, premium look
        textTheme: GoogleFonts.montserratTextTheme(
          Theme.of(context).textTheme,
        ),

        // Global Button Style
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kRichBlack,
            foregroundColor: kGold,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // Global Text Field Style
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[400]!),
          ),
          labelStyle: TextStyle(color: kRichBlack.withOpacity(0.8)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kRichBlack, width: 2.0),
          ),
        ),

        // Global Card Style
        cardTheme: CardThemeData(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
        ),

        // Global AppBar Style
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: kRichBlack,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const AnimatedSplash(),
    );
  }
}
