import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/venta_provider.dart';
import '../../providers/carrito_provider.dart';
import '../../models/venta.dart';
import '../../utils/app_colors.dart';
import 'nueva_venta_screen.dart';
import 'detalle_venta_screen.dart';
import '../../utils/recordatorio_service.dart';

class VentasScreen extends StatefulWidget {
  const VentasScreen({super.key});

  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  // Opciones de filtro: null = todas
  final List<Map<String, dynamic>> _filtros = [
    {'label': 'Todas', 'value': null, 'icon': Icons.list_alt},
    {
      'label': 'En Proceso',
      'value': 'en_proceso',
      'icon': Icons.hourglass_top_rounded,
    },
    {
      'label': 'Completadas',
      'value': 'completado',
      'icon': Icons.check_circle_rounded,
    },
    {'label': 'Canceladas', 'value': 'cancelado', 'icon': Icons.cancel_rounded},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VentaProvider>().cargarVentas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: Consumer<VentaProvider>(
        builder: (context, provider, _) {
          return CustomScrollView(
            slivers: [
              // ── SliverAppBar principal ──────────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                floating: false,
                backgroundColor: AppColors.primario,
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_active_outlined,
                      color: Colors.white,
                    ),
                    tooltip: 'Verificar recordatorios',
                    onPressed: () async {
                      await RecordatorioService.instance.verificarYNotificar();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('🔔 Recordatorios verificados'),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.primario,
                          ),
                        );
                      }
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ventas y Servicios',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '${provider.ventas.length} registros',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primario, AppColors.secundario],
                      ),
                    ),
                  ),
                ),
                // ── Chips de filtro en el AppBar ──────────────────
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(48),
                  child: SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      itemCount: _filtros.length,
                      itemBuilder: (context, index) {
                        final filtro = _filtros[index];
                        final seleccionado =
                            provider.filtroEstatus == filtro['value'];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: seleccionado,
                            label: Text(filtro['label']),
                            avatar: Icon(
                              filtro['icon'] as IconData,
                              size: 16,
                              color: seleccionado
                                  ? AppColors.primario
                                  : Colors.white,
                            ),
                            onSelected: (_) =>
                                provider.cambiarFiltro(filtro['value']),
                            selectedColor: Colors.white,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.2,
                            ),
                            labelStyle: TextStyle(
                              color: seleccionado
                                  ? AppColors.primario
                                  : Colors.white,
                              fontWeight: seleccionado
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            checkmarkColor: AppColors.primario,
                            side: BorderSide.none,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // ── Resumen de estatus (tarjetas pequeñas) ──────────
              SliverToBoxAdapter(
                child: _ResumenEstatus(ventas: provider.ventas),
              ),

              // ── Cargando ────────────────────────────────────────
              if (provider.cargando)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primario),
                  ),
                )
              // ── Lista vacía ─────────────────────────────────────
              else if (provider.ventas.isEmpty)
                const SliverFillRemaining(child: _EmptyState())
              // ── SliverList de ventas ────────────────────────────
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final venta = provider.ventas[index];
                      return _VentaCard(
                        venta: venta,
                        onTap: () => _abrirDetalle(context, venta),
                      );
                    }, childCount: provider.ventas.length),
                  ),
                ),
            ],
          );
        },
      ),

      // ── FAB para nueva venta ────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _nuevaVenta(context),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Nueva Venta'),
        backgroundColor: AppColors.acento,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _nuevaVenta(BuildContext context) {
    // Limpia el carrito antes de iniciar una nueva venta
    context.read<CarritoProvider>().limpiar();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NuevaVentaScreen()),
    ).then((_) => context.read<VentaProvider>().cargarVentas());
  }

  void _abrirDetalle(BuildContext context, Venta venta) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalleVentaScreen(venta: venta)),
    ).then((_) => context.read<VentaProvider>().cargarVentas());
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Resumen de estatus (3 contadores)
// ══════════════════════════════════════════════════════════════════
class _ResumenEstatus extends StatelessWidget {
  final List<Venta> ventas;
  const _ResumenEstatus({required this.ventas});

  @override
  Widget build(BuildContext context) {
    final enProceso = ventas
        .where((v) => v.estatus == EstatusVenta.en_proceso)
        .length;
    final completado = ventas
        .where((v) => v.estatus == EstatusVenta.completado)
        .length;
    final cancelado = ventas
        .where((v) => v.estatus == EstatusVenta.cancelado)
        .length;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _StatCard(
            cantidad: enProceso,
            label: 'En Proceso',
            color: AppColors.enProceso,
            icon: Icons.hourglass_top_rounded,
          ),
          const SizedBox(width: 8),
          _StatCard(
            cantidad: completado,
            label: 'Completadas',
            color: AppColors.primario,
            icon: Icons.check_circle_rounded,
          ),
          const SizedBox(width: 8),
          _StatCard(
            cantidad: cancelado,
            label: 'Canceladas',
            color: AppColors.cancelado,
            icon: Icons.cancel_rounded,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int cantidad;
  final String label;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.cantidad,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              '$cantidad',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Tarjeta de Venta
// ══════════════════════════════════════════════════════════════════
class _VentaCard extends StatelessWidget {
  final Venta venta;
  final VoidCallback onTap;

  const _VentaCard({required this.venta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorEstatus = AppColors.porEstatus(venta.estatus.value);
    final iconoEstatus = AppColors.iconoPorEstatus(venta.estatus.value);
    final fechaFormatter = DateFormat('dd MMM yyyy', 'es');
    final diasRestantes = venta.fechaEntrega.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Fila superior: cliente + estatus ───────────────
              Row(
                children: [
                  // Avatar cliente
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primario.withValues(alpha: 0.1),
                    child: Text(
                      venta.clienteNombre?.isNotEmpty == true
                          ? venta.clienteNombre![0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          venta.clienteNombre ?? 'Cliente desconocido',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Registro: ${fechaFormatter.format(venta.fechaRegistro)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge de estatus
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: venta.estatus == EstatusVenta.completado
                          ? AppColors.primario.withValues(alpha: 0.1)
                          : colorEstatus.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: venta.estatus == EstatusVenta.completado
                            ? AppColors.primario.withValues(alpha: 0.4)
                            : colorEstatus.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          iconoEstatus,
                          size: 12,
                          color: venta.estatus == EstatusVenta.completado
                              ? AppColors.primario
                              : colorEstatus,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          venta.estatus.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: venta.estatus == EstatusVenta.completado
                                ? AppColors.primario
                                : colorEstatus,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 16),

              // ── Fila inferior: entrega + total + días ───────────
              Row(
                children: [
                  // Fecha de entrega
                  Icon(Icons.event, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    'Entrega: ${fechaFormatter.format(venta.fechaEntrega)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const Spacer(),

                  // Total
                  Text(
                    '\$${venta.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primario,
                    ),
                  ),
                ],
              ),

              // ── Indicador de días restantes (solo en proceso) ───
              if (venta.estatus == EstatusVenta.en_proceso) ...[
                const SizedBox(height: 8),
                _DiasRestantesBar(diasRestantes: diasRestantes),
              ],

              // ── Notas (si hay) ──────────────────────────────────
              if (venta.notas != null && venta.notas!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.notes, size: 13, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        venta.notas!,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Barra de días restantes (widget creativo #3)
// ══════════════════════════════════════════════════════════════════
class _DiasRestantesBar extends StatelessWidget {
  final int diasRestantes;
  const _DiasRestantesBar({required this.diasRestantes});

  @override
  Widget build(BuildContext context) {
    // Define color según urgencia
    Color color;
    String mensaje;

    if (diasRestantes < 0) {
      color = AppColors.cancelado;
      mensaje = '¡Vencido hace ${diasRestantes.abs()} día(s)!';
    } else if (diasRestantes == 0) {
      color = Colors.orange;
      mensaje = '¡Entrega HOY!';
    } else if (diasRestantes <= 2) {
      color = Colors.orange;
      mensaje = 'Faltan $diasRestantes día(s)';
    } else {
      color = AppColors.enProceso;
      mensaje = 'Faltan $diasRestantes día(s)';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(
            diasRestantes <= 0 ? Icons.warning_amber_rounded : Icons.schedule,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            mensaje,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Estado vacío
// ══════════════════════════════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Sin ventas registradas',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el botón + para registrar\ntu primera venta',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
