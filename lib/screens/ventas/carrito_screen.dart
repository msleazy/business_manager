import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/carrito_provider.dart';
import '../../utils/app_colors.dart';

class CarritoScreen extends StatelessWidget {
  const CarritoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        title: const Text('Mi Carrito'),
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        actions: [
          // Botón para vaciar el carrito
          Consumer<CarritoProvider>(
            builder: (context, carrito, _) {
              if (carrito.totalItems == 0) return const SizedBox();
              return TextButton.icon(
                onPressed: () => _confirmarVaciar(context),
                icon: const Icon(Icons.delete_sweep, color: Colors.white),
                label: const Text(
                  'Vaciar',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<CarritoProvider>(
        builder: (context, carrito, _) {
          // ── Carrito vacío ─────────────────────────────────────────
          if (carrito.totalItems == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tu carrito está vacío',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Regresa y agrega productos',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Volver'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primario,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // ── Lista de ítems ──────────────────────────────────
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: carrito.items.length,
                  itemBuilder: (context, index) {
                    final item = carrito.items[index];
                    return _CarritoItemCard(item: item);
                  },
                ),
              ),

              // ── Resumen total ───────────────────────────────────
              _ResumenTotal(carrito: carrito),
            ],
          );
        },
      ),
    );
  }

  void _confirmarVaciar(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('¿Vaciar carrito?'),
        content: const Text('Se eliminarán todos los productos agregados.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<CarritoProvider>().limpiar();
              Navigator.pop(context); // cierra dialog
              Navigator.pop(context); // regresa a nueva venta
            },
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Tarjeta de ítem en carrito
// ══════════════════════════════════════════════════════════════════
class _CarritoItemCard extends StatelessWidget {
  final ItemCarrito item;
  const _CarritoItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Ícono del producto
            CircleAvatar(
              backgroundColor: AppColors.primario.withValues(alpha: 0.1),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primario,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.producto.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    '\$${item.producto.precio.toStringAsFixed(2)} / ${item.producto.unidad}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Control de cantidad
            Row(
              children: [
                IconButton(
                  onPressed: () => context.read<CarritoProvider>().reducir(
                    item.producto.id!,
                  ),
                  icon: const Icon(Icons.remove_circle_outline),
                  color: AppColors.cancelado,
                  iconSize: 26,
                ),
                Column(
                  children: [
                    Text(
                      '${item.cantidad.toInt()}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primario,
                      ),
                    ),
                    Text(
                      item.producto.unidad,
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () =>
                      context.read<CarritoProvider>().agregar(item.producto),
                  icon: const Icon(Icons.add_circle_outline),
                  color: AppColors.enProceso,
                  iconSize: 26,
                ),
              ],
            ),

            // Subtotal
            SizedBox(
              width: 70,
              child: Text(
                '\$${item.subtotal.toStringAsFixed(2)}',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primario,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Resumen del total
// ══════════════════════════════════════════════════════════════════
class _ResumenTotal extends StatelessWidget {
  final CarritoProvider carrito;
  const _ResumenTotal({required this.carrito});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Línea de subtotales por ítem
          ...carrito.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item.producto.nombre} ×${item.cantidad.toInt()}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  Text(
                    '\$${item.subtotal.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          const Divider(thickness: 1.5),

          // Total final
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total (${carrito.totalItems} productos)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$${carrito.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primario,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Botón regresar
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Seguir agregando'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.primario),
                foregroundColor: AppColors.primario,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
