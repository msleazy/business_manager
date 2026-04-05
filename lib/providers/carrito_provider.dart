import 'package:flutter/foundation.dart';
import '../models/detalle_venta.dart';
import '../models/producto.dart';

// Clase auxiliar que representa un ítem en el carrito
class ItemCarrito {
  final Producto producto;
  double cantidad;

  ItemCarrito({required this.producto, this.cantidad = 1});

  double get subtotal => producto.precio * cantidad;
}

class CarritoProvider with ChangeNotifier {
  // Mapa: productoId → ItemCarrito (evita duplicados)
  final Map<int, ItemCarrito> _items = {};

  List<ItemCarrito> get items => _items.values.toList();

  // Total de ítems distintos (para el badge del AppBar)
  int get totalItems => _items.length;

  // Total monetario del carrito
  double get total =>
      _items.values.fold(0, (suma, item) => suma + item.subtotal);

  // ── Agregar o incrementar producto ───────────────────────────────
  void agregar(Producto producto, {double cantidad = 1}) {
    if (_items.containsKey(producto.id)) {
      // Si ya existe, solo incrementa la cantidad
      _items[producto.id]!.cantidad += cantidad;
    } else {
      // Si es nuevo, lo agrega al carrito
      _items[producto.id!] = ItemCarrito(
        producto: producto,
        cantidad: cantidad,
      );
    }
    notifyListeners();
  }

  // ── Reducir cantidad o eliminar si llega a 0 ─────────────────────
  void reducir(int productoId) {
    if (!_items.containsKey(productoId)) return;
    if (_items[productoId]!.cantidad <= 1) {
      _items.remove(productoId);
    } else {
      _items[productoId]!.cantidad--;
    }
    notifyListeners();
  }

  // ── Eliminar ítem directamente ────────────────────────────────────
  void eliminar(int productoId) {
    _items.remove(productoId);
    notifyListeners();
  }

  // ── Vaciar el carrito (después de crear la venta) ─────────────────
  void limpiar() {
    _items.clear();
    notifyListeners();
  }

  // ── Convertir carrito a lista de DetalleVenta ─────────────────────
  // Se usa al momento de guardar la venta en la DB
  List<DetalleVenta> toDetalles() {
    return _items.values.map((item) {
      return DetalleVenta(
        ventaId: 0, // Se asignará después de crear la venta
        productoId: item.producto.id!,
        cantidad: item.cantidad,
        precioUnitario: item.producto.precio,
        subtotal: item.subtotal,
        productoNombre: item.producto.nombre,
        productoUnidad: item.producto.unidad,
      );
    }).toList();
  }
}
