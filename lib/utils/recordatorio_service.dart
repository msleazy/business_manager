import 'package:intl/intl.dart';
import '../repositories/venta_repository.dart';
import 'notification_service.dart';

class RecordatorioService {
  static final RecordatorioService instance = RecordatorioService._internal();
  RecordatorioService._internal();

  final VentaRepository _ventaRepo = VentaRepository();
  final _fechaFormatter = DateFormat('dd/MM/yyyy', 'es');

  // ── Verifica y lanza recordatorios para ventas en 2 días ─────────
  Future<void> verificarYNotificar() async {
    try {
      // Obtiene ventas que vencen exactamente en 2 días
      final ventasProximas = await _ventaRepo.obtenerProximasAVencer();

      if (ventasProximas.isEmpty) return;

      // Construye la lista de ventas para notificar
      final ventasParaNotificar = ventasProximas
          .map(
            (v) => {
              'id': v.id!,
              'cliente': v.clienteNombre ?? 'Cliente',
              'fecha': _fechaFormatter.format(v.fechaEntrega),
            },
          )
          .toList();

      // Lanza las notificaciones
      await NotificationService.instance.verificarEntregasProximas(
        ventasParaNotificar,
      );
    } catch (e) {
      // No interrumpimos la app si las notificaciones fallan
      print('Error al verificar recordatorios: $e');
    }
  }
}
