import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const DjNeoApp());

class DjNeoApp extends StatelessWidget {
  const DjNeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Djneo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF), // Ciano neón
          secondary: Color(0xFF39FF14), // Verde neón
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// --- BANCO DE DATOS (SQLITE) ---
class DbHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    String path = p.join(await getDatabasesPath(), 'djneo.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY,
          username TEXT,
          password TEXT
        )
      ''');
        await db.rawInsert(
          "INSERT INTO users (username, password) VALUES ('neo', 'admin123')",
        );
      },
    );
  }

  Future<bool> login(String username, String password) async {
    final dbClient = await db;
    var res = await dbClient.rawQuery(
      "SELECT * FROM users WHERE username = ? AND password = ?",
      [username, password],
    );
    return res.isNotEmpty;
  }
}

// --- PANTALLA 1: LOGIN / PRESENTACIÓN ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final db = DbHelper();
  bool _isLoading = false;

  void _doLogin() async {
    setState(() => _isLoading = true);
    bool isAuth = await db.login(_userCtrl.text, _passCtrl.text);
    setState(() => _isLoading = false);

    if (isAuth) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Credenciales incorrectas (Usa: neo / admin123)'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- IMAGEN DE PORTADA ---
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/djneo_splash.png', // o djneo_splash.png si es png
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'ALTERANDO TU REALIDAD',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: _userCtrl,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 40),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _doLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'ENTRAR',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),

              // --- AUTOR ---
              const SizedBox(height: 20),
              const Text(
                'Autor: Neddy Etman Choque Flores',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- CONTENEDOR PRINCIPAL DE NAVEGACIÓN ---
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const MusicScreen(),
    const ReservationScreen(),
    const WebScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _screens[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: Colors.black,
        selectedItemColor: const Color(0xFF00E5FF),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
            label: 'Música',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Reservas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.language), label: 'Web'),
        ],
      ),
    );
  }
}

// --- PANTALLA 2: REPRODUCTOR (ENLACES YOUTUBE) ---
class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key});

  Future<void> _launchYT(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('SETS & CURADURÍA',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),

        // --- MIX 1 ---
        Card(
          color: const Color(0xFF1E1E1E),
          child: ListTile(
            leading: const Icon(Icons.play_circle_fill,
                color: Color(0xFF39FF14), size: 40),
            title: const Text('DJ Neo Salsa & Bachata Set'),
            subtitle: const Text('Social Edition'),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => _launchYT('https://youtu.be/yiWZQX4opRE'),
          ),
        ),
        const SizedBox(height: 12),

        // --- MIX 2 ---
        Card(
          color: const Color(0xFF1E1E1E),
          child: ListTile(
            leading: const Icon(Icons.play_circle_fill,
                color: Color(0xFF39FF14), size: 40),
            title: const Text('DJ Neo Set 2'),
            subtitle: const Text('Mix Crossover'),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () =>
                _launchYT('https://www.youtube.com/watch?v=IydmECBWUmE&t=208s'),
          ),
        ),
        const SizedBox(height: 12),

        // --- MIX 3 ---
        Card(
          color: const Color(0xFF1E1E1E),
          child: ListTile(
            leading: const Icon(Icons.play_circle_fill,
                color: Color(0xFF39FF14), size: 40),
            title: const Text('DJ Neo Mix 2026'),
            subtitle: const Text('Urbano / Hits'),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => _launchYT('https://youtu.be/22-jbfPnXoU'),
          ),
        ),
      ],
    );
  }
}

// --- PANTALLA 3: RESERVAS DE EVENTOS ---
class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final _eventCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  String _selectedService = 'Set por Horas (Previas)';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RESERVA DE EVENTOS',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _eventCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del Evento / Cliente',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dateCtrl,
              decoration: const InputDecoration(
                labelText: 'Fecha (DD/MM/AAAA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedService,
              decoration: const InputDecoration(
                labelText: 'Tipo de Servicio',
                border: OutlineInputBorder(),
              ),
              items: [
                'Set por Horas (Previas)',
                'Evento Completo (Matrimonios/15 años)',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _selectedService = val!),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Solicitud para "$_selectedService" registrada localmente.',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF39FF14),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 55),
              ),
              child: const Text(
                'SOLICITAR BOOKING',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA 4: NAVEGACIÓN WEB (WEBVIEW) ---
class WebScreen extends StatefulWidget {
  const WebScreen({super.key});

  @override
  State<WebScreen> createState() => _WebScreenState();
}

class _WebScreenState extends State<WebScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF121212))
      ..loadRequest(Uri.parse('https://www.choqueflores.org'));
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: controller);
  }
}
