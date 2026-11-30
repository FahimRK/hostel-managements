import 'package:flutter/material.dart';
import 'store.dart';
import 'main.dart';

String _greet() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

class ActionTile extends StatelessWidget {
  final String title, sub;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const ActionTile(this.title, this.sub, this.icon, this.color, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: InkWell(
          onTap: onTap,
          child: Stack(children: [
            Positioned(top: -30, right: -30, child: orb(100, color.withAlpha(28))),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(colors: [color, shade(color)]),
                  ),
                  child: Icon(icon, color: Colors.white),
                ),
                const Spacer(),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ]),
            ),
          ]),
        ),
      );
}

class StudentHome extends StatelessWidget {
  const StudentHome({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (c, _) {
          final s = Store.i;
          final me = s.me;
          if (me == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final name = me['name']!;
          final studentLabel = '${me['sid']} - $name';
          final myPayments = s.mods['payments']!.rows.where((r) => s.matchesStudent(r['student'], me)).toList();
          final myMeals = s.mods['food']!.rows.where((r) => s.matchesStudent(r['student'], me)).toList();
          final roomDues = myPayments.where((r) => r['status'] == 'Unpaid').fold(0, (a, r) => a + n(r['due']));
          final foodDues = myMeals.where((r) => r['status'] != 'Paid').fold(0, (a, r) => a + n(r['cost']));
          final totalDues = roomDues + foodDues;

          final open = s.mods['complaints']!.rows
              .where((r) => s.matchesStudent(r['student'], me) && r['status'] != 'Resolved')
              .length;
          final room = me['room']!.isEmpty ? 'Pending' : me['room']!;
          final notifCount = s.notifications.length;

          Widget stat(String label, String value, IconData ic, Color col) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [col, shade(col)],
                    ),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(ic, color: Colors.white70, size: 20),
                    const SizedBox(height: 14),
                    Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
              );

          final tiles = <Widget>[
            ActionTile('My Account', 'Lifetime history & dues', Icons.account_balance_rounded, modColor['payments']!,
                () => go(c, AccountPanelPage(studentFilter: me))),
            ActionTile('My Payments', 'Pay room rent & receipts', Icons.payments_rounded, const Color(0xFF059669),
                () => go(c, ModulePage(s.mods['payments']!, title: 'My Payments', filter: (r) => s.matchesStudent(r['student'], me), canAdd: false, canDelete: false))),
            ActionTile('My Meals', 'Pay food bill & log', Icons.restaurant_rounded, modColor['food']!,
                () => go(c, ModulePage(s.mods['food']!, title: 'My Meals (Tap to Pay)', filter: (r) => s.matchesStudent(r['student'], me), canAdd: false, canDelete: false))),
            ActionTile('My Attendance', 'Check-in & out log', Icons.fact_check_rounded, modColor['attendance']!,
                () => go(c, ModulePage(s.mods['attendance']!, title: 'My Attendance', filter: (r) => s.matchesStudent(r['who'], me), canAdd: false, canDelete: false))),
            ActionTile('My Requests', 'Complaints & room change', Icons.report_problem_rounded, modColor['complaints']!,
                () => go(c, ModulePage(s.mods['complaints']!, title: 'My Requests', addTitle: 'New request', filter: (r) => s.matchesStudent(r['student'], me), canDelete: false, formKeys: const ['type', 'details'], preset: {'student': studentLabel, 'status': 'Pending', 'solution': ''}))),
            ActionTile('Notices', 'Hostel announcements', Icons.campaign_rounded, modColor['notices']!,
                () => go(c, ModulePage(s.mods['notices']!, title: 'Notice Board', filter: (r) => r['target'] != 'Staff', canAdd: false, canDelete: false))),
            ActionTile('My Profile', 'Details, meals & room', Icons.person_rounded, const Color(0xFF4F46E5),
                () => go(c, const ProfilePage())),
          ];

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
                                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                              ]),
                            ),
                            IconButton(
                              tooltip: 'Notifications',
                              onPressed: () => go(c, const NotificationsPage()),
                              icon: Badge(
                                label: Text('$notifCount'),
                                isLabelVisible: notifCount > 0,
                                child: const Icon(Icons.notifications_rounded, color: Colors.white),
                              ),
                            ),
                            IconButton(tooltip: 'Logout', onPressed: s.logout, icon: const Icon(Icons.logout_rounded, color: Colors.white)),
                          ]),
                          const SizedBox(height: 18),
                          Text('Student ID ${me['sid']}  •  $appName', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                  child: Reveal(Row(children: [
                    stat('Total Dues', '৳$totalDues', Icons.account_balance_wallet_rounded, const Color(0xFFEF4444)),
                    stat('Room', room, Icons.meeting_room_rounded, const Color(0xFF0EA5E9)),
                    stat('Open requests', '$open', Icons.pending_actions_rounded, const Color(0xFFF97316)),
                  ])),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Text('Services', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.05,
                  ),
                  delegate: SliverChildBuilderDelegate((c, i) => Reveal(i: i, tiles[i]), childCount: tiles.length),
                ),
              ),
            ]),
          );
        },
      );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final s = Store.i;
        final me = s.me ?? <String, String>{};
        const labels = {
          'sid': 'Student ID',
          'name': 'Name',
          'age': 'Age',
          'gender': 'Gender',
          'phone': 'Phone',
          'address': 'Address',
          'guardian': 'Guardian',
          'dept': 'Department',
          'semester': 'Semester',
          'room': 'Room',
        };
        final name = me['name'] ?? '';
        final myMeals = s.mods['food']!.rows.where((r) => s.matchesStudent(r['student'], me)).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('My Profile')),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: navy,
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(color: amber, fontSize: 34, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
            const SizedBox(height: 16),
            for (final e in labels.entries)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  title: Text(e.value, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  subtitle: Text(
                    (me[e.key] ?? '').isEmpty ? (e.key == 'room' ? 'Not assigned yet' : '—') : me[e.key]!,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Text('My Meal Consumption (Tap unpaid to pay)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            if (myMeals.isEmpty)
              const Card(
                elevation: 0,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No meals recorded under your ID yet.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              for (final meal in myMeals)
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEDD5),
                      child: Icon(Icons.restaurant_rounded, color: Color(0xFFF97316)),
                    ),
                    title: Text('${meal['meal']} — ${meal['menu']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${meal['date']} • Cost: ৳${meal['cost']}'),
                    trailing: badge(meal),
                    onTap: () => handleFoodTap(context, meal),
                  ),
                ),
          ]),
        );
      },
    );
  }
}

class _F {
  final String k, label;
  final IconData icon;
  final bool num;
  const _F(this.k, this.label, this.icon, {this.num = false});
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const fields = [
    _F('sid', 'Student ID', Icons.badge_rounded),
    _F('name', 'Full name', Icons.person_rounded),
    _F('age', 'Age', Icons.cake_rounded, num: true),
    _F('phone', 'Phone number', Icons.phone_rounded, num: true),
    _F('address', 'Address', Icons.home_rounded),
    _F('guardian', 'Guardian name & phone', Icons.family_restroom_rounded),
    _F('dept', 'Department', Icons.school_rounded),
    _F('semester', 'Semester', Icons.calendar_month_rounded),
  ];
  final ctl = {for (final f in fields) f.k: TextEditingController()};
  final pw = TextEditingController(), pw2 = TextEditingController();
  String gender = 'Male';
  bool hide = true, submitting = false;
  String? err;

  InputDecoration _dec(String label, IconData icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF1F4F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );

  Future<void> _submit() async {
    final r = {for (final f in fields) f.k: ctl[f.k]!.text.trim(), 'gender': gender};
    if (r['sid']!.isEmpty || r['name']!.isEmpty || r['phone']!.isEmpty || r['dept']!.isEmpty) {
      setState(() => err = 'Student ID, name, phone and department are required');
      return;
    }
    if (pw.text.length < 6) {
      setState(() => err = 'Password must be at least 6 characters');
      return;
    }
    if (pw.text != pw2.text) {
      setState(() => err = 'Passwords do not match');
      return;
    }
    setState(() {
      submitting = true;
      err = null;
    });
    final e = await Store.i.register(r, pw.text);
    if (!mounted) return;
    setState(() => submitting = false);
    if (e != null) {
      setState(() => err = e);
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (d) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        content: const Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.hourglass_top_rounded, color: amber, size: 56),
          SizedBox(height: 10),
          Text('Request sent!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          SizedBox(height: 6),
          Text(
            'Admin will review your registration. You can log in with your Student ID once it is approved.',
            textAlign: TextAlign.center,
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(d);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Backdrop(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                    ),
                    const Logo(size: 64),
                    const SizedBox(height: 10),
                    const Text('Student Registration', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 18),
                    Theme(
                      data: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: navy, secondary: amber)),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          for (final f in fields)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: TextField(
                                controller: ctl[f.k],
                                keyboardType: f.num ? TextInputType.number : null,
                                decoration: _dec(f.label, f.icon),
                              ),
                            ),
                          const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 8, children: [
                            for (final g in ['Male', 'Female'])
                              ChoiceChip(
                                label: Text(g),
                                selected: gender == g,
                                onSelected: (_) => setState(() => gender = g),
                              )
                          ]),
                          const SizedBox(height: 14),
                          TextField(
                            controller: pw,
                            obscureText: hide,
                            decoration: _dec(
                              'Password (min 6)',
                              Icons.lock_rounded,
                              suffix: IconButton(
                                icon: Icon(hide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                                onPressed: () => setState(() => hide = !hide),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(controller: pw2, obscureText: hide, decoration: _dec('Confirm password', Icons.lock_outline_rounded)),
                          if (err != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(err!, style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600)),
                            ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: navy,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: submitting ? null : _submit,
                              child: submitting
                                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                                  : const Text('Send registration request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}
