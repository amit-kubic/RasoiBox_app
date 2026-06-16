import 'package:flutter/material.dart';
import 'package:recipe/controller/recipe_controller.dart';
import 'package:recipe/view/dashborad_screen.dart';
import 'package:recipe/view/login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthCheck(),
    );
  }
}

class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  final AuthController auth = AuthController();
  bool? isLogged;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  void checkLogin() async {
    bool logged = await auth.isLoggedIn();
    setState(() {
      isLogged = logged;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLogged == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return isLogged! ? const DashboardScreen() : const LoginScreen();
  }
}
