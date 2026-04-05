import 'package:flutter/foundation.dart';
import '../models/venta.dart';
import '../models/detalle_venta.dart';
import '../repositories/venta_repository.dart';
import '../repositories/detalle_venta_repository.dart';

class VentaProvider with ChangeNotifier {
  final VentaRepository _ventaRepo = VentaRepository();
  final DetalleVentaRepository _detalleRepo = DetalleVentaRepository();

  List<Venta> _ventas = [];
  List<DetalleVenta> _detalleVentaActual = [];
  bool _cargando = false;
  String? _error;

  // Filtro activo: null = todas, 'en_proceso', 'completado', 'cancelado'
  String? _filtroEstatus;

  List<Venta> get ventas => _ventas;
  List<DetalleVenta> get detalleVentaActual => _detalleVentaActual;
  bool get cargando => _cargando;
  String? get error => _error;
  String? get filtroEstatus => _filtroEstatus;

  // ── Carga ventas (con o sin filtro) ──────────────────────────────
  Future<void> cargarVentas() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      if (_filtroEstatus == null) {
        _ventas = await _ventaRepo.obtenerTodas();
      } else {
        _ventas = await _ventaRepo.obtenerPorEstatus(_filtroEstatus!);
      }
    } catch (e) {
      _error = 'Error al cargar ventas: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  // ── Cambia el filtro y recarga ────────────────────────────────────
  Future<void> cambiarFiltro(String? estatus) async {
    _filtroEstatus = estatus;
    await cargarVentas();
  }

  // ── Carga ventas de un día específico (para el calendario) ───────
  Future<List<Venta>> obtenerPorFecha(DateTime fecha) async {
    return await _ventaRepo.obtenerPorFecha(fecha);
  }

  // ── Carga el detalle de una venta específica ──────────────────────
  Future<void> cargarDetalle(int ventaId) async {
    try {
      _detalleVentaActual = await _detalleRepo.obtenerPorVenta(ventaId);
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar detalle: $e';
      notifyListeners();
    }
  }

  // ── Crear venta completa con sus detalles (transacción) ──────────
  Future<bool> crearVentaCompleta(
    Venta venta,
    List<DetalleVenta> detalles,
  ) async {
    try {
      // 1. Insertar la venta y obtener su ID generado
      final ventaId = await _ventaRepo.insertar(venta);

      // 2. Asignar el ventaId a cada detalle e insertarlos en lote
      final detallesConId = detalles
          .map((d) => d.copyWith(ventaId: ventaId))
          .toList();
      await _detalleRepo.insertarLote(detallesConId);

      await cargarVentas();
      return true;
    } catch (e) {
      _error = 'Error al crear venta: $e';
      notifyListeners();
      return false;
    }
  }

  // ── Actualizar estatus de una venta ──────────────────────────────
  Future<bool> actualizarEstatus(int id, String estatus) async {
    try {
      await _ventaRepo.actualizarEstatus(id, estatus);
      await cargarVentas();
      return true;
    } catch (e) {
      _error = 'Error al actualizar estatus: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminar(int id) async {
    try {
      await _ventaRepo.eliminar(id);
      await cargarVentas();
      return true;
    } catch (e) {
      _error = 'Error al eliminar: $e';
      notifyListeners();
      return false;
    }
  }

  // ── Construye el mapa de eventos para table_calendar ─────────────
  // Retorna { DateTime: [Venta, Venta...] }
  Map<DateTime, List<Venta>> get eventosCalendario {
    final Map<DateTime, List<Venta>> eventos = {};
    for (final venta in _ventas) {
      // Normalizamos la fecha (sin hora) para que el calendario funcione bien
      final fecha = DateTime(
        venta.fechaEntrega.year,
        venta.fechaEntrega.month,
        venta.fechaEntrega.day,
      );
      eventos.putIfAbsent(fecha, () => []).add(venta);
    }
    return eventos;
  }
}
