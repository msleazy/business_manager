import 'package:flutter/foundation.dart';
import '../models/cliente.dart';
import '../repositories/cliente_repository.dart';

class ClienteProvider with ChangeNotifier {
  final ClienteRepository _repo = ClienteRepository();

  List<Cliente> _clientes = [];
  bool _cargando = false;
  String? _error;

  List<Cliente> get clientes => _clientes;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargarClientes() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _clientes = await _repo.obtenerTodos();
    } catch (e) {
      _error = 'Error al cargar clientes: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> agregar(Cliente cliente) async {
    try {
      await _repo.insertar(cliente);
      await cargarClientes();
      return true;
    } catch (e) {
      _error = 'Error al agregar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizar(Cliente cliente) async {
    try {
      await _repo.actualizar(cliente);
      await cargarClientes();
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
      await cargarClientes();
      return true;
    } catch (e) {
      _error = 'Error al eliminar: $e';
      notifyListeners();
      return false;
    }
  }
}
