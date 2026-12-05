import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_config.dart';
import 'store.dart';
import 'student.dart';

const Color navy = Color(0xFF0F2942);
const Color teal = Color(0xFF0D9488);
const Color accent = Color(0xFFF59E0B);
const Color softBg = Color(0xFFF4F6FA);

const RoundedRectangleBorder _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
);

const List<BoxShadow> _softShadow = [
  BoxShadow(
    color: Color(0x14000000),
    blurRadius: 20,
    offset: Offset(0, 8),
  ),
];

const BoxConstraints _sheetConstraints = BoxConstraints(maxWidth: 620);

// ==================== RESPONSIVE HELPERS ====================
double _sw(BuildContext c) => MediaQuery.of(c).size.width;
bool isMobile(BuildContext c) => _sw(c) < 600;
bool isDesktop(BuildContext c) => _sw(c) >= 1100;

int gridCols(BuildContext c) {
  final w = _sw(c);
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
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

// ==================== DATE/TIME PICKERS ====================
bool _isDateField(String k) => ['date', 'outDate', 'returnDate'].contains(k);
bool _isTimeField(String k) =>
    ['time', 'arrivedAt', 'inTime', 'outTime'].contains(k);

Future<void> pickDateInto(
    BuildContext ctx, TextEditingController ctl) async {
  final now = DateTime.now();
  DateTime initial = now;
  try {
    if (ctl.text.trim().isNotEmpty) {
      final parts = ctl.text.trim().split('-');
      if (parts.length == 3) {
        initial =
            DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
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
          .copyWith(colorScheme: const ColorScheme.light(primary: navy)),
      child: child!,
    ),
  );
  if (picked != null) {
    ctl.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }
}

Future<void> pickTimeInto(
    BuildContext ctx, TextEditingController ctl) async {
  TimeOfDay initial = TimeOfDay.now();
  try {
    if (ctl.text.trim().isNotEmpty) {
      final parts = ctl.text.trim().split(':');
      if (parts.length >= 2) {
        initial = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }
  } catch (_) {}
  final picked = await showTimePicker(
    context: ctx,
    initialTime: initial,
    builder: (c, child) => Theme(
      data: Theme.of(c)
          .copyWith(colorScheme: const ColorScheme.light(primary: navy)),
      child: child!,
    ),
  );
  if (picked != null) {
    ctl.text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }
}

// ==================== MAIN ====================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  await Store.i.init();
  runApp(const HostelApp());
}

class HostelApp extends StatelessWidget {
  const HostelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SEU Smart Hostel',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: teal,
          tertiary: accent,
        ),
        scaffoldBackgroundColor: softBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
              fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 0.3),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: navy, width: 1.6)),
        ),
      ),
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
// LOGIN PAGE — gradient fills whole bg, card centered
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [navy, Color(0xFF1E3A5F), Color(0xFF0F2942)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child:
                          Icon(Icons.apartment_rounded, color: navy, size: 40),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'SEU Smart Hostel',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5),
                    ),
                    const Text(
                      'Role-Based Management Portal',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      elevation: 12,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24)),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Wrap(
                              spacing: 8,
                              children:
                                  ['student', 'admin', 'warden', 'guard'].map((r) {
                                final active = role == r;
                                return ChoiceChip(
                                  label:
                                      Text(r[0].toUpperCase() + r.substring(1)),
                                  selected: active,
                                  selectedColor: navy,
                                  labelStyle: TextStyle(
                                      color: active ? Colors.white : navy,
                                      fontWeight: FontWeight.w700),
                                  onSelected: (_) => _selectRole(r),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: u,
                              decoration: InputDecoration(
                                labelText:
                                    role == 'student' ? 'Student ID' : 'Username',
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
                                  onPressed: () =>
                                      setState(() => hidePw = !hidePw),
                                ),
                              ),
                              onSubmitted: (_) => _submit(),
                            ),
                            if (err != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(err!,
                                    style: const TextStyle(
                                        color: Color(0xFFDC2626),
                                        fontWeight: FontWeight.w600)),
                              ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                    backgroundColor: navy),
                                onPressed: loading ? null : _submit,
                                child: loading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: Colors.white))
                                    : const Text('Sign In',
                                        style: TextStyle(fontSize: 16)),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: _forgotPassword,
                                  child:
                                      const Text('Forgot Password (OTP)?'),
                                ),
                                TextButton(
                                  onPressed: _openRegister,
                                  child: const Text('New Student?'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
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
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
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
                    const Row(children: [
                      Icon(Icons.pin_rounded, color: navy),
                      SizedBox(width: 8),
                      Text('Select Available Student ID',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 6),
                    Text('${Store.i.availableIds.length} IDs available',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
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
                                  style: TextStyle(color: Colors.grey)))
                          : ListView.separated(
                              itemCount: ids.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) => ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: navy.withAlpha(20),
                                  child: Text(
                                    ids[i].substring(ids[i].length - 2),
                                    style: const TextStyle(
                                        color: navy,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11),
                                  ),
                                ),
                                title: Text(ids[i],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                trailing: const Icon(
                                    Icons.chevron_right_rounded),
                                onTap: () {
                                  ctl.text = ids[i];
                                  Navigator.pop(ctx);
                                },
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
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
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
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text(
                      'Pick from available IDs assigned by the university.',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 14),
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
                        labelText: 'Phone Number (Used for OTP)',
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
                        labelText: 'Create Password (min 6)',
                        prefixIcon: Icon(Icons.lock_rounded)),
                  ),
                  if (regErr != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(regErr!,
                          style: const TextStyle(color: Colors.red)),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: navy),
                      onPressed: busy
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                    content: Text(
                                        'Registration submitted! Wait for Admin approval.'),
                                  ));
                                }
                              }
                            },
                      child: const Text('Submit Registration'),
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
    final confirmPwCtl = TextEditingController();

    bool otpSent = false;
    bool busy = false;
    bool obscure = true;
    String? demoOtp;
    String? maskedPhone;
    String? dialogErr;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(sheet).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.verified_user_rounded, color: navy),
                    SizedBox(width: 10),
                    Text('Reset Password via OTP',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    otpSent
                        ? 'Enter the 6-digit OTP sent to $maskedPhone and set a new password.'
                        : 'Verify your Student ID and registered phone number to get a 6-digit OTP.',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  if (otpSent && demoOtp != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF10B981)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.sms_rounded,
                            color: Color(0xFF059669)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Demo SMS ($maskedPhone): OTP is $demoOtp (Valid 2 min)',
                            style: const TextStyle(
                                color: Color(0xFF065F46),
                                fontWeight: FontWeight.w700,
                                fontSize: 13),
                          ),
                        ),
                      ]),
                    ),
                  if (!otpSent) ...[
                    TextField(
                      controller: sidCtl,
                      decoration: const InputDecoration(
                          labelText: 'Student ID',
                          prefixIcon: Icon(Icons.badge_rounded)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneCtl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Registered Phone Number',
                          prefixIcon: Icon(Icons.phone_rounded)),
                    ),
                  ] else ...[
                    TextField(
                      controller: otpCtl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                          labelText: '6-Digit OTP Code',
                          prefixIcon: Icon(Icons.pin_rounded)),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: newPwCtl,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: 'New Password (min 6)',
                        prefixIcon: const Icon(Icons.lock_reset_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(obscure
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded),
                          onPressed: () => set(() => obscure = !obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmPwCtl,
                      obscureText: obscure,
                      decoration: const InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded)),
                    ),
                  ],
                  if (dialogErr != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(dialogErr!,
                          style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w600)),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: navy),
                      onPressed: busy
                          ? null
                          : () async {
                              if (!otpSent) {
                                set(() {
                                  busy = true;
                                  dialogErr = null;
                                });
                                final res = await Store.i.requestPasswordOtp(
                                    sidCtl.text, phoneCtl.text);
                                if (!sheet.mounted) return;
                                set(() {
                                  busy = false;
                                  if (res.error != null) {
                                    dialogErr = res.error;
                                  } else {
                                    otpSent = true;
                                    demoOtp = res.otp;
                                    maskedPhone = res.maskedPhone;
                                  }
                                });
                              } else {
                                if (newPwCtl.text != confirmPwCtl.text) {
                                  set(() =>
                                      dialogErr = 'Passwords do not match');
                                  return;
                                }
                                set(() {
                                  busy = true;
                                  dialogErr = null;
                                });
                                final e = await Store.i
                                    .verifyOtpAndResetPassword(sidCtl.text,
                                        otpCtl.text, newPwCtl.text);
                                if (!sheet.mounted) return;
                                if (e != null) {
                                  set(() {
                                    busy = false;
                                    dialogErr = e;
                                  });
                                } else {
                                  Navigator.pop(sheet);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                      content: Text(
                                          'Password reset successful! You can log in now.'),
                                    ));
                                  }
                                }
                              }
                            },
                      child: busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.4, color: Colors.white))
                          : Text(
                              otpSent
                                  ? 'Verify OTP & Update Password'
                                  : 'Send OTP',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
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
                                  dialogErr = null;
                                });
                                final res = await Store.i.requestPasswordOtp(
                                    sidCtl.text, phoneCtl.text);
                                if (!sheet.mounted) return;
                                set(() {
                                  busy = false;
                                  if (res.error != null) {
                                    dialogErr = res.error;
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

// =========================================================
// STAFF SHELL — responsive grid, max-width
// =========================================================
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
          backgroundColor: softBg,
          appBar: AppBar(
            title: Text('${s.role.toUpperCase()} DASHBOARD'),
            actions: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_rounded),
                    onPressed: () => _openStaffNotifs(context, s),
                  ),
                  if (unread > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle),
                        child: Text('$unread',
                            style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
              IconButton(
                  icon: const Icon(Icons.logout_rounded),
                  tooltip: 'Logout',
                  onPressed: s.logout),
            ],
          ),
          body: AppBody(
            maxWidth: 1200,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (s.syncError != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(s.syncError!,
                        style: const TextStyle(
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w600)),
                  ),
                if (activeSos.isNotEmpty)
                  InkWell(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ModulePage(m: s.mods['sos']!))),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFFDC2626), Color(0xFFB91C1C)]),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: _softShadow,
                      ),
                      child: Row(children: [
                        const Icon(Icons.sos_rounded,
                            color: Colors.white, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${activeSos.length} ACTIVE SOS: ${activeSos.first['name']} (Room ${activeSos.first['room']}) — Tap to respond!',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      ]),
                    ),
                  ),
                Row(children: [
                  _stat('Students', '${s.mods['students']!.rows.length}', navy,
                      Icons.school_rounded),
                  const SizedBox(width: 10),
                  _stat('Rooms', '${s.mods['rooms']!.rows.length}', teal,
                      Icons.meeting_room_rounded),
                  const SizedBox(width: 10),
                  _stat(
                    s.role == 'admin' ? 'Pending' : 'SOS',
                    s.role == 'admin' ? '$pendingRegs' : '${activeSos.length}',
                    const Color(0xFFDC2626),
                    s.role == 'admin'
                        ? Icons.how_to_reg_rounded
                        : Icons.sos_rounded,
                  ),
                ]),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RoomDirectoryPage())),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF0D9488), Color(0xFF0F766E)]),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: _softShadow,
                    ),
                    child: const Row(children: [
                      CircleAvatar(
                        backgroundColor: Colors.white24,
                        child:
                            Icon(Icons.apartment_rounded, color: Colors.white),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Room Directory',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15)),
                              Text(
                                  'কোন রুমে কে আছে — নাম, ID, dept দেখো',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: Colors.white),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCols(context),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: s.visibleMods.length,
                  itemBuilder: (_, idx) {
                    final m = s.visibleMods[idx];
                    return InkWell(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ModulePage(m: m))),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: _softShadow,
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
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                        color: m.color.withAlpha(28),
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    child: Icon(m.icon,
                                        color: m.color, size: 20),
                                  ),
                                  Text('${m.rows.length}',
                                      style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: m.color)),
                                ]),
                            Text(m.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stat(String label, String val, Color c, IconData icon) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: _softShadow),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: c, size: 18),
            const SizedBox(height: 8),
            Text(val,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w900, color: c)),
            Text(label,
                style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  void _openStaffNotifs(BuildContext c, Store s) {
    s.markAllNotifsRead();
    final list = s.myNotifications;
    showModalBottomSheet(
      context: c,
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Role Notifications',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (list.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No notifications yet.'))
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: list.length,
                    itemBuilder: (_, idx) {
                      final n = list[idx];
                      return ListTile(
                        leading: Icon(
                          n['urgent'] == 'true'
                              ? Icons.warning_rounded
                              : Icons.notifications_rounded,
                          color: n['urgent'] == 'true'
                              ? const Color(0xFFDC2626)
                              : navy,
                        ),
                        title: Text(n['title'] ?? '',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${n['body']}\n${n['time']}'),
                        isThreeLine: true,
                      );
                    },
                  ),
                ),
            ]),
      ),
    );
  }
}

// =========================================================
// ROOM DIRECTORY PAGE
// =========================================================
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
        final roomNums = rooms.keys.toList()..sort();
        final filtered =
            roomNums.where((r) => r.contains(_search.trim())).toList();

        return Scaffold(
          backgroundColor: softBg,
          appBar: AppBar(title: const Text('ROOM DIRECTORY')),
          body: AppBody(
            maxWidth: 1000,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                        hintText: 'Search room number…',
                        prefixIcon: Icon(Icons.search_rounded)),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text('No rooms found.',
                              style: TextStyle(color: Colors.grey)))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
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
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: _softShadow),
                              child: ExpansionTile(
                                shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(18))),
                                leading: CircleAvatar(
                                  backgroundColor:
                                      (full ? const Color(0xFFDC2626) : teal)
                                          .withAlpha(25),
                                  child: Icon(Icons.meeting_room_rounded,
                                      color: full
                                          ? const Color(0xFFDC2626)
                                          : teal),
                                ),
                                title: Text('Room $num',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15)),
                                subtitle: Text(
                                  '${occ.length}/$cap occupied • ${room['floor'] ?? '-'} floor • ${room['type'] ?? '-'}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                children: [
                                  if (occ.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                            'No students in this room yet.',
                                            style: TextStyle(
                                                color: Colors.grey,
                                                fontStyle: FontStyle.italic)),
                                      ),
                                    )
                                  else
                                    ...occ.map((s) => ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor: navy.withAlpha(20),
                                            child: Text(
                                              (s['name'] ?? '?')
                                                  .substring(0, 1)
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                  color: navy,
                                                  fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                          title: Text(s['name'] ?? 'Unknown',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                          subtitle: Text(
                                              'ID: ${s['sid']} • ${s['dept']} (${s['semester']}) • 📞 ${s['phone']}'),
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

// =========================================================
// MODULE PAGE — max-width body
// =========================================================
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
  Color get col => m.color;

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
          backgroundColor: softBg,
          appBar: AppBar(title: Text(m.title)),
          floatingActionButton: canAdd
              ? FloatingActionButton.extended(
                  backgroundColor: col,
                  foregroundColor: Colors.white,
                  onPressed: () => _openEditor(context, null),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add New'),
                )
              : null,
          body: AppBody(
            maxWidth: 1000,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchCtl,
                  onChanged: (v) => setState(() => q = v),
                  decoration: InputDecoration(
                    hintText: 'Search ${m.title}...',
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
                    ? const Center(
                        child: Text('No records found.',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: rows.length,
                        itemBuilder: (_, idx) =>
                            _buildRowCard(context, rows[idx]),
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
    final isUrgent = m.id == 'sos' && status == 'Active';
    final Color bg;
    final Color fg;
    if (isUrgent || danger.contains(status)) {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFB91C1C);
    } else if (good.contains(status)) {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF166534);
    } else {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFF92400E);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status,
          style:
              TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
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
          borderRadius: BorderRadius.circular(16),
          boxShadow: _softShadow),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('$title ${sub.isNotEmpty ? "• $sub" : ""}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              if (status.isNotEmpty) _statusPill(status),
            ]),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: m.fields.skip(2).take(4).map((f) {
                final val = r[f.key] ?? '';
                if (val.isEmpty) return const SizedBox.shrink();
                return Text('${f.label}: $val',
                    style:
                        const TextStyle(color: Colors.black54, fontSize: 12));
              }).toList(),
            ),
            _quickActions(c, r, role),
          ]),
        ),
      ),
    );
  }

  void _showRoomDetails(BuildContext c, Rec room) {
    final occupants = Store.i.getOccupantsOfRoom(room['room'] ?? '');
    final cap = int.tryParse(room['capacity'] ?? '0') ?? 0;
    showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CircleAvatar(
                    radius: 26,
                    backgroundColor: teal.withAlpha(25),
                    child:
                        const Icon(Icons.meeting_room_rounded, color: teal)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Room ${room['room']}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(
                          '${room['floor'] ?? '-'} floor • ${room['type'] ?? '-'} • ${occupants.length}/$cap occupied',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ]),
                ),
              ]),
              const Divider(height: 24),
              const Text('Occupants',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (occupants.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No students in this room yet.',
                      style: TextStyle(
                          color: Colors.grey, fontStyle: FontStyle.italic)),
                )
              else
                ...occupants.map((s) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: navy.withAlpha(20),
                        child: Text(
                          (s['name'] ?? '?').substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                              color: navy, fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(s['name'] ?? 'Unknown',
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          'ID: ${s['sid']} • ${s['dept']} (${s['semester']})'),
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
            foregroundColor: navy, visualDensity: VisualDensity.compact),
        icon: const Icon(Icons.manage_accounts_rounded, size: 16),
        label: const Text('Manage / Remove'),
        onPressed: () => _showStudentDetails(c, r),
      ));
    } else if (m.id == 'requests' &&
        r['status'] == 'Pending' &&
        role == 'admin') {
      buttons.add(FilledButton(
        style:
            FilledButton.styleFrom(backgroundColor: const Color(0xFF059669)),
        onPressed: () => _approveRegDialog(c, r),
        child: const Text('Approve'),
      ));
      buttons.add(OutlinedButton(
        onPressed: () => Store.i.rejectRegistration(r),
        child: const Text('Reject'),
      ));
    } else if (m.id == 'sos' && r['status'] != 'Resolved') {
      final next = r['status'] == 'Active' ? 'Responded' : 'Resolved';
      buttons.add(FilledButton(
        style:
            FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
        onPressed: () {
          final updated = Map<String, String>.from(r)..['status'] = next;
          Store.i.save(m, updated);
        },
        child: Text(next == 'Responded' ? 'Mark Responded' : 'Mark Resolved'),
      ));
    } else if (m.id == 'gatepass') {
      if (r['status'] == 'Pending' &&
          (role == 'warden' || role == 'admin')) {
        buttons.add(FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF059669)),
          onPressed: () => Store.i.updateGatePassStatus(r, 'Approved'),
          child: const Text('Approve Pass'),
        ));
        buttons.add(OutlinedButton(
          onPressed: () => Store.i.updateGatePassStatus(r, 'Rejected'),
          child: const Text('Reject'),
        ));
      } else if (r['status'] == 'Approved' &&
          (role == 'guard' || role == 'admin')) {
        buttons.add(FilledButton(
          onPressed: () => Store.i.updateGatePassStatus(r, 'Exited'),
          child: const Text('Confirm Gate Exit'),
        ));
      } else if (r['status'] == 'Exited' &&
          (role == 'guard' || role == 'admin')) {
        buttons.add(FilledButton(
          style: FilledButton.styleFrom(backgroundColor: teal),
          onPressed: () => Store.i.updateGatePassStatus(r, 'Returned'),
          child: const Text('Confirm Return'),
        ));
      }
    } else if (m.id == 'parcels' && r['status'] == 'At Gate') {
      buttons.add(FilledButton(
        style:
            FilledButton.styleFrom(backgroundColor: const Color(0xFF9333EA)),
        onPressed: () {
          final updated = Map<String, String>.from(r)
            ..['status'] = 'Handed Over';
          Store.i.save(m, updated);
        },
        child: const Text('Mark Handed Over'),
      ));
    } else if (m.id == 'roomswap' &&
        r['status'] == 'Matched' &&
        (role == 'warden' || role == 'admin')) {
      buttons.add(FilledButton(
        style:
            FilledButton.styleFrom(backgroundColor: const Color(0xFF6D28D9)),
        onPressed: () {
          final e = Store.i.approveRoomSwap(r);
          ScaffoldMessenger.of(c)
              .showSnackBar(SnackBar(content: Text(e ?? 'Swap completed!')));
        },
        child: const Text('Approve Mutual Swap'),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Approve ${req['name']}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: roomCtl,
                decoration: const InputDecoration(
                    labelText: 'Assign Room No (optional)')),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child:
                    Text(err!, style: const TextStyle(color: Colors.red)),
              ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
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
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(sheet).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: col,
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
                            style: const TextStyle(color: Colors.grey)),
                      ]),
                ),
              ]),
              const Divider(height: 24),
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
                    hintText: 'Leave blank to keep current password',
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
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(err!,
                      style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600)),
                ),
              if (canEdit) ...[
                const SizedBox(height: 18),
                Row(children: [
                  if (isAdmin)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFDC2626)),
                          minimumSize: const Size(0, 50),
                        ),
                        icon: const Icon(Icons.person_remove_rounded),
                        label: const Text('Remove'),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: sheet,
                            builder: (d) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              title: const Text('Remove Student?'),
                              content: Text(
                                  'Remove ${stu['name']} (${stu['sid']})?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(d, false),
                                    child: const Text('Cancel')),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFFDC2626)),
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
                                    content:
                                        Text('${stu['name']} removed.')),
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
                          backgroundColor: col,
                          minimumSize: const Size(0, 50)),
                      onPressed: () async {
                        final newPw = pwCtl.text.trim();
                        if (isAdmin && newPw.isNotEmpty && newPw.length < 6) {
                          set(() => err =
                              'New password must be at least 6 characters');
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
                              set(() => err =
                                  'Password update failed. Check connection.');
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
                                    : 'Student details updated'),
                              ),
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
              : (_isTimeField(f.key) ? Store.i.nowTimeStr() : ''));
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
      showDragHandle: true,
      constraints: _sheetConstraints,
      shape: _sheetShape,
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
                          fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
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
                    if (_isDateField(f.key)) {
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
                              tooltip: 'Pick date',
                              onPressed: () => pickDateInto(sheet, ctl),
                            ),
                          ),
                        ),
                      );
                    }
                    if (_isTimeField(f.key)) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: ctl,
                          decoration: InputDecoration(
                            labelText: f.label,
                            prefixIcon:
                                const Icon(Icons.access_time_rounded),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.schedule_rounded),
                              tooltip: 'Pick time',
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
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w600)),
                    ),
                  const SizedBox(height: 8),
                  Row(children: [
                    if (canDelete)
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFDC2626),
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
                            backgroundColor: col,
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
                        child:
                            Text(isEdit ? 'Save Changes' : 'Create Record'),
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
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(
              width: 110,
              child: Text(k,
                  style: const TextStyle(
                      color: Colors.grey, fontWeight: FontWeight.w600))),
          Expanded(
              child:
                  Text(v, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );
}
