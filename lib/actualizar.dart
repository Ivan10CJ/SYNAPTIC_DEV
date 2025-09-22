import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'bd/database.dart';

class ActualizarPerfilPage extends StatefulWidget {
  final Map<String, dynamic> usuario;

  ActualizarPerfilPage({required this.usuario});

  @override
  _ActualizarPerfilPageState createState() => _ActualizarPerfilPageState();
}

class _ActualizarPerfilPageState extends State<ActualizarPerfilPage> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _imagen;
  String? _imagenPath;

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
    if (_userCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('El usuario no puede estar vacío')),
      );
      return;
    }

    try {
      // Actualizar usuario en la base de datos
      await DatabaseHelper.instance.updateUser({
        'username': _userCtrl.text,
        'password': _passCtrl.text.isNotEmpty
            ? _passCtrl.text
            : widget.usuario['password'],
        'imagen': _imagenPath,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Perfil actualizado correctamente')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al actualizar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Actualizar Perfil')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _seleccionarImagen,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _imagen != null
                    ? FileImage(_imagen!)
                    : (_imagenPath != null
                          ? FileImage(File(_imagenPath!))
                          : AssetImage('assets/user_default.png')
                                as ImageProvider),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomRight,
                      child: CircleAvatar(
                        radius: 15,
                        child: Icon(Icons.camera_alt, size: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _userCtrl,
              decoration: InputDecoration(
                labelText: "Usuario",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Nueva Contraseña",
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _actualizarPerfil,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                minimumSize: Size(double.infinity, 48),
              ),
              child: Text("Actualizar Perfil"),
            ),
          ],
        ),
      ),
    );
  }
}
