import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:login/Providers/auth_provider.dart';
import 'package:login/config/api_config.dart';
import 'package:login/models/maestro_model.dart';
import 'package:login/service/maestro_service.dart';

class ObjetosPage extends StatefulWidget {
  const ObjetosPage({Key? key}) : super(key: key);

  @override
  State<ObjetosPage> createState() => _ObjetosPageState();
}

class _ObjetosPageState extends State<ObjetosPage> {
  final MaestrosService _maestrosService = MaestrosService();
  
  List<Objeto> _objetos = [];
  List<Categoria> _categorias = [];
  bool _isLoading = false;
  bool _loadingCategorias = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategorias();
    _loadObjetos();
  }

  // ============================================
  // CARGAR CATEGORÍAS
  // ============================================
  Future<void> _loadCategorias() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.accessToken == null) return;

    setState(() => _loadingCategorias = true);

    try {
      final categorias = await _maestrosService.getCategorias(
        authProvider.accessToken!,
      );

      setState(() {
        _categorias = categorias;
        _loadingCategorias = false;
      });
    } catch (e) {
      setState(() {
        _loadingCategorias = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar categorías: ${e.toString()}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // ============================================
  // CARGAR OBJETOS
  // ============================================
  Future<void> _loadObjetos() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.accessToken == null) {
      setState(() => _errorMessage = 'No hay sesión activa');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/api/maestros/objetos/');
      final response = await http.get(
        url,
        headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _objetos = data.map((e) => Objeto.fromJson(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error al cargar objetos: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al conectar con el servidor: $e';
        _isLoading = false;
      });
    }
  }

  // ============================================
  // CREAR OBJETO CON CATEGORÍA
  // ============================================
  Future<void> _crearObjeto() async {
    await showDialog(
      context: context,
      builder: (context) => CreateObjetoDialog(
        categorias: _categorias,
        onObjetoCreado: () {
          _loadObjetos();
          _loadCategorias(); // Recargar categorías por si se creó una nueva
        },
      ),
    );
  }

  // ============================================
  // EDITAR OBJETO
  // ============================================
  Future<void> _editarObjeto(Objeto obj) async {
    await showDialog(
      context: context,
      builder: (context) => EditObjetoDialog(
        objeto: obj,
        categorias: _categorias,
        onObjetoEditado: () {
          _loadObjetos();
          _loadCategorias(); // Recargar categorías por si se creó una nueva
        },
      ),
    );
  }

  // ============================================
  // ELIMINAR OBJETO
  // ============================================
  Future<void> _eliminarObjeto(int id) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Seguro que deseas eliminar este objeto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final url = Uri.parse('${ApiConfig.baseUrl}/api/maestros/objetos/$id/');
    final response = await http.delete(
      url,
      headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
    );

    if (response.statusCode == 204) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Objeto eliminado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
      _loadObjetos();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al eliminar: ${response.body}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================
  // INTERFAZ MEJORADA
  // ============================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Objetos'),
        backgroundColor: const Color(0xFF4FC3C3),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4FC3C3),
        onPressed: _crearObjeto,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red[700]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadObjetos,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4FC3C3),
                        ),
                      ),
                    ],
                  ),
                )
              : _objetos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text(
                            'No hay objetos registrados',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Presiona el botón + para crear uno',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadObjetos,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = 2;
                          if (constraints.maxWidth > 1200) {
                            crossAxisCount = 3;
                          } else if (constraints.maxWidth < 600) {
                            crossAxisCount = 1;
                          }

                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.3,
                            ),
                            itemCount: _objetos.length,
                            itemBuilder: (context, index) {
                              final obj = _objetos[index];
                              return Card(
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Título con ícono
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF4FC3C3)
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.inventory_2,
                                              color: Color(0xFF4FC3C3),
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              obj.nombreObjeto,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Color(0xFF2C3E50),
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),

                                      // Stock
                                      Row(
                                        children: [
                                          Icon(Icons.shopping_cart,
                                              size: 16, color: Colors.grey[600]),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Stock: ${obj.cantStock ?? 0}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[700],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 8),

                                      // Categoría
                                      if (obj.categoria != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.purple[50],
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            obj.categoria!.nombreCategoria,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.purple[700],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),

                                      const SizedBox(height: 8),

                                      // Descripción
                                      if (obj.descripcion != null &&
                                          obj.descripcion!.isNotEmpty)
                                        Text(
                                          obj.descripcion!,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),

                                      const Spacer(),

                                      const Divider(height: 20),

                                      // Botones
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                _editarObjeto(obj),
                                            icon: const Icon(Icons.edit,
                                                size: 16),
                                            label: const Text('Editar'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.blue,
                                              side: const BorderSide(
                                                  color: Colors.blue),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 8,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                _eliminarObjeto(obj.objetoId),
                                            icon: const Icon(Icons.delete,
                                                size: 16),
                                            label: const Text('Eliminar'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.red,
                                              side: const BorderSide(
                                                  color: Colors.red),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 8,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}

// ============================================
// DIÁLOGO PARA CREAR OBJETO (MEJORADO CON CREACIÓN DE CATEGORÍA)
// ============================================
class CreateObjetoDialog extends StatefulWidget {
  final List<Categoria> categorias;
  final VoidCallback onObjetoCreado;

  const CreateObjetoDialog({
    Key? key,
    required this.categorias,
    required this.onObjetoCreado,
  }) : super(key: key);

  @override
  State<CreateObjetoDialog> createState() => _CreateObjetoDialogState();
}

class _CreateObjetoDialogState extends State<CreateObjetoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _stockController = TextEditingController();
  final _imagenUrlController = TextEditingController();
  final _nuevaCategoriaController = TextEditingController();

  // 🔥 NUEVA LÓGICA: Modo de selección de categoría
  String _modoCategoria = 'existente'; // 'existente' o 'nueva'
  int? _categoriaSeleccionada;
  
  bool _activo = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _stockController.dispose();
    _imagenUrlController.dispose();
    _nuevaCategoriaController.dispose();
    super.dispose();
  }

  Future<void> _crearObjeto() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar categoría según el modo
    if (_modoCategoria == 'existente' && _categoriaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una categoría'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_modoCategoria == 'nueva' && _nuevaCategoriaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor escribe el nombre de la nueva categoría'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    setState(() => _isLoading = true);

    try {
      // 🔥 NUEVA LÓGICA: Decidir entre categoria_id o categoria_nombre
      final Map<String, dynamic> data = {
        'Nombre_Objetos': _nombreController.text.trim(),
        'Descripcion': _descripcionController.text.trim(),
        'Cant_Stock': int.parse(_stockController.text.trim()),
        'Imagen_Url': _imagenUrlController.text.trim().isEmpty
            ? null
            : _imagenUrlController.text.trim(),
        'Activo': _activo,
      };

      // Agregar categoría según el modo
      if (_modoCategoria == 'existente') {
        data['categoria_id'] = _categoriaSeleccionada;
      } else {
        data['categoria_nombre'] = _nuevaCategoriaController.text.trim();
      }

      print('🔧 Enviando datos: $data');

      final url = Uri.parse('${ApiConfig.baseUrl}/api/maestros/objetos/');
      final response = await http.post(
        url,
        headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
        body: jsonEncode(data),
      );

      print('📥 Respuesta: ${response.statusCode} - ${response.body}');

      if (mounted) {
        Navigator.pop(context);

        if (response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _modoCategoria == 'nueva' 
                  ? 'Objeto y categoría creados correctamente' 
                  : 'Objeto creado correctamente'
              ),
              backgroundColor: Colors.green,
            ),
          );
          widget.onObjetoCreado();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al crear: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 750),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nuevo Objeto',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Nombre
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del objeto *',
                          prefixIcon: Icon(Icons.inventory_2),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),

                      // 🔥 NUEVA SECCIÓN: Selector de modo de categoría
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Categoría *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            // Botones de radio para elegir modo
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('Seleccionar existente'),
                                    value: 'existente',
                                    groupValue: _modoCategoria,
                                    onChanged: (value) {
                                      setState(() {
                                        _modoCategoria = value!;
                                        _nuevaCategoriaController.clear();
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('Crear nueva'),
                                    value: 'nueva',
                                    groupValue: _modoCategoria,
                                    onChanged: (value) {
                                      setState(() {
                                        _modoCategoria = value!;
                                        _categoriaSeleccionada = null;
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 12),
                            
                            // Mostrar dropdown o textfield según el modo
                            if (_modoCategoria == 'existente')
                              DropdownButtonFormField<int>(
                                value: _categoriaSeleccionada,
                                decoration: const InputDecoration(
                                  labelText: 'Selecciona una categoría',
                                  prefixIcon: Icon(Icons.category),
                                  border: OutlineInputBorder(),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                                items: widget.categorias.map((cat) {
                                  return DropdownMenuItem<int>(
                                    value: cat.categoriaId,
                                    child: Text(cat.nombreCategoria),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() => _categoriaSeleccionada = value);
                                },
                              )
                            else
                              TextFormField(
                                controller: _nuevaCategoriaController,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre de la nueva categoría',
                                  prefixIcon: Icon(Icons.add_circle_outline),
                                  border: OutlineInputBorder(),
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: 'Ej: Herramientas',
                                ),
                                validator: _modoCategoria == 'nueva'
                                    ? (value) =>
                                        value!.isEmpty ? 'Campo requerido' : null
                                    : null,
                              ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),

                      // Stock
                      TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad en stock *',
                          prefixIcon: Icon(Icons.shopping_cart),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value!.isEmpty) return 'Campo requerido';
                          if (int.tryParse(value) == null) {
                            return 'Debe ser un número';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Descripción
                      TextFormField(
                        controller: _descripcionController,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          prefixIcon: Icon(Icons.description),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // URL de imagen
                      TextFormField(
                        controller: _imagenUrlController,
                        decoration: const InputDecoration(
                          labelText: 'URL de imagen (opcional)',
                          prefixIcon: Icon(Icons.image),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Switch Activo
                      SwitchListTile(
                        title: const Text('Objeto activo'),
                        subtitle: const Text(
                            'Desactiva si no quieres que esté disponible'),
                        value: _activo,
                        activeColor: const Color(0xFF4FC3C3),
                        onChanged: (value) {
                          setState(() => _activo = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Botones
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _crearObjeto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FC3C3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Crear Objeto'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================
// DIÁLOGO PARA EDITAR OBJETO (MEJORADO CON CREACIÓN DE CATEGORÍA)
// ============================================
class EditObjetoDialog extends StatefulWidget {
  final Objeto objeto;
  final List<Categoria> categorias;
  final VoidCallback onObjetoEditado;

  const EditObjetoDialog({
    Key? key,
    required this.objeto,
    required this.categorias,
    required this.onObjetoEditado,
  }) : super(key: key);

  @override
  State<EditObjetoDialog> createState() => _EditObjetoDialogState();
}

class _EditObjetoDialogState extends State<EditObjetoDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;
  late TextEditingController _stockController;
  late TextEditingController _imagenUrlController;
  final _nuevaCategoriaController = TextEditingController();

  // 🔥 NUEVA LÓGICA: Modo de selección de categoría
  String _modoCategoria = 'existente';
  late int? _categoriaSeleccionada;
  late bool _activo;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.objeto.nombreObjeto);
    _descripcionController =
        TextEditingController(text: widget.objeto.descripcion ?? '');
    _stockController =
        TextEditingController(text: widget.objeto.cantStock?.toString() ?? '0');
    _imagenUrlController =
        TextEditingController(text: widget.objeto.imagenUrl ?? '');
    _categoriaSeleccionada = widget.objeto.categoriaId;
    _activo = widget.objeto.activo ?? true;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _stockController.dispose();
    _imagenUrlController.dispose();
    _nuevaCategoriaController.dispose();
    super.dispose();
  }

  Future<void> _editarObjeto() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar categoría según el modo
    if (_modoCategoria == 'existente' && _categoriaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una categoría'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_modoCategoria == 'nueva' && _nuevaCategoriaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor escribe el nombre de la nueva categoría'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    setState(() => _isLoading = true);

    try {
      // 🔥 NUEVA LÓGICA: Decidir entre categoria_id o categoria_nombre
      final Map<String, dynamic> data = {
        'Nombre_Objetos': _nombreController.text.trim(),
        'Descripcion': _descripcionController.text.trim(),
        'Cant_Stock': int.parse(_stockController.text.trim()),
        'Imagen_Url': _imagenUrlController.text.trim().isEmpty
            ? null
            : _imagenUrlController.text.trim(),
        'Activo': _activo,
      };

      // Agregar categoría según el modo
      if (_modoCategoria == 'existente') {
        data['categoria_id'] = _categoriaSeleccionada;
      } else {
        data['categoria_nombre'] = _nuevaCategoriaController.text.trim();
      }

      print('🔧 Enviando datos: $data');

      final url = Uri.parse(
          '${ApiConfig.baseUrl}/api/maestros/objetos/${widget.objeto.objetoId}/');
      final response = await http.patch(
        url,
        headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
        body: jsonEncode(data),
      );

      print('📥 Respuesta: ${response.statusCode} - ${response.body}');

      if (mounted) {
        Navigator.pop(context);

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _modoCategoria == 'nueva' 
                  ? 'Objeto actualizado y categoría creada' 
                  : 'Objeto actualizado correctamente'
              ),
              backgroundColor: Colors.blue,
            ),
          );
          widget.onObjetoEditado();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al actualizar: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 750),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Editar Objeto',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del objeto *',
                          prefixIcon: Icon(Icons.inventory_2),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),

                      // 🔥 NUEVA SECCIÓN: Selector de modo de categoría
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Categoría *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('Seleccionar existente'),
                                    value: 'existente',
                                    groupValue: _modoCategoria,
                                    onChanged: (value) {
                                      setState(() {
                                        _modoCategoria = value!;
                                        _nuevaCategoriaController.clear();
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<String>(
                                    title: const Text('Crear nueva'),
                                    value: 'nueva',
                                    groupValue: _modoCategoria,
                                    onChanged: (value) {
                                      setState(() {
                                        _modoCategoria = value!;
                                        _categoriaSeleccionada = null;
                                      });
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 12),
                            
                            if (_modoCategoria == 'existente')
                              DropdownButtonFormField<int>(
                                value: _categoriaSeleccionada,
                                decoration: const InputDecoration(
                                  labelText: 'Selecciona una categoría',
                                  prefixIcon: Icon(Icons.category),
                                  border: OutlineInputBorder(),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                                items: widget.categorias.map((cat) {
                                  return DropdownMenuItem<int>(
                                    value: cat.categoriaId,
                                    child: Text(cat.nombreCategoria),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() => _categoriaSeleccionada = value);
                                },
                              )
                            else
                              TextFormField(
                                controller: _nuevaCategoriaController,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre de la nueva categoría',
                                  prefixIcon: Icon(Icons.add_circle_outline),
                                  border: OutlineInputBorder(),
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: 'Ej: Herramientas',
                                ),
                                validator: _modoCategoria == 'nueva'
                                    ? (value) =>
                                        value!.isEmpty ? 'Campo requerido' : null
                                    : null,
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad en stock *',
                          prefixIcon: Icon(Icons.shopping_cart),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value!.isEmpty) return 'Campo requerido';
                          if (int.tryParse(value) == null) {
                            return 'Debe ser un número';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descripcionController,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          prefixIcon: Icon(Icons.description),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _imagenUrlController,
                        decoration: const InputDecoration(
                          labelText: 'URL de imagen (opcional)',
                          prefixIcon: Icon(Icons.image),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      SwitchListTile(
                        title: const Text('Objeto activo'),
                        subtitle: const Text(
                            'Desactiva si no quieres que esté disponible'),
                        value: _activo,
                        activeColor: const Color(0xFF4FC3C3),
                        onChanged: (value) {
                          setState(() => _activo = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _editarObjeto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Guardar Cambios'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}