import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  // Singleton
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _inicializado = false;

  // ── Inicializar el plugin ────────────────────────────────────────
  Future<void> inicializar() async {
    if (_inicializado) return;

    // Configuración para Android
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // Configuración para Linux
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Abrir',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      linux: linuxSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Aquí podríamos navegar a la venta específica en el futuro
        debugPrint('Notificación tocada: ${details.payload}');
      },
    );

    _inicializado = true;
    debugPrint('✅ NotificationService inicializado');
  }

  // ── Mostrar notificación inmediata ───────────────────────────────
  Future<void> mostrarNotificacion({
    required int id,
    required String titulo,
    required String cuerpo,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'business_manager_channel', // ID del canal
      'Business Manager', // Nombre del canal
      channelDescription: 'Recordatorios de entregas pendientes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF1565C0),
    );

    const linuxDetails = LinuxNotificationDetails(
      urgency: LinuxNotificationUrgency.normal,
    );

    const details = NotificationDetails(
      android: androidDetails,
      linux: linuxDetails,
    );

    await _plugin.show(id, titulo, cuerpo, details, payload: payload);
  }

  // ── Verificar y notificar ventas próximas a vencer ───────────────
  Future<void> verificarEntregasProximas(
    List<Map<String, dynamic>> ventas,
  ) async {
    for (final venta in ventas) {
      await mostrarNotificacion(
        id: venta['id'] as int,
        titulo: '⏰ Entrega próxima en 2 días',
        cuerpo: 'El pedido de ${venta['cliente']} vence el ${venta['fecha']}',
        payload: '${venta['id']}',
      );
    }
  }

  // ── Cancelar una notificación ────────────────────────────────────
  Future<void> cancelar(int id) async {
    await _plugin.cancel(id);
  }

  // ── Cancelar todas las notificaciones ───────────────────────────
  Future<void> cancelarTodas() async {
    await _plugin.cancelAll();
  }
}
