import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_config.dart';
import 'store.dart';
import 'student.dart';

// =========================================================
// DESIGN SYSTEM (was theme.dart — merged here)
// =========================================================
const Color ink = Color(0xFF0B1220);
const Color inkSoft = Color(0xFF334155);
const Color primary = Color(0xFF6366F1);
const Color primaryDark = Color(0xFF4F46E5);
const Color violet = Color(0xFF8B5CF6);
const Color mint = Color(0xFF10B981);
const Color coral = Color(0xFFF43F5E);
const Color amber = Color(0xFFF59E0B);
const Color sky = Color(0xFF0EA5E9);
const Color muted = Color(0xFF64748B);
const Color bg = Color(0xFFF6F7FB);
const Color surface = Color(0xFFFFFFFF);

// Legacy aliases (needed by store.dart / student.dart)
const Color navy = primaryDark;
const Color teal = mint;

const LinearGradient brandGradient = LinearGradient(
  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient darkBrandGradient = LinearGradient(
  colors: [Color(0xFF0B1220), Color(0xFF1E1B4B), Color(0xFF4F46E5)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient sosGradient = LinearGradient(
  colors: [Color(0xFFF43F5E), Color(0xFFBE123C)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient successGradient = LinearGradient(
  colors: [Color(0xFF10B981), Color(0xFF047857)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const List<BoxShadow> softShadow = [
  BoxShadow(color: Color(0x0A0B1220), blurRadius: 20, offset: Offset(0, 6)),
];
const List<BoxShadow> cardShadow = [
  BoxShadow(color: Color(0x0F0B1220), blurRadius: 28, offset: Offset(0, 10)),
];
const List<BoxShadow> glowShadow = [
  BoxShadow(color: Color(0x336366F1), blurRadius: 28, offset: Offset(0, 10)),
];

const RoundedRectangleBorder sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
);
const BoxConstraints sheetConstraints = BoxConstraints(maxWidth: 620);

LinearGradient gradientFor(Color c) => LinearGradient(
      colors: [c, Color.lerp(c, Colors.black, 0.22)!],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

// ---------- Responsive ----------
double sw(BuildContext c) => MediaQuery.of(c).size.width;
bool isDesktop(BuildContext c) => sw(c) >= 1100;

int gridCols(BuildContext c) {
  final w = sw(c);
  if (w < 600) return 2;
  if (w < 900) return 3;
  if (w < 1400) return 4;
  return 5;
}

class AppBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const AppBody({super.key, required this.child, this.maxWidth = 1100});
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

// ---------- Reusable widgets ----------
class GradientIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Gradient gradient;
  final double padding;
  final double radius;
  const GradientIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.gradient = brandGradient,
    this.padding = 10,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: glowShadow,
        ),
        child: Icon(icon, color: Colors.white, size: size),
      );
}

class PressCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius radius;
  final List<BoxShadow>? shadows;
  const PressCard({
    super.key,
    required this.child,
    this.onTap,
    this.radius = const BorderRadius.all(Radius.circular(20)),
    this.shadows,
  });

  @override
  State<PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<PressCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => _c.forward(),
        onTapUp: (_) => _c.reverse(),
        onTapCancel: () => _c.reverse(),
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: widget.radius,
              boxShadow: widget.shadows ?? softShadow,
            ),
            child: ClipRRect(
              borderRadius: widget.radius,
              child: widget.child,
            ),
          ),
        ),
      );
}

// =========================================================
// DATE/TIME PICKERS
// =========================================================
bool _isDateField(String k) => ['date', 'outDate', 'returnDate'].contains(k);
bool _isTimeField(String k) =>
    ['time', 'arrivedAt', 'inTime', 'outTime'].contains(k);

Future<void> pickDateInto(BuildContext ctx, TextEditingController ctl) async {
  final now = DateTime.now();
  DateTime initial = now;
  try {
    if (ctl.text.trim().isNotEmpty) {
      final p = ctl.text.trim().split('-');
      if (p.length == 3) {
        initial = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
      }
    }
  } catch (_) {}
  final picked = await showDatePicker(
    context: ctx,
    initialDate: initial,
    firstDate: DateTime(now.year - 2),
    lastDate: DateTime(now.year + 2),
    builder: (c, child) => Theme(
      data: Theme.of(c)
          .copyWith(colorScheme: const ColorScheme.light(primary: primary)),
      child: child!,
    ),
  );
  if (picked != null) {
    ctl.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }
}

Future<void> pickTimeInto(BuildContext ctx, TextEditingController ctl) async {
  TimeOfDay initial = TimeOfDay.now();
  try {
    if (ctl.text.trim().isNotEmpty) {
      final p = ctl.text.trim().split(':');
      if (p.length >= 2) {
        initial = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
      }
    }
  } catch (_) {}
  final picked = await showTimePicker(
    context: ctx,
    initialTime: initial,
    builder: (c, child) => Theme(
      data: Theme.of(c)
          .copyWith(colorScheme: const ColorScheme.light(primary: primary)),
      child: child!,
    ),
  );
  if (picked != null) {
    ctl.text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }
}

// =========================================================
// MAIN
// =========================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  await Store.i.init();
  runApp(const HostelApp());
}

ThemeData _buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: violet,
      tertiary: mint,
      surface: surface,
      error: coral,
    ),
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink).copyWith(
          displaySmall: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              color: ink,
              height: 1.1),
          headlineSmall: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: ink),
          titleLarge: const TextStyle(
              fontSize: 17, fontWeight: FontWeight.w700, color: ink),
          titleMedium: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700, color: ink),
          bodyMedium: const TextStyle(fontSize: 14, color: ink),
          bodySmall: const TextStyle(fontSize: 12, color: muted),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 18,
        letterSpacing: -0.4,
        color: ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(
            fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.2),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        minimumSize: const Size(0, 52),
        side: BorderSide(color: primary.withAlpha(80)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: muted, fontSize: 14),
      labelStyle: const TextStyle(color: muted, fontSize: 14),
      prefixIconColor: primary,
      suffixIconColor: muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: coral, width: 1.4),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: const Color(0xFFF1F5F9),
      selectedColor: primary,
      labelStyle: const TextStyle(
          fontWeight: FontWeight.w700, fontSize: 13, color: ink),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: surface,
      shape: sheetShape,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle:
          const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(
        color: Color(0xFFE2E8F0), thickness: 1, space: 1),
  );
}

class HostelApp extends StatelessWidget {
  const HostelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SEU Smart Hostel',
      theme: _buildTheme(),
      home: ListenableBuilder(
        listenable: Store.i,
        builder: (_, __) {
          final r = Store.i.role;
          if (r.isEmpty) return const LoginPage();
          if (r == 'student') return const StudentHome();
          return const StaffShell();
        },
      ),
    );
  }
}

// =========================================================
// LOGIN
// =========================================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String role = 'student';
  final u = TextEditingController(text: '2211221122');
  final p = TextEditingController(text: '123456');
  bool hidePw = true;
  bool loading = false;
  String? err;

  @override
  void dispose() {
    u.dispose();
    p.dispose();
    super.dispose();
  }

  void _selectRole(String r) {
    setState(() {
      role = r;
      err = null;
      if (r == 'student') {
        u.text = '2211221122';
        p.text = '123456';
      } else {
        u.text = r;
        p.text = '${r}123';
      }
    });
  }

  Future<void> _submit() async {
    if (loading) return;
    setState(() {
      loading = true;
      err = null;
    });
    final res = await Store.i.login(u.text, p.text);
    if (!mounted) return;
    setState(() {
      loading = false;
      err = res;
    });
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  Widget _brandPanel() {
    return Container(
      decoration: const BoxDecoration(gradient: darkBrandGradient),
      child: Stack(
        children: [
          Positioned(
              top: -80,
              right: -60,
              child: _blob(260, Colors.white.withAlpha(14))),
          Positioned(
              bottom: -100,
              left: -80,
              child: _blob(300, Colors.white.withAlpha(10))),
          Positioned(
              top: 140,
              left: 40,
              child: _blob(120, Colors.white.withAlpha(16))),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const GradientIcon(Icons.apartment_rounded,
                    size: 40, padding: 16, radius: 20),
                const SizedBox(height: 32),
                const Text(
                  'SEU\nSmart Hostel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(24),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Role-Based Management Portal',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4),
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'One platform for students, wardens,\nguards and admins.',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _formCard() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(24),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Welcome back 👋',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: ink)),
          const SizedBox(height: 6),
          const Text('Sign in to continue',
              style: TextStyle(color: muted, fontSize: 14)),
          const SizedBox(height: 24),
          const Text('I am a…',
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 13, color: ink)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['student', 'admin', 'warden', 'guard'].map((r) {
              final active = role == r;
              return GestureDetector(
                onTap: () => _selectRole(r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: active ? brandGradient : null,
                    color: active ? null : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: active ? glowShadow : null,
                  ),
                  child: Text(
                    r[0].toUpperCase() + r.substring(1),
                    style: TextStyle(
                      color: active ? Colors.white : ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: u,
            decoration: InputDecoration(
              labelText: role == 'student' ? 'Student ID' : 'Username',
              prefixIcon: const Icon(Icons.person_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: p,
            obscureText: hidePw,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_rounded),
              suffixIcon: IconButton(
                icon: Icon(hidePw
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded),
                onPressed: () => setState(() => hidePw = !hidePw),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (err != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline_rounded, color: coral, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(err!,
                      style: const TextStyle(
                          color: Color(0xFFB91C1C),
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ),
              ]),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: brandGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: glowShadow,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: loading ? null : _submit,
                  child: Center(
                    child: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.4, color: Colors.white))
                        : const Text('Sign In',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                  onPressed: _forgotPassword,
                  child: const Text('Forgot Password?')),
              TextButton(
                  onPressed: _openRegister,
                  child: const Text('New Student →')),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = sw(context) >= 900;
    return Scaffold(
      backgroundColor: bg,
      body: desktop
          ? Row(children: [
              Expanded(flex: 5, child: _brandPanel()),
              Expanded(flex: 4, child: Center(child: _formCard())),
            ])
          : Container(
              decoration: const BoxDecoration(gradient: darkBrandGradient),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const GradientIcon(Icons.apartment_rounded,
                            size: 32, padding: 14, radius: 18),
                        const SizedBox(height: 14),
                        const Text('SEU Smart Hostel',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.5)),
                        const Text('Role-Based Management Portal',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 20),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: _formCard(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  // ---------- ID PICKER ----------
  void _openIdPicker(BuildContext sheetCtx, TextEditingController ctl) {
    final searchCtl = TextEditingController();
    showModalBottomSheet(
      context: sheetCtx,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final ids = Store.i.availableIds
              .where((id) => id.contains(searchCtl.text.trim()))
              .toList();
          return Padding(
            padding: EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SizedBox(
              height: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const GradientIcon(Icons.pin_rounded, size: 18),
                    const SizedBox(width: 12),
                    const Text('Select Available ID',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 4),
                  Text('${Store.i.availableIds.length} IDs available',
                      style: const TextStyle(color: muted, fontSize: 12)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: searchCtl,
                    onChanged: (_) => set(() {}),
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search ID…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: searchCtl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                searchCtl.clear();
                                set(() {});
                              })
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ids.isEmpty
                        ? const Center(
                            child: Text('No matching IDs available',
                                style: TextStyle(color: muted)))
                        : ListView.separated(
                            itemCount: ids.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 6),
                            itemBuilder: (_, i) => InkWell(
                              onTap: () {
                                ctl.text = ids[i];
                                Navigator.pop(ctx);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Row(children: [
                                  GradientIcon(
                                    Icons.badge_rounded,
                                    size: 14,
                                    padding: 8,
                                    radius: 10,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(ids[i],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
                                  const Spacer(),
                                  const Icon(Icons.chevron_right_rounded,
                                      color: muted),
                                ]),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openRegister() {
    final ctls = {
      'sid': TextEditingController(),
      'name': TextEditingController(),
      'dept': TextEditingController(text: 'CSE'),
      'semester': TextEditingController(text: '1st'),
      'age': TextEditingController(text: '20'),
      'phone': TextEditingController(),
      'address': TextEditingController(),
      'guardian': TextEditingController(),
      'pw': TextEditingController(),
    };
    String gender = 'Male';
    String? regErr;
    bool busy = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(sheet).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Student Registration',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4)),
                const SizedBox(height: 4),
                const Text(
                    'Pick from available IDs assigned by the university.',
                    style: TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 18),
                TextField(
                  controller: ctls['sid'],
                  readOnly: true,
                  onTap: () => _openIdPicker(sheet, ctls['sid']!),
                  decoration: InputDecoration(
                    labelText: 'Student ID (tap to select)',
                    prefixIcon: const Icon(Icons.badge_rounded),
                    suffixIcon: IconButton(
                        icon: const Icon(Icons.search_rounded),
                        onPressed: () =>
                            _openIdPicker(sheet, ctls['sid']!)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctls['name'],
                  decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_rounded)),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: ctls['dept'],
                      decoration: const InputDecoration(
                          labelText: 'Department',
                          prefixIcon: Icon(Icons.school_rounded)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: ctls['semester'],
                      decoration: const InputDecoration(
                          labelText: 'Semester',
                          prefixIcon: Icon(Icons.timeline_rounded)),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: gender,
                      items: ['Male', 'Female']
                          .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => set(() => gender = v!),
                      decoration: const InputDecoration(
                          labelText: 'Gender',
                          prefixIcon: Icon(Icons.wc_rounded)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: ctls['age'],
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Age',
                          prefixIcon: Icon(Icons.cake_rounded)),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                TextField(
                  controller: ctls['phone'],
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_rounded)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctls['guardian'],
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'Guardian Phone',
                      prefixIcon: Icon(Icons.contact_phone_rounded)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctls['address'],
                  decoration: const InputDecoration(
                      labelText: 'Home Address',
                      prefixIcon: Icon(Icons.home_rounded)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctls['pw'],
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Password (min 6)',
                      prefixIcon: Icon(Icons.lock_rounded)),
                ),
                if (regErr != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(regErr!,
                        style: const TextStyle(color: coral)),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: brandGradient,
                        borderRadius: BorderRadius.circular(16)),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: busy
                            ? null
                            : () async {
                                if (ctls['sid']!.text.trim().isEmpty) {
                                  set(() =>
                                      regErr = 'Please select a Student ID');
                                  return;
                                }
                                set(() {
                                  busy = true;
                                  regErr = null;
                                });
                                final e = await Store.i.register({
                                  'sid': ctls['sid']!.text.trim(),
                                  'name': ctls['name']!.text.trim(),
                                  'dept': ctls['dept']!.text.trim(),
                                  'semester': ctls['semester']!.text.trim(),
                                  'gender': gender,
                                  'age': ctls['age']!.text.trim(),
                                  'phone': ctls['phone']!.text.trim(),
                                  'address': ctls['address']!.text.trim(),
                                  'guardian': ctls['guardian']!.text.trim(),
                                }, ctls['pw']!.text.trim());
                                if (!sheet.mounted) return;
                                if (e != null) {
                                  set(() {
                                    busy = false;
                                    regErr = e;
                                  });
                                } else {
                                  Navigator.pop(sheet);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(
                                      content: Text(
                                          'Registration submitted! Wait for Admin approval.'),
                                    ));
                                  }
                                }
                              },
                        child: Center(
                          child: busy
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.4, color: Colors.white))
                              : const Text('Submit Registration',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _forgotPassword() {
    final sidCtl =
        TextEditingController(text: role == 'student' ? u.text.trim() :
