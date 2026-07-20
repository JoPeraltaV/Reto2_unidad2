import 'package:flutter/material.dart';

class LoginProvider extends ChangeNotifier {
  bool _verClave = false;
  bool _cargando = false;

  bool get verClave => _verClave;
  bool get cargando => _cargando;

  void cambiarVisibilidadClave() {
    _verClave = !_verClave;
    notifyListeners();
  }

  void setCargando(bool valor) {
    _cargando = valor;
    notifyListeners();
  }
}