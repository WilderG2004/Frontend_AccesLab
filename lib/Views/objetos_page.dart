import 'package:flutter/material.dart';

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Objetos - AccesLab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const ObjetosPage(),
    );
  }
}

class ObjetosPage extends StatefulWidget {
  const ObjetosPage({Key? key}) : super(key: key);

  @override
  State<ObjetosPage> createState() => _ObjetosPageState();
}

class _ObjetosPageState extends State<ObjetosPage> {
  // Simular rol del usuario (vendría de tu API Django)
  final String userRole = "Estudiante"; // Cambiar a "Administrador", "Técnico"
  
  String _searchQuery = "";
  String _filterCategoria = "Todas";
  String _filterEstado = "Todos";
  String _filterLaboratorio = "Todos";
  int _filterCantidadMin = 0;
  String _ordenamiento = "nombre";

  // Datos simulados (vendrían de tu API Django)
  final List<Map<String, dynamic>> _objetos = [
    {
      'id': 1,
      'nombre': 'Microscopio óptico Zeiss',
      'codigo': 'OBJ-MIC-101',
      'laboratorio': 'Laboratorio de Biología 101',
      'estado': 'Disponible',
      'cantidad': 5,
      'categoria': 'Equipos',
      'descripcion': 'Microscopio óptico profesional con aumento de 100x a 1000x',
      'imagen': 'https://plus.unsplash.com/premium_photo-1758741334874-57aabddb96ba?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=774',
      'fecha_adquisicion': '2023-01-15',
      'responsable': 'Dra. Ana Jiménez',
      'notas': 'Requiere calibración cada 6 meses. Uso delicado.',
      'historial_prestamos': [
        {'usuario': 'Kate Mendoza', 'fecha_prestamo': '2025-10-20', 'fecha_devolucion': '2025-10-22', 'estado': 'Devuelto'},
        {'usuario': 'Juan Pérez', 'fecha_prestamo': '2025-10-15', 'fecha_devolucion': '2025-10-17', 'estado': 'Devuelto'},
      ],
    },
    {
      'id': 2,
      'nombre': 'Bureta graduada 50ml',
      'codigo': 'OBJ-BUR-203',
      'laboratorio': 'Laboratorio de Química 301',
      'estado': 'Disponible',
      'cantidad': 12,
      'categoria': 'Herramientas',
      'descripcion': 'Bureta de vidrio con precisión de 0.1ml',
      'imagen': 'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=400',
      'fecha_adquisicion': '2022-08-10',
      'responsable': 'Dr. Carlos Méndez',
      'notas': 'Lavar con agua destilada después de cada uso.',
      'historial_prestamos': [],
    },
    {
      'id': 3,
      'nombre': 'Ácido Sulfúrico H2SO4 1L',
      'codigo': 'OBJ-REA-305',
      'laboratorio': 'Laboratorio de Química 301',
      'estado': 'Disponible',
      'cantidad': 3,
      'categoria': 'Reactivos',
      'descripcion': 'Ácido sulfúrico concentrado al 98%',
      'imagen': 'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=400',
      'fecha_adquisicion': '2024-03-20',
      'responsable': 'Dr. Carlos Méndez',
      'notas': '⚠️ PELIGRO: Corrosivo. Usar con protección completa. Almacenar en lugar ventilado.',
      'historial_prestamos': [
        {'usuario': 'María García', 'fecha_prestamo': '2025-10-18', 'fecha_devolucion': null, 'estado': 'En uso'},
      ],
    },
    {
      'id': 4,
      'nombre': 'Computador Dell i7',
      'codigo': 'OBJ-PC-402',
      'laboratorio': 'Laboratorio de Informática 402',
      'estado': 'Mantenimiento',
      'cantidad': 1,
      'categoria': 'Equipos',
      'descripcion': 'PC de escritorio Intel Core i7, 16GB RAM, SSD 512GB',
      'imagen': 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=400',
      'fecha_adquisicion': '2023-06-01',
      'responsable': 'Ing. Pedro Ramírez',
      'notas': 'En reparación por falla en tarjeta gráfica. Fecha estimada de reparación: 2025-11-05',
      'historial_prestamos': [],
    },
    {
      'id': 5,
      'nombre': 'Pipeta automática 10-100µl',
      'codigo': 'OBJ-PIP-107',
      'laboratorio': 'Laboratorio de Biología 101',
      'estado': 'Prestado',
      'cantidad': 0,
      'categoria': 'Herramientas',
      'descripcion': 'Pipeta de volumen variable para laboratorio',
      'imagen': 'https://images.unsplash.com/photo-1582719471137-c3967ffb1c42?w=400',
      'fecha_adquisicion': '2023-09-12',
      'responsable': 'Dra. Ana Jiménez',
      'notas': 'Calibrar antes de cada uso de precisión.',
      'historial_prestamos': [
        {'usuario': 'Pedro Martínez', 'fecha_prestamo': '2025-10-25', 'fecha_devolucion': null, 'estado': 'En uso'},
      ],
    },
    {
      'id': 6,
      'nombre': 'Multímetro digital Fluke',
      'codigo': 'OBJ-MUL-208',
      'laboratorio': 'Laboratorio de Física 205',
      'estado': 'Disponible',
      'cantidad': 8,
      'categoria': 'Equipos',
      'descripcion': 'Multímetro profesional para mediciones eléctricas',
      'imagen': 'https://images.unsplash.com/photo-1564325724739-bae0bd08762c?w=400',
      'fecha_adquisicion': '2024-01-10',
      'responsable': 'Ing. María Torres',
      'notas': 'Verificar baterías antes de usar.',
      'historial_prestamos': [],
    },
    {
      'id': 7,
      'nombre': 'Hidróxido de Sodio NaOH 500g',
      'codigo': 'OBJ-REA-306',
      'laboratorio': 'Laboratorio de Química 301',
      'estado': 'Agotado',
      'cantidad': 0,
      'categoria': 'Reactivos',
      'descripcion': 'Hidróxido de sodio en lentejas',
      'imagen': 'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=400',
      'fecha_adquisicion': '2024-02-15',
      'responsable': 'Dr. Carlos Méndez',
      'notas': '⚠️ Reactivo agotado. En proceso de reposición.',
      'historial_prestamos': [],
    },
    {
      'id': 8,
      'nombre': 'Balanza analítica 0.0001g',
      'codigo': 'OBJ-BAL-104',
      'laboratorio': 'Laboratorio de Química 301',
      'estado': 'Disponible',
      'cantidad': 2,
      'categoria': 'Equipos',
      'descripcion': 'Balanza de precisión para pesaje de sustancias',
      'imagen': 'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=400',
      'fecha_adquisicion': '2023-11-05',
      'responsable': 'Dr. Carlos Méndez',
      'notas': 'Calibrar semanalmente. No mover de su ubicación.',
      'historial_prestamos': [],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ENCABEZADO
            _buildHeader(),
            const SizedBox(height: 24),
            
            // BUSCADOR Y ORDENAMIENTO
            _buildSearchBar(),
            const SizedBox(height: 16),
            
            // FILTROS
            _buildFilters(),
            const SizedBox(height: 24),
            
            // RESULTADOS
            _buildResultsHeader(),
            const SizedBox(height: 16),
            
            // GRID DE OBJETOS
            Expanded(
              child: _buildObjetosGrid(),
            ),
          ],
        ),
      ),
      floatingActionButton: userRole == "Administrador" || userRole == "Técnico"
          ? FloatingActionButton.extended(
              onPressed: () => _showAddObjetoDialog(context),
              backgroundColor: const Color(0xFF4FC3C3),
              icon: const Icon(Icons.add),
              label: const Text('Agregar Objeto'),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF4FC3C3).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.inventory_2,
            color: Color(0xFF4FC3C3),
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Objetos Disponibles',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            Text(
              'Gestiona y consulta los recursos de los laboratorios',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar por nombre o código del objeto...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF4FC3C3)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            value: _ordenamiento,
            underline: const SizedBox(),
            icon: const Icon(Icons.sort),
            items: const [
              DropdownMenuItem(value: 'nombre', child: Text('Ordenar por nombre')),
              DropdownMenuItem(value: 'cantidad', child: Text('Ordenar por cantidad')),
              DropdownMenuItem(value: 'estado', child: Text('Ordenar por estado')),
            ],
            onChanged: (value) {
              setState(() {
                _ordenamiento = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list, color: Color(0xFF4FC3C3)),
              const SizedBox(width: 8),
              const Text(
                'Filtros',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _filterCategoria = "Todas";
                    _filterEstado = "Todos";
                    _filterLaboratorio = "Todos";
                    _filterCantidadMin = 0;
                  });
                },
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Limpiar filtros'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              // Filtro Categoría
              _buildFilterDropdown(
                label: 'Categoría',
                value: _filterCategoria,
                items: ['Todas', 'Equipos', 'Reactivos', 'Herramientas', 'Otros'],
                onChanged: (value) => setState(() => _filterCategoria = value!),
              ),
              
              // Filtro Estado
              _buildFilterDropdown(
                label: 'Estado',
                value: _filterEstado,
                items: ['Todos', 'Disponible', 'Prestado', 'Mantenimiento', 'Agotado'],
                onChanged: (value) => setState(() => _filterEstado = value!),
              ),
              
              // Filtro Laboratorio
              _buildFilterDropdown(
                label: 'Laboratorio',
                value: _filterLaboratorio,
                items: ['Todos', 'Laboratorio de Química 301', 'Laboratorio de Física 205', 'Laboratorio de Biología 101', 'Laboratorio de Informática 402'],
                onChanged: (value) => setState(() => _filterLaboratorio = value!),
              ),
              
              // Filtro Cantidad mínima
              SizedBox(
                width: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cantidad mínima: $_filterCantidadMin',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    Slider(
                      value: _filterCantidadMin.toDouble(),
                      min: 0,
                      max: 20,
                      divisions: 20,
                      activeColor: const Color(0xFF4FC3C3),
                      onChanged: (value) {
                        setState(() {
                          _filterCantidadMin = value.toInt();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: const SizedBox(),
              items: items.map((item) {
                return DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader() {
    final filteredObjetos = _getFilteredObjetos();
    return Row(
      children: [
        Text(
          '${filteredObjetos.length} objeto(s) encontrado(s)',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        const Spacer(),
        // Estadísticas rápidas
        _buildQuickStat('Disponibles', filteredObjetos.where((o) => o['estado'] == 'Disponible').length, Colors.green),
        const SizedBox(width: 16),
        _buildQuickStat('Prestados', filteredObjetos.where((o) => o['estado'] == 'Prestado').length, Colors.orange),
        const SizedBox(width: 16),
        _buildQuickStat('Mantenimiento', filteredObjetos.where((o) => o['estado'] == 'Mantenimiento').length, Colors.blue),
      ],
    );
  }

  Widget _buildQuickStat(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredObjetos() {
    return _objetos.where((obj) {
      final matchesSearch = _searchQuery.isEmpty ||
          obj['nombre'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          obj['codigo'].toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategoria = _filterCategoria == "Todas" || obj['categoria'] == _filterCategoria;
      final matchesEstado = _filterEstado == "Todos" || obj['estado'] == _filterEstado;
      final matchesLaboratorio = _filterLaboratorio == "Todos" || obj['laboratorio'] == _filterLaboratorio;
      final matchesCantidad = obj['cantidad'] >= _filterCantidadMin;
      
      return matchesSearch && matchesCategoria && matchesEstado && matchesLaboratorio && matchesCantidad;
    }).toList();
  }

  Widget _buildObjetosGrid() {
    final filteredObjetos = _getFilteredObjetos();
    
    if (filteredObjetos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No se encontraron objetos',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  _filterCategoria = "Todas";
                  _filterEstado = "Todos";
                  _filterLaboratorio = "Todos";
                  _filterCantidadMin = 0;
                  _searchQuery = "";
                });
              },
              child: const Text('Limpiar búsqueda y filtros'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1400 ? 4 : (constraints.maxWidth > 1000 ? 3 : (constraints.maxWidth > 600 ? 2 : 1));
        
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: filteredObjetos.length,
          itemBuilder: (context, index) {
            return _buildObjetoCard(filteredObjetos[index]);
          },
        );
      },
    );
  }

  Widget _buildObjetoCard(Map<String, dynamic> objeto) {
    Color estadoColor;
    IconData estadoIcon;
    
    switch (objeto['estado']) {
      case 'Disponible':
        estadoColor = Colors.green;
        estadoIcon = Icons.check_circle;
        break;
      case 'Prestado':
        estadoColor = Colors.orange;
        estadoIcon = Icons.loop;
        break;
      case 'Mantenimiento':
        estadoColor = Colors.blue;
        estadoIcon = Icons.build;
        break;
      case 'Agotado':
        estadoColor = Colors.red;
        estadoIcon = Icons.cancel;
        break;
      default:
        estadoColor = Colors.grey;
        estadoIcon = Icons.help;
    }

    IconData categoriaIcon;
    switch (objeto['categoria']) {
      case 'Equipos':
        categoriaIcon = Icons.precision_manufacturing;
        break;
      case 'Reactivos':
        categoriaIcon = Icons.science;
        break;
      case 'Herramientas':
        categoriaIcon = Icons.handyman;
        break;
      default:
        categoriaIcon = Icons.inventory;
    }

    return InkWell(
      onTap: () => _showObjetoDetails(context, objeto),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                image: DecorationImage(
                  image: NetworkImage(objeto['imagen']),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                  // Estado
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: estadoColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(estadoIcon, size: 12, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            objeto['estado'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Categoría
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(categoriaIcon, size: 12, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            objeto['categoria'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Contenido
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nombre
                    Text(
                      objeto['nombre'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      objeto['codigo'],
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Laboratorio
                    Row(
                      children: [
                        Icon(Icons.domain, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            objeto['laboratorio'],
                            style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    
                    const Divider(height: 20),
                    
                    // Cantidad
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.inventory,
                              size: 18,
                              color: objeto['cantidad'] > 0 ? const Color(0xFF4FC3C3) : Colors.red,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Cantidad: ${objeto['cantidad']}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: objeto['cantidad'] > 0 ? const Color(0xFF2C3E50) : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Botón ver detalles
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showObjetoDetails(context, objeto),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4FC3C3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                                                    'Ver detalles',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showObjetoDetails(BuildContext context, Map<String, dynamic> objeto) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título y botón cerrar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        objeto['nombre'],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Imagen
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      objeto['imagen'],
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Info general
                  Text('Código: ${objeto['codigo']}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  Text('Laboratorio: ${objeto['laboratorio']}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  Text('Categoría: ${objeto['categoria']}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  Text('Estado: ${objeto['estado']}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  Text('Cantidad disponible: ${objeto['cantidad']}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  const SizedBox(height: 16),

                  // Descripción
                  const Text(
                    'Descripción:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(objeto['descripcion'], style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 16),

                  // Notas
                  const Text(
                    'Notas:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(objeto['notas'], style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 20),

                  // Historial de préstamos
                  if (objeto['historial_prestamos'].isNotEmpty) ...[
                    const Text(
                      'Historial de préstamos:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      children: objeto['historial_prestamos'].map<Widget>((prestamo) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${prestamo['usuario']}'),
                              Text('${prestamo['estado']}'),
                              Text(prestamo['fecha_prestamo']),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ] else
                    const Text(
                      'Sin historial de préstamos.',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  const SizedBox(height: 24),

                  // Botones según rol
                  if (userRole == "Administrador" || userRole == "Técnico") ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditObjetoDialog(context, objeto);
                          },
                          child: const Text('Editar'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _confirmarEliminarObjeto(context, objeto);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddObjetoDialog(BuildContext context) {
    String nombre = '';
    String codigo = '';
    String laboratorio = '';
    String categoria = 'Equipos';
    int cantidad = 0;
    String estado = 'Disponible';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar nuevo objeto'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  onChanged: (v) => nombre = v,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Código'),
                  onChanged: (v) => codigo = v,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Laboratorio'),
                  onChanged: (v) => laboratorio = v,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Cantidad'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => cantidad = int.tryParse(v) ?? 0,
                ),
                DropdownButtonFormField<String>(
                  value: categoria,
                  items: ['Equipos', 'Reactivos', 'Herramientas']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => categoria = v!,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                ),
                DropdownButtonFormField<String>(
                  value: estado,
                  items: ['Disponible', 'Prestado', 'Mantenimiento', 'Agotado']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => estado = v!,
                  decoration: const InputDecoration(labelText: 'Estado'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _objetos.add({
                    'id': _objetos.length + 1,
                    'nombre': nombre,
                    'codigo': codigo,
                    'laboratorio': laboratorio,
                    'categoria': categoria,
                    'cantidad': cantidad,
                    'estado': estado,
                    'imagen': 'https://via.placeholder.com/300',
                    'descripcion': '',
                    'notas': '',
                    'historial_prestamos': [],
                  });
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3C3)),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _showEditObjetoDialog(BuildContext context, Map<String, dynamic> objeto) {
    // En la práctica, aquí podrías usar controladores de texto
    _showAddObjetoDialog(context); // por simplicidad reutilizamos el formulario
  }

  void _confirmarEliminarObjeto(BuildContext context, Map<String, dynamic> objeto) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar objeto'),
          content: Text('¿Estás seguro de eliminar "${objeto['nombre']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _objetos.remove(objeto);
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }
}
