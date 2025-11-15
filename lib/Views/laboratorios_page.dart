import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:login/Providers/auth_provider.dart';
import 'package:login/config/api_config.dart';
import 'package:login/models/maestro_model.dart';
import 'package:login/service/maestro_service.dart';

class LaboratoriosPage extends StatefulWidget {
  const LaboratoriosPage({Key? key}) : super(key: key);

  @override
  State<LaboratoriosPage> createState() => _LaboratoriosPageState();
}

class _LaboratoriosPageState extends State<LaboratoriosPage> {
  List<Laboratorio> _laboratorios = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLaboratorios();
  }

  Future<void> _loadLaboratorios() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.accessToken == null) {
      setState(() {
        _errorMessage = 'No hay sesión activa';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/api/maestros/laboratorios/');
      final response = await http.get(
        url,
        headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _laboratorios = data.map((e) => Laboratorio.fromJson(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error al cargar laboratorios: ${response.statusCode}';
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
  // 🔥 CREAR NUEVO LABORATORIO CON HORARIOS
  // ============================================
  Future<void> _crearLaboratorio() async {
    await showDialog(
      context: context,
      builder: (context) => CreateLaboratorioDialog(
        onLaboratorioCreado: _loadLaboratorios,
      ),
    );
  }

  Future<void> _editarLaboratorio(Laboratorio lab) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final TextEditingController nombreController =
        TextEditingController(text: lab.nombreLaboratorio);
    final TextEditingController capacidadController =
        TextEditingController(text: lab.capacidad.toString());
    final TextEditingController ubicacionController =
        TextEditingController(text: lab.ubicacion ?? '');

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Laboratorio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: 'Nombre del laboratorio'),
            ),
            TextField(
              controller: capacidadController,
              decoration: const InputDecoration(labelText: 'Capacidad (número)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: ubicacionController,
              decoration: const InputDecoration(labelText: 'Ubicación'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Guardar cambios'),
            onPressed: () async {
              final url = Uri.parse(
                  '${ApiConfig.baseUrl}/api/maestros/laboratorios/${lab.laboratorioId}/');
              final data = {
                'Nombre_Laboratorio': nombreController.text,
                'Capacidad': int.tryParse(capacidadController.text) ?? 0,
                'Ubicacion': ubicacionController.text,
              };

              final response = await http.patch(
                url,
                headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
                body: jsonEncode(data),
              );

              Navigator.pop(context);

              if (response.statusCode == 200) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Laboratorio actualizado correctamente'),
                  backgroundColor: Colors.blue,
                ));
                _loadLaboratorios();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Error al actualizar: ${response.body}'),
                  backgroundColor: Colors.red,
                ));
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarLaboratorio(int id) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text(
            '¿Seguro que deseas eliminar este laboratorio? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            child: const Text('Eliminar'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final url = Uri.parse('${ApiConfig.baseUrl}/api/maestros/laboratorios/$id/');
    final response = await http.delete(
      url,
      headers: ApiConfig.getAuthHeaders(authProvider.accessToken!),
    );

    if (response.statusCode == 204) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Laboratorio eliminado correctamente'),
        backgroundColor: Colors.green,
      ));
      _loadLaboratorios();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error al eliminar laboratorio: ${response.body}'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Laboratorios'),
        backgroundColor: const Color(0xFF4FC3C3),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4FC3C3),
        onPressed: _crearLaboratorio,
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
                        onPressed: _loadLaboratorios,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4FC3C3),
                        ),
                      ),
                    ],
                  ),
                )
              : _laboratorios.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.science_outlined,
                              size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text(
                            'No hay laboratorios registrados',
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
                      onRefresh: _loadLaboratorios,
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
                              childAspectRatio: 1.4,
                            ),
                            itemCount: _laboratorios.length,
                            itemBuilder: (context, index) {
                              final lab = _laboratorios[index];
                              return InkWell(
                                onTap: () {
                                  // 🔥 Navegar a detalles
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LabDetailsPage(
                                        laboratorio: lab,
                                        onUpdate: _loadLaboratorios,
                                      ),
                                    ),
                                  );
                                },
                                child: Card(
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
                                                Icons.science,
                                                color: Color(0xFF4FC3C3),
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                lab.nombreLaboratorio,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                  color: Color(0xFF2C3E50),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        _buildInfoRow(
                                          Icons.people,
                                          'Capacidad',
                                          '${lab.capacidad} personas',
                                        ),
                                        const SizedBox(height: 8),
                                        _buildInfoRow(
                                          Icons.location_on,
                                          'Ubicación',
                                          lab.ubicacion ?? 'No especificada',
                                        ),
                                        const Spacer(),
                                        const Divider(height: 24),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            OutlinedButton.icon(
                                              onPressed: () =>
                                                  _editarLaboratorio(lab),
                                              icon: const Icon(Icons.edit,
                                                  size: 18),
                                              label: const Text('Editar'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.blue,
                                                side: const BorderSide(
                                                    color: Colors.blue),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            OutlinedButton.icon(
                                              onPressed: () =>
                                                  _eliminarLaboratorio(
                                                      lab.laboratorioId ?? 0),
                                              icon: const Icon(Icons.delete,
                                                  size: 18),
                                              label: const Text('Eliminar'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.red,
                                                side: const BorderSide(
                                                    color: Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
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

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: value),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ============================================
// 🔥 DIÁLOGO PARA CREAR LABORATORIO CON HORARIOS
// ============================================
class CreateLaboratorioDialog extends StatefulWidget {
  final VoidCallback onLaboratorioCreado;

  const CreateLaboratorioDialog({
    Key? key,
    required this.onLaboratorioCreado,
  }) : super(key: key);

  @override
  State<CreateLaboratorioDialog> createState() =>
      _CreateLaboratorioDialogState();
}

class _CreateLaboratorioDialogState extends State<CreateLaboratorioDialog> {
  final _formKey = GlobalKey<FormState>();
  final MaestrosService _maestrosService = MaestrosService();

  final _nombreController = TextEditingController();
  final _capacidadController = TextEditingController();
  final _ubicacionController = TextEditingController();

  bool _isLoading = false;

  // Lista de horarios a crear
  final List<Map<String, dynamic>> _horarios = [];

  @override
  void dispose() {
    _nombreController.dispose();
    _capacidadController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }

  Future<void> _crearLaboratorio() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    setState(() => _isLoading = true);

    try {
      // 1. Crear laboratorio
      final labData = {
        'Nombre_Laboratorio': _nombreController.text.trim(),
        'Capacidad': int.parse(_capacidadController.text.trim()),
        'Ubicacion': _ubicacionController.text.trim(),
      };

      final url = Uri.parse('${ApiConfig.baseUrl}/api/maestros/laboratorios/');
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${authProvider.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(labData),
      );

      if (response.statusCode == 201) {
        final labCreado = Laboratorio.fromJson(jsonDecode(response.body));

        // 2. Crear horarios si hay
        if (_horarios.isNotEmpty) {
          for (var horario in _horarios) {
            await _maestrosService.createHorarioLaboratorio(
              authProvider.accessToken!,
              {
                'Laboratorio_Id': labCreado.laboratorioId,
                'Dia_Semana': horario['dia'],
                'Hora_Inicio': horario['horaInicio'],
                'Hora_Fin': horario['horaFin'],
              },
            );
          }
        }

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Laboratorio creado con ${_horarios.length} horario(s)'),
              backgroundColor: Colors.green,
            ),
          );
          widget.onLaboratorioCreado();
        }
      } else {
        throw Exception('Error al crear laboratorio: ${response.body}');
      }
    } catch (e) {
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

  void _agregarHorario() {
    showDialog(
      context: context,
      builder: (context) => _AddHorarioDialog(
        onHorarioAgregado: (horario) {
          setState(() {
            _horarios.add(horario);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nuevo Laboratorio',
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nombre
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del laboratorio *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? 'Campo requerido' : null,
                      ),
                      const SizedBox(height: 16),

                      // Capacidad
                      TextFormField(
                        controller: _capacidadController,
                        decoration: const InputDecoration(
                          labelText: 'Capacidad *',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value!.isEmpty) return 'Campo requerido';
                          if (int.tryParse(value) == null)
                            return 'Debe ser un número';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Ubicación
                      TextFormField(
                        controller: _ubicacionController,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 🔥 SECCIÓN DE HORARIOS
                      Row(
                        children: [
                          const Text(
                            'Horarios Disponibles',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _agregarHorario,
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar horario'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (_horarios.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text(
                              'Sin horarios configurados',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                        ..._horarios.asMap().entries.map((entry) {
                          final index = entry.key;
                          final horario = entry.value;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.schedule, color: Colors.blue[700]),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '${horario['dia']}: ${horario['horaInicio']} - ${horario['horaFin']}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _horarios.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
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
                    onPressed: _isLoading ? null : _crearLaboratorio,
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
                        : const Text('Crear Laboratorio'),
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
// DIÁLOGO PARA AGREGAR UN HORARIO
// ============================================
class _AddHorarioDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onHorarioAgregado;

  const _AddHorarioDialog({required this.onHorarioAgregado});

  @override
  State<_AddHorarioDialog> createState() => _AddHorarioDialogState();
}

class _AddHorarioDialogState extends State<_AddHorarioDialog> {
  String _diaSeleccionado = 'Lunes';
  TimeOfDay _horaInicio = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _horaFin = const TimeOfDay(hour: 10, minute: 0);

  final List<String> _dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo'
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Horario'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Día
          DropdownButtonFormField<String>(
            value: _diaSeleccionado,
            decoration: const InputDecoration(
              labelText: 'Día',
              border: OutlineInputBorder(),
            ),
            items: _dias.map((dia) {
              return DropdownMenuItem(value: dia, child: Text(dia));
            }).toList(),
            onChanged: (value) {
              setState(() => _diaSeleccionado = value!);
            },
          ),
          const SizedBox(height: 16),

          // Hora inicio
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text('Hora Inicio'),
            subtitle: Text(_horaInicio.format(context)),
            onTap: () async {
              final hora = await showTimePicker(
                context: context,
                initialTime: _horaInicio,
              );
              if (hora != null) {
                setState(() => _horaInicio = hora);
              }
            },
          ),

          // Hora fin
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text('Hora Fin'),
            subtitle: Text(_horaFin.format(context)),
            onTap: () async {
              final hora = await showTimePicker(
                context: context,
                initialTime: _horaFin,
              );
              if (hora != null) {
                setState(() => _horaFin = hora);
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onHorarioAgregado({
              'dia': _diaSeleccionado,
              'horaInicio':
                  '${_horaInicio.hour.toString().padLeft(2, '0')}:${_horaInicio.minute.toString().padLeft(2, '0')}:00',
              'horaFin':
                  '${_horaFin.hour.toString().padLeft(2, '0')}:${_horaFin.minute.toString().padLeft(2, '0')}:00',
            });
            Navigator.pop(context);
          },
          child: const Text('Agregar'),
        ),
      ],
    );
  }
}

// ============================================
// 🔥 PÁGINA DE DETALLES CON HORARIOS
// ============================================
class LabDetailsPage extends StatefulWidget {
  final Laboratorio laboratorio;
  final VoidCallback onUpdate;

  const LabDetailsPage({
    Key? key,
    required this.laboratorio,
    required this.onUpdate,
  }) : super(key: key);

  @override
  State<LabDetailsPage> createState() => _LabDetailsPageState();
}

class _LabDetailsPageState extends State<LabDetailsPage> {
  final MaestrosService _maestrosService = MaestrosService();
  List<HorarioLaboratorio> _horarios = [];
  bool _loadingHorarios = false;
  String? _errorHorarios;

  @override
  void initState() {
    super.initState();
    _loadHorarios();
  }

  Future<void> _loadHorarios() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (widget.laboratorio.laboratorioId == null) return;

    setState(() {
      _loadingHorarios = true;
      _errorHorarios = null;
    });

    try {
      final horarios = await _maestrosService.getHorariosLaboratorio(
        authProvider.accessToken!,
        laboratorioId: widget.laboratorio.laboratorioId!,
      );

      if (mounted) {
        setState(() {
          _horarios = horarios;
          _loadingHorarios = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorHorarios = 'Error al cargar horarios';
          _loadingHorarios = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF4FC3C3),
        foregroundColor: Colors.white,
        title: Text(widget.laboratorio.nombreLaboratorio),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header con gradiente
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4FC3C3), Color(0xFF2C3E50)],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        const Icon(Icons.science, size: 40, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.laboratorio.nombreLaboratorio,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (widget.laboratorio.laboratorioId != null)
                          Text(
                            widget.laboratorio.laboratorioId!.toString(),
                            style:
                                TextStyle(color: Colors.white.withOpacity(0.8)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Contenido
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Info básica
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline, color: Color(0xFF4FC3C3)),
                              SizedBox(width: 8),
                              Text(
                                'Información General',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.people, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text(
                                  'Capacidad: ${widget.laboratorio.capacidad} personas'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text(
                                  'Ubicación: ${widget.laboratorio.ubicacion ?? "No especificada"}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 🔥 HORARIOS
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.schedule, color: Color(0xFF4FC3C3)),
                              SizedBox(width: 8),
                              Text(
                                'Horarios Disponibles',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_loadingHorarios)
                            const Center(
                                child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ))
                          else if (_errorHorarios != null)
                            Text(_errorHorarios!,
                                style: const TextStyle(color: Colors.red))
                          else if (_horarios.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.orange),
                                  SizedBox(width: 8),
                                  Text('No hay horarios configurados'),
                                ],
                              ),
                            )
                          else
                            ..._agruparPorDia().entries.map((entry) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.blue[200]!),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: entry.value.map((h) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green[100],
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              h.rangoHorario,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.green[800],
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<HorarioLaboratorio>> _agruparPorDia() {
    final Map<String, List<HorarioLaboratorio>> agrupados = {};
    for (var h in _horarios) {
      if (!agrupados.containsKey(h.diaSemana)) {
        agrupados[h.diaSemana] = [];
      }
      agrupados[h.diaSemana]!.add(h);
    }
    return agrupados;
  }
}


