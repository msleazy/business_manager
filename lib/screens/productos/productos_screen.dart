import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/producto_provider.dart';
import '../../models/categoria.dart';
import '../../models/producto.dart';
import '../../utils/app_colors.dart';

class ProductosScreen extends StatefulWidget {
  final Categoria categoria;

  const ProductosScreen({super.key, required this.categoria});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  @override
  void initState() {
    super.initState();
    // Carga los productos de esta categoría al abrir la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductoProvider>().cargarPorCategoria(widget.categoria.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorCategoria = Color(widget.categoria.color);

    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: Consumer<ProductoProvider>(
        builder: (context, provider, _) {
          if (provider.cargando) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primario),
            );
          }

          return CustomScrollView(
            slivers: [
              // ── SliverAppBar con color de la categoría ──────────
              SliverAppBar(
                expandedHeight: 130,
                pinned: true,
                floating: false,
                backgroundColor: colorCategoria,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    widget.categoria.nombre,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colorCategoria,
                          colorCategoria.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: Icon(
                        _iconoDesdeString(widget.categoria.icono),
                        size: 60,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Chip(
                      label: Text(
                        '${provider.productos.length} productos',
                        style: TextStyle(
                          color: colorCategoria,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ],
              ),

              // ── Estado vacío ────────────────────────────────────
              if (provider.productos.isEmpty)
                SliverFillRemaining(
                  child: _EmptyState(colorCategoria: colorCategoria),
                )
              else
                // ── SliverGrid: Grid de productos ─────────────────
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid(
                    // 2 columnas adaptables al ancho de pantalla
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.85,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final producto = provider.productos[index];
                      return _ProductoCard(
                        producto: producto,
                        colorCategoria: colorCategoria,
                        onEditar: () =>
                            _mostrarFormulario(context, producto: producto),
                        onEliminar: () => _confirmarEliminar(context, producto),
                      );
                    }, childCount: provider.productos.length),
                  ),
                ),
            ],
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Producto'),
        backgroundColor: colorCategoria,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _mostrarFormulario(BuildContext context, {Producto? producto}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductoFormSheet(
        categoriaId: widget.categoria.id!,
        productoEditar: producto,
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, Producto producto) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar producto?'),
        content: Text('Se eliminará "${producto.nombre}" permanentemente.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ProductoProvider>().eliminar(
                producto.id!,
                producto.categoriaId,
              );
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  IconData _iconoDesdeString(String nombre) {
    const iconos = {
      'category': Icons.category,
      'shopping_bag': Icons.shopping_bag,
      'restaurant': Icons.restaurant,
      'build': Icons.build,
      'computer': Icons.computer,
      'local_florist': Icons.local_florist,
      'checkroom': Icons.checkroom,
      'sports': Icons.sports,
      'pets': Icons.pets,
      'home': Icons.home,
    };
    return iconos[nombre] ?? Icons.category;
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Tarjeta de Producto (Grid)
// ══════════════════════════════════════════════════════════════════
class _ProductoCard extends StatelessWidget {
  final Producto producto;
  final Color colorCategoria;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const _ProductoCard({
    required this.producto,
    required this.colorCategoria,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onEditar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con ícono y menú
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: colorCategoria.withOpacity(0.12),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: colorCategoria,
                      size: 20,
                    ),
                  ),
                  // Menú de opciones (widget creativo #2 - PopupMenuButton)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      if (value == 'editar') onEditar();
                      if (value == 'eliminar') onEliminar();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'editar',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: AppColors.primario,
                            ),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'eliminar',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'Eliminar',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Nombre del producto
              Text(
                producto.nombre,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Descripción
              if (producto.descripcion != null)
                Text(
                  producto.descripcion!,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

              const Spacer(),

              // Precio y unidad
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorCategoria.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '\$${producto.precio.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorCategoria,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '/${producto.unidad}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorCategoria.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Formulario de Producto
// ══════════════════════════════════════════════════════════════════
class _ProductoFormSheet extends StatefulWidget {
  final int categoriaId;
  final Producto? productoEditar;

  const _ProductoFormSheet({required this.categoriaId, this.productoEditar});

  @override
  State<_ProductoFormSheet> createState() => _ProductoFormSheetState();
}

class _ProductoFormSheetState extends State<_ProductoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _precioCtrl;
  String _unidadSeleccionada = 'pieza';

  final List<String> _unidades = [
    'pieza',
    'kg',
    'litro',
    'metro',
    'caja',
    'servicio',
    'hora',
    'par',
    'paquete',
    'rollo',
  ];

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(
      text: widget.productoEditar?.nombre ?? '',
    );
    _descCtrl = TextEditingController(
      text: widget.productoEditar?.descripcion ?? '',
    );
    _precioCtrl = TextEditingController(
      text: widget.productoEditar != null
          ? widget.productoEditar!.precio.toString()
          : '',
    );
    _unidadSeleccionada = widget.productoEditar?.unidad ?? 'pieza';
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    _precioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.productoEditar != null;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              esEdicion ? 'Editar Producto' : 'Nuevo Producto',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primario,
              ),
            ),
            const SizedBox(height: 20),

            // Nombre
            TextFormField(
              controller: _nombreCtrl,
              decoration: InputDecoration(
                labelText: 'Nombre del producto *',
                prefixIcon: const Icon(Icons.inventory_2_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'El nombre es obligatorio'
                  : null,
            ),
            const SizedBox(height: 16),

            // Descripción
            TextFormField(
              controller: _descCtrl,
              decoration: InputDecoration(
                labelText: 'Descripción (opcional)',
                prefixIcon: const Icon(Icons.notes_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Precio y Unidad en fila
            Row(
              children: [
                // Precio
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _precioCtrl,
                    decoration: InputDecoration(
                      labelText: 'Precio *',
                      prefixIcon: const Icon(Icons.attach_money),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Requerido';
                      if (double.tryParse(v) == null) return 'Número inválido';
                      if (double.parse(v) < 0) return 'Debe ser ≥ 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // Unidad (DropdownButtonFormField)
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _unidadSeleccionada,
                    decoration: InputDecoration(
                      labelText: 'Unidad',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: _unidades
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) => setState(() => _unidadSeleccionada = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Botón guardar
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _guardar,
                icon: Icon(esEdicion ? Icons.save : Icons.add),
                label: Text(esEdicion ? 'Guardar Cambios' : 'Crear Producto'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primario,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProductoProvider>();
    bool ok;

    if (widget.productoEditar == null) {
      ok = await provider.agregar(
        Producto(
          categoriaId: widget.categoriaId,
          nombre: _nombreCtrl.text.trim(),
          descripcion: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          precio: double.parse(_precioCtrl.text),
          unidad: _unidadSeleccionada,
        ),
      );
    } else {
      ok = await provider.actualizar(
        widget.productoEditar!.copyWith(
          nombre: _nombreCtrl.text.trim(),
          descripcion: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          precio: double.parse(_precioCtrl.text),
          unidad: _unidadSeleccionada,
        ),
      );
    }

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? '✅ Producto guardado' : '❌ Error al guardar'),
          backgroundColor: ok ? AppColors.enProceso : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Estado vacío
// ══════════════════════════════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  final Color colorCategoria;
  const _EmptyState({required this.colorCategoria});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: colorCategoria.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Sin productos aún',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el botón + para agregar\ntu primer producto',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
