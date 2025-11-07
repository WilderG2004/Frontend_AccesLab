import 'package:flutter/material.dart';

void main() {
  runApp(const AccesLabApp());
}

class AccesLabApp extends StatelessWidget {
  const AccesLabApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laboratorios - AccesLab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        fontFamily: 'Roboto',
      ),
      home: const LaboratoriosPage(),
    );
  }
}

class LaboratoriosPage extends StatefulWidget {
  const LaboratoriosPage({Key? key}) : super(key: key);

  @override
  State<LaboratoriosPage> createState() => _LaboratoriosPageState();
}

class _LaboratoriosPageState extends State<LaboratoriosPage> {
  String _searchQuery = "";
  String _filterFacultad = "Todas";
  String _filterTipo = "Todos";
  String _filterDisponibilidad = "Todos";
  int _filterCapacidad = 0;
  String _ordenamiento = "nombre";

  // Datos simulados (vendrían de tu API Django)
  final List<Map<String, dynamic>> _laboratorios = [
    {
      'id': 1,
      'nombre': 'Laboratorio de Química 301',
      'codigo': 'LAB-QUI-301',
      'facultad': 'Ciencias',
      'tipo': 'Química',
      'capacidad': 30,
      'ubicacion': 'Edificio C, Piso 3',
      'estado': 'Disponible',
      'descripcion': 'Laboratorio equipado para prácticas de química general y orgánica',
      'equipamiento': ['Campanas extractoras', 'Buretas', 'Pipetas', 'Balanzas analíticas', 'Microscopios'],
      'responsable': 'Dr. Carlos Méndez',
      'email': 'carlos.mendez@ucc.edu.co',
      'telefono': '320-555-0123',
      'horarios_disponibles': ['08:00-10:00', '10:00-12:00', '14:00-16:00'],
      'horarios_ocupados': ['16:00-18:00'],
      'normas': [
        'Uso obligatorio de bata de laboratorio',
        'No consumir alimentos o bebidas',
        'Reportar cualquier incidente inmediatamente',
      ],
      'imagenes': [
        'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=800',
      ],
    },
    {
      'id': 2,
      'nombre': 'Laboratorio de Física 205',
      'codigo': 'LAB-FIS-205',
      'facultad': 'Ingeniería',
      'tipo': 'Física',
      'capacidad': 25,
      'ubicacion': 'Edificio F, Piso 2',
      'estado': 'Disponible',
      'descripcion': 'Espacio para experimentos de mecánica, óptica y electricidad',
      'equipamiento': ['Péndulos', 'Cronómetros', 'Dinamómetros', 'Prismas', 'Multímetros'],
      'responsable': 'Ing. María Torres',
      'email': 'maria.torres@ucc.edu.co',
      'telefono': '320-555-0124',
      'horarios_disponibles': ['08:00-10:00', '12:00-14:00', '16:00-18:00'],
      'horarios_ocupados': ['10:00-12:00', '14:00-16:00'],
      'normas': [
        'Manipular equipos con cuidado',
        'Reportar cualquier daño',
        'Seguir protocolos de seguridad',
      ],
      'imagenes': [
        'https://images.unsplash.com/photo-1564325724739-bae0bd08762c?w=800',
      ],
    },
    {
      'id': 3,
      'nombre': 'Laboratorio de Biología 101',
      'codigo': 'LAB-BIO-101',
      'facultad': 'Ciencias',
      'tipo': 'Biología',
      'capacidad': 20,
      'ubicacion': 'Edificio B, Piso 1',
      'estado': 'Ocupado',
      'descripcion': 'Laboratorio para estudios de microbiología y biología celular',
      'equipamiento': ['Microscopios ópticos', 'Estufas de cultivo', 'Autoclaves', 'Centrífugas'],
      'responsable': 'Dra. Ana Jiménez',
      'email': 'ana.jimenez@ucc.edu.co',
      'telefono': '320-555-0125',
      'horarios_disponibles': ['14:00-16:00', '16:00-18:00'],
      'horarios_ocupados': ['08:00-10:00', '10:00-12:00'],
      'normas': [
        'Esterilizar todo el material',
        'Desechar residuos biológicos correctamente',
        'Usar guantes y mascarilla',
      ],
      'imagenes': [
        'https://images.unsplash.com/photo-1582719471137-c3967ffb1c42?w=800',
      ],
    },
    {
      'id': 4,
      'nombre': 'Laboratorio de Informática 402',
      'codigo': 'LAB-INF-402',
      'facultad': 'Ingeniería',
      'tipo': 'Informática',
      'capacidad': 40,
      'ubicacion': 'Edificio I, Piso 4',
      'estado': 'Disponible',
      'descripcion': 'Sala con equipos de última generación para desarrollo de software',
      'equipamiento': ['40 Computadores Intel i7', 'Pantallas duales', 'Software especializado', 'Pizarras digitales'],
      'responsable': 'Ing. Pedro Ramírez',
      'email': 'pedro.ramirez@ucc.edu.co',
      'telefono': '320-555-0126',
      'horarios_disponibles': ['08:00-10:00', '10:00-12:00', '14:00-16:00', '16:00-18:00'],
      'horarios_ocupados': [],
      'normas': [
        'No instalar software no autorizado',
        'Guardar trabajos en carpetas designadas',
        'Apagar equipos al finalizar',
      ],
      'imagenes': [
        'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800',
      ],
    },
    {
      'id': 5,
      'nombre': 'Laboratorio de Química 302',
      'codigo': 'LAB-QUI-302',
      'facultad': 'Ciencias',
      'tipo': 'Química',
      'capacidad': 28,
      'ubicacion': 'Edificio C, Piso 3',
      'estado': 'Mantenimiento',
      'descripcion': 'Laboratorio especializado en química analítica',
      'equipamiento': ['Espectrofotómetros', 'Cromatógrafos', 'pH-metros', 'Agitadores magnéticos'],
      'responsable': 'Dr. Luis Vargas',
      'email': 'luis.vargas@ucc.edu.co',
      'telefono': '320-555-0127',
      'horarios_disponibles': [],
      'horarios_ocupados': [],
      'normas': [
        'Uso de equipo de protección personal',
        'Verificar reactivos antes de usar',
        'Registro de uso de equipos',
      ],
      'imagenes': [
        'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=800',
      ],
    },
    {
      'id': 6,
      'nombre': 'Laboratorio de Física 206',
      'codigo': 'LAB-FIS-206',
      'facultad': 'Ingeniería',
      'tipo': 'Física',
      'capacidad': 22,
      'ubicacion': 'Edificio F, Piso 2',
      'estado': 'Disponible',
      'descripcion': 'Laboratorio de física moderna y cuántica',
      'equipamiento': ['Kits de óptica', 'Generadores de ondas', 'Osciloscopios', 'Fuentes de voltaje'],
      'responsable': 'Dr. Roberto Sánchez',
      'email': 'roberto.sanchez@ucc.edu.co',
      'telefono': '320-555-0128',
      'horarios_disponibles': ['08:00-10:00', '14:00-16:00'],
      'horarios_ocupados': ['10:00-12:00'],
      'normas': [
        'Calibrar instrumentos antes de usar',
        'No forzar conexiones',
        'Reportar anomalías',
      ],
      'imagenes': [
        'https://images.unsplash.com/photo-1564325724739-bae0bd08762c?w=800',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(24),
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
            
            // GRID DE LABORATORIOS
            Expanded(
              child: _buildLaboratoriosGrid(),
            ),
          ],
        ),
      ),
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
            Icons.domain,
            color: Color(0xFF4FC3C3),
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laboratorios Disponibles',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            Text(
              'Explora y reserva los espacios de la universidad',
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
              hintText: 'Buscar por nombre o código de laboratorio...',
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
              DropdownMenuItem(value: 'capacidad', child: Text('Ordenar por capacidad')),
              DropdownMenuItem(value: 'disponibilidad', child: Text('Ordenar por disponibilidad')),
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
                    _filterFacultad = "Todas";
                    _filterTipo = "Todos";
                    _filterDisponibilidad = "Todos";
                    _filterCapacidad = 0;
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
              // Filtro Facultad
              _buildFilterDropdown(
                label: 'Facultad',
                value: _filterFacultad,
                items: ['Todas', 'Ciencias', 'Ingeniería', 'Biología'],
                onChanged: (value) => setState(() => _filterFacultad = value!),
              ),
              
              // Filtro Tipo
              _buildFilterDropdown(
                label: 'Tipo',
                value: _filterTipo,
                items: ['Todos', 'Química', 'Física', 'Biología', 'Informática'],
                onChanged: (value) => setState(() => _filterTipo = value!),
              ),
              
              // Filtro Disponibilidad
              _buildFilterDropdown(
                label: 'Disponibilidad',
                value: _filterDisponibilidad,
                items: ['Todos', 'Hoy', 'Mañana', 'Esta semana'],
                onChanged: (value) => setState(() => _filterDisponibilidad = value!),
              ),
              
              // Filtro Capacidad
              SizedBox(
                width: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Capacidad mínima: $_filterCapacidad',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    Slider(
                      value: _filterCapacidad.toDouble(),
                      min: 0,
                      max: 50,
                      divisions: 10,
                      activeColor: const Color(0xFF4FC3C3),
                      onChanged: (value) {
                        setState(() {
                          _filterCapacidad = value.toInt();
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
      width: 180,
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
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader() {
    final filteredLabs = _getFilteredLaboratorios();
    return Row(
      children: [
        Text(
          '${filteredLabs.length} laboratorio(s) encontrado(s)',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getFilteredLaboratorios() {
    return _laboratorios.where((lab) {
      final matchesSearch = _searchQuery.isEmpty ||
          lab['nombre'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          lab['codigo'].toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesFacultad = _filterFacultad == "Todas" || lab['facultad'] == _filterFacultad;
      final matchesTipo = _filterTipo == "Todos" || lab['tipo'] == _filterTipo;
      final matchesCapacidad = lab['capacidad'] >= _filterCapacidad;
      
      return matchesSearch && matchesFacultad && matchesTipo && matchesCapacidad;
    }).toList();
  }

  Widget _buildLaboratoriosGrid() {
    final filteredLabs = _getFilteredLaboratorios();
    
    if (filteredLabs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No se encontraron laboratorios',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  _filterFacultad = "Todas";
                  _filterTipo = "Todos";
                  _filterDisponibilidad = "Todos";
                  _filterCapacidad = 0;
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
        final crossAxisCount = constraints.maxWidth > 1200 ? 3 : (constraints.maxWidth > 800 ? 2 : 1);
        
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.85,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: filteredLabs.length,
          itemBuilder: (context, index) {
            return _buildLabCard(filteredLabs[index]);
          },
        );
      },
    );
  }

  Widget _buildLabCard(Map<String, dynamic> lab) {
    Color estadoColor;
    IconData estadoIcon;
    
    switch (lab['estado']) {
      case 'Disponible':
        estadoColor = Colors.green;
        estadoIcon = Icons.check_circle;
        break;
      case 'Ocupado':
        estadoColor = Colors.red;
        estadoIcon = Icons.cancel;
        break;
      case 'Mantenimiento':
        estadoColor = Colors.orange;
        estadoIcon = Icons.build;
        break;
      default:
        estadoColor = Colors.grey;
        estadoIcon = Icons.help;
    }

    return InkWell(
      onTap: () => _showLabDetails(context, lab),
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
            // Imagen del laboratorio
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                image: DecorationImage(
                  image: NetworkImage(lab['imagenes'][0]),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  // Overlay oscuro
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
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: estadoColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(estadoIcon, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            lab['estado'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Información
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nombre
                    Text(
                      lab['nombre'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lab['codigo'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Ubicación
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            lab['ubicacion'],
                            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Capacidad y tipo
                    Row(
                      children: [
                        Icon(Icons.people, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${lab['capacidad']} personas',
                          style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4FC3C3).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            lab['tipo'],
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4FC3C3),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    
                    // Horarios disponibles
                    if ((lab['horarios_disponibles'] as List).isNotEmpty) ...[
                      const Divider(height: 16),
                      Text(
                        'Horarios disponibles hoy:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: (lab['horarios_disponibles'] as List).take(2).map((horario) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.green.withOpacity(0.3)),
                            ),
                            child: Text(
                              horario,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    
                    const SizedBox(height: 12),
                    
                    // Botón ver detalles
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showLabDetails(context, lab),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4FC3C3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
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

  void _showLabDetails(BuildContext context, Map<String, dynamic> lab) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LabDetailsPage(lab: lab),
      ),
    );
  }
}

// PÁGINA DE DETALLES DEL LABORATORIO
class LabDetailsPage extends StatefulWidget {
  final Map<String, dynamic> lab;

  const LabDetailsPage({Key? key, required this.lab}) : super(key: key);

  @override
  State<LabDetailsPage> createState() => _LabDetailsPageState();
}

class _LabDetailsPageState extends State<LabDetailsPage> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
        title: Text(widget.lab['nombre']),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Galería de imágenes
            _buildImageGallery(),
            
            // Contenido
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Información principal
                  _buildMainInfo(),
                  const SizedBox(height: 24),
                  
                  // Horarios
                  _buildHorariosSection(),
                  const SizedBox(height: 24),

                  // Equipamiento
                  _buildEquipamientoSection(),
                  const SizedBox(height: 24),

                  // Normas
                  _buildNormasSection(),
                  const SizedBox(height: 24),

                  // Botón de contacto con el responsable
                  _buildContactoButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery() {
    final images = widget.lab['imagenes'] as List;
    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                child: Image.network(
                  images[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              );
            },
          ),
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                (index) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == index
                        ? const Color(0xFF4FC3C3)
                        : Colors.white.withOpacity(0.6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainInfo() {
    final lab = widget.lab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lab['nombre'],
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          lab['descripcion'],
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.location_on, size: 16, color: Colors.grey[700]),
            const SizedBox(width: 4),
            Text(
              lab['ubicacion'],
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
            const SizedBox(width: 16),
            Icon(Icons.people, size: 16, color: Colors.grey[700]),
            const SizedBox(width: 4),
            Text(
              '${lab['capacidad']} personas',
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHorariosSection() {
    final horarios = widget.lab['horarios_disponibles'] as List;
    if (horarios.isEmpty) {
      return const Text(
        'No hay horarios disponibles',
        style: TextStyle(fontSize: 13, color: Colors.red),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Horarios disponibles:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: horarios.map((h) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                h,
                style: const TextStyle(fontSize: 12, color: Colors.green),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEquipamientoSection() {
    final equipamiento = widget.lab['equipamiento'] as List;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Equipamiento:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        ...equipamiento.map((e) => Row(
              children: [
                const Icon(Icons.check, size: 14, color: Color(0xFF4FC3C3)),
                const SizedBox(width: 6),
                Text(
                  e,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ],
            )),
      ],
    );
  }

  Widget _buildNormasSection() {
    final normas = widget.lab['normas'] as List;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Normas de uso:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        ...normas.map((n) => Row(
              children: [
                const Icon(Icons.rule, size: 14, color: Colors.orange),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    n,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ),
              ],
            )),
      ],
    );
  }

  Widget _buildContactoButton() {
    final lab = widget.lab;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          // Aquí podrías abrir email o llamar al responsable
        },
        icon: const Icon(Icons.email),
        label: Text('Contactar a ${lab['responsable']}'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2C3C50),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
