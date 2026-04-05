import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../providers/venta_provider.dart';
import '../../models/venta.dart';
import '../../utils/app_colors.dart';
import '../ventas/detalle_venta_screen.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  DateTime _focusDia = DateTime.now();
  DateTime? _diaSeleccionado;
  CalendarFormat _formatoCalendario = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _diaSeleccionado = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Cargamos TODAS las ventas para mostrar en el calendario
      context.read<VentaProvider>().cambiarFiltro(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: Consumer<VentaProvider>(
        builder: (context, provider, _) {
          final eventos = provider.eventosCalendario;

          return CustomScrollView(
            slivers: [
              // ── SliverAppBar ──────────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.primario,
                title: const Text(
                  'Calendario',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  // Botón para regresar a hoy
                  IconButton(
                    icon: const Icon(Icons.today, color: Colors.white),
                    tooltip: 'Hoy',
                    onPressed: () {
                      setState(() {
                        _focusDia = DateTime.now();
                        _diaSeleccionado = DateTime.now();
                      });
                    },
                  ),
                ],
              ),

              // ── Calendario ────────────────────────────────────
              SliverToBoxAdapter(
                child: Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TableCalendar<Venta>(
                    locale: 'es_ES',
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusDia,
                    calendarFormat: _formatoCalendario,
                    selectedDayPredicate: (dia) =>
                        isSameDay(_diaSeleccionado, dia),

                    // ── Eventos por día ───────────────────────
                    eventLoader: (dia) {
                      final fechaNorm = DateTime(dia.year, dia.month, dia.day);
                      return eventos[fechaNorm] ?? [];
                    },

                    // ── Al seleccionar un día ─────────────────
                    onDaySelected: (diaSelec, diaFocus) {
                      setState(() {
                        _diaSeleccionado = diaSelec;
                        _focusDia = diaFocus;
                      });

                      // Obtener eventos del día seleccionado
                      final fechaNorm = DateTime(
                        diaSelec.year,
                        diaSelec.month,
                        diaSelec.day,
                      );
                      final ventasDia = eventos[fechaNorm] ?? [];

                      if (ventasDia.isNotEmpty) {
                        _mostrarEventosDia(context, diaSelec, ventasDia);
                      }
                    },

                    onFormatChanged: (formato) {
                      setState(() => _formatoCalendario = formato);
                    },

                    onPageChanged: (focusDia) {
                      setState(() => _focusDia = focusDia);
                    },

                    // ── Estilos del calendario ────────────────
                    calendarStyle: CalendarStyle(
                      // Día de hoy
                      todayDecoration: BoxDecoration(
                        color: AppColors.primario.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: const TextStyle(
                        color: AppColors.primario,
                        fontWeight: FontWeight.bold,
                      ),
                      // Día seleccionado
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.primario,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      // Marcadores de eventos
                      markerDecoration: const BoxDecoration(
                        color: AppColors.acento,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 3,
                      markerSize: 6,
                      markerMargin: const EdgeInsets.symmetric(horizontal: 1),
                    ),

                    // ── Header del calendario ─────────────────
                    headerStyle: HeaderStyle(
                      formatButtonDecoration: BoxDecoration(
                        border: Border.all(color: AppColors.primario),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      formatButtonTextStyle: const TextStyle(
                        color: AppColors.primario,
                        fontSize: 12,
                      ),
                      titleTextStyle: const TextStyle(
                        color: AppColors.primario,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      leftChevronIcon: const Icon(
                        Icons.chevron_left,
                        color: AppColors.primario,
                      ),
                      rightChevronIcon: const Icon(
                        Icons.chevron_right,
                        color: AppColors.primario,
                      ),
                    ),

                    // ── Marcadores personalizados por estatus ──
                    calendarBuilders: CalendarBuilders(
                      markerBuilder: (context, dia, ventas) {
                        if (ventas.isEmpty) return const SizedBox();
                        return _MarkerEstatus(ventas: ventas);
                      },
                    ),
                  ),
                ),
              ),

              // ── Leyenda de colores ────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _LeyendaItem(
                            color: AppColors.enProceso,
                            label: 'En Proceso',
                          ),
                          _LeyendaItem(
                            color: AppColors.primario,
                            label: 'Completado',
                          ),
                          _LeyendaItem(
                            color: AppColors.cancelado,
                            label: 'Cancelado',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Ventas del día seleccionado ───────────────────
              SliverToBoxAdapter(
                child: _VentasDiaSeleccionado(
                  diaSeleccionado: _diaSeleccionado,
                  eventos: eventos,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Modal a pantalla completa con ventas del día ──────────────
  void _mostrarEventosDia(
    BuildContext context,
    DateTime dia,
    List<Venta> ventas,
  ) {
    final fechaFormatter = DateFormat('EEEE dd \'de\' MMMM', 'es');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // Handle
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Título del día
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      const Icon(Icons.event, color: AppColors.primario),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          fechaFormatter.format(dia).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primario,
                          ),
                        ),
                      ),
                      // Contador de ventas
                      Chip(
                        label: Text(
                          '${ventas.length} venta(s)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primario,
                          ),
                        ),
                        backgroundColor: AppColors.primario.withValues(
                          alpha: 0.1,
                        ),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                // Lista de ventas del día
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: ventas.length,
                    itemBuilder: (context, index) {
                      final venta = ventas[index];
                      final color = AppColors.porEstatus(venta.estatus.value);
                      final icono = AppColors.iconoPorEstatus(
                        venta.estatus.value,
                      );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetalleVentaScreen(venta: venta),
                              ),
                            ).then(
                              (_) =>
                                  context.read<VentaProvider>().cargarVentas(),
                            );
                          },
                          leading: CircleAvatar(
                            backgroundColor:
                                venta.estatus == EstatusVenta.completado
                                ? AppColors.primario.withValues(alpha: 0.1)
                                : color.withValues(alpha: 0.15),
                            child: Icon(
                              icono,
                              color: venta.estatus == EstatusVenta.completado
                                  ? AppColors.primario
                                  : color,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            venta.clienteNombre ?? 'Cliente',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(venta.estatus.label),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${venta.total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primario,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Marcadores de estatus por día
// ══════════════════════════════════════════════════════════════════
class _MarkerEstatus extends StatelessWidget {
  final List<Venta> ventas;
  const _MarkerEstatus({required this.ventas});

  @override
  Widget build(BuildContext context) {
    // Agrupamos por estatus para mostrar un punto de cada color
    final Set<String> estatusMostrados = {};
    final List<Widget> puntos = [];

    for (final venta in ventas) {
      if (!estatusMostrados.contains(venta.estatus.value)) {
        estatusMostrados.add(venta.estatus.value);
        Color color;
        switch (venta.estatus) {
          case EstatusVenta.en_proceso:
            color = AppColors.enProceso;
            break;
          case EstatusVenta.completado:
            color = AppColors.primario;
            break;
          case EstatusVenta.cancelado:
            color = AppColors.cancelado;
            break;
        }
        puntos.add(
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: venta.estatus == EstatusVenta.completado
                  ? Border.all(color: Colors.grey.shade300, width: 1)
                  : null,
            ),
          ),
        );
      }
      if (puntos.length >= 3) break;
    }

    return Positioned(bottom: 4, child: Row(children: puntos));
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Leyenda de colores
// ══════════════════════════════════════════════════════════════════
class _LeyendaItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LeyendaItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: color == AppColors.primario
                ? Border.all(color: Colors.grey.shade300)
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Ventas del día seleccionado (bajo el calendario)
// ══════════════════════════════════════════════════════════════════
class _VentasDiaSeleccionado extends StatelessWidget {
  final DateTime? diaSeleccionado;
  final Map<DateTime, List<Venta>> eventos;

  const _VentasDiaSeleccionado({
    required this.diaSeleccionado,
    required this.eventos,
  });

  @override
  Widget build(BuildContext context) {
    if (diaSeleccionado == null) return const SizedBox();

    final fechaNorm = DateTime(
      diaSeleccionado!.year,
      diaSeleccionado!.month,
      diaSeleccionado!.day,
    );
    final ventasDia = eventos[fechaNorm] ?? [];

    if (ventasDia.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Sin entregas este día',
            style: TextStyle(color: Colors.grey[400]),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Entregas del día (${ventasDia.length})',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.primario,
            ),
          ),
          const SizedBox(height: 8),
          ...ventasDia.map(
            (v) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.porEstatus(
                    v.estatus.value,
                  ).withValues(alpha: 0.15),
                  child: Icon(
                    AppColors.iconoPorEstatus(v.estatus.value),
                    size: 16,
                    color: AppColors.porEstatus(v.estatus.value),
                  ),
                ),
                title: Text(
                  v.clienteNombre ?? 'Cliente',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(v.estatus.label),
                trailing: Text(
                  '\$${v.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primario,
                  ),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetalleVentaScreen(venta: v),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
