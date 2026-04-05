import 'package:flutter/foundation.dart';
import '../models/producto.dart';
import '../repositories/producto_repository.dart';

class ProductoProvider with ChangeNotifier {
  final ProductoRepository _repo = ProductoRepository();

  List<Producto> _productos = [];
  bool _cargando = false;
  String? _error;

  List<Producto> get productos => _productos;
  bool get cargando => _cargando;
  String? get error => _error;

  // Carga productos filtrados por categoría
  Future<void> cargarPorCategoria(int categoriaId) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _productos = await _repo.obtenerPorCategoria(categoriaId);
    } catch (e) {
      _error = 'Error al cargar productos: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cargarTodos() async {
    _cargando = true;
    notifyListeners();
    try {
      _productos = await _repo.obtenerTodos();
    } catch (e) {
      _error = 'Error al cargar productos: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> agregar(Producto producto) async {
    try {
      await _repo.insertar(producto);
      await cargarPorCategoria(producto.categoriaId);
      return true;
    } catch (e) {
      _error = 'Error al agregar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizar(Producto producto) async {
    try {
      await _repo.actualizar(producto);
      await cargarPorCategoria(producto.categoriaId);
      return true;
    } catch (e) {
      _error = 'Error al actualizar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminar(int id, int categoriaId) async {
    try {
      await _repo.eliminar(id);
      await cargarPorCategoria(categoriaId);
      return true;
    } catch (e) {
      _error = 'Error al eliminar: $e';
      notifyListeners();
      return false;
    }
  }
}
