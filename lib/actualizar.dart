import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'services/auth_service.dart';

class ActualizarPerfilPage extends StatefulWidget {
  final Map<String, dynamic> usuario;

  ActualizarPerfilPage({required this.usuario});

  @override
  _ActualizarPerfilPageState createState() => _ActualizarPerfilPageState();
}

class _ActualizarPerfilPageState extends State<ActualizarPerfilPage> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmPassCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _imagen;
  String? _imagenPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _userCtrl.text = widget.usuario['username'];
    _imagenPath = widget.usuario['imagen'];
  }

  Future<void> _seleccionarImagen() async {
    final XFile? imagen = await _picker.pickImage(source: ImageSource.gallery);
    if (imagen != null) {
      setState(() {
        _imagen = File(imagen.path);
        _imagenPath = imagen.path;
      });
    }
  }

  Future<void> _actualizarPerfil() async {
    if (_isLoading) return;

    // Validaciones
    if (_userCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El usuario no puede estar vacío')),
      );
      return;
    }

    // Validar contraseña si se está cambiando
    if (_passCtrl.text.isNotEmpty) {
      if (_passCtrl.text.length < 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La contraseña debe tener al menos 4 caracteres'),
          ),
        );
        return;
      }

      if (_passCtrl.text != _confirmPassCtrl.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Las contraseñas no coinciden')),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Actualizar usuario en la base de datos
      await AuthService().updateUser({
        'username': _userCtrl.text,
        'password': _passCtrl.text.isNotEmpty
            ? _passCtrl.text
            : widget.usuario['password'],
        'imagen': _imagenPath,
      });

      // Devolver el usuario actualizado a la página anterior
      Map<String, dynamic> updatedUser = {
        'id': widget.usuario['id'],
        'username': _userCtrl.text,
        'password': _passCtrl.text.isNotEmpty
            ? _passCtrl.text
            : widget.usuario['password'],
        'imagen': _imagenPath,
      };

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil actualizado correctamente'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updatedUser);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Actualizar Perfil'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _seleccionarImagen,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _imagen != null
                    ? FileImage(_imagen!)
                    : (_imagenPath != null && _imagenPath!.isNotEmpty
                          ? FileImage(File(_imagenPath!))
                          : const AssetImage('assets/user_default.jpg')
                                as ImageProvider),
                child: Stack(
                  children: [
                    if (_imagen == null &&
                        (_imagenPath == null || _imagenPath!.isEmpty))
                      Align(
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.green,
                        child: Icon(
                          Icons.camera_alt,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.width < 400 ? 16 : 20),
            TextField(
              controller: _userCtrl,
              decoration: InputDecoration(
                labelText: "Usuario",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.width < 400 ? 12 : 16),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Nueva Contraseña (opcional)",
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
                hintText: "Dejar vacío para mantener la actual",
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.width < 400 ? 12 : 16),
            TextField(
              controller: _confirmPassCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Confirmar Nueva Contraseña",
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
                hintText: "Solo si cambias la contraseña",
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.width < 400 ? 20 : 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _actualizarPerfil,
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
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text("Actualizando..."),
                      ],
                    )
                  : Text("Actualizar Perfil"),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.1),
          ],
        ),
      ),
    );
  }
}
