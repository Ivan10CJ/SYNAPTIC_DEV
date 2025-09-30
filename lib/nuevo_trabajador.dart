import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/auth_service.dart';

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
  bool titulado = false;

  // Validación de email
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "El correo es requerido";
    }
    
    // Patrón de validación de email
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return "Ingrese un correo electrónico válido";
    }
    
    return null;
  }

  // Validación de teléfono
  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return "El teléfono es requerido";
    }
    
    // Verificar que solo contenga números
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return "El teléfono solo debe contener números";
    }
    
    // Verificar que tenga exactamente 10 dígitos
    if (value.length != 10) {
      return "El teléfono debe tener exactamente 10 dígitos";
    }
    
    return null;
  }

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
      titulado = (widget.editData!['titulado'] ?? 0) == 1;
    }
  }

  Future<void> _guardar() async {
    if (_formKey.currentState!.validate()) {
      try {
        if (widget.editData == null) {
          await AuthService().insertTrabajador({
            'nombre': _nombreCtrl.text,
            'numero': _numeroCtrl.text,
            'area': _areaCtrl.text,
            'telefono': _telefonoCtrl.text,
            'correo': _correoCtrl.text,
            'titulado': titulado ? 1 : 0,
            'activo': activo ? 1 : 0,
          });
        } else {
          await AuthService().updateTrabajador({
            'id': widget.editData!['id'],
            'nombre': _nombreCtrl.text,
            'numero': _numeroCtrl.text,
            'area': _areaCtrl.text,
            'telefono': _telefonoCtrl.text,
            'correo': _correoCtrl.text,
            'titulado': titulado ? 1 : 0,
            'activo': activo ? 1 : 0,
          });
        }
        
        // Mostrar alert de confirmación
        await _showSuccessDialog();
        
      } catch (e) {
        // Mostrar error si algo falla
        _showErrorDialog(e.toString());
      }
    }
  }

  Future<void> _showSuccessDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.editData == null ? 'Trabajador Agregado' : 'Trabajador Actualizado',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            widget.editData == null 
                ? 'El trabajador se ha agregado exitosamente.'
                : 'La información del trabajador se ha actualizado exitosamente.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar dialog
                Navigator.of(context).pop(); // Volver a la pantalla anterior
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String error) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text('Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Ocurrió un error al guardar el trabajador: $error',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.editData == null ? "Nuevo Trabajador" : "Editar Trabajador",
          style: TextStyle(
            fontSize: MediaQuery.of(context).size.width < 400 ? 16 : 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width < 400 ? 16 : 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(
                  labelText: "Nombre completo",
                  labelStyle: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                ),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              SizedBox(height: MediaQuery.of(context).size.width < 400 ? 12 : 16),
              TextFormField(
                controller: _numeroCtrl,
                decoration: InputDecoration(
                  labelText: "Número de trabajador",
                  labelStyle: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              TextFormField(
                controller: _areaCtrl,
                decoration: InputDecoration(
                  labelText: "Área",
                  labelStyle: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                ),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              TextFormField(
                controller: _telefonoCtrl,
                decoration: InputDecoration(
                  labelText: "Teléfono",
                  labelStyle: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _validatePhone,
              ),
              TextFormField(
                controller: _correoCtrl,
                decoration: InputDecoration(
                  labelText: "Correo",
                  labelStyle: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                ),
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              SizedBox(height: MediaQuery.of(context).size.width < 400 ? 12 : 16),
              SwitchListTile(
                title: Text(
                  "Titulado",
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                subtitle: Text(
                  "¿El trabajador cuenta con título profesional?",
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 12 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                value: titulado,
                onChanged: (v) => setState(() => titulado = v),
                activeColor: Colors.blue[700],
              ),
              SwitchListTile(
                title: Text(
                  "Activo",
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                  ),
                ),
                subtitle: Text(
                  "¿El trabajador está actualmente activo?",
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 12 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                value: activo,
                onChanged: (v) => setState(() => activo = v),
                activeColor: Colors.green[700],
              ),
              SizedBox(height: MediaQuery.of(context).size.width < 400 ? 20 : 24),
              ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 48),
                ),
                child: Text(
                  "Guardar",
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width < 400 ? 14 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
            ],
          ),
        ),
      ),
    );
  }
}
