import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'bd/database.dart';

class NuevoTrabajadorPage extends StatefulWidget {
  final Map<String, dynamic>? editData;
  NuevoTrabajadorPage({this.editData});

  @override
  _NuevoTrabajadorPageState createState() => _NuevoTrabajadorPageState();
}

class _NuevoTrabajadorPageState extends State<NuevoTrabajadorPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _nombreCtrl = TextEditingController();
  TextEditingController _numeroCtrl = TextEditingController();
  TextEditingController _areaCtrl = TextEditingController();
  TextEditingController _telefonoCtrl = TextEditingController();
  TextEditingController _correoCtrl = TextEditingController();

  bool activo = true;

  @override
  void initState() {
    super.initState();
    if (widget.editData != null) {
      _nombreCtrl.text = widget.editData!['nombre'];
      _numeroCtrl.text = widget.editData!['numero'];
      _areaCtrl.text = widget.editData!['area'];
      _telefonoCtrl.text = widget.editData!['telefono'];
      _correoCtrl.text = widget.editData!['correo'];
      activo = widget.editData!['activo'] == 1;
    }
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate()) {
      if (widget.editData == null) {
        await DatabaseHelper.instance.insert({
          'nombre': _nombreCtrl.text,
          'numero': _numeroCtrl.text,
          'area': _areaCtrl.text,
          'telefono': _telefonoCtrl.text,
          'correo': _correoCtrl.text,
          'activo': activo ? 1 : 0,
        });
      } else {
        await DatabaseHelper.instance.update({
          'id': widget.editData!['id'],
          'nombre': _nombreCtrl.text,
          'numero': _numeroCtrl.text,
          'area': _areaCtrl.text,
          'telefono': _telefonoCtrl.text,
          'correo': _correoCtrl.text,
          'activo': activo ? 1 : 0,
        });
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editData == null ? "Nuevo Trabajador" : "Editar Trabajador",
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(labelText: "Nombre completo"),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _numeroCtrl,
                decoration: InputDecoration(labelText: "Numero de trabajador"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              TextFormField(
                controller: _areaCtrl,
                decoration: InputDecoration(labelText: "Area"),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              TextFormField(
                controller: _telefonoCtrl,
                decoration: InputDecoration(labelText: "Teléfono"),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              TextFormField(
                controller: _correoCtrl,
                decoration: InputDecoration(labelText: "Correo"),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              SwitchListTile(
                title: Text("Activo"),
                value: activo,
                onChanged: (v) => setState(() => activo = v),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  minimumSize: Size(double.infinity, 48),
                ),
                child: Text("Guardar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
