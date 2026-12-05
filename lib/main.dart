import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_config.dart';
import 'store.dart';
import 'student.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  await Store.i.init();
  runApp(const HostelApp());
}

class HostelApp extends StatelessWidget {
  const HostelApp({super.key});

  ThemeData _theme() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: violet,
        tertiary: mint,
        surface: Colors.white,
        error: coral,
      ),
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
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
          letterSpacing: -0.3,
          color: ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.2),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 50),
          side: BorderSide(color: primary.withAlpha(80)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SEU Smart Hostel',
      theme: _theme(),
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

// ============================================================
// LOGIN PAGE
// ============================================================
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
          Positioned(top: -80, right: -60, child: _blob(260, Colors.white.withAlpha(18))),
          Positioned(bottom: -100, left: -80, child: _blob(300, Colors.white.withAlpha(14))),
          Positioned(top: 140, left: 40, child: _blob(120, Colors.white.withAlpha(20))),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: const Icon(Icons.apartment_rounded,
                      color: Colors.white, size: 40),
                ),
                const SizedBox(height: 32),
                const Text(
                  'SEU\nSmart Hostel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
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
                  'One platform for students, wardens, guards and admins.',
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
            color: Colors.black.withAlpha(20),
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
                    boxShadow: active ? strongShadow : null,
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
                boxShadow: strongShadow,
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
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(Icons.apartment_rounded,
                              color: Colors.white, size: 32),
                        ),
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

  void _openIdPicker(BuildContext sheetCtx, TextEditingController ctl) {
    final searchCtl = TextEditingController();
    showModalBottomSheet(
      context: sheetCtx,
      isScrollControlled: true,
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
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            gradient: brandGradient,
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.pin_rounded,
                            color: Colors.white, size: 18),
                      ),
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
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          gradient: brandGradient,
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: Text(
                                        ids[i].substring(ids[i].length - 2),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800),
                                      ),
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
                  ]),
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
                  const Text('Pick from available IDs assigned by the university.',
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
                            .map((e) => DropdownMenuItem(
                                value: e, child: Text(e)))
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
                                    set(() => regErr =
                                        'Please select a Student ID');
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
                                        strokeWidth: 2.4,
                                        color: Colors.white))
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
                ]),
          ),
        ),
      ),
    );
  }

  void _forgotPassword() {
    final sidCtl =
        TextEditingController(text: role == 'student' ? u.text.trim() : '');
    final phoneCtl = TextEditingController();
    final otpCtl = TextEditingController();
    final newPwCtl = TextEditingController();
    final confirmCtl = TextEditingController();
    bool otpSent = false;
    bool busy = false;
    bool obscure = true;
    String? demoOtp, maskedPhone, dErr;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: brandGradient,
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.verified_user_rounded,
                          color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 12),
                    const Text('Reset Password',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    otpSent
                        ? 'Enter the 6-digit OTP sent to $maskedPhone.'
                        : 'Verify your Student ID and phone number to get a 6-digit OTP.',
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  if (otpSent && demoOtp != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: mint),
                      ),
                      child: Row(children: [
                        const Icon(Icons.sms_rounded, color: mint),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('Demo SMS ($maskedPhone): OTP $demoOtp',
                              style: const TextStyle(
                                  color: Color(0xFF065F46),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                        ),
                      ]),
                    ),
                  if (!otpSent) ...[
                    TextField(
                        controller: sidCtl,
                        decoration: const InputDecoration(
                            labelText: 'Student ID',
                            prefixIcon: Icon(Icons.badge_rounded))),
                    const SizedBox(height: 12),
                    TextField(
                        controller: phoneCtl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                            labelText: 'Registered Phone',
                            prefixIcon: Icon(Icons.phone_rounded))),
                  ] else ...[
                    TextField(
                        controller: otpCtl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(
                            labelText: 'OTP Code',
                            prefixIcon: Icon(Icons.pin_rounded))),
                    const SizedBox(height: 8),
                    TextField(
                        controller: newPwCtl,
                        obscureText: obscure,
                        decoration: InputDecoration(
                            labelText: 'New Password',
                            prefixIcon: const Icon(Icons.lock_reset_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(obscure
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded),
                              onPressed: () => set(() => obscure = !obscure),
                            ))),
                    const SizedBox(height: 12),
                    TextField(
                        controller: confirmCtl,
                        obscureText: obscure,
                        decoration: const InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: Icon(Icons.lock_outline_rounded))),
                  ],
                  if (dErr != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(dErr!,
                          style: const TextStyle(
                              color: coral, fontWeight: FontWeight.w600)),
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
                                  if (!otpSent) {
                                    set(() {
                                      busy = true;
                                      dErr = null;
                                    });
                                    final res = await Store.i
                                        .requestPasswordOtp(
                                            sidCtl.text, phoneCtl.text);
                                    if (!sheet.mounted) return;
                                    set(() {
                                      busy = false;
                                      if (res.error != null) {
                                        dErr = res.error;
                                      } else {
                                        otpSent = true;
                                        demoOtp = res.otp;
                                        maskedPhone = res.maskedPhone;
                                      }
                                    });
                                  } else {
                                    if (newPwCtl.text != confirmCtl.text) {
                                      set(() =>
                                          dErr = 'Passwords do not match');
                                      return;
                                    }
                                    set(() {
                                      busy = true;
                                      dErr = null;
                                    });
                                    final e = await Store.i
                                        .verifyOtpAndResetPassword(sidCtl.text,
                                            otpCtl.text, newPwCtl.text);
                                    if (!sheet.mounted) return;
                                    if (e != null) {
                                      set(() {
                                        busy = false;
                                        dErr = e;
                                      });
                                    } else {
                                      Navigator.pop(sheet);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                          content: Text(
                                              'Password reset successful!'),
                                        ));
                                      }
                                    }
                                  }
                                },
                          child: Center(
                            child: busy
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white))
                                : Text(otpSent ? 'Verify & Update' : 'Send OTP',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (otpSent)
                    Center(
                      child: TextButton(
                        onPressed: busy
                            ? null
                            : () async {
                                set(() {
                                  busy = true;
                                  dErr = null;
                                });
                                final res = await Store.i.requestPasswordOtp(
                                    sidCtl.text, phoneCtl.text);
                                if (!sheet.mounted) return;
                                set(() {
                                  busy = false;
                                  if (res.error != null) {
                                    dErr = res.error;
                                  } else {
                                    demoOtp = res.otp;
                                    otpCtl.clear();
                                  }
                                });
                              },
                        child: const Text('Resend OTP'),
                      ),
                    ),
                ]),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// STAFF SHELL
// ============================================================
class StaffShell extends StatelessWidget {
  const StaffShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final s = Store.i;
        final activeSos = s.mods['sos']!
            .rows
            .where((x) => x['status'] == 'Active')
            .toList();
        final pendingRegs = s.mods['requests']!
            .rows
            .where((x) => x['status'] == 'Pending')
            .length;
        final unread = s.unreadNotifCount;

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: AppBody(
              maxWidth: 1200,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: brandGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: strongShadow),
                      child: const Icon(Icons.apartment_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('SEU Smart Hostel',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              letterSpacing: -0.3)),
                    ),
                    _iconBtn(
                      icon: Icons.notifications_rounded,
                      badge: unread,
                      onTap: () => _openStaffNotifs(context, s),
                    ),
                    const SizedBox(width: 8),
                    _iconBtn(
                      icon: Icons.logout_rounded,
                      onTap: s.logout,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: darkBrandGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: strongShadow,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -20,
                          right: -20,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withAlpha(20),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(35),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s.role.toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                    letterSpacing: 1.2),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Welcome back!',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.6),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Here\'s what\'s happening in your hostel today.',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (s.syncError != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: const Color(0xFFFECACA))),
                      child: Text(s.syncError!,
                          style: const TextStyle(
                              color: Color(0xFFB91C1C),
                              fontWeight: FontWeight.w600)),
                    ),
                  if (activeSos.isNotEmpty)
                    InkWell(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ModulePage(m: s.mods['sos']!))),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: sosGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                                color: coral.withAlpha(70),
                                blurRadius: 24,
                                offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: Colors.white.withAlpha(50),
                                borderRadius: BorderRadius.circular(14)),
                            child: const Icon(Icons.sos_rounded,
                                color: Colors.white, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${activeSos.length} ACTIVE SOS',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          letterSpacing: 0.3)),
                                  Text(
                                    '${activeSos.first['name']} • Room ${activeSos.first['room']}',
                                    style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12),
                                  ),
                                ]),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: Colors.white),
                        ]),
                      ),
                    ),
                  Row(children: [
                    _statCard('Students', '${s.mods['students']!.rows.length}',
                        sky, Icons.school_rounded),
                    const SizedBox(width: 12),
                    _statCard('Rooms', '${s.mods['rooms']!.rows.length}', mint,
                        Icons.meeting_room_rounded),
                    const SizedBox(width: 12),
                    _statCard(
                        s.role == 'admin' ? 'Pending' : 'Active SOS',
                        s.role == 'admin'
                            ? '$pendingRegs'
                            : '${activeSos.length}',
                        coral,
                        s.role == 'admin'
                            ? Icons.how_to_reg_rounded
                            : Icons.sos_rounded),
                  ]),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RoomDirectoryPage())),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: successGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: mint.withAlpha(70),
                              blurRadius: 24,
                              offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: Colors.white.withAlpha(60),
                              borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.apartment_rounded,
                              color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Room Directory',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                        letterSpacing: -0.2)),
                                SizedBox(height: 2),
                                Text('কার রুমে কে আছে — নাম, ID, dept সব দেখো',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12)),
                              ]),
                        ),
                        const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(children: [
                    const Text('Modules',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text('${s.visibleMods.length}',
                          style: const TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridCols(context),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.15,
                    ),
                    itemCount: s.visibleMods.length,
                    itemBuilder: (_, idx) {
                      final m = s.visibleMods[idx];
                      return InkWell(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ModulePage(m: m))),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: gradientFor(m.color),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                  color: m.color.withAlpha(60),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8)),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(60),
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: Icon(m.icon,
                                          color: Colors.white, size: 20),
                                    ),
                                    Text('${m.rows.length}',
                                        style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: -0.5)),
                                  ]),
                              Text(m.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: Colors.white,
                                      letterSpacing: -0.2)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _iconBtn(
      {required IconData icon, int? badge, required VoidCallback onTap}) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: softShadow),
            child: Icon(icon, color: ink, size: 20),
          ),
        ),
        if (badge != null && badge > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              decoration:
                  const BoxDecoration(color: coral, shape: BoxShape.circle),
              child: Text('$badge',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w800)),
            ),
          ),
      ],
    );
  }

  Widget _statCard(String label, String val, Color c, IconData icon) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: softShadow),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: c.withAlpha(28), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: c, size: 18),
            ),
            const SizedBox(height: 12),
            Text(val,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: ink,
                    letterSpacing: -0.8)),
            Text(label,
                style: const TextStyle(
                    color: muted, fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  void _openStaffNotifs(BuildContext c, Store s) {
    s.markAllNotifsRead();
    final list = s.myNotifications;
    showModalBottomSheet(
      context: c,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notifications',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (list.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No notifications yet.',
                        style: TextStyle(color: muted)))
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: list.length,
                    itemBuilder: (_, idx) {
                      final n = list[idx];
                      final urgent = n['urgent'] == 'true';
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: urgent
                              ? const Color(0xFFFEF2F2)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    color: urgent ? coral : primary,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Icon(
                                  urgent
                                      ? Icons.warning_rounded
                                      : Icons.notifications_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(n['title'] ?? '',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13)),
                                      Text(n['body'] ?? '',
                                          style: const TextStyle(
                                              color: muted, fontSize: 12)),
                                      Text(n['time'] ?? '',
                                          style: const TextStyle(
                                              color: muted, fontSize: 10)),
                                    ]),
                              ),
                            ]),
                      );
                    },
                  ),
                ),
            ]),
      ),
    );
  }
}

// ============================================================
// ROOM DIRECTORY
// ============================================================
class RoomDirectoryPage extends StatefulWidget {
  const RoomDirectoryPage({super.key});
  @override
  State<RoomDirectoryPage> createState() => _RoomDirectoryPageState();
}

class _RoomDirectoryPageState extends State<RoomDirectoryPage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final rooms = Store.i.getRoomsWithOccupants();
        final nums = rooms.keys.toList()..sort();
        final filtered = nums.where((r) => r.contains(_search.trim())).toList();

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(title: const Text('Room Directory')),
          body: AppBody(
            maxWidth: 1000,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search room number…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text('No rooms found.',
                              style: TextStyle(color: muted)))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final num = filtered[i];
                            final room = Store.i.mods['rooms']!.rows.firstWhere(
                                (r) => r['room'] == num,
                                orElse: () => const {});
                            final occ = rooms[num]!;
                            final cap =
                                int.tryParse(room['capacity'] ?? '0') ?? 0;
                            final full = cap > 0 && occ.length >= cap;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: softShadow),
                              child: ExpansionTile(
                                shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(20))),
                                collapsedShape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(20))),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: gradientFor(full ? coral : mint),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.meeting_room_rounded,
                                      color: Colors.white, size: 20),
                                ),
                                title: Text('Room $num',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15)),
                                subtitle: Text(
                                  '${occ.length}/$cap • ${room['floor'] ?? '-'} floor • ${room['type'] ?? '-'}',
                                  style: const TextStyle(
                                      fontSize: 12, color: muted),
                                ),
                                children: [
                                  if (occ.isEmpty)
                                    const Padding(
                                      padding:
                                          EdgeInsets.fromLTRB(16, 0, 16, 16),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                            'No students in this room yet.',
                                            style: TextStyle(
                                                color: muted,
                                                fontStyle:
                                                    FontStyle.italic)),
                                      ),
                                    )
                                  else
                                    ...occ.map((s) => ListTile(
                                          leading: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                                gradient: brandGradient,
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            child: Text(
                                              (s['name'] ?? '?')
                                                  .substring(0, 1)
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12),
                                            ),
                                          ),
                                          title: Text(s['name'] ?? 'Unknown',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                          subtitle: Text(
                                              'ID: ${s['sid']} • ${s['dept']} (${s['semester']})'),
                                        )),
                                  const SizedBox(height: 6),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// MODULE PAGE
// ============================================================
class ModulePage extends StatefulWidget {
  final Mod m;
  const ModulePage({super.key, required this.m});
  @override
  State<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<ModulePage> {
  final TextEditingController _searchCtl = TextEditingController();
  String q = '';

  Mod get m => widget.m;

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final role = Store.i.role;
        final canAdd = m.canAdd.contains(role);
        final rows = m.rows.where((r) {
          if (q.trim().isEmpty) return true;
          return r.values.any((v) => v.toLowerCase().contains(q.toLowerCase()));
        }).toList();

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(title: Text(m.title)),
          floatingActionButton: canAdd
              ? FloatingActionButton.extended(
                  backgroundColor: m.color,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  onPressed: () => _openEditor(context, null),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add New',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                )
              : null,
          body: AppBody(
            maxWidth: 1000,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TextField(
                  controller: _searchCtl,
                  onChanged: (v) => setState(() => q = v),
                  decoration: InputDecoration(
                    hintText: 'Search ${m.title}…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: q.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchCtl.clear();
                              setState(() => q = '');
                            })
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                            Icon(Icons.inbox_rounded,
                                size: 60, color: m.color.withAlpha(80)),
                            const SizedBox(height: 12),
                            const Text('No records yet',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16)),
                            const Text('Tap + to add the first one',
                                style:
                                    TextStyle(color: muted, fontSize: 12)),
                          ]))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                        itemCount: rows.length,
                        itemBuilder: (_, idx) => _buildRowCard(context, rows[idx]),
                      ),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _statusPill(String status) {
    final good = {
      'Paid', 'Present', 'Approved', 'Verified', 'Resolved',
      'Handed Over', 'Returned', 'Completed', 'Recovered', 'Assisted',
      'Claimed', 'Active', 'Available', 'Action Taken',
    };
    final danger = {
      'Due', 'Absent', 'Rejected', 'Blocked', 'Issue Noted', 'Full',
    };
    final urgent = m.id == 'sos' && status == 'Active';
    final Color bgC, fgC;
    if (urgent || danger.contains(status)) {
      bgC = const Color(0xFFFEF2F2);
      fgC = const Color(0xFFB91C1C);
    } else if (good.contains(status)) {
      bgC = const Color(0xFFECFDF5);
      fgC = const Color(0xFF047857);
    } else {
      bgC = const Color(0xFFFFFBEB);
      fgC = const Color(0xFFB45309);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration:
          BoxDecoration(color: bgC, borderRadius: BorderRadius.circular(20)),
      child: Text(status,
          style: TextStyle(
              color: fgC, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }

  Widget _buildRowCard(BuildContext c, Rec r) {
    final role = Store.i.role;
    final titleKey = m.fields.isNotEmpty ? m.fields[0].key : '';
    final subKey = m.fields.length > 1 ? m.fields[1].key : '';
    final title = r[titleKey] ?? 'Record';
    final sub = r[subKey] ?? '';
    final status = r['status'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: softShadow),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          if (m.id == 'students') {
            _showStudentDetails(c, r);
          } else if (m.id == 'rooms') {
            _showRoomDetails(c, r);
          } else if (m.canEdit.contains(role)) {
            _openEditor(c, r);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: m.color.withAlpha(28),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(m.icon, color: m.color, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('$title ${sub.isNotEmpty ? "• $sub" : ""}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: -0.2)),
              ),
              if (status.isNotEmpty) _statusPill(status),
            ]),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: m.fields.skip(2).take(4).map((f) {
                final val = r[f.key] ?? '';
                if (val.isEmpty) return const SizedBox.shrink();
                return Text('${f.label}: $val',
                    style: const TextStyle(color: muted, fontSize: 12));
              }).toList(),
            ),
            _quickActions(c, r, role),
          ]),
        ),
      ),
    );
  }

  void _showRoomDetails(BuildContext c, Rec room) {
    final occ = Store.i.getOccupantsOfRoom(room['room'] ?? '');
    final cap = int.tryParse(room['capacity'] ?? '0') ?? 0;
    showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      gradient: successGradient,
                      borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.meeting_room_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Room ${room['room']}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(
                            '${room['floor'] ?? '-'} floor • ${room['type'] ?? '-'} • ${occ.length}/$cap occupied',
                            style: const TextStyle(color: muted, fontSize: 12)),
                      ]),
                ),
              ]),
              const Divider(height: 28),
              const Text('Occupants',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              if (occ.isEmpty)
                const Text('No students in this room yet.',
                    style: TextStyle(color: muted, fontStyle: FontStyle.italic))
              else
                ...occ.map((s) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              gradient: brandGradient,
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            (s['name'] ?? '?').substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s['name'] ?? 'Unknown',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                Text(
                                    'ID: ${s['sid']} • ${s['dept']} (${s['semester']})',
                                    style: const TextStyle(
                                        color: muted, fontSize: 11)),
                              ]),
                        ),
                      ]),
                    )),
            ]),
      ),
    );
  }

  Widget _quickActions(BuildContext c, Rec r, String role) {
    final buttons = <Widget>[];
    if (m.id == 'students' && role == 'admin') {
      buttons.add(OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: const Size(0, 40)),
        icon: const Icon(Icons.manage_accounts_rounded, size: 16),
        label: const Text('Manage'),
        onPressed: () => _showStudentDetails(c, r),
      ));
    } else if (m.id == 'requests' &&
        r['status'] == 'Pending' &&
        role == 'admin') {
      buttons.add(FilledButton(
        style: FilledButton.styleFrom(
            backgroundColor: mint, minimumSize: const Size(0, 40)),
        onPressed: () => _approveRegDialog(c, r),
        child: const Text('Approve'),
      ));
      buttons.add(OutlinedButton(
        style: OutlinedButton.styleFrom(
            foregroundColor: coral,
            side: const BorderSide(color: coral),
            minimumSize: const Size(0, 40)),
        onPressed: () => Store.i.rejectRegistration(r),
        child: const Text('Reject'),
      ));
    } else if (m.id == 'sos' && r['status'] != 'Resolved') {
      final next = r['status'] == 'Active' ? 'Responded' : 'Resolved';
      buttons.add(FilledButton(
        style: FilledButton.styleFrom(
            backgroundColor: coral, minimumSize: const Size(0, 40)),
        onPressed: () {
          final u = Map<String, String>.from(r)..['status'] = next;
          Store.i.save(m, u);
        },
        child: Text(next == 'Responded' ? 'Mark Responded' : 'Mark Resolved'),
      ));
    } else if (m.id == 'gatepass') {
      if (r['status'] == 'Pending' &&
          (role == 'warden' || role == 'admin')) {
        buttons.add(FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: mint, minimumSize: const Size(0, 40)),
          onPressed: () => Store.i.updateGatePassStatus(r, 'Approved'),
          child: const Text('Approve'),
        ));
        buttons.add(OutlinedButton(
          style: OutlinedButton.styleFrom(
              foregroundColor: coral,
              side: const BorderSide(color: coral),
              minimumSize: const Size(0, 40)),
          onPressed: () => Store.i.updateGatePassStatus(r, 'Rejected'),
          child: const Text('Reject'),
        ));
      } else if (r['status'] == 'Approved' &&
          (role == 'guard' || role == 'admin')) {
        buttons.add(FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: () => Store.i.updateGatePassStatus(r, 'Exited'),
          child: const Text('Confirm Exit'),
        ));
      } else if (r['status'] == 'Exited' &&
          (role == 'guard' || role == 'admin')) {
        buttons.add(FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: mint, minimumSize: const Size(0, 40)),
          onPressed: () => Store.i.updateGatePassStatus(r, 'Returned'),
          child: const Text('Confirm Return'),
        ));
      }
    } else if (m.id == 'parcels' && r['status'] == 'At Gate') {
      buttons.add(FilledButton(
        style: FilledButton.styleFrom(
            backgroundColor: violet, minimumSize: const Size(0, 40)),
        onPressed: () {
          final u = Map<String, String>.from(r)..['status'] = 'Handed Over';
          Store.i.save(m, u);
        },
        child: const Text('Mark Handed Over'),
      ));
    } else if (m.id == 'roomswap' &&
        r['status'] == 'Matched' &&
        (role == 'warden' || role == 'admin')) {
      buttons.add(FilledButton(
        style: FilledButton.styleFrom(
            backgroundColor: violet, minimumSize: const Size(0, 40)),
        onPressed: () {
          final e = Store.i.approveRoomSwap(r);
          ScaffoldMessenger.of(c)
              .showSnackBar(SnackBar(content: Text(e ?? 'Swap completed!')));
        },
        child: const Text('Approve Swap'),
      ));
    }

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(spacing: 8, children: buttons),
    );
  }

  void _approveRegDialog(BuildContext c, Rec req) {
    final roomCtl = TextEditingController();
    String? err;
    showDialog(
      context: c,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22)),
          title: Text('Approve ${req['name']}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: roomCtl,
                decoration: const InputDecoration(
                    labelText: 'Assign Room No (optional)')),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(err!, style: const TextStyle(color: coral)),
              ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final e = Store.i.approveRegistration(req, roomCtl.text);
                if (e != null) {
                  set(() => err = e);
                } else {
                  Navigator.pop(d);
                }
              },
              child: const Text('Approve'),
            ),
          ],
        ),
      ),
    );
  }

  void _showStudentDetails(BuildContext c, Rec stu) {
    final role = Store.i.role;
    final isAdmin = role == 'admin';
    final canEdit = m.canEdit.contains(role);
    final pwCtl = TextEditingController();
    final roomCtl = TextEditingController(text: stu['room'] ?? '');
    final phoneCtl = TextEditingController(text: stu['phone'] ?? '');
    bool hidePw = true;
    String? err;

    showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(sheet).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      gradient: brandGradient,
                      borderRadius: BorderRadius.circular(16)),
                  child: Text((stu['name'] ?? '?')[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(stu['name'] ?? '',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(
                            'ID: ${stu['sid']} • ${stu['dept']} (${stu['semester']})',
                            style: const TextStyle(color: muted)),
                      ]),
                ),
              ]),
              const Divider(height: 28),
              _infoRow('Gender / Age', '${stu['gender']} • ${stu['age']} yrs'),
              _infoRow('Address', stu['address'] ?? '—'),
              _infoRow('Guardian', stu['guardian'] ?? '—'),
              const SizedBox(height: 14),
              TextField(
                controller: phoneCtl,
                readOnly: !canEdit,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roomCtl,
                readOnly: !canEdit,
                decoration:
                    const InputDecoration(labelText: 'Assigned Room No'),
              ),
              if (isAdmin) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: pwCtl,
                  obscureText: hidePw,
                  decoration: InputDecoration(
                    labelText: 'Reset Password (Hidden)',
                    hintText: 'Leave blank to keep current',
                    prefixIcon: const Icon(Icons.lock_reset_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(hidePw
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded),
                      onPressed: () => set(() => hidePw = !hidePw),
                    ),
                  ),
                ),
              ],
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(err!,
                      style: const TextStyle(
                          color: coral, fontWeight: FontWeight.w600)),
                ),
              if (canEdit) ...[
                const SizedBox(height: 18),
                Row(children: [
                  if (isAdmin)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: coral,
                          side: const BorderSide(color: coral),
                          minimumSize: const Size(0, 50),
                        ),
                        icon: const Icon(Icons.person_remove_rounded),
                        label: const Text('Remove'),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: sheet,
                            builder: (d) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22)),
                              title: const Text('Remove Student?'),
                              content: Text(
                                  'Remove ${stu['name']} (${stu['sid']})?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(d, false),
                                    child: const Text('Cancel')),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                      backgroundColor: coral),
                                  onPressed: () => Navigator.pop(d, true),
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await Store.i.removeStudent(stu);
                            if (sheet.mounted) Navigator.pop(sheet);
                            if (c.mounted) {
                              ScaffoldMessenger.of(c).showSnackBar(
                                SnackBar(
                                    content: Text('${stu['name']} removed.')),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  if (isAdmin) const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50)),
                      onPressed: () async {
                        final newPw = pwCtl.text.trim();
                        if (isAdmin && newPw.isNotEmpty && newPw.length < 6) {
                          set(() => err =
                              'Password must be at least 6 characters');
                          return;
                        }
                        final roomErr =
                            Store.i.updateStudentRoom(stu, roomCtl.text);
                        if (roomErr != null) {
                          set(() => err = roomErr);
                          return;
                        }
                        if (isAdmin && newPw.isNotEmpty) {
                          try {
                            await Store.i.setStudentPassword(
                                stu['sid'] ?? '', newPw);
                          } catch (_) {
                            if (sheet.mounted) {
                              set(() => err = 'Password update failed');
                            }
                            return;
                          }
                        }
                        stu['phone'] = phoneCtl.text.trim();
                        Store.i.save(m, stu);
                        if (sheet.mounted) {
                          Navigator.pop(sheet);
                          if (c.mounted) {
                            ScaffoldMessenger.of(c).showSnackBar(
                              SnackBar(
                                  content: Text(newPw.isNotEmpty
                                      ? 'Saved with new password'
                                      : 'Student updated')),
                            );
                          }
                        }
                      },
                      child: const Text('Save Changes'),
                    ),
                  ),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  void _openEditor(BuildContext c, Rec? existing) {
    final isEdit = existing != null;
    final canDelete = isEdit && m.canDelete.contains(Store.i.role);
    final ctls = <String, TextEditingController>{};
    final dropVals = <String, String>{};
    for (final f in m.fields) {
      final initVal = existing?[f.key] ??
          (f.key == 'date'
              ? Store.i.todayStr()
              : (isTimeField(f.key) ? Store.i.nowTimeStr() : ''));
      if (f.options != null) {
        dropVals[f.key] =
            f.options!.contains(initVal) ? initVal : f.options!.first;
      } else {
        ctls[f.key] = TextEditingController(text: initVal);
      }
    }
    String? formErr;

    showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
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
                  Text('${isEdit ? "Edit" : "Add"} ${m.title}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  ...m.fields.map((f) {
                    if (f.options != null) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DropdownButtonFormField<String>(
                          value: dropVals[f.key],
                          items: f.options!
                              .map((o) => DropdownMenuItem(
                                  value: o, child: Text(o)))
                              .toList(),
                          onChanged: (v) => set(() => dropVals[f.key] = v!),
                          decoration: InputDecoration(labelText: f.label),
                        ),
                      );
                    }
                    final ctl = ctls[f.key]!;
                    if (isDateField(f.key)) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: ctl,
                          decoration: InputDecoration(
                            labelText: f.label,
                            prefixIcon:
                                const Icon(Icons.calendar_month_rounded),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.today_rounded),
                              onPressed: () => pickDateInto(sheet, ctl),
                            ),
                          ),
                        ),
                      );
                    }
                    if (isTimeField(f.key)) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: ctl,
                          decoration: InputDecoration(
                            labelText: f.label,
                            prefixIcon: const Icon(Icons.access_time_rounded),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.schedule_rounded),
                              onPressed: () => pickTimeInto(sheet, ctl),
                            ),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: ctl,
                        maxLines: f.multiline ? 3 : 1,
                        decoration: InputDecoration(labelText: f.label),
                      ),
                    );
                  }),
                  if (formErr != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(formErr!,
                          style: const TextStyle(
                              color: coral, fontWeight: FontWeight.w600)),
                    ),
                  const SizedBox(height: 8),
                  Row(children: [
                    if (canDelete)
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                              foregroundColor: coral,
                              side: const BorderSide(color: coral),
                              minimumSize: const Size(0, 48)),
                          icon: const Icon(Icons.delete_rounded),
                          label: const Text('Delete'),
                          onPressed: () {
                            Store.i.remove(m, existing);
                            Navigator.pop(sheet);
                          },
                        ),
                      ),
                    if (canDelete) const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: m.color,
                            minimumSize: const Size(0, 48)),
                        onPressed: () {
                          for (final f in m.fields) {
                            if (f.required &&
                                f.options == null &&
                                ctls[f.key]!.text.trim().isEmpty) {
                              set(() => formErr = '${f.label} is required');
                              return;
                            }
                          }
                          final rec = <String, String>{
                            if (existing != null && existing['_id'] != null)
                              '_id': existing['_id']!,
                          };
                          for (final f in m.fields) {
                            rec[f.key] = f.options != null
                                ? dropVals[f.key]!
                                : ctls[f.key]!.text.trim();
                          }
                          if (!isEdit && m.id == 'students') {
                            final err = Store.i.createStudentDirectly(rec);
                            if (err != null) {
                              set(() => formErr = err);
                              return;
                            }
                          } else if (isEdit) {
                            Store.i.save(m, rec);
                          } else {
                            Store.i.create(m, rec);
                          }
                          Navigator.pop(sheet);
                        },
                        child: Text(isEdit ? 'Save' : 'Create'),
                      ),
                    ),
                  ]),
                ]),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          SizedBox(
              width: 110,
              child: Text(k,
                  style: const TextStyle(
                      color: muted, fontWeight: FontWeight.w600))),
          Expanded(
              child:
                  Text(v, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );
}
