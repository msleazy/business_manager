import 'package:flutter/foundation.dart';
import '../models/categoria.dart';
import '../repositories/categoria_repository.dart';

class CategoriaProvider with ChangeNotifier {
  final CategoriaRepository _repo = CategoriaRepository();

  List<Categoria> _categorias = [];
  bool _cargando = false;
  String? _error;

  // Getters para exponer el estado a la UI
  List<Categoria> get categorias => _categorias;
  bool get cargando => _cargando;
  String? get error => _error;

  // Carga todas las categorías desde la DB
  Future<void> cargarCategorias() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _categorias = await _repo.obtenerTodas();
    } catch (e) {
      _error = 'Error al cargar categorías: $e';
    } finally {
      _cargando = false;
      notifyListeners(); // Notifica a los widgets que escuchan
    }
  }

  Future<bool> agregar(Categoria categoria) async {
    try {
      await _repo.insertar(categoria);
      await cargarCategorias(); // Recarga la lista actualizada
      return true;
    } catch (e) {
      _error = 'Error al agregar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizar(Categoria categoria) async {
    try {
      await _repo.actualizar(categoria);
      await cargarCategorias();
      return true;
    } catch (e) {
      _error = 'Error al actualizar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await _repo.eliminar(id);
      await cargarCategorias();
      return true;
    } catch (e) {
      _error = 'Error al eliminar: $e';
      notifyListeners();
      return false;
    }
  }
}
