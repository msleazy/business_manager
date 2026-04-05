import 'dart:io'; // ← NUEVO
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // ← NUEVO
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/categoria_provider.dart';
import 'providers/producto_provider.dart';
import 'providers/cliente_provider.dart';
import 'providers/venta_provider.dart';
import 'providers/carrito_provider.dart';
import 'screens/ventas/ventas_screen.dart';
import 'screens/calendario/calendario_screen.dart';
import 'screens/categorias/categorias_screen.dart';
import 'screens/clientes/clientes_screen.dart';
import 'utils/app_colors.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'utils/notification_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null); // ← nueva línea

  if (Platform.isLinux || Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Registramos todos los providers aquí para que estén
      // disponibles en cualquier parte del árbol de widgets
      providers: [
        ChangeNotifierProvider(create: (_) => CategoriaProvider()),
        ChangeNotifierProvider(create: (_) => ProductoProvider()),
        ChangeNotifierProvider(create: (_) => ClienteProvider()),
        ChangeNotifierProvider(create: (_) => VentaProvider()),
        ChangeNotifierProvider(create: (_) => CarritoProvider()),
      ],
      child: MaterialApp(
        title: 'Business Manager',
        debugShowCheckedModeBanner: false,
        locale: const Locale('es', 'MX'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('es', ''),
          Locale('en', ''),
        ],
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primario,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          // Fuente moderna para toda la app
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primario,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: AppColors.acento,
            foregroundColor: Colors.white,
          ),
          cardTheme: CardThemeData(
            color: AppColors.fondoTarjeta,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Índice de la pestaña activa
  int _indiceActual = 0;

  // Lista de pantallas (se mantienen vivas al cambiar de pestaña)
  final List<Widget> _pantallas = [
    const VentasScreen(),
    const CalendarioScreen(),
    const CategoriasScreen(),
    const ClientesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack mantiene el estado de cada pantalla
      // al navegar entre pestañas (no las destruye)
      body: IndexedStack(index: _indiceActual, children: _pantallas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (indice) {
          setState(() => _indiceActual = indice);
        },
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primario.withOpacity(0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppColors.primario),
            label: 'Ventas',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: AppColors.primario),
            label: 'Calendario',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category, color: AppColors.primario),
            label: 'Categorías',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: AppColors.primario),
            label: 'Clientes',
          ),
        ],
      ),
    );
  }
}
