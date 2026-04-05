import 'package:flutter/material.dart';

class AppColors {
  // ── Colores principales ───────────────────────────────────────────
  static const Color primario = Color(0xFF1565C0); // Azul oscuro
  static const Color secundario = Color(0xFF42A5F5); // Azul claro
  static const Color acento = Color(0xFFFFA000); // Ámbar

  // ── Colores de estatus (usados en toda la app) ────────────────────
  static const Color enProceso = Color(0xFF43A047); // Verde
  static const Color completado = Color(0xFFFFFFFF); // Blanco
  static const Color cancelado = Color(0xFFE53935); // Rojo

  // ── Colores de fondo ──────────────────────────────────────────────
  static const Color fondo = Color(0xFFF5F7FA);
  static const Color fondoTarjeta = Color(0xFFFFFFFF);

  // ── Método utilitario: color según estatus ────────────────────────
  static Color porEstatus(String estatus) {
    switch (estatus) {
      case 'en_proceso':
        return enProceso;
      case 'completado':
        return completado;
      case 'cancelado':
        return cancelado;
      default:
        return Colors.grey;
    }
  }

  // ── Ícono según estatus ───────────────────────────────────────────
  static IconData iconoPorEstatus(String estatus) {
    switch (estatus) {
      case 'en_proceso':
        return Icons.hourglass_top_rounded;
      case 'completado':
        return Icons.check_circle_rounded;
      case 'cancelado':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline;
    }
  }
}
