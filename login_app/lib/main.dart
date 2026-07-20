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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Iniciar sesión',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  TextField(
                    controller: correoController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      hintText: 'ejemplo@correo.com',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: claveController,
                    obscureText: !loginProvider.verClave,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      border: const OutlineInputBorder(),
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
                      border: OutlineInputBorder(),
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
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Entrar'),
                  ),
                ],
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
        title: const Text('Home'),
      ),
      body: Center(
        child: Text(
          'Hola, $correo',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}