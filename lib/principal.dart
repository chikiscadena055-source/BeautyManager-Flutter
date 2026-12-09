import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String api = 'http://localhost:8080/BeautyManager/api';

const Color rosadoFondo = Color(0xFFFCE4EC);
const Color rosadoPrincipal = Color(0xFFC2185B);
const Color rosadoClaro = Color(0xFFF8BBD0);
const Color rosadoOscuro = Color(0xFF880E4F);

class Principal extends StatelessWidget {
  const Principal({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Beauty Manager',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: rosadoFondo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: rosadoPrincipal,
          primary: rosadoPrincipal,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: rosadoPrincipal,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const PantallaPrincipal(),
    );
  }
}

class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BEAUTY MANAGER')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/imagenes/salon.png',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '¡Bienvenida a Beauty Manager!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: rosadoOscuro,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tu belleza, nuestro compromiso.',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 30),
              const Text(
                'Administra fácilmente tu salón de belleza.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: 220,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rosadoPrincipal,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('COMENZAR'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MenuPrincipal()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuPrincipal extends StatelessWidget {
  const MenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MENÚ PRINCIPAL')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Administración del salón',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: rosadoOscuro,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Selecciona el módulo que deseas consultar',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            tarjetaModulo(
              context,
              'Clientes',
              'Registra y administra tus clientes',
              Icons.people,
              'clientes',
            ),
            tarjetaModulo(
              context,
              'Servicios',
              'Consulta los servicios del salón',
              Icons.content_cut,
              'servicios',
            ),
            tarjetaModulo(
              context,
              'Citas',
              'Administra las citas de tus clientes',
              Icons.calendar_month,
              'citas',
            ),
            tarjetaModulo(
              context,
              'Productos',
              'Controla los productos disponibles',
              Icons.shopping_bag,
              'productos',
            ),
          ],
        ),
      ),
    );
  }

  Widget tarjetaModulo(
    BuildContext context,
    String titulo,
    String descripcion,
    IconData icono,
    String ruta,
  ) {
    return Card(
      color: Colors.white,
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: rosadoClaro,
          child: Icon(icono, color: rosadoOscuro),
        ),
        title: Text(
          titulo,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: rosadoOscuro,
          ),
        ),
        subtitle: Text(descripcion),
        trailing: const Icon(Icons.arrow_forward_ios, color: rosadoPrincipal),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ModuloDatos(titulo: titulo, ruta: ruta),
            ),
          );
        },
      ),
    );
  }
}

class ModuloDatos extends StatefulWidget {
  final String titulo;
  final String ruta;

  const ModuloDatos({super.key, required this.titulo, required this.ruta});

  @override
  State<ModuloDatos> createState() => _ModuloDatosState();
}

class _ModuloDatosState extends State<ModuloDatos> {
  List<Map<String, dynamic>> registros = [];
  bool cargando = true;
  String? error;

  List<String> get campos {
    switch (widget.ruta) {
      case 'clientes':
        return ['nombre', 'cedula', 'direccion', 'celular', 'correo'];
      case 'servicios':
        return ['nombre', 'precio', 'descripcion'];
      case 'productos':
        return ['nombre', 'precio', 'stock'];
      case 'citas':
        return [
          'fecha_hora',
          'estado',
          'id_Cliente',
          'id_Empleado',
          'id_Servicio',
        ];
      default:
        return [];
    }
  }

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final respuesta = await http
          .get(Uri.parse('$api/${widget.ruta}'))
          .timeout(const Duration(seconds: 20));

      if (respuesta.statusCode != 200) {
        throw Exception('Error ${respuesta.statusCode}');
      }

      final dynamic datos = jsonDecode(respuesta.body);
      final List<dynamic> lista = datos is List
          ? datos
          : (datos['datos'] ?? []);

      if (!mounted) return;

      setState(() {
        registros = lista.map((e) => Map<String, dynamic>.from(e)).toList();
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No fue posible cargar la información.';
      });
    }
  }

  Future<void> guardarRegistro(Map<String, dynamic> datos, int? id) async {
    final url = id == null
        ? Uri.parse('$api/${widget.ruta}')
        : Uri.parse('$api/${widget.ruta}/$id');

    final respuesta = id == null
        ? await http.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(datos),
          )
        : await http.put(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(datos),
          );

    if (respuesta.statusCode != 200 && respuesta.statusCode != 201) {
      throw Exception(respuesta.body);
    }
  }

  Future<void> eliminarRegistro(int id) async {
    try {
      final respuesta = await http.delete(Uri.parse('$api/${widget.ruta}/$id'));

      if (respuesta.statusCode == 200 || respuesta.statusCode == 204) {
        mostrarMensaje('Registro eliminado correctamente.');
        await cargarDatos();
      } else {
        throw Exception(respuesta.body);
      }
    } catch (e) {
      mostrarMensaje('No se pudo eliminar el registro.');
    }
  }

  void mostrarMensaje(String mensaje) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> abrirFormulario({Map<String, dynamic>? registro}) async {
    final resultado = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioRegistro(
          titulo: widget.titulo,
          campos: campos,
          registro: registro,
        ),
      ),
    );

    if (!mounted || resultado == null) return;

    try {
      final id = registro == null
          ? null
          : int.tryParse(registro['id'].toString());

      await guardarRegistro(resultado, id);

      if (!mounted) return;

      mostrarMensaje('Registro guardado correctamente.');
      await cargarDatos();
    } catch (e) {
      mostrarMensaje('No se pudo guardar el registro.');
    }
  }

  Future<void> confirmarEliminar(Map<String, dynamic> registro) async {
    final id = int.tryParse(registro['id'].toString());

    if (id == null) {
      mostrarMensaje('No se encontró el identificador.');
      return;
    }

    final confirmar = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmarEliminacion(
          nombre: registro['nombre']?.toString() ?? 'este registro',
        ),
      ),
    );

    if (!mounted || confirmar != true) return;

    await eliminarRegistro(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo.toUpperCase()),
        actions: [
          IconButton(
            tooltip: 'Actualizar lista',
            icon: const Icon(Icons.refresh),
            onPressed: cargarDatos,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Administración de ${widget.titulo}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: rosadoOscuro,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Consulta, registra, actualiza y elimina '
              '${widget.titulo.toLowerCase()}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: rosadoPrincipal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
              onPressed: () => abrirFormulario(),
              icon: const Icon(Icons.add),
              label: Text('Registrar ${widget.titulo}'),
            ),
            const SizedBox(height: 15),
            Expanded(child: construirLista()),
          ],
        ),
      ),
    );
  }

  Widget construirLista() {
    if (cargando) {
      return const Center(
        child: CircularProgressIndicator(color: rosadoPrincipal),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: cargarDatos,
              child: const Text('Intentar nuevamente'),
            ),
          ],
        ),
      );
    }

    if (registros.isEmpty) {
      return const Center(
        child: Text(
          'No hay registros disponibles.',
          style: TextStyle(
            fontSize: 17,
            color: rosadoOscuro,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: registros.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, indice) {
        final registro = registros[indice];

        final nombre =
            registro['nombre'] ??
            registro['fecha_hora'] ??
            'Registro ${registro['id'] ?? ''}';

        return Card(
          color: Colors.white,
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: rosadoOscuro,
                  ),
                ),
                const Divider(),
                ...registro.entries
                    .where((e) => e.key != 'id')
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '${e.key.replaceAll('_', ' ')}: '
                          '${e.value ?? ''}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Actualizar',
                      color: rosadoPrincipal,
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        abrirFormulario(registro: registro);
                      },
                    ),
                    IconButton(
                      tooltip: 'Eliminar',
                      color: Colors.red,
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        confirmarEliminar(registro);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class FormularioRegistro extends StatefulWidget {
  final String titulo;
  final List<String> campos;
  final Map<String, dynamic>? registro;

  const FormularioRegistro({
    super.key,
    required this.titulo,
    required this.campos,
    this.registro,
  });

  @override
  State<FormularioRegistro> createState() => _FormularioRegistroState();
}

class _FormularioRegistroState extends State<FormularioRegistro> {
  final Map<String, TextEditingController> controladores = {};

  List<Map<String, dynamic>> clientes = [];
  List<Map<String, dynamic>> empleados = [];
  List<Map<String, dynamic>> servicios = [];

  String? clienteSeleccionado;
  String? empleadoSeleccionado;
  String? servicioSeleccionado;

  String estadoSeleccionado = 'Pendiente';

  DateTime? fechaSeleccionada;
  TimeOfDay? horaSeleccionada;

  bool cargandoOpciones = false;
  String? errorOpciones;
  String? campoInvalido;

  bool get esCita => widget.campos.contains('fecha_hora');

  @override
  void initState() {
    super.initState();

    for (final campo in widget.campos) {
      controladores[campo] = TextEditingController(
        text: widget.registro == null
            ? ''
            : (widget.registro![campo]?.toString() ?? ''),
      );
    }

    if (esCita) {
      estadoSeleccionado =
          widget.registro?['estado']?.toString() ?? 'Pendiente';

      final fechaTexto = widget.registro?['fecha_hora']?.toString() ?? '';

      if (fechaTexto.isNotEmpty) {
        final fecha = DateTime.tryParse(fechaTexto.replaceFirst(' ', 'T'));

        if (fecha != null) {
          fechaSeleccionada = fecha;
          horaSeleccionada = TimeOfDay.fromDateTime(fecha);
        }
      }

      cargarOpciones();
    }
  }

  @override
  void dispose() {
    for (final controlador in controladores.values) {
      controlador.dispose();
    }
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> consultarLista(String ruta) async {
    final respuesta = await http
        .get(Uri.parse('$api/$ruta'))
        .timeout(const Duration(seconds: 20));

    if (respuesta.statusCode != 200) {
      throw Exception('No se pudo consultar $ruta');
    }

    final dynamic datos = jsonDecode(respuesta.body);

    final List<dynamic> lista = datos is List ? datos : (datos['datos'] ?? []);

    return lista.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> cargarOpciones() async {
    setState(() {
      cargandoOpciones = true;
      errorOpciones = null;
    });

    try {
      final resultados = await Future.wait([
        consultarLista('clientes'),
        consultarLista('empleados'),
        consultarLista('servicios'),
      ]);

      if (!mounted) return;

      setState(() {
        clientes = resultados[0];
        empleados = resultados[1];
        servicios = resultados[2];

        clienteSeleccionado = obtenerIdInicial(
          widget.registro,
          'id_Cliente',
          clientes,
        );

        empleadoSeleccionado = obtenerIdInicial(
          widget.registro,
          'id_Empleado',
          empleados,
        );

        servicioSeleccionado = obtenerIdInicial(
          widget.registro,
          'id_Servicio',
          servicios,
        );

        cargandoOpciones = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargandoOpciones = false;
        errorOpciones =
            'No se pudieron cargar clientes, empleados '
            'o servicios. Verifica que la API esté funcionando.';
      });
    }
  }

  String? obtenerIdInicial(
    Map<String, dynamic>? registro,
    String campo,
    List<Map<String, dynamic>> lista,
  ) {
    if (registro == null) return null;

    final id = registro[campo]?.toString();

    if (id == null) return null;

    for (final elemento in lista) {
      if (obtenerId(elemento, campo) == id) {
        return id;
      }
    }

    return null;
  }

  String obtenerId(Map<String, dynamic> elemento, String campo) {
    final posibles = [campo, 'id', 'id_Cliente', 'id_Empleado', 'id_Servicio'];

    for (final llave in posibles) {
      final valor = elemento[llave];

      if (valor != null) {
        return valor.toString();
      }
    }

    return '';
  }

  String obtenerNombre(Map<String, dynamic> elemento) {
    return (elemento['nombre'] ??
            elemento['nombre_Cliente'] ??
            elemento['nombre_Empleado'] ??
            elemento['nombre_Servicio'] ??
            'Sin nombre')
        .toString();
  }

  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Selecciona la fecha de la cita',
      cancelText: 'CANCELAR',
      confirmText: 'ACEPTAR',
    );

    if (fecha != null) {
      setState(() {
        fechaSeleccionada = fecha;
        campoInvalido = null;
      });
    }
  }

  Future<void> seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: horaSeleccionada ?? TimeOfDay.now(),
      helpText: 'Selecciona la hora de la cita',
      cancelText: 'CANCELAR',
      confirmText: 'ACEPTAR',
    );

    if (hora != null) {
      setState(() {
        horaSeleccionada = hora;
        campoInvalido = null;
      });
    }
  }

  String formatoFechaHora() {
    final fecha = fechaSeleccionada!;
    final hora = horaSeleccionada!;

    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    final horas = hora.hour.toString().padLeft(2, '0');
    final minutos = hora.minute.toString().padLeft(2, '0');

    return '$anio-$mes-$dia $horas:$minutos:00';
  }

  void guardar() {
    if (esCita) {
      if (fechaSeleccionada == null || horaSeleccionada == null) {
        setState(() {
          campoInvalido = 'fecha_hora';
        });
        return;
      }

      if (clienteSeleccionado == null ||
          empleadoSeleccionado == null ||
          servicioSeleccionado == null) {
        setState(() {
          campoInvalido = 'seleccion';
        });
        return;
      }

      final datos = <String, dynamic>{
        'fecha_hora': formatoFechaHora(),
        'estado': estadoSeleccionado,
        'id_Cliente': clienteSeleccionado,
        'id_Empleado': empleadoSeleccionado,
        'id_Servicio': servicioSeleccionado,
      };

      Navigator.pop(context, datos);
      return;
    }

    for (final campo in widget.campos) {
      if (controladores[campo]!.text.trim().isEmpty) {
        setState(() {
          campoInvalido = campo;
        });
        return;
      }
    }

    final datos = <String, dynamic>{};

    for (final campo in widget.campos) {
      datos[campo] = controladores[campo]!.text.trim();
    }

    Navigator.pop(context, datos);
  }

  Widget selector({
    required String etiqueta,
    required List<Map<String, dynamic>> opciones,
    required String? valor,
    required String campoId,
    required ValueChanged<String?> alCambiar,
    required IconData icono,
  }) {
    final valoresDisponibles = opciones
        .map((elemento) => obtenerId(elemento, campoId))
        .where((id) => id.isNotEmpty)
        .toSet();

    final valorActual = valor != null && valoresDisponibles.contains(valor)
        ? valor
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        value: valorActual,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icono, color: rosadoPrincipal),
        ),
        items: opciones
            .map((elemento) {
              final id = obtenerId(elemento, campoId);

              return DropdownMenuItem<String>(
                value: id.isEmpty ? null : id,
                child: Text(
                  obtenerNombre(elemento),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            })
            .where((item) => item.value != null)
            .toList(),
        onChanged: alCambiar,
      ),
    );
  }

  Widget construirFormularioCita() {
    if (cargandoOpciones) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: CircularProgressIndicator(color: rosadoPrincipal)),
      );
    }

    if (errorOpciones != null) {
      return Column(
        children: [
          Text(
            errorOpciones!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: cargarOpciones,
            icon: const Icon(Icons.refresh),
            label: const Text('VOLVER A CARGAR'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Fecha de la cita',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: seleccionarFecha,
          icon: const Icon(Icons.calendar_month),
          label: Text(
            fechaSeleccionada == null
                ? 'Seleccionar fecha'
                : '${fechaSeleccionada!.day.toString().padLeft(2, '0')}/'
                      '${fechaSeleccionada!.month.toString().padLeft(2, '0')}/'
                      '${fechaSeleccionada!.year}',
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Hora de la cita',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: seleccionarHora,
          icon: const Icon(Icons.access_time),
          label: Text(
            horaSeleccionada == null
                ? 'Seleccionar hora'
                : horaSeleccionada!.format(context),
          ),
        ),
        if (campoInvalido == 'fecha_hora')
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Text(
              'Selecciona la fecha y la hora.',
              style: TextStyle(color: Colors.red),
            ),
          ),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(
          value: estadoSeleccionado,
          decoration: const InputDecoration(
            labelText: 'Estado de la cita',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.event_available, color: rosadoPrincipal),
          ),
          items: const [
            DropdownMenuItem(value: 'Pendiente', child: Text('Pendiente')),
            DropdownMenuItem(value: 'Confirmada', child: Text('Confirmada')),
            DropdownMenuItem(value: 'Cancelada', child: Text('Cancelada')),
          ],
          onChanged: (valor) {
            if (valor != null) {
              setState(() {
                estadoSeleccionado = valor;
              });
            }
          },
        ),
        const SizedBox(height: 18),
        selector(
          etiqueta: 'Seleccionar cliente',
          opciones: clientes,
          valor: clienteSeleccionado,
          campoId: 'id_Cliente',
          icono: Icons.person,
          alCambiar: (valor) {
            setState(() {
              clienteSeleccionado = valor;
            });
          },
        ),
        selector(
          etiqueta: 'Seleccionar empleado preferido',
          opciones: empleados,
          valor: empleadoSeleccionado,
          campoId: 'id_Empleado',
          icono: Icons.badge,
          alCambiar: (valor) {
            setState(() {
              empleadoSeleccionado = valor;
            });
          },
        ),
        selector(
          etiqueta: 'Seleccionar servicio',
          opciones: servicios,
          valor: servicioSeleccionado,
          campoId: 'id_Servicio',
          icono: Icons.content_cut,
          alCambiar: (valor) {
            setState(() {
              servicioSeleccionado = valor;
            });
          },
        ),
        if (campoInvalido == 'seleccion')
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Selecciona el cliente, el empleado y el servicio.',
              style: TextStyle(color: Colors.red),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.registro != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editando
              ? 'ACTUALIZAR ${widget.titulo.toUpperCase()}'
              : 'REGISTRAR ${widget.titulo.toUpperCase()}',
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              color: Colors.white,
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      editando
                          ? 'Editar ${widget.titulo}'
                          : 'Nuevo ${widget.titulo}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: rosadoOscuro,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (esCita)
                      construirFormularioCita()
                    else
                      ...widget.campos.map((campo) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: TextField(
                            controller: controladores[campo],
                            keyboardType:
                                campo == 'precio' ||
                                    campo == 'stock' ||
                                    campo.startsWith('id_')
                                ? TextInputType.number
                                : TextInputType.text,
                            decoration: InputDecoration(
                              labelText: campo.replaceAll('_', ' '),
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(
                                Icons.edit_note,
                                color: rosadoPrincipal,
                              ),
                              errorText: campoInvalido == campo
                                  ? 'Este campo es obligatorio'
                                  : null,
                            ),
                            onChanged: (_) {
                              if (campoInvalido == campo) {
                                setState(() {
                                  campoInvalido = null;
                                });
                              }
                            },
                          ),
                        );
                      }),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: rosadoPrincipal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                      onPressed:
                          esCita && (cargandoOpciones || errorOpciones != null)
                          ? null
                          : guardar,
                      icon: const Icon(Icons.save),
                      label: const Text('GUARDAR'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.cancel),
                      label: const Text('CANCELAR'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ConfirmarEliminacion extends StatelessWidget {
  final String nombre;

  const ConfirmarEliminacion({super.key, required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CONFIRMAR ELIMINACIÓN')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber, size: 65, color: rosadoPrincipal),
              const SizedBox(height: 20),
              const Text(
                '¿Deseas eliminar este registro?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(nombre),
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('SÍ, ELIMINAR'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('CANCELAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
