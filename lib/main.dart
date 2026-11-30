import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'firebase_config.dart';
import 'store.dart';
import 'student.dart';

const navy = Color(0xFF0F1B2D);
const navy2 = Color(0xFF1B2F4E);
const amber = Color(0xFFF5A623);
const appName = 'SEU Hostel';
const tagline = 'Hostel Management System';

const modColor = <String, Color>{
  'students': Color(0xFF4F46E5),
  'rooms': Color(0xFF0EA5E9),
  'payments': Color(0xFF10B981),
  'attendance': Color(0xFF8B5CF6),
  'food': Color(0xFFF97316),
  'staff': Color(0xFF14B8A6),
  'complaints': Color(0xFFEF4444),
  'notices': Color(0xFFF59E0B),
  'visitors': Color(0xFF475569),
  'requests': Color(0xFFEC4899),
};

Color shade(Color c, [double t = .28]) => Color.lerp(c, Colors.black, t)!;
String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
double iv(double v, double a, double b) => ((v - a) / (b - a)).clamp(0.0, 1.0).toDouble();
Widget orb(double s, Color c) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: c));

void go(BuildContext c, Widget p) => Navigator.push(
      c,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, a, __) => p,
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.05, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
    );

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: firebaseOptions);
    Store.i.init();
  } catch (e) {
    runApp(MaterialApp(home: Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Firebase setup error:\n$e', textAlign: TextAlign.center))))));
    return;
  }
  runApp(const HostelApp());
}

class Reveal extends StatelessWidget {
  final Widget child;
  final int i;
  const Reveal(this.child, {this.i = 0, super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 350 + i * 70),
        curve: Curves.easeOutCubic,
        builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: ch)),
        child: child,
      );
}

class Backdrop extends StatelessWidget {
  final Widget child;
  const Backdrop({required this.child, super.key});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [navy, navy2, Color(0xFF0B4A6F)]),
        ),
        child: Stack(children: [
          Positioned(top: -80, right: -60, child: orb(260, amber.withAlpha(36))),
          Positioned(bottom: -100, left: -80, child: orb(300, Colors.white.withAlpha(14))),
          child,
        ]),
      );
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({this.size = 80, super.key});
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(size * .26);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(borderRadius: r, boxShadow: [BoxShadow(color: amber.withAlpha(70), blurRadius: size * .35)]),
      child: ClipRRect(borderRadius: r, child: Image.asset('assets/icon.png', fit: BoxFit.cover)),
    );
  }
}

class HostelApp extends StatefulWidget {
  const HostelApp({super.key});
  @override
  State<HostelApp> createState() => _HostelAppState();
}

class _HostelAppState extends State<HostelApp> {
  bool booted = false;

  ThemeData _theme(Brightness b) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: navy, secondary: amber, brightness: b),
        scaffoldBackgroundColor: b == Brightness.light ? const Color(0xFFF3F5F9) : const Color(0xFF0B1220),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (_, __) => MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: !booted
                ? Splash(key: const ValueKey('s'), onDone: () => setState(() => booted = true))
                : Store.i.role.isEmpty
                    ? const LoginPage(key: ValueKey('l'))
                    : Store.i.role == 'student'
                        ? const StudentHome(key: ValueKey('st'))
                        : const HomePage(key: ValueKey('h')),
          ),
        ),
      );
}

class Splash extends StatefulWidget {
  final VoidCallback onDone;
  const Splash({required this.onDone, super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: Center(
            child: AnimatedBuilder(
              animation: ac,
              builder: (_, __) {
                final logo = Curves.elasticOut.transform(iv(ac.value, 0, .6));
                final text = Curves.easeOut.transform(iv(ac.value, .4, .85));
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  Transform.scale(scale: logo, child: Opacity(opacity: iv(ac.value, 0, .25), child: const Logo(size: 124))),
                  const SizedBox(height: 28),
                  Opacity(
                    opacity: text,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - text)),
                      child: Column(children: [
                        const Text(appName, style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 1)),
                        const SizedBox(height: 6),
                        Text(tagline.toUpperCase(), style: const TextStyle(color: amber, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 3)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 44),
                  SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(value: ac.value, minHeight: 4, borderRadius: BorderRadius.circular(4), color: amber, backgroundColor: Colors.white24),
                  ),
                ]);
              },
            ),
          ),
        ),
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final u = TextEditingController(text: 'admin'), p = TextEditingController();
  bool hide = true, busy = false;
  String? err;
  String role = 'admin';
  static const roles = {
    'admin': Icons.admin_panel_settings_rounded,
    'warden': Icons.supervisor_account_rounded,
    'guard': Icons.shield_rounded,
    'student': Icons.school_rounded,
  };

  Future<void> _go() async {
    setState(() {
      busy = true;
      err = null;
    });
    final e = await Store.i.login(u.text, p.text);
    if (!mounted) return;
    if (e != null) {
      setState(() {
        busy = false;
        err = e;
      });
    }
  }

  void _forgotPassword() {
    showDialog(
      context: context,
      builder: (d) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(children: [
          Icon(Icons.support_agent_rounded, color: navy),
          SizedBox(width: 10),
          Text('Forgot Password?'),
        ]),
        content: const Text(
          'Please contact Hostel Support or the Admin office with your Student ID to reset your password.\n\nSupport Desk: +880 1700-000000',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: navy),
            onPressed: () => Navigator.pop(d),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon, {Widget? suffix, String? error}) => InputDecoration(
        labelText: label,
        errorText: error,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF1F4F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(children: [
                    const Reveal(Logo(size: 92)),
                    const SizedBox(height: 18),
                    const Reveal(i: 1, Text(appName, style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 1))),
                    const SizedBox(height: 4),
                    Reveal(i: 1, Text(tagline.toUpperCase(), style: const TextStyle(color: amber, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 3))),
                    const SizedBox(height: 28),
                    Reveal(
                      i: 2,
                      Theme(
                        data: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: navy, secondary: amber)),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [BoxShadow(color: Colors.black.withAlpha(60), blurRadius: 40, offset: const Offset(0, 20))],
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Welcome back', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: navy)),
                            const SizedBox(height: 2),
                            const Text('Sign in to continue', style: TextStyle(color: Colors.black54)),
                            const SizedBox(height: 16),
                            Wrap(spacing: 8, children: [
                              for (final e in roles.entries)
                                ChoiceChip(
                                  avatar: Icon(e.value, size: 18),
                                  label: Text(cap(e.key)),
                                  selected: role == e.key,
                                  onSelected: (_) => setState(() {
                                    role = e.key;
                                    u.text = e.key == 'student' ? '' : e.key;
                                    p.clear();
                                    err = null;
                                  }),
                                ),
                            ]),
                            const SizedBox(height: 16),
                            TextField(controller: u, decoration: _dec(role == 'student' ? 'Student ID' : 'Username', Icons.person_rounded)),
                            const SizedBox(height: 12),
                            TextField(
                              controller: p,
                              obscureText: hide,
                              onSubmitted: (_) => busy ? null : _go(),
                              decoration: _dec('Password', Icons.lock_rounded,
                                  error: err,
                                  suffix: IconButton(icon: Icon(hide ? Icons.visibility_rounded : Icons.visibility_off_rounded), onPressed: () => setState(() => hide = !hide))),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _forgotPassword,
                                child: const Text('Forgot Password?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: navy, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                onPressed: busy ? null : _go,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: busy
                                      ? const SizedBox(key: ValueKey('b'), width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                                      : const Text('Login', key: ValueKey('t'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Center(child: Text(role == 'student' ? 'Demo: 2024100000196 / student123' : 'Demo password: ${role}123', style: const TextStyle(fontSize: 12, color: Colors.black45))),
                            if (role == 'student') Center(child: TextButton(onPressed: () => go(context, const RegisterPage()), child: const Text('New student? Register here'))),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Reveal(i: 3, Text('Team Maverick · CSE346.6', style: TextStyle(color: Colors.white54, fontSize: 12))),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  String _greet() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon'