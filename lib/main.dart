import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

final ValueNotifier<bool> globalReelSoundOn = ValueNotifier<bool>(true);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://supabase.co',
    anonKey: 'sb_publishable__b9JiB0LAvgGJSmqfjvMgA_iFSJ8nHI',
  );
  runApp(const AlbertorioApp());
}

final supabase = Supabase.instance.client;

class AlbertorioApp extends StatefulWidget {
  const AlbertorioApp({super.key});
  @override
  State<AlbertorioApp> createState() => _AlbertorioAppState();
}

class _AlbertorioAppState extends State<AlbertorioApp> {
  bool isDarkMode = false;
  void toggleTheme(bool val) => setState(() => isDarkMode = val);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Albertorio Chatting',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF075E54),
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
      ),
      home: SecurityLockScreen(onThemeChanged: toggleTheme, isDarkMode: isDarkMode),
    );
  }
}

class SecurityLockScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;
  const SecurityLockScreen({super.key, required this.onThemeChanged, required this.isDarkMode});

  @override
  State<SecurityLockScreen> createState() => _SecurityLockScreenState();
}

class _SecurityLockScreenState extends State<SecurityLockScreen> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String _error = '';

  Future<void> _verifyCode() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final res = await supabase.from('app_config').select().eq('id', 1).maybeSingle();
      final correctCode = (res != null ? res['access_code'] : 'SUTHAR').toString().trim().toUpperCase();
      final lockEnabled = res != null ? (res['is_lock_enabled'] ?? true) : true;

      if (!lockEnabled || _codeCtrl.text.trim().toUpperCase() == correctCode) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AuthGate(onThemeChanged: widget.onThemeChanged, isDarkMode: widget.isDarkMode),
          ),
        );
      } else {
        setState(() => _error = 'Galat Security Code!');
      }
    } catch (e) {
      if (_codeCtrl.text.trim().toUpperCase() == 'SUTHAR') {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AuthGate(onThemeChanged: widget.onThemeChanged, isDarkMode: widget.isDarkMode),
          ),
        );
      } else {
        setState(() => _error = 'Galat Security Code!');
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF075E54),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 60, color: Color(0xFF075E54)),
                const SizedBox(height: 12),
                const Text('Albertorio Chatting', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('6-letter security code dalein', textAlign: TextAlign.center),
                const SizedBox(height: 18),
                TextField(
                  controller: _codeCtrl,
                  maxLength: 6,
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, letterSpacing: 6, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: '••••••',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                if (_error.isNotEmpty)
                  Text(_error, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white),
                    onPressed: _loading ? null : _verifyCode,
                    child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('UNLOCK APP'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;
  const AuthGate({super.key, required this.onThemeChanged, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentSession != null) {
          return MainHomeScreen(onThemeChanged: onThemeChanged, isDarkMode: isDarkMode);
        }
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        await supabase.auth.signInWithPassword(email: _emailCtrl.text.trim(), password: _passCtrl.text.trim());
      } else {
        final res = await supabase.auth.signUp(email: _emailCtrl.text.trim(), password: _passCtrl.text.trim());
        if (res.user != null) {
          final uname = _nameCtrl.text.trim().isEmpty ? 'user_${res.user!.id.substring(0, 5)}' : _nameCtrl.text.trim();
          await supabase.from('profiles').upsert({
            'id': res.user!.id,
            'username': uname.toLowerCase().replaceAll(' ', '_'),
            'full_name': _nameCtrl.text.trim().isEmpty ? uname : _nameCtrl.text.trim(),
          });
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Albertorio Login' : 'Sign Up'), backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_isLogin) ...[
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Aapka Naam', border: OutlineInputBorder())),
              const SizedBox(height: 12),
            ],
            TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white),
                onPressed: _loading ? null : _submit,
                child: _loading ? const CircularProgressIndicator(color: Colors.white) : Text(_isLogin ? 'LOGIN' : 'SIGN UP'),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(_isLogin ? 'Naya account banayein (Sign Up)' : 'Pehle se account hai? Login karein'),
            ),
          ],
        ),
      ),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final bool isDarkMode;
  const MainHomeScreen({super.key, required this.onThemeChanged, required this.isDarkMode});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsAndStoriesTab(),
      const ReelsTab(),
      const FeedPostsTab(),
      const SearchTab(),
      SettingsTab(onThemeChanged: widget.onThemeChanged, isDarkMode: widget.isDarkMode),
    ];

    return Scaffold(
      body: pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.video_library), label: 'Reels'),
          NavigationDestination(icon: Icon(Icons.grid_on), label: 'Posts'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
