import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:badges/badges.dart' as badges;
import '../../providers/categoria_provider.dart';
import '../../providers/producto_provider.dart';
import '../../providers/cliente_provider.dart';
import '../../providers/venta_provider.dart';
import '../../providers/carrito_provider.dart';
import '../../models/cliente.dart';
import '../../models/categoria.dart';
import '../../models/producto.dart';
import '../../models/venta.dart';
import '../../utils/app_colors.dart';
import 'carrito_screen.dart';

class NuevaVentaScreen extends StatefulWidget {
  const NuevaVentaScreen({super.key});

  @override
  State<NuevaVentaScreen> createState() => _NuevaVentaScreenState();
}

class _NuevaVentaScreenState extends State<NuevaVentaScreen> {
  // Paso actual del formulario (0: Cliente, 1: Productos, 2: Resumen)
  int _pasoActual = 0;

  // Datos seleccionados
  Cliente? _clienteSeleccionado;
  Categoria? _categoriaSeleccionada;
  DateTime _fechaEntrega = DateTime.now().add(const Duration(days: 7));
  final TextEditingController _notasCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClienteProvider>().cargarClientes();
      context.read<CategoriaProvider>().cargarCategorias();
    });
  }

  @override
  void dispose() {
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        title: const Text('Nueva Venta'),
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        actions: [
          // ── Badge con contador del carrito ──────────────────────
          Consumer<CarritoProvider>(
            builder: (context, carrito, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: badges.Badge(
                  showBadge: carrito.totalItems > 0,
                  badgeContent: Text(
                    '${carrito.totalItems}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  badgeStyle: const badges.BadgeStyle(
                    badgeColor: AppColors.acento,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: carrito.totalItems > 0
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CarritoScreen(),
                            ),
                          )
                        : null,
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // ── Indicador de pasos ────────────────────────────────────
          _PasoIndicador(pasoActual: _pasoActual),

          // ── Contenido del paso actual ─────────────────────────────
          Expanded(
            child: IndexedStack(
              index: _pasoActual,
              children: [
                // Paso 0: Seleccionar cliente y fecha
                _PasoCliente(
                  clienteSeleccionado: _clienteSeleccionado,
                  fechaEntrega: _fechaEntrega,
                  notasCtrl: _notasCtrl,
                  onClienteSeleccionado: (c) =>
                      setState(() => _clienteSeleccionado = c),
                  onFechaSeleccionada: (f) => setState(() => _fechaEntrega = f),
                ),
                // Paso 1: Seleccionar categoría y productos
                _PasoProductos(
                  categoriaSeleccionada: _categoriaSeleccionada,
                  onCategoriaSeleccionada: (c) {
                    setState(() => _categoriaSeleccionada = c);
                    if (c != null) {
                      context.read<ProductoProvider>().cargarPorCategoria(
                        c.id!,
                      );
                    }
                  },
                ),
                // Paso 2: Resumen final
                _PasoResumen(
                  cliente: _clienteSeleccionado,
                  fechaEntrega: _fechaEntrega,
                  notas: _notasCtrl.text,
                ),
              ],
            ),
          ),

          // ── Botones de navegación entre pasos ────────────────────
          _NavegacionPasos(
            pasoActual: _pasoActual,
            onAnterior: _pasoActual > 0
                ? () => setState(() => _pasoActual--)
                : null,
            onSiguiente: _pasoActual < 2 ? _validarYAvanzar : null,
            onFinalizar: _pasoActual == 2 ? _guardarVenta : null,
          ),
        ],
      ),
    );
  }

  // ── Valida el paso actual antes de avanzar ──────────────────────
  void _validarYAvanzar() {
    if (_pasoActual == 0 && _clienteSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠ Selecciona un cliente para continuar'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_pasoActual == 1 && context.read<CarritoProvider>().totalItems == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠ Agrega al menos un producto'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _pasoActual++);
  }

  // ── Guarda la venta completa ────────────────────────────────────
  Future<void> _guardarVenta() async {
    final carrito = context.read<CarritoProvider>();
    final ventaProvider = context.read<VentaProvider>();

    final venta = Venta(
      clienteId: _clienteSeleccionado!.id!,
      fechaRegistro: DateTime.now(),
      fechaEntrega: _fechaEntrega,
      estatus: EstatusVenta.en_proceso,
      total: carrito.total,
      notas: _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
    );

    final ok = await ventaProvider.crearVentaCompleta(
      venta,
      carrito.toDetalles(),
    );

    if (ok) {
      carrito.limpiar();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Venta registrada exitosamente'),
            backgroundColor: AppColors.enProceso,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Indicador de pasos
// ══════════════════════════════════════════════════════════════════
class _PasoIndicador extends StatelessWidget {
  final int pasoActual;
  const _PasoIndicador({required this.pasoActual});

  @override
  Widget build(BuildContext context) {
    final pasos = ['Cliente', 'Productos', 'Resumen'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        children: List.generate(pasos.length * 2 - 1, (i) {
          if (i.isOdd) {
            // Línea conectora
            return Expanded(
              child: Container(
                height: 2,
                color: i ~/ 2 < pasoActual
                    ? AppColors.primario
                    : Colors.grey[300],
              ),
            );
          }
          final paso = i ~/ 2;
          final completado = paso < pasoActual;
          final activo = paso == pasoActual;
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: completado || activo
                      ? AppColors.primario
                      : Colors.grey[300],
                ),
                child: Center(
                  child: completado
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                          '${paso + 1}',
                          style: TextStyle(
                            color: activo ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pasos[paso],
                style: TextStyle(
                  fontSize: 10,
                  color: activo ? AppColors.primario : Colors.grey,
                  fontWeight: activo ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Paso 0 — Selección de Cliente
// ══════════════════════════════════════════════════════════════════
class _PasoCliente extends StatelessWidget {
  final Cliente? clienteSeleccionado;
  final DateTime fechaEntrega;
  final TextEditingController notasCtrl;
  final ValueChanged<Cliente?> onClienteSeleccionado;
  final ValueChanged<DateTime> onFechaSeleccionada;

  const _PasoCliente({
    required this.clienteSeleccionado,
    required this.fechaEntrega,
    required this.notasCtrl,
    required this.onClienteSeleccionado,
    required this.onFechaSeleccionada,
  });

  @override
  Widget build(BuildContext context) {
    final fechaFormatter = DateFormat('dd/MM/yyyy', 'es');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¿Para quién es esta venta?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primario,
            ),
          ),
          const SizedBox(height: 16),

          // ── Selector de cliente ───────────────────────────────
          Consumer<ClienteProvider>(
            builder: (context, provider, _) {
              return DropdownButtonFormField<Cliente>(
                value: clienteSeleccionado,
                decoration: InputDecoration(
                  labelText: 'Seleccionar Cliente *',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: provider.clientes
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.nombre)),
                    )
                    .toList(),
                onChanged: onClienteSeleccionado,
                hint: const Text('Selecciona un cliente'),
              );
            },
          ),
          const SizedBox(height: 16),

          // ── Selector de fecha de entrega ──────────────────────
          InkWell(
            onTap: () async {
              final fecha = await showDatePicker(
                context: context,
                initialDate: fechaEntrega,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                locale: const Locale('es'),
              );
              if (fecha != null) onFechaSeleccionada(fecha);
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Fecha de Entrega *',
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(fechaFormatter.format(fechaEntrega)),
            ),
          ),
          const SizedBox(height: 16),

          // ── Notas opcionales ──────────────────────────────────
          TextFormField(
            controller: notasCtrl,
            decoration: InputDecoration(
              labelText: 'Notas adicionales (opcional)',
              prefixIcon: const Icon(Icons.notes_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Paso 1 — Selección de Productos
// ══════════════════════════════════════════════════════════════════
class _PasoProductos extends StatelessWidget {
  final Categoria? categoriaSeleccionada;
  final ValueChanged<Categoria?> onCategoriaSeleccionada;

  const _PasoProductos({
    required this.categoriaSeleccionada,
    required this.onCategoriaSeleccionada,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Selector de categoría ─────────────────────────────
        Consumer<CategoriaProvider>(
          builder: (context, catProvider, _) {
            return Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<Categoria>(
                value: categoriaSeleccionada,
                decoration: InputDecoration(
                  labelText: 'Categoría de productos',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: catProvider.categorias
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.nombre)),
                    )
                    .toList(),
                onChanged: onCategoriaSeleccionada,
                hint: const Text('Selecciona una categoría'),
              ),
            );
          },
        ),

        // ── Lista de productos de la categoría ────────────────
        Expanded(
          child: Consumer<ProductoProvider>(
            builder: (context, prodProvider, _) {
              if (categoriaSeleccionada == null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.category_outlined,
                        size: 60,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Selecciona una categoría\npara ver sus productos',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                );
              }

              if (prodProvider.cargando) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primario),
                );
              }

              if (prodProvider.productos.isEmpty) {
                return Center(
                  child: Text(
                    'Esta categoría no tiene productos',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: prodProvider.productos.length,
                itemBuilder: (context, index) {
                  final producto = prodProvider.productos[index];
                  return _ProductoCarritoItem(
                    producto: producto,
                    colorCategoria: Color(categoriaSeleccionada!.color),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Item de producto con control de cantidad
// ══════════════════════════════════════════════════════════════════
class _ProductoCarritoItem extends StatelessWidget {
  final Producto producto;
  final Color colorCategoria;

  const _ProductoCarritoItem({
    required this.producto,
    required this.colorCategoria,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CarritoProvider>(
      builder: (context, carrito, _) {
        final itemEnCarrito = carrito.items
            .where((i) => i.producto.id == producto.id)
            .firstOrNull;
        final cantidad = itemEnCarrito?.cantidad ?? 0;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Ícono del producto
                CircleAvatar(
                  backgroundColor: colorCategoria.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: colorCategoria,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),

                // Info del producto
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '\$${producto.precio.toStringAsFixed(2)} / ${producto.unidad}',
                        style: TextStyle(
                          color: colorCategoria,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Control de cantidad
                Row(
                  children: [
                    // Botón restar
                    IconButton(
                      onPressed: cantidad > 0
                          ? () => carrito.reducir(producto.id!)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppColors.cancelado,
                      iconSize: 28,
                    ),
                    // Cantidad actual
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${cantidad.toInt()}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: cantidad > 0
                              ? AppColors.primario
                              : Colors.grey,
                        ),
                      ),
                    ),
                    // Botón sumar
                    IconButton(
                      onPressed: () => carrito.agregar(producto),
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.enProceso,
                      iconSize: 28,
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

// ══════════════════════════════════════════════════════════════════
// WIDGET: Paso 2 — Resumen final
// ══════════════════════════════════════════════════════════════════
class _PasoResumen extends StatelessWidget {
  final Cliente? cliente;
  final DateTime fechaEntrega;
  final String notas;

  const _PasoResumen({
    required this.cliente,
    required this.fechaEntrega,
    required this.notas,
  });

  @override
  Widget build(BuildContext context) {
    final fechaFormatter = DateFormat('dd/MM/yyyy', 'es');

    return Consumer<CarritoProvider>(
      builder: (context, carrito, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Resumen de la Venta',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primario,
                ),
              ),
              const SizedBox(height: 16),

              // Datos del pedido
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _ResumenFila(
                        icono: Icons.person,
                        label: 'Cliente',
                        valor: cliente?.nombre ?? '—',
                      ),
                      const Divider(),
                      _ResumenFila(
                        icono: Icons.event,
                        label: 'Entrega',
                        valor: fechaFormatter.format(fechaEntrega),
                      ),
                      if (notas.isNotEmpty) ...[
                        const Divider(),
                        _ResumenFila(
                          icono: Icons.notes,
                          label: 'Notas',
                          valor: notas,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Productos en el carrito
              const Text(
                'Productos',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...carrito.items.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    title: Text(item.producto.nombre),
                    subtitle: Text(
                      '${item.cantidad.toInt()} ${item.producto.unidad} × \$${item.producto.precio.toStringAsFixed(2)}',
                    ),
                    trailing: Text(
                      '\$${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Total
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primario.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primario.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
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
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ResumenFila extends StatelessWidget {
  final IconData icono;
  final String label;
  final String valor;

  const _ResumenFila({
    required this.icono,
    required this.label,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icono, size: 18, color: AppColors.primario),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Navegación entre pasos
// ══════════════════════════════════════════════════════════════════
class _NavegacionPasos extends StatelessWidget {
  final int pasoActual;
  final VoidCallback? onAnterior;
  final VoidCallback? onSiguiente;
  final VoidCallback? onFinalizar;

  const _NavegacionPasos({
    required this.pasoActual,
    this.onAnterior,
    this.onSiguiente,
    this.onFinalizar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Botón Anterior
          if (onAnterior != null)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onAnterior,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Anterior'),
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

          if (onAnterior != null) const SizedBox(width: 12),

          // Botón Siguiente o Finalizar
          Expanded(
            flex: 2,
            child: FilledButton.icon(
              onPressed: onSiguiente ?? onFinalizar,
              icon: Icon(pasoActual == 2 ? Icons.check : Icons.arrow_forward),
              label: Text(pasoActual == 2 ? 'Confirmar Venta' : 'Siguiente'),
              style: FilledButton.styleFrom(
                backgroundColor: pasoActual == 2
                    ? AppColors.enProceso
                    : AppColors.primario,
                padding: const EdgeInsets.symmetric(vertical: 14),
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
