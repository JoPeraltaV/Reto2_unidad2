import 'package:flutter/material.dart';

class LoginProvider extends ChangeNotifier {
  bool _verClave = false;
  bool _cargando = false;
  String _correo = '';

  bool get verClave => _verClave;
  bool get cargando => _cargando;
  String get correo => _correo;

  void cambiarVisibilidadClave() {
    _verClave = !_verClave;
    notifyListeners();
  }

  void setCargando(bool valor) {
    _cargando = valor;
    notifyListeners();
  }

  void guardarCorreo(String correo) {
    _correo = correo.trim();
    notifyListeners();
  }
}
