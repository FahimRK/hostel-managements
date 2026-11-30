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
  'students': Color(0xFF4F46E5), 'rooms': Color(0xFF0EA5E9), 'payments': Color(0xFF10B981),
  'attendance': Color(0xFF8B5CF6), 'food': Color(0xFFF97316), 'staff': Color(0xFF14B8A6),
  'complaints': Color(0xFFEF4444), 'notices': Color(0xFFF59E0B), 'visitors': Color(0xFF475569), 'requests': Color(0xFFEC4899),
};

Color shade(Color c, [double t = .28]) => Color.lerp(c, Colors.black, t)!;
String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
double iv(double v, double a, double b) => ((v - a) / (b - a)).clamp(0.0, 1.0).toDouble();
Widget orb(double s, Color c) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: c));

void go(BuildContext c, Widget p) => Navigator.push(
      c,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, a, __) => p,
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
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

/// Fade + slide-up entrance. Higher [i] = slightly later.
class Reveal extends StatelessWidget {
  final Widget child;
  final int i;
  const Reveal(this.child, {this.i = 0, super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 400 + i * 90),
        curve: Curves.easeOutCubic,
        builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: ch)),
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
            duration: const Duration(milliseconds: 500),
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
  late final AnimationController ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2700), () {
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
  static const roles = {'admin': Icons.admin_panel_settings_rounded, 'warden': Icons.supervisor_account_rounded, 'guard': Icons.shield_rounded, 'student': Icons.school_rounded};

  Future<void> _go() async {
    setState(() {
      busy = true;
      err = null;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final e = await Store.i.login(u.text, p.text);
    if (e != null) {
      setState(() {
        busy = false;
        err = e;
      });
    }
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
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: navy, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                onPressed: busy ? null : _go,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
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
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.i;
    const statIcons = [Icons.school_rounded, Icons.meeting_room_rounded, Icons.payments_rounded, Icons.report_problem_rounded, Icons.security_rounded, Icons.badge_rounded, Icons.how_to_reg_rounded];
    const statColors = [Color(0xFF4F46E5), Color(0xFF0EA5E9), Color(0xFFEF4444), Color(0xFFF97316), Color(0xFF475569), Color(0xFF14B8A6), Color(0xFF8B5CF6)];
    return ListenableBuilder(
      listenable: s,
      builder: (c, _) {
        final mods = s.visible;
        final stats = s.stats.entries.toList();
        return Scaffold(
          body: CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                child: Backdrop(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 26),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Logo(size: 46),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(_greet(), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                              Text('Welcome, ${cap(s.role)}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                            ]),
                          ),
                          IconButton(tooltip: 'Logout', onPressed: s.logout, icon: const Icon(Icons.logout_rounded, color: Colors.white)),
                        ]),
                        const SizedBox(height: 18),
                        Text('$appName  •  ${today()}', style: const TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: .5)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            if (s.role == 'admin')
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 118,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 16, 4, 0),
                    itemCount: stats.length,
                    itemBuilder: (_, i) => Reveal(
                      i: i,
                      Container(
                        width: 142,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [statColors[i], shade(statColors[i])]),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Icon(statIcons[i], color: Colors.white70, size: 22),
                          Text(stats[i].value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                          Text(stats[i].key, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 10), child: Text('Modules', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 200, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 1.05),
                delegate: SliverChildBuilderDelegate((c, i) => Reveal(i: i, ModuleTile(mods[i])), childCount: mods.length),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class ModuleTile extends StatelessWidget {
  final Module m;
  const ModuleTile(this.m, {super.key});
  @override
  Widget build(BuildContext context) {
    final col = modColor[m.id] ?? navy;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: () => go(context, ModulePage(m)),
        child: Stack(children: [
          Positioned(top: -30, right: -30, child: orb(100, col.withAlpha(28))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), gradient: LinearGradient(colors: [col, shade(col)])),
                child: Icon(m.icon, color: Colors.white),
              ),
              const Spacer(),
              Text(m.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('${m.rows.length} records', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
          ),
        ]),
      ),
    );
  }
}

Widget? badge(Rec r) {
  final s = r['status'] ?? r['flag'];
  if (s == null || s.isEmpty) return null;
  const good = ['Paid', 'Present', 'Served', 'Resolved', 'Normal', 'Approved'];
  const bad = ['Unpaid', 'Absent', 'Pending', 'Incident', 'Rejected'];
  final c = good.contains(s) ? const Color(0xFF16A34A) : (bad.contains(s) ? const Color(0xFFDC2626) : const Color(0xFFD97706));
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: c.withAlpha(30), borderRadius: BorderRadius.circular(20)),
    child: Text(s, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

void showReceipt(BuildContext c, Rec r) {
  Widget kv(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(a, style: const TextStyle(color: Colors.grey)), Text(b, style: const TextStyle(fontWeight: FontWeight.w700))]),
      );
  showDialog(
    context: c,
    builder: (d) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, v, ch) => Transform.scale(scale: v, child: ch),
          child: const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 64),
        ),
        const SizedBox(height: 8),
        const Text('Payment Receipt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text('#R${r.hashCode.abs() % 100000}', style: const TextStyle(color: Colors.grey)),
        const Divider(height: 24),
        kv('Student', r['student'] ?? ''),
        kv('Month', r['month'] ?? ''),
        kv('Method', r['method'] ?? ''),
        kv('Date', r['date'] ?? ''),
        const Divider(height: 24),
        kv('Amount', '৳${r['amount']}'),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Close'))],
    ),
  );
}

class ModulePage extends StatefulWidget {
  final Module m;
  final String? title, addTitle;
  final bool Function(Rec)? filter;
  final bool canAdd, canDelete;
  final List<String>? formKeys;
  final Rec preset;
  const ModulePage(this.m,
      {this.title, this.addTitle, this.filter, this.canAdd = true, this.canDelete = true, this.formKeys, this.preset = const <String, String>{}, super.key});
  @override
  State<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<ModulePage> {
  String q = '';
  Module get m => widget.m;
  Color get col => modColor[m.id] ?? navy;
  bool get staff => Store.i.role != 'student';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (c, _) {
          final add = widget.canAdd && m.id != 'requests';
          final del = widget.canDelete && m.id != 'requests';
          final title = widget.title ?? m.title;
          final rows = m.rows
              .where((r) => (widget.filter?.call(r) ?? true) && (q.isEmpty || r.values.any((v) => v.toLowerCase().contains(q.toLowerCase()))))
              .toList();
          if (m.id == 'notices') {
            rows.sort((a, b) => (b['pinned'] == 'Yes' ? 1 : 0) - (a['pinned'] == 'Yes' ? 1 : 0));
          }
          return Scaffold(
            floatingActionButton: add
                ? FloatingActionButton.extended(
                    onPressed: () => _form(c),
                    backgroundColor: col,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(widget.addTitle ?? 'Add'),
                  )
                : null,
            body: Column(children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col, shade(col, .4)]),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 8, 18),
                    child: Column(children: [
                      Row(children: [
                        IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
                        Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800))),
                        if (staff) IconButton(tooltip: 'Copy as CSV', onPressed: () => _csv(c), icon: const Icon(Icons.file_copy_rounded, color: Colors.white)),
                      ]),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
                        child: TextField(
                          onChanged: (v) => setState(() => q = v),
                          cursorColor: Colors.white,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            hintStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withAlpha(40),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(m.icon, size: 72, color: col.withAlpha(90)),
                          const SizedBox(height: 10),
                          const Text('Nothing here yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          if (add) const Text('Tap the button to create one', style: TextStyle(color: Colors.grey)),
                        ]),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                        itemCount: rows.length,
                        itemBuilder: (c, i) {
                          final r = rows[i];
                          final card = Card(
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                              leading: CircleAvatar(backgroundColor: col.withAlpha(30), child: Icon(m.icon, color: col, size: 20)),
                              title: Text(r[m.titleKey] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text(m.sub(r), maxLines: 3, overflow: TextOverflow.ellipsis),
                              trailing: badge(r),
                              onTap: () => _tap(c, r),
                            ),
                          );
                          if (!del) return card;
                          return Dismissible(
                            key: ObjectKey(r),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 22),
                              decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(18)),
                              child: const Icon(Icons.delete_rounded, color: Colors.white),
                            ),
                            onDismissed: (_) => Store.i.remove(m, r),
                            child: card,
                          );
                        },
                      ),
              ),
            ]),
          );
        },
      );

  void _tap(BuildContext c, Rec r) {
    if (m.id == 'payments') {
      if (r['status'] == 'Paid') {
        showReceipt(c, r);
      } else {
        _pay(c, r);
      }
    } else if (m.id == 'complaints' && staff) {
      const s = ['Pending', 'In progress', 'Resolved'];
      r['status'] = s[(s.indexOf(r['status']!) + 1) % 3];
      Store.i.save(m, r);
    } else if (m.id == 'requests' && r['status'] == 'Pending') {
      _decide(c, r);
    }
  }

  static const _sheetShape = RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28)));

  void _csv(BuildContext c) {
    String q(String? v) => '"${(v ?? '').replaceAll('"', '""')}"';
    final head = m.fields.map((f) => q(f.label)).join(',');
    final body = m.rows.map((r) => m.fields.map((f) => q(r[f.key])).join(',')).join('\n');
    Clipboard.setData(ClipboardData(text: '$head\n$body'));
    ScaffoldMessenger.of(c).showSnackBar(const SnackBar(behavior: SnackBarBehavior.floating, content: Text('CSV copied to clipboard')));
  }

  void _pay(BuildContext c, Rec r) {
    final opts = staff ? ['Cash', 'bKash', 'Nagad', 'Card'] : ['bKash', 'Nagad', 'Card'];
    var method = opts.first;
    final amt = n(r['due']) > 0 ? r['due'] : r['amount'];
    showModalBottomSheet(
      context: c,
      showDragHandle: true,
      shape: _sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pay ৳$amt', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text('${r['month']} hostel fee', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            const Text('Payment method', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [for (final o in opts) ChoiceChip(label: Text(o), selected: method == o, onSelected: (_) => set(() => method = o))]),
            const SizedBox(height: 8),
            const Text('Demo mode: no real money is moved.', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: col, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () {
                  r['status'] = 'Paid';
                  r['due'] = '0';
                  r['method'] = method;
                  r['date'] = today();
                  Store.i.save(m, r);
                  Navigator.pop(sheet);
                  showReceipt(c, r);
                },
                child: const Text('Confirm payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _decide(BuildContext c, Rec r) {
    final room = TextEditingController();
    String? error;
    showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      showDragHandle: true,
      shape: _sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(sheet).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r['name'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('ID ${r['sid']} • ${r['dept']} • Sem ${r['semester']}'),
            Text('Phone ${r['phone']} • Guardian ${r['guardian']}'),
            const SizedBox(height: 14),
            TextField(
              controller: room,
              decoration: InputDecoration(labelText: 'Assign room no (optional)', filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
            ),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600))),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50), foregroundColor: const Color(0xFFDC2626)),
                  onPressed: () {
                    Store.i.reject(r);
                    Navigator.pop(sheet);
                  },
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 50), backgroundColor: col),
                  onPressed: () {
                    final e = Store.i.approve(r, room.text.trim());
                    if (e != null) {
                      set(() => error = e);
                    } else {
                      Navigator.pop(sheet);
                    }
                  },
                  child: const Text('Approve'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _form(BuildContext c) {
    final fs = m.fields.where((f) => widget.formKeys == null || widget.formKeys!.contains(f.key)).toList();
    final ctl = {for (final f in fs) f.key: TextEditingController(text: f.options?.first ?? (f.key == 'date' ? today() : ''))};
    String? error;
    showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: _sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(sheet).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.addTitle ?? 'Add ${m.title}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              for (final f in fs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: f.options != null
                      ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(f.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 8, runSpacing: 4, children: [
                            for (final o in f.options!) ChoiceChip(label: Text(o), selected: ctl[f.key]!.text == o, onSelected: (_) => set(() => ctl[f.key]!.text = o)),
                          ]),
                        ])
                      : TextField(
                          controller: ctl[f.key],
                          keyboardType: f.number ? TextInputType.number : null,
                          decoration: InputDecoration(labelText: f.label, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
                        ),
                ),
              if (error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(error!, style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600))),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: col, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: () {
                    final r = <String, String>{for (final f in m.fields) f.key: ctl[f.key]?.text.trim() ?? '', ...widget.preset};
                    final e = Store.i.add(m, r);
                    if (e != null) {
                      set(() => error = e);
                      return;
                    }
                    Navigator.pop(sheet);
                    if (m.id == 'payments' && r['status'] == 'Paid') showReceipt(c, r);
                  },
                  child: const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
