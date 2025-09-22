import 'package:flutter/material.dart';
import 'dart:io';
import 'bd/database.dart';
import 'nuevo_trabajador.dart';
import 'actualizar.dart';

class TrabajadoresPage extends StatefulWidget {
  final Map<String, dynamic> usuario;

  TrabajadoresPage({required this.usuario});

  @override
  _TrabajadoresPageState createState() => _TrabajadoresPageState();
}

class _TrabajadoresPageState extends State<TrabajadoresPage> {
  int filtro = 0; // 0=todos, 1=activos, 2=inactivos
  List<Map<String, dynamic>> trabajadores = [];

  @override
  void initState() {
    super.initState();
    _cargarTrabajadores();
  }

  Future<void> _cargarTrabajadores() async {
    List<Map<String, dynamic>> data;
    if (filtro == 0) {
      data = await DatabaseHelper.instance.getAll();
    } else {
      data = await DatabaseHelper.instance.getByEstado(filtro == 1 ? 1 : 0);
    }
    setState(() {
      trabajadores = data;
    });
  }

  Future<void> _eliminar(int id) async {
    await DatabaseHelper.instance.delete(id);
    _cargarTrabajadores();
  }

  Future<void> _cambiarEstado(int id, int estado) async {
    await DatabaseHelper.instance.update({'id': id, 'activo': estado});
    _cargarTrabajadores();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Trabajadores"),
          actions: [
            // Foto de perfil en la esquina superior derecha
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) =>
                        ActualizarPerfilPage(usuario: widget.usuario),
                  ),
                ).then((actualizado) {
                  if (actualizado == true) {
                    // Recargar datos si es necesario
                    setState(() {});
                  }
                });
              },
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundImage: widget.usuario['imagen'] != null
                      ? FileImage(File(widget.usuario['imagen']))
                      : AssetImage('assets/user_default.jpg') as ImageProvider,
                ),
              ),
            ),
          ],
          bottom: TabBar(
            onTap: (i) {
              filtro = i;
              _cargarTrabajadores();
            },
            tabs: [
              Tab(text: "Todos"),
              Tab(text: "Activos"),
              Tab(text: "Inactivos"),
            ],
          ),
        ),
        body: ListView.builder(
          itemCount: trabajadores.length,
          itemBuilder: (context, i) {
            final t = trabajadores[i];
            return Card(
              margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ExpansionTile(
                title: Text(t['nombre']),
                children: [
                  ListTile(title: Text("Área: ${t['area'] ?? ''}")),
                  ListTile(title: Text("Teléfono: ${t['telefono'] ?? ''}")),
                  ListTile(title: Text("Correo: ${t['correo'] ?? ''}")),
                  ListTile(
                    title: Text(
                      "Estado: ${t['activo'] == 1 ? 'Activo' : 'Inactivo'}",
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.orange),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (c) => NuevoTrabajadorPage(editData: t),
                            ),
                          ).then((_) => _cargarTrabajadores());
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminar(t['id']),
                      ),
                      IconButton(
                        icon: Icon(
                          t['activo'] == 1 ? Icons.cancel : Icons.check_circle,
                          color: t['activo'] == 1 ? Colors.grey : Colors.green,
                        ),
                        onPressed: () =>
                            _cambiarEstado(t['id'], t['activo'] == 1 ? 0 : 1),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.green,
          child: Icon(Icons.person_add),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => NuevoTrabajadorPage()),
            ).then((_) => _cargarTrabajadores());
          },
        ),
      ),
    );
  }
}
