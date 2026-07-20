import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/login_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => LoginProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login App',

      theme: ThemeData(
        useMaterial3: true,

        scaffoldBackgroundColor: const Color(0xFFFFF7F5),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB8A1D9),
          primary: const Color(0xFFB8A1D9),
          secondary: const Color(0xFFF2C6D4),
          surface: const Color(0xFFFFFBFA),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,

          labelStyle: const TextStyle(
            color: Color(0xFF7C6A9B),
          ),

          hintStyle: const TextStyle(
            color: Color(0xFFA49AAA),
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFD9CDEA),
            ),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFD9CDEA),
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFB8A1D9),
              width: 2,
            ),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB8A1D9),
            foregroundColor: Colors.white,

            disabledBackgroundColor: const Color(0xFFE7DFEC),
            disabledForegroundColor: const Color(0xFF9A929F),

            padding: const EdgeInsets.symmetric(
              vertical: 16,
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF2C6D4),
          foregroundColor: Color(0xFF4A4453),
          centerTitle: true,
          elevation: 0,
        ),
      ),

      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final correoController = TextEditingController();
  final claveController = TextEditingController();
  final confirmarClaveController = TextEditingController();

  @override
  void initState() {
    super.initState();

    correoController.addListener(actualizarPantalla);
    claveController.addListener(actualizarPantalla);
    confirmarClaveController.addListener(actualizarPantalla);
  }

  void actualizarPantalla() {
    setState(() {});
  }

  bool get camposLlenos {
    return correoController.text.trim().isNotEmpty &&
        claveController.text.isNotEmpty &&
        confirmarClaveController.text.isNotEmpty;
  }

  bool correoValido(String correo) {
    final expresionRegular = RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w{2,}$',
    );

    return expresionRegular.hasMatch(
      correo.trim(),
    );
  }

  @override
  void dispose() {
    correoController.removeListener(actualizarPantalla);
    claveController.removeListener(actualizarPantalla);
    confirmarClaveController.removeListener(actualizarPantalla);

    correoController.dispose();
    claveController.dispose();
    confirmarClaveController.dispose();

    super.dispose();
  }

  Future<void> iniciarSesion() async {
    final correo = correoController.text.trim();
    final clave = claveController.text;
    final confirmarClave = confirmarClaveController.text;

    if (!correoValido(correo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ingresa un correo electrónico válido',
          ),
        ),
      );

      return;
    }

    if (clave != confirmarClave) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Las contraseñas no coinciden',
          ),
        ),
      );

      return;
    }

    context.read<LoginProvider>().setCargando(true);

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    context.read<LoginProvider>().guardarCorreo(correo);

    context.read<LoginProvider>().setCargando(false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loginProvider = context.watch<LoginProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 400,
              ),

              child: Container(
                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBFA),

                  borderRadius: BorderRadius.circular(24),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 70,
                      color: Color(0xFFB8A1D9),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Iniciar sesión',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7C6A9B),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Ingresa tus datos para continuar',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF8F8795),
                      ),
                    ),

                    const SizedBox(height: 30),

                    TextField(
                      controller: correoController,
                      keyboardType: TextInputType.emailAddress,

                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        hintText: 'ejemplo@correo.com',

                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: Color(0xFFB8A1D9),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: claveController,
                      obscureText: !loginProvider.verClave,

                      decoration: InputDecoration(
                        labelText: 'Contraseña',

                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFFB8A1D9),
                        ),

                        suffixIcon: IconButton(
                          onPressed: () {
                            context
                                .read<LoginProvider>()
                                .cambiarVisibilidadClave();
                          },

                          icon: Icon(
                            loginProvider.verClave
                                ? Icons.visibility_off
                                : Icons.visibility,

                            color: const Color(0xFF7C6A9B),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: confirmarClaveController,
                      obscureText: !loginProvider.verClave,

                      decoration: const InputDecoration(
                        labelText: 'Confirmar contraseña',

                        prefixIcon: Icon(
                          Icons.lock_reset,
                          color: Color(0xFFB8A1D9),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed:
                          !camposLlenos || loginProvider.cargando
                              ? null
                              : iniciarSesion,

                      child:
                          loginProvider.cargando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,

                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Entrar',

                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final correo = context.watch<LoginProvider>().correo;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(30),

          decoration: BoxDecoration(
            color: const Color(0xFFFFFBFA),
            borderRadius: BorderRadius.circular(24),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                size: 70,
                color: Color(0xFFF2AFC3),
              ),

              const SizedBox(height: 20),

              const Text(
                '¡Inicio de sesión exitoso!',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7C6A9B),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Hola, $correo',
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF4A4453),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}