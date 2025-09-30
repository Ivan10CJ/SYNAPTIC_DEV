// login.dart
import 'package:flutter/material.dart';
import 'trabajadores.dart';
import 'services/auth_service.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  String error = "";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      await AuthService().init();
      print('Servicio de autenticación inicializado');
    } catch (e) {
      print('Error inicializando autenticación: $e');
    }
  }

  void _login() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
      error = "";
    });

    try {
      print('Intentando login con usuario: ${_userCtrl.text}');
      
      // Validar que los campos no estén vacíos
      if (_userCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
        setState(() {
          error = "Por favor ingresa usuario y contraseña";
        });
        return;
      }
      
      final usuario = await AuthService().login(_userCtrl.text, _passCtrl.text);
      print('Usuario encontrado: $usuario');

      if (usuario != null) {
        print('Login exitoso');
        Navigator.pushReplacementNamed(
          context,
          '/trabajadores',
          arguments: usuario,
        );
      } else {
        print('Login fallido - Usuario: ${_userCtrl.text}, Contraseña ingresada: ${_passCtrl.text}');
        setState(() {
          error = "Usuario o contraseña incorrectos";
        });
      }
    } catch (e) {
      print('Error en login: $e');
      setState(() {
        error = "Error al conectar con el sistema: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _userCtrl,
                decoration: InputDecoration(
                  labelText: "Usuario",
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 48),
                ),
                child: _isLoading 
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text("Ingresando..."),
                      ],
                    )
                  : Text("Ingresar"),
              ),
              if (error.isNotEmpty) ...[
                SizedBox(height: 10),
                Text(error, style: TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
