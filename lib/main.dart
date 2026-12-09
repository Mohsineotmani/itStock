import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/stock_provider.dart';
import 'screens/assignments_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/login_screen.dart';
import 'widgets/app_drawer.dart';

Future<void> main() async {
  // 1. Crée le pont entre votre code Dart et le système (Android/Windows/iOS)
  WidgetsFlutterBinding.ensureInitialized();
  // 2. Charge les variables depuis le fichier .env
  final env = await _loadEnv();

  // 3. Initialise Supabase (a besoin d'accéder au stockage local et au réseau du système)
  await Supabase.initialize(
    url: env['SUPABASE_URL'] ?? '',
    anonKey: env['SUPABASE_ANON_KEY'] ?? '',
  );

  // 4. Affiche enfin l'application à l'écran
  runApp(const ITStockApp());

  /*
  Normalement, c'est runApp() qui crée automatiquement ce lien avec le système.
  Mais comme main() est async et que vous appelez await Supabase.initialize(...) avant runApp(), Supabase essaie d'utiliser le stockage du téléphone (pour sauvegarder la session utilisateur) alors que le moteur Flutter n'est pas encore démarré.
  Résultat : L'application plante immédiatement au démarrage avec une erreur rouge (Binding has not yet been initialized).
*/
}

/// Charge les variables d'environnement depuis le fichier .env.
Future<Map<String, String>> _loadEnv() async {
  final content = await rootBundle.loadString('.env');
  final env = <String, String>{};
  for (final line in content.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final index = trimmed.indexOf('=');
    if (index != -1) {
      final key = trimmed.substring(0, index).trim();
      final value = trimmed.substring(index + 1).trim();
      env[key] = value;
    }
  }
  return env;
}

/// Widget racine de l'application qui configure le thème et l'authentification.
class ITStockApp extends StatefulWidget {
  const ITStockApp({super.key});

  @override
  State<ITStockApp> createState() => _ITStockAppState();
}

class _ITStockAppState extends State<ITStockApp> {
  /// Écoute les changements de connexion/déconnexion pour rafraîchir l'écran.
  @override
  void initState() {
    super.initState();
    Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = Supabase.instance.client.auth.currentSession != null;

    return ChangeNotifierProvider(
      create: (_) => StockProvider(),
      child: MaterialApp(
        title: 'ITStock — ENIAD Berkane',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2563EB),
            primary: const Color(0xFF2563EB),
          ),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF2563EB),
            foregroundColor: Colors.white,
          ),
          useMaterial3: true,
        ),
        home: isLoggedIn ? const MainScreen() : const LoginScreen(),
      ),
    );
  }
}

/// Écran principal contenant la barre de navigation du bas et le menu latéral.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<String> _titles = const [
    'Tableau de bord',
    'Inventaire',
    'Affectations',
  ];

  final List<Widget> _screens = const [
    DashboardScreen(),
    InventoryScreen(),
    AssignmentsScreen(),
  ];

  /// Charge toutes les données au démarrage de l'écran principal.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_currentIndex])),
      drawer: AppDrawer(
        currentIndex: _currentIndex,
        onSelectTab: (index) {
          setState(() => _currentIndex = index);
        },
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Inventaire',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_ind),
            label: 'Affectations',
          ),
        ],
      ),
    );
  }
}
