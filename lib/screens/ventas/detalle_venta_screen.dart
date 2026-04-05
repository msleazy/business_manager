import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/venta_provider.dart';
import '../../models/venta.dart';
import '../../models/detalle_venta.dart';
import '../../utils/app_colors.dart';

class DetalleVentaScreen extends StatefulWidget {
  final Venta venta;
  const DetalleVentaScreen({super.key, required this.venta});

  @override
  State<DetalleVentaScreen> createState() => _DetalleVentaScreenState();
}

class _DetalleVentaScreenState extends State<DetalleVentaScreen> {
  late Venta _venta;
  final fechaFormatter = DateFormat('dd MMM yyyy', 'es');

  @override
  void initState() {
    super.initState();
    _venta = widget.venta;
    // Carga el detalle de la venta al abrir
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VentaProvider>().cargarDetalle(_venta.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorEstatus = AppColors.porEstatus(_venta.estatus.value);
    final iconoEstatus = AppColors.iconoPorEstatus(_venta.estatus.value);

    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar con color del estatus ─────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: _venta.estatus == EstatusVenta.completado
                ? AppColors.primario
                : colorEstatus,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _venta.estatus == EstatusVenta.completado
                          ? AppColors.primario
                          : colorEstatus,
                      (_venta.estatus == EstatusVenta.completado
                              ? AppColors.primario
                              : colorEstatus)
                          .withValues(alpha: 0.7),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 80, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Cliente
                      Text(
                        _venta.clienteNombre ?? 'Cliente',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Estatus badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(iconoEstatus, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              _venta.estatus.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Botones de cambio de estatus en el AppBar
            actions: [
              if (_venta.estatus == EstatusVenta.en_proceso) ...[
                IconButton(
                  icon: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                  ),
                  tooltip: 'Marcar Completado',
                  onPressed: () => _cambiarEstatus(EstatusVenta.completado),
                ),
                IconButton(
                  icon: const Icon(Icons.cancel_outlined, color: Colors.white),
                  tooltip: 'Cancelar Venta',
                  onPressed: () => _cambiarEstatus(EstatusVenta.cancelado),
                ),
              ],
            ],
          ),

          // ── Info general de la venta ──────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tarjeta de fechas e info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _InfoFila(
                            icono: Icons.calendar_today,
                            label: 'Fecha de registro',
                            valor: fechaFormatter.format(_venta.fechaRegistro),
                          ),
                          const Divider(),
                          _InfoFila(
                            icono: Icons.event_available,
                            label: 'Fecha de entrega',
                            valor: fechaFormatter.format(_venta.fechaEntrega),
                            valorColor: _colorFechaEntrega(),
                          ),
                          if (_venta.notas != null) ...[
                            const Divider(),
                            _InfoFila(
                              icono: Icons.notes,
                              label: 'Notas',
                              valor: _venta.notas!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Detalle de productos ──────────────────────
                  const Text(
                    'Productos',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // ── Lista de productos ────────────────────────────────
          Consumer<VentaProvider>(
            builder: (context, provider, _) {
              final detalles = provider.detalleVentaActual;

              if (detalles.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: AppColors.primario,
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index == detalles.length) {
                      // Total al final de la lista
                      return _TotalCard(total: _venta.total);
                    }
                    return _DetalleItemCard(detalle: detalles[index]);
                  }, childCount: detalles.length + 1),
                ),
              );
            },
          ),

          // ── Botón eliminar venta ──────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: OutlinedButton.icon(
                onPressed: () => _confirmarEliminar(context),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  'Eliminar Venta',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Color de la fecha según urgencia
  Color _colorFechaEntrega() {
    if (_venta.estatus != EstatusVenta.en_proceso) return Colors.black87;
    final dias = _venta.fechaEntrega.difference(DateTime.now()).inDays;
    if (dias < 0) return AppColors.cancelado;
    if (dias <= 2) return Colors.orange;
    return AppColors.enProceso;
  }

  // Cambiar estatus con confirmación
  Future<void> _cambiarEstatus(EstatusVenta nuevoEstatus) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          nuevoEstatus == EstatusVenta.completado
              ? '¿Marcar como completado?'
              : '¿Cancelar esta venta?',
        ),
        content: Text(
          nuevoEstatus == EstatusVenta.completado
              ? 'Se marcará la venta como completada.'
              : 'Se marcará la venta como cancelada. Esta acción es permanente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: nuevoEstatus == EstatusVenta.completado
                  ? AppColors.primario
                  : Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmado == true && context.mounted) {
      final ok = await context.read<VentaProvider>().actualizarEstatus(
        _venta.id!,
        nuevoEstatus.value,
      );
      if (ok) {
        setState(() {
          _venta = _venta.copyWith(estatus: nuevoEstatus);
        });
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                nuevoEstatus == EstatusVenta.completado
                    ? '✅ Venta marcada como completada'
                    : '❌ Venta cancelada',
              ),
              backgroundColor: nuevoEstatus == EstatusVenta.completado
                  ? AppColors.enProceso
                  : Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  // Confirmar eliminación
  void _confirmarEliminar(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('¿Eliminar venta?'),
        content: const Text(
          'Se eliminará esta venta y todos sus productos. '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await context.read<VentaProvider>().eliminar(_venta.id!);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Fila de información
// ══════════════════════════════════════════════════════════════════
class _InfoFila extends StatelessWidget {
  final IconData icono;
  final String label;
  final String valor;
  final Color? valorColor;

  const _InfoFila({
    required this.icono,
    required this.label,
    required this.valor,
    this.valorColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: AppColors.primario),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valorColor ?? Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Tarjeta de ítem del detalle
// ══════════════════════════════════════════════════════════════════
class _DetalleItemCard extends StatelessWidget {
  final DetalleVenta detalle;
  const _DetalleItemCard({required this.detalle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primario.withValues(alpha: 0.1),
          child: const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.primario,
            size: 20,
          ),
        ),
        title: Text(
          detalle.productoNombre ?? 'Producto',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${detalle.cantidad.toInt()} ${detalle.productoUnidad ?? ''} '
          '× \$${detalle.precioUnitario.toStringAsFixed(2)}',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Text(
          '\$${detalle.subtotal.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primario,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Tarjeta de total
// ══════════════════════════════════════════════════════════════════
class _TotalCard extends StatelessWidget {
  final double total;
  const _TotalCard({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primario.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primario.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'TOTAL',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primario,
            ),
          ),
          Text(
            '\$${total.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primario,
            ),
          ),
        ],
      ),
    );
  }
}
