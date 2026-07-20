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
  // Controllers de los 3 campos.
  final correoController = TextEditingController();
  final claveController = TextEditingController();
  final confirmarClaveController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Cada vez que escribimos o borramos algo,
    // actualizamos la pantalla para revisar
    // si el botón debe activarse o desactivarse.
    correoController.addListener(actualizarPantalla);
    claveController.addListener(actualizarPantalla);
    confirmarClaveController.addListener(actualizarPantalla);
  }

  void actualizarPantalla() {
    setState(() {});
  }

  // Devuelve true solamente si los 3 campos tienen contenido.
  bool get camposLlenos {
    return correoController.text.trim().isNotEmpty &&
        claveController.text.isNotEmpty &&
        confirmarClaveController.text.isNotEmpty;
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
    final clave = claveController.text;
    final confirmarClave = confirmarClaveController.text;

    // Validamos que ambas contraseñas sean iguales.
    if (clave != confirmarClave) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Las contraseñas no coinciden'),
        ),
      );

      return;
    }

    // Activamos la carga usando Provider.
    context.read<LoginProvider>().setCargando(true);

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    // Terminamos la carga.
    context.read<LoginProvider>().setCargando(false);

    // Navegamos hacia Home.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch escucha cambios del Provider.
    final loginProvider = context.watch<LoginProvider>();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Iniciar sesión',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // CAMPO CORREO
            TextField(
              controller: correoController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // CAMPO CONTRASEÑA
            TextField(
              controller: claveController,
              obscureText: !loginProvider.verClave,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () {
                    // read ejecuta una acción del Provider.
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

            // CAMPO CONFIRMAR CONTRASEÑA
            TextField(
              controller: confirmarClaveController,
              obscureText: !loginProvider.verClave,
              decoration: const InputDecoration(
                labelText: 'Confirmar contraseña',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            // BOTÓN ENTRAR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // Si falta algún campo o está cargando,
                // el botón queda deshabilitado.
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
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: const Center(
        child: Text(
          '¡Inicio de sesión exitoso!',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}