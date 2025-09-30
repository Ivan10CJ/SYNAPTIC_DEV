import 'package:flutter/material.dart';
import 'dart:io';
import 'services/auth_service.dart';
import 'nuevo_trabajador.dart';
import 'actualizar.dart';
import 'widgets/animated_search_bar.dart';
import 'widgets/animated_worker_card.dart';

class TrabajadoresPage extends StatefulWidget {
  final Map<String, dynamic> usuario;

  TrabajadoresPage({required this.usuario});

  @override
  _TrabajadoresPageState createState() => _TrabajadoresPageState();
}

class _TrabajadoresPageState extends State<TrabajadoresPage>
    with TickerProviderStateMixin {
  int filtro = 0; // 0=todos, 1=activos, 2=inactivos
  List<Map<String, dynamic>> trabajadores = [];
  List<Map<String, dynamic>> trabajadoresFiltrados = [];
  String _searchQuery = '';
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  late Map<String, dynamic> _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.usuario;
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    );
    _fabAnimationController.forward();
    _cargarTrabajadores();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _cargarTrabajadores() async {
    List<Map<String, dynamic>> data;
    if (filtro == 0) {
      data = await AuthService().getAllTrabajadores();
    } else {
      data = await AuthService().getTrabajadoresByEstado(filtro == 1 ? 1 : 0);
    }
    setState(() {
      trabajadores = data;
      _filtrarTrabajadores();
    });
  }

  void _filtrarTrabajadores() {
    if (_searchQuery.isEmpty) {
      trabajadoresFiltrados = List.from(trabajadores);
    } else {
      trabajadoresFiltrados = trabajadores.where((trabajador) {
        final nombre = (trabajador['nombre'] ?? '').toString().toLowerCase();
        final area = (trabajador['area'] ?? '').toString().toLowerCase();
        final numero = (trabajador['numero'] ?? '').toString().toLowerCase();
        final telefono = (trabajador['telefono'] ?? '')
            .toString()
            .toLowerCase();
        final correo = (trabajador['correo'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();

        return nombre.contains(query) ||
            area.contains(query) ||
            numero.contains(query) ||
            telefono.contains(query) ||
            correo.contains(query);
      }).toList();
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _filtrarTrabajadores();
    });
  }

  Future<void> _eliminar(int id) async {
    await AuthService().deleteTrabajador(id);
    _cargarTrabajadores();
  }

  Future<void> _cambiarEstado(int id, int estado) async {
    await AuthService().updateTrabajadorEstado(id, estado);
    _cargarTrabajadores();
  }

  Future<void> _exportarExcel() async {
    try {
      final result = await AuthService().exportToExcel();
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al exportar: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _importarExcel() async {
    try {
      final result = await AuthService().importFromExcel();
      if (result.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${result.length} trabajadores importados exitosamente',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _cargarTrabajadores();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al importar: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _descargarPlantilla() async {
    try {
      final result = await AuthService().createExcelTemplate();
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            backgroundColor: Colors.blue,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al descargar plantilla: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _cerrarSesion() async {
    // Mostrar diálogo de confirmación
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await AuthService().logout();

        // Navegar a la página de login y limpiar el stack
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesión cerrada exitosamente'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cerrar sesión: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.green[700],
          title: Text(
            "Gestión de Trabajadores",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: MediaQuery.of(context).size.width < 400 ? 16 : 20,
            ),
          ),
          actions: [
            // Menú de Excel
            PopupMenuButton<String>(
              icon: Icon(Icons.table_chart, color: Colors.green[700]),
              onSelected: (value) {
                switch (value) {
                  case 'export':
                    _exportarExcel();
                    break;
                  case 'import':
                    _importarExcel();
                    break;
                  case 'template':
                    _descargarPlantilla();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(Icons.upload, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Exportar Excel'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'import',
                  child: Row(
                    children: [
                      Icon(Icons.download, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Importar Excel'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'template',
                  child: Row(
                    children: [
                      Icon(Icons.description, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Descargar Plantilla'),
                    ],
                  ),
                ),
              ],
            ),
            // Menú de usuario
            PopupMenuButton<String>(
              icon: CircleAvatar(
                backgroundColor: Colors.green[100],
                backgroundImage:
                    _currentUser['imagen'] != null &&
                        _currentUser['imagen'].isNotEmpty
                    ? FileImage(File(_currentUser['imagen']))
                    : null,
                child:
                    _currentUser['imagen'] == null ||
                        _currentUser['imagen'].isEmpty
                    ? Icon(Icons.person, color: Colors.green[700])
                    : null,
              ),
              onSelected: (value) async {
                switch (value) {
                  case 'profile':
                    final updatedUser = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) =>
                            ActualizarPerfilPage(usuario: _currentUser),
                      ),
                    );

                    if (updatedUser != null) {
                      setState(() {
                        _currentUser = updatedUser;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Perfil actualizado correctamente'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                    break;
                  case 'logout':
                    await _cerrarSesion();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Actualizar Perfil'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Cerrar Sesión'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            indicatorColor: Colors.green[700],
            labelColor: Colors.green[700],
            unselectedLabelColor: Colors.grey[600],
            labelStyle: TextStyle(
              fontSize: MediaQuery.of(context).size.width < 400 ? 12 : 14,
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: MediaQuery.of(context).size.width < 400 ? 12 : 14,
            ),
            onTap: (i) {
              setState(() {
                filtro = i;
              });
              _cargarTrabajadores();
            },
            tabs: const [
              Tab(text: "Todos"),
              Tab(text: "Activos"),
              Tab(text: "Inactivos"),
            ],
          ),
        ),
        body: Column(
          children: [
            // Barra de búsqueda
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: AnimatedSearchBar(
                hintText: "Buscar trabajadores...",
                onChanged: _onSearchChanged,
                onClear: () {
                  setState(() {
                    _searchQuery = '';
                    _filtrarTrabajadores();
                  });
                },
              ),
            ),
            // Contador de resultados
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[100],
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${trabajadoresFiltrados.length} trabajador(es) encontrado(s)',
                    style: TextStyle(
                      color: Colors.grey[600], 
                      fontSize: MediaQuery.of(context).size.width < 400 ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ),
            // Lista de trabajadores
            Expanded(
              child: trabajadoresFiltrados.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: trabajadoresFiltrados.length,
                      itemBuilder: (context, i) {
                        final t = trabajadoresFiltrados[i];
                        return AnimatedWorkerCard(
                          trabajador: t,
                          index: i,
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (c) =>
                                    NuevoTrabajadorPage(editData: t),
                              ),
                            ).then((_) => _cargarTrabajadores());
                          },
                          onDelete: () => _showDeleteDialog(t),
                          onToggleStatus: () =>
                              _cambiarEstado(t['id'], t['activo'] == 1 ? 0 : 1),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: ScaleTransition(
          scale: _fabAnimation,
          child: FloatingActionButton.extended(
            backgroundColor: Colors.green[700],
            foregroundColor: Colors.white,
            icon: const Icon(Icons.person_add),
            label: const Text('Agregar'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (c) => NuevoTrabajadorPage()),
              ).then((_) => _cargarTrabajadores());
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty
                ? 'No hay trabajadores'
                : 'No se encontraron resultados',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Agrega tu primer trabajador usando el botón +'
                : 'Intenta con otros términos de búsqueda',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(Map<String, dynamic> trabajador) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de que quieres eliminar a ${trabajador['nombre']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _eliminar(trabajador['id']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
