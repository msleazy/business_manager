import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/categoria_provider.dart';
import '../../models/categoria.dart';
import '../../utils/app_colors.dart';
import '../productos/productos_screen.dart';

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  @override
  void initState() {
    super.initState();
    // Cargamos las categorías al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoriaProvider>().cargarCategorias();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: Consumer<CategoriaProvider>(
        builder: (context, provider, _) {
          // ── Estado: Cargando ────────────────────────────────────
          if (provider.cargando) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primario),
            );
          }

          return CustomScrollView(
            slivers: [
              // ── SliverAppBar con efecto parallax ───────────────
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: AppColors.primario,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'Categorías',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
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
                // Contador de categorías en el AppBar
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Chip(
                      label: Text(
                        '${provider.categorias.length}',
                        style: const TextStyle(
                          color: AppColors.primario,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ],
              ),

              // ── Estado: Lista vacía ────────────────────────────
              if (provider.categorias.isEmpty)
                SliverFillRemaining(child: _EmptyState())
              else
                // ── SliverList: Lista de categorías ───────────────
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final categoria = provider.categorias[index];
                      return _CategoriaCard(
                        categoria: categoria,
                        onEditar: () =>
                            _mostrarFormulario(context, categoria: categoria),
                        onEliminar: () =>
                            _confirmarEliminar(context, categoria),
                      );
                    }, childCount: provider.categorias.length),
                  ),
                ),
            ],
          );
        },
      ),

      // ── FAB para agregar nueva categoría ─────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva Categoría'),
        backgroundColor: AppColors.acento,
        foregroundColor: Colors.white,
      ),
    );
  }

  // ── Modal para Agregar / Editar ─────────────────────────────────
  void _mostrarFormulario(BuildContext context, {Categoria? categoria}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el sheet ocupe más espacio
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoriaFormSheet(categoriaEditar: categoria),
    );
  }

  // ── Diálogo de confirmación para eliminar ───────────────────────
  void _confirmarEliminar(BuildContext context, Categoria categoria) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar categoría?'),
        content: Text(
          'Se eliminará "${categoria.nombre}" y todos sus productos.\n'
          'Esta acción no se puede deshacer.',
        ),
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
              final ok = await context.read<CategoriaProvider>().eliminar(
                categoria.id!,
              );
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Error al eliminar la categoría'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// WIDGET: Tarjeta de categoría
// ══════════════════════════════════════════════════════════════════
class _CategoriaCard extends StatelessWidget {
  final Categoria categoria;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const _CategoriaCard({
    required this.categoria,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(categoria.color);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      // ✅ InkWell para hacer toda la tarjeta tappable
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Navega a los productos de esta categoría
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductosScreen(categoria: categoria),
            ),
          );
        },
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(_iconoDesdeString(categoria.icono), color: color),
          ),
          title: Text(
            categoria.nombre,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: categoria.descripcion != null
              ? Text(
                  categoria.descripcion!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.primario,
                ),
                tooltip: 'Editar',
                onPressed: onEditar,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Eliminar',
                onPressed: onEliminar,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Convierte el string del ícono guardado en IconData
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
// WIDGET: Formulario en Bottom Sheet
// ══════════════════════════════════════════════════════════════════
class _CategoriaFormSheet extends StatefulWidget {
  final Categoria? categoriaEditar;
  const _CategoriaFormSheet({this.categoriaEditar});

  @override
  State<_CategoriaFormSheet> createState() => _CategoriaFormSheetState();
}

class _CategoriaFormSheetState extends State<_CategoriaFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _descCtrl;
  String _iconoSeleccionado = 'category';
  int _colorSeleccionado = 0xFF1565C0;

  // Opciones de íconos disponibles
  final Map<String, IconData> _iconosDisponibles = {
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

  // Paleta de colores predefinidos
  final List<int> _coloresDisponibles = [
    0xFF1565C0, // Azul
    0xFF2E7D32, // Verde
    0xFFC62828, // Rojo
    0xFFE65100, // Naranja
    0xFF6A1B9A, // Morado
    0xFF00838F, // Cyan
    0xFF4E342E, // Café
    0xFF37474F, // Gris azulado
    0xFFF9A825, // Amarillo
    0xFFAD1457, // Rosa
  ];

  @override
  void initState() {
    super.initState();
    // Si estamos editando, pre-llenamos los campos
    _nombreCtrl = TextEditingController(
      text: widget.categoriaEditar?.nombre ?? '',
    );
    _descCtrl = TextEditingController(
      text: widget.categoriaEditar?.descripcion ?? '',
    );
    _iconoSeleccionado = widget.categoriaEditar?.icono ?? 'category';
    _colorSeleccionado = widget.categoriaEditar?.color ?? 0xFF1565C0;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.categoriaEditar != null;
    // padding extra para que el teclado no tape el formulario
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
            // Handle visual del bottom sheet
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

            // Título del formulario
            Text(
              esEdicion ? 'Editar Categoría' : 'Nueva Categoría',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primario,
              ),
            ),
            const SizedBox(height: 20),

            // ── Campo: Nombre ─────────────────────────────────────
            TextFormField(
              controller: _nombreCtrl,
              decoration: InputDecoration(
                labelText: 'Nombre *',
                prefixIcon: const Icon(Icons.label_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'El nombre es obligatorio'
                  : null,
            ),
            const SizedBox(height: 16),

            // ── Campo: Descripción ────────────────────────────────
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
            const SizedBox(height: 20),

            // ── Selector de Ícono ─────────────────────────────────
            const Text('Ícono', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _iconosDisponibles.entries.map((entry) {
                final seleccionado = entry.key == _iconoSeleccionado;
                return GestureDetector(
                  onTap: () => setState(() => _iconoSeleccionado = entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: seleccionado
                          ? Color(_colorSeleccionado).withOpacity(0.2)
                          : Colors.grey[100],
                      border: Border.all(
                        color: seleccionado
                            ? Color(_colorSeleccionado)
                            : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      entry.value,
                      color: seleccionado
                          ? Color(_colorSeleccionado)
                          : Colors.grey,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // ── Selector de Color ─────────────────────────────────
            const Text('Color', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _coloresDisponibles.map((colorVal) {
                final seleccionado = colorVal == _colorSeleccionado;
                return GestureDetector(
                  onTap: () => setState(() => _colorSeleccionado = colorVal),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(colorVal),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: seleccionado ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: seleccionado
                          ? [
                              BoxShadow(
                                color: Color(colorVal).withOpacity(0.6),
                                blurRadius: 6,
                              ),
                            ]
                          : [],
                    ),
                    child: seleccionado
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Botón Guardar ─────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _guardar,
                icon: Icon(esEdicion ? Icons.save : Icons.add),
                label: Text(esEdicion ? 'Guardar Cambios' : 'Crear Categoría'),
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

    final provider = context.read<CategoriaProvider>();
    bool ok;

    if (widget.categoriaEditar == null) {
      // ── Crear nueva categoría ───────────────────────────────────
      ok = await provider.agregar(
        Categoria(
          nombre: _nombreCtrl.text.trim(),
          descripcion: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          icono: _iconoSeleccionado,
          color: _colorSeleccionado,
        ),
      );
    } else {
      // ── Actualizar categoría existente ──────────────────────────
      ok = await provider.actualizar(
        widget.categoriaEditar!.copyWith(
          nombre: _nombreCtrl.text.trim(),
          descripcion: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          icono: _iconoSeleccionado,
          color: _colorSeleccionado,
        ),
      );
    }

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? '✅ Categoría guardada' : '❌ Error al guardar'),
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
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Sin categorías aún',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el botón + para crear\ntu primera categoría',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
