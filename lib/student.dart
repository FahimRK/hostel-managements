import 'package:flutter/material.dart';
import 'store.dart';

const Color _navy = Color(0xFF0F2942);
const Color _teal = Color(0xFF0D9488);

// ==================== RESPONSIVE HELPERS ====================
const BoxConstraints _sheetConstraints = BoxConstraints(maxWidth: 620);
const List<BoxShadow> _softShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8)),
];

double _sw(BuildContext c) => MediaQuery.of(c).size.width;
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
  const AppBody({super.key, required this.child, this.maxWidth = 900});
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

// ==================== DATE/TIME PICKER HELPERS ====================
Future<void> pickDateInto(
    BuildContext ctx, TextEditingController ctl) async {
  final now = DateTime.now();
  DateTime initial = now;
  try {
    if (ctl.text.trim().isNotEmpty) {
      final parts = ctl.text.trim().split('-');
      if (parts.length == 3) {
        initial = DateTime(int.parse(parts[0]), int.parse(parts[1]),
            int.parse(parts[2]));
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
          .copyWith(colorScheme: const ColorScheme.light(primary: _navy)),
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
        initial = TimeOfDay(
            hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }
  } catch (_) {}
  final picked = await showTimePicker(
    context: ctx,
    initialTime: initial,
    builder: (c, child) => Theme(
      data: Theme.of(c)
          .copyWith(colorScheme: const ColorScheme.light(primary: _navy)),
      child: child!,
    ),
  );
  if (picked != null) {
    ctl.text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }
}

// ==================== STUDENT HOME ====================
class StudentHome extends StatefulWidget {
  const StudentHome({super.key});
  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final s = Store.i;
        final stu = s.currentStudent;
        final unread = s.unreadNotifCount;
        final desktop = isDesktop(context);

        final pages = [
          _buildDashboard(s, stu),
          _buildSmartHub(s, stu),
          _buildFinanceAndAttendance(s),
          _buildComplaints(s, stu),
          _buildProfile(s, stu),
        ];

        const labels = ['Home', 'Smart Hub', 'Records', 'Issues', 'Profile'];
        const icons = [
          Icons.home_rounded,
          Icons.auto_awesome_rounded,
          Icons.receipt_long_rounded,
          Icons.build_rounded,
          Icons.person_rounded,
        ];

        final content = AppBody(maxWidth: 900, child: pages[_tab]);

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6FA),
          appBar: AppBar(
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            title: const Text('SEU Smart Hostel',
                style: TextStyle(fontWeight: FontWeight.w800)),
            actions: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_rounded),
                    onPressed: () => _openNotifications(s),
                  ),
                  if (unread > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Color(0xFFEF4444), shape: BoxShape.circle),
                        child: Text('$unread',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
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
          body: desktop
              ? Row(children: [
                  NavigationRail(
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    labelType: NavigationRailLabelType.all,
                    backgroundColor: Colors.white,
                    indicatorColor: _navy.withAlpha(28),
                    selectedIconTheme: const IconThemeData(color: _navy),
                    selectedLabelTextStyle: const TextStyle(
                        color: _navy, fontWeight: FontWeight.w700),
                    destinations: List.generate(
                      labels.length,
                      (i) => NavigationRailDestination(
                        icon: Icon(icons[i]),
                        selectedIcon: Icon(icons[i], color: _navy),
                        label: Text(labels[i]),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: content),
                ])
              : content,
          bottomNavigationBar: desktop
              ? null
              : NavigationBar(
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  destinations: List.generate(
                    labels.length,
                    (i) => NavigationDestination(
                        icon: Icon(icons[i]), label: labels[i]),
                  ),
                ),
        );
      },
    );
  }

  // --- TAB 1: DASHBOARD ---
  Widget _buildDashboard(Store s, Rec? stu) {
    final notices = s.mods['notices']!.rows;
    final myParcels = s.mods['parcels']!
        .rows
        .where((p) => p['sid'] == s.uid && p['status'] == 'At Gate')
        .length;
    final activePass = s.mods['gatepass']!
        .rows
        .where((g) => g['sid'] == s.uid && g['status'] == 'Approved')
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [_navy, Color(0xFF1E3A5F)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: _softShadow,
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Welcome, ${stu?['name'] ?? s.uid}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              _chip('ID: ${s.uid}', Colors.white24, Colors.white),
              _chip('Room: ${_valOrDash(stu?['room'], 'Unassigned')}', _teal,
                  Colors.white),
              if (myParcels > 0)
                _chip('$myParcels Parcel at Gate', const Color(0xFF9333EA),
                    Colors.white),
            ]),
          ]),
        ),
        const SizedBox(height: 14),

        // SOS
        InkWell(
          onTap: _openSosSheet,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
            ),
            child: const Row(children: [
              CircleAvatar(
                  backgroundColor: Color(0xFFDC2626),
                  child: Icon(Icons.sos_rounded, color: Colors.white)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Emergency SOS Panic Button',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF991B1B),
                              fontSize: 16)),
                      Text(
                          'Tap to alert Admin, Warden & Guard immediately',
                          style: TextStyle(
                              color: Color(0xFFB91C1C), fontSize: 12)),
                    ]),
              ),
              Icon(Icons.chevron_right_rounded, color: Color(0xFFDC2626)),
            ]),
          ),
        ),

        if (activePass.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Row(children: [
              const Icon(Icons.verified_rounded,
                  color: Color(0xFF059669), size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Approved Gate Pass: ${activePass.first['code']}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF065F46))),
                      Text(
                          'To ${activePass.first['destination']} • Show at Main Gate',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF047857))),
                    ]),
              ),
            ]),
          ),
        ],

        const SizedBox(height: 18),
        const Text('Hostel Notice Board',
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
        const SizedBox(height: 8),
        if (notices.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No notices published yet.')))
        else
          ...notices.map((n) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: ExpansionTile(
                  leading: const Icon(Icons.campaign_rounded,
                      color: Color(0xFFD97706)),
                  title: Text(n['title'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${n['category'] ?? 'General'} • ${n['date'] ?? ''} • By ${n['by'] ?? 'Admin'}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text(n['body'] ?? '')),
                  ],
                ),
              )),
      ],
    );
  }

  // --- TAB 2: SMART HUB (adaptive grid) ---
  Widget _buildSmartHub(Store s, Rec? stu) {
    final items = [
      ('Emergency SOS', 'Urgent alert to staff', Icons.sos_rounded,
          const Color(0xFFDC2626), _openSosSheet),
      ('Digital Gate Pass', 'Night-out & home leave',
          Icons.qr_code_2_rounded, const Color(0xFF0284C7),
          () => _openGatePassSheet(s)),
      ('Parcel Locker', 'Courier arrival log',
          Icons.local_shipping_rounded, const Color(0xFF9333EA),
          () => _openParcelSheet(s)),
      ('Sick & Medicine', 'Room meal / doctor help',
          Icons.medical_services_rounded, const Color(0xFFE11D48),
          () => _openSickSheet(s)),
      ('Laundry & Facility', 'Book 1-hr time slot',
          Icons.local_laundry_service_rounded, const Color(0xFF0891B2),
          () => _openLaundrySheet(s)),
      ('Study Room', 'Seat & quiet hours', Icons.menu_book_rounded,
          const Color(0xFF3730A3), () => _openStudyRoomSheet(s)),
      ('Room Swap', 'Mutual room exchange', Icons.swap_horiz_rounded,
          const Color(0xFF6D28D9), () => _openRoomSwapSheet(s)),
      ('Lost & Found', 'Hostel lost/found board',
          Icons.find_in_page_rounded, const Color(0xFFCA8A04),
          () => _openLostFoundSheet(s)),
      ('Anonymous Box', 'Private ragging report', Icons.shield_rounded,
          const Color(0xFF1E293B), () => _openAnonymousSheet(s)),
      ('Room Assets', 'Handover checklist', Icons.inventory_2_rounded,
          const Color(0xFF0F766E), () => _openAssetsSheet(s, stu)),
      ('No-Dues Clearance', 'Auto clearance cert',
          Icons.verified_rounded, const Color(0xFF15803D),
          () => _openClearanceSheet(s)),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridCols(context),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemCount: items.length,
      itemBuilder: (_, idx) {
        final item = items[idx];
        return InkWell(
          onTap: item.$5,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: item.$4.withAlpha(60)),
              boxShadow: _softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: item.$4.withAlpha(30),
                  child: Icon(item.$3, color: item.$4),
                ),
                const SizedBox(height: 10),
                Text(item.$1,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14)),
                Text(item.$2,
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- TAB 3: PAYMENTS & ATTENDANCE ---
  Widget _buildFinanceAndAttendance(Store s) {
    final pays =
        s.mods['payments']!.rows.where((p) => p['sid'] == s.uid).toList();
    final att =
        s.mods['attendance']!.rows.where((a) => a['sid'] == s.uid).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('My Payments',
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
        const SizedBox(height: 8),
        if (pays.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('No payment records yet.')))
        else
          ...pays.map((p) => Card(
                child: ListTile(
                  leading: Icon(
                    Icons.payments_rounded,
                    color: p['status'] == 'Paid'
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                  ),
                  title: Text('${p['month']} — ৳${p['amount']}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${p['method']} • ${p['date']}'),
                  trailing: _statusBadge(p['status'] ?? 'Due'),
                ),
              )),
        const SizedBox(height: 18),
        const Text('My Attendance',
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
        const SizedBox(height: 8),
        if (att.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('No attendance records yet.')))
        else
          ...att.map((a) => Card(
                child: ListTile(
                  leading: const Icon(Icons.fact_check_rounded,
                      color: Color(0xFF4F46E5)),
                  title: Text(a['date'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Time: ${a['time'] ?? '-'}'),
                  trailing: _statusBadge(a['status'] ?? 'Present'),
                ),
              )),
      ],
    );
  }

  // --- TAB 4: COMPLAINTS ---
  Widget _buildComplaints(Store s, Rec? stu) {
    final list =
        s.mods['complaints']!.rows.where((c) => c['sid'] == s.uid).toList();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        onPressed: () => _openComplaintDialog(s, stu),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Report Issue'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('My Maintenance Complaints',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
          const SizedBox(height: 8),
          if (list.isEmpty)
            const Card(
                child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No complaints submitted.')))
          else
            ...list.map((c) => Card(
                  child: ListTile(
                    title: Text('${c['category']} (Room ${c['room']})',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${c['issue']}\n${c['date']}'),
                    isThreeLine: true,
                    trailing: _statusBadge(c['status'] ?? 'Open'),
                  ),
                )),
        ],
      ),
    );
  }

  // --- TAB 5: PROFILE ---
  Widget _buildProfile(Store s, Rec? stu) {
    final displayName = _valOrDash(stu?['name'], s.uid);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: _navy,
                  child: Text(
                    displayName[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(
                          'ID: ${s.uid} • ${_valOrDash(stu?['dept'], 'Student')} (${_valOrDash(stu?['semester'], 'Active')})',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ]),
                ),
              ]),
              const Divider(height: 24),
              _kv('Room No', _valOrDash(stu?['room'], 'Unassigned')),
              _kv('Phone', _valOrDash(stu?['phone'])),
              _kv('Guardian', _valOrDash(stu?['guardian'])),
              _kv('Address', _valOrDash(stu?['address'])),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openChangePasswordSheet(s),
                    icon: const Icon(Icons.lock_reset_rounded),
                    label: const Text('Change Password'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626)),
                    onPressed: s.logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout'),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ],
    );
  }

  // --- SOS SHEET ---
  void _openSosSheet() {
    String type = 'Medical';
    final noteCtl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Trigger Emergency SOS',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFDC2626))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  items: ['Medical', 'Security', 'Fire/Hazard', 'Other']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => set(() => type = v!),
                  decoration: const InputDecoration(
                      labelText: 'Emergency Type',
                      prefixIcon: Icon(Icons.warning_rounded)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Quick Note (optional)',
                      prefixIcon: Icon(Icons.notes_rounded)),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626)),
                    icon: const Icon(Icons.sos_rounded),
                    label: const Text('SEND URGENT SOS NOW'),
                    onPressed: () async {
                      await Store.i.triggerSos(type, noteCtl.text);
                      if (ctx.mounted) Navigator.pop(ctx);
                      _snack('SOS Alert sent to Admin, Warden & Guard!');
                    },
                  ),
                ),
              ]),
        ),
      ),
    );
  }

  // --- GATE PASS SHEET ---
  void _openGatePassSheet(Store s) {
    final dest = TextEditingController();
    final reason = TextEditingController();
    final outDate = TextEditingController(text: s.todayStr());
    final retDate = TextEditingController(text: s.todayStr());
    final myPasses =
        s.mods['gatepass']!.rows.where((g) => g['sid'] == s.uid).toList();
    String? err;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Night-Out / Home-Leave Gate Pass',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  TextField(
                      controller: dest,
                      decoration: const InputDecoration(
                          labelText: 'Destination',
                          prefixIcon: Icon(Icons.place_rounded))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: reason,
                      decoration: const InputDecoration(
                          labelText: 'Reason',
                          prefixIcon: Icon(Icons.edit_note_rounded))),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: outDate,
                        decoration: InputDecoration(
                          labelText: 'Out Date',
                          prefixIcon:
                              const Icon(Icons.calendar_month_rounded),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.today_rounded),
                            tooltip: 'Pick date',
                            onPressed: () => pickDateInto(ctx, outDate),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: retDate,
                        decoration: InputDecoration(
                          labelText: 'Return Date',
                          prefixIcon:
                              const Icon(Icons.calendar_month_rounded),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.today_rounded),
                            tooltip: 'Pick date',
                            onPressed: () => pickDateInto(ctx, retDate),
                          ),
                        ),
                      ),
                    ),
                  ]),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: _navy,
                          minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        final e = await s.requestGatePass(
                          destination: dest.text,
                          reason: reason.text,
                          outDate: outDate.text,
                          returnDate: retDate.text,
                        );
                        if (e != null) {
                          set(() => err = e);
                        } else {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack('Gate Pass request sent to Warden!');
                        }
                      },
                      child: const Text('Request Digital Gate Pass'),
                    ),
                  ),
                  if (myPasses.isNotEmpty) ...[
                    const Divider(height: 24),
                    const Text('My Gate Passes',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    ...myPasses.map((g) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                              '${g['code']} • ${g['destination']}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              '${g['outDate']} to ${g['returnDate']}'),
                          trailing: _statusBadge(g['status'] ?? 'Pending'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // --- PARCEL SHEET ---
  void _openParcelSheet(Store s) {
    final parcels =
        s.mods['parcels']!.rows.where((p) => p['sid'] == s.uid).toList();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Parcel & Courier Locker Log',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (parcels.isEmpty)
                const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No parcels logged for your ID yet.'))
              else
                ...parcels.map((p) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.local_shipping_rounded,
                          color: Color(0xFF9333EA)),
                      title: Text(p['courier'] ?? 'Courier',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          'Arrived: ${p['arrivedAt']} • ${p['tracking'] ?? ''}'),
                      trailing: _statusBadge(p['status'] ?? 'At Gate'),
                    )),
            ]),
      ),
    );
  }

  // --- SICK SHEET ---
  void _openSickSheet(Store s) {
    final symptom = TextEditingController();
    final note = TextEditingController();
    String need = 'Room Meal';
    String? err;
    final mySick =
        s.mods['sick']!.rows.where((x) => x['sid'] == s.uid).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sick Leave & Medicine Request',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  TextField(
                      controller: symptom,
                      decoration: const InputDecoration(
                          labelText: 'Symptoms (e.g. Fever)',
                          prefixIcon: Icon(Icons.sick_rounded))),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: need,
                    items: [
                      'Room Meal',
                      'Medicine',
                      'Doctor Call',
                      'Hospital Escort'
                    ]
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => need = v!),
                    decoration: const InputDecoration(
                        labelText: 'Assistance Needed',
                        prefixIcon: Icon(Icons.medical_services_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: note,
                      decoration: const InputDecoration(
                          labelText: 'Medicine / Extra Note',
                          prefixIcon: Icon(Icons.notes_rounded))),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE11D48),
                          minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        if (symptom.text.trim().isEmpty) {
                          set(() => err = 'Please enter your symptoms');
                          return;
                        }
                        await s.submitSickRequest(
                            symptom: symptom.text,
                            need: need,
                            note: note.text);
                        if (ctx.mounted) Navigator.pop(ctx);
                        _snack('Sick assistance request sent to Warden!');
                      },
                      child: const Text('Request Assistance'),
                    ),
                  ),
                  if (mySick.isNotEmpty) ...[
                    const Divider(height: 20),
                    ...mySick.map((x) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${x['need']} — ${x['symptom']}'),
                          subtitle: Text(x['date'] ?? ''),
                          trailing: _statusBadge(x['status'] ?? 'Pending'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // --- LAUNDRY SHEET ---
  void _openLaundrySheet(Store s) {
    String facility = 'Washing Machine 1';
    String slot = '16:00-17:00';
    final dateCtl = TextEditingController(text: s.todayStr());
    String? err;
    final myBookings =
        s.mods['laundry']!.rows.where((l) => l['sid'] == s.uid).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Laundry & Facility Booking',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: facility,
                    items: [
                      'Washing Machine 1',
                      'Washing Machine 2',
                      'Iron Station',
                      'Common TV/Game Room'
                    ]
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => facility = v!),
                    decoration: const InputDecoration(
                        labelText: 'Facility',
                        prefixIcon:
                            Icon(Icons.local_laundry_service_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dateCtl,
                    decoration: InputDecoration(
                      labelText: 'Date',
                      prefixIcon: const Icon(Icons.calendar_month_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.today_rounded),
                        tooltip: 'Pick date',
                        onPressed: () => pickDateInto(ctx, dateCtl),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: slot,
                    items: [
                      '08:00-09:00',
                      '10:00-11:00',
                      '14:00-15:00',
                      '16:00-17:00',
                      '18:00-19:00',
                      '20:00-21:00'
                    ]
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => slot = v!),
                    decoration: const InputDecoration(
                        labelText: 'Time Slot',
                        prefixIcon: Icon(Icons.access_time_rounded)),
                  ),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0891B2),
                          minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        final e = await s.bookLaundrySlot(
                            facility: facility,
                            date: dateCtl.text.trim(),
                            slot: slot);
                        if (e != null) {
                          set(() => err = e);
                        } else {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack('Slot booked successfully!');
                        }
                      },
                      child: const Text('Confirm Slot Booking'),
                    ),
                  ),
                  if (myBookings.isNotEmpty) ...[
                    const Divider(height: 20),
                    ...myBookings.map((b) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${b['facility']} (${b['slot']})'),
                          subtitle: Text(b['date'] ?? ''),
                          trailing: _statusBadge(b['status'] ?? 'Booked'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // --- STUDY ROOM SHEET ---
  void _openStudyRoomSheet(Store s) {
    String type = 'Seat Reservation';
    String seat = 'Seat A1';
    String slot = '19:00-22:00';
    final note = TextEditingController();
    final dateCtl = TextEditingController(text: s.todayStr());
    String? err;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Study Room & Quiet Hours',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: type,
                    items: ['Seat Reservation', 'Quiet Hours Report']
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => type = v!),
                    decoration: const InputDecoration(
                        labelText: 'Mode',
                        prefixIcon: Icon(Icons.menu_book_rounded)),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: seat,
                    items: [
                      'Seat A1',
                      'Seat A2',
                      'Seat A3',
                      'Seat B1',
                      'Seat B2',
                      'Seat B3',
                      'Quiet Zone'
                    ]
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => seat = v!),
                    decoration: const InputDecoration(
                        labelText: 'Seat / Area',
                        prefixIcon: Icon(Icons.event_seat_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: dateCtl,
                    decoration: InputDecoration(
                      labelText: 'Date',
                      prefixIcon: const Icon(Icons.calendar_month_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.today_rounded),
                        tooltip: 'Pick date',
                        onPressed: () => pickDateInto(ctx, dateCtl),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: slot,
                    items: [
                      '09:00-12:00',
                      '14:00-17:00',
                      '19:00-22:00',
                      '22:00-01:00'
                    ]
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => slot = v!),
                    decoration: const InputDecoration(
                        labelText: 'Time Slot',
                        prefixIcon: Icon(Icons.access_time_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: note,
                      decoration: const InputDecoration(
                          labelText: 'Notes / Noise Details',
                          prefixIcon: Icon(Icons.notes_rounded))),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF3730A3),
                          minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        final e = await s.bookStudyRoom(
                            type: type,
                            seat: seat,
                            date: dateCtl.text.trim(),
                            slot: slot,
                            note: note.text);
                        if (e != null) {
                          set(() => err = e);
                        } else {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack(type == 'Seat Reservation'
                              ? 'Study seat reserved!'
                              : 'Quiet Hours report sent to Warden!');
                        }
                      },
                      child: Text(type == 'Seat Reservation'
                          ? 'Reserve Seat'
                          : 'Submit Noise Report'),
                    ),
                  ),
                ]),
          ),
        ),
      ),
    );
  }

  // --- ROOM SWAP SHEET ---
  void _openRoomSwapSheet(Store s) {
    final desired = TextEditingController();
    String pref = 'Quiet';
    String? err;
    final swaps = s.mods['roomswap']!.rows;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Roommate Compatibility & Swap Market',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  TextField(
                      controller: desired,
                      decoration: const InputDecoration(
                          labelText:
                              'Desired Room / Floor (e.g. 2nd Floor AC)',
                          prefixIcon: Icon(Icons.home_work_rounded))),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: pref,
                    items: ['Quiet', 'Early Bird', 'Night Owl', 'Any']
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => pref = v!),
                    decoration: const InputDecoration(
                        labelText: 'Roommate Lifestyle Preference',
                        prefixIcon: Icon(Icons.tune_rounded)),
                  ),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF6D28D9),
                          minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        if (desired.text.trim().isEmpty) {
                          set(() =>
                              err = 'Enter your desired room or floor');
                          return;
                        }
                        final e = await s.requestRoomSwap(
                            desiredRoom: desired.text, preference: pref);
                        if (e != null) {
                          set(() => err = e);
                        } else {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack('Swap listing posted!');
                        }
                      },
                      child: const Text('Post Room Swap Request'),
                    ),
                  ),
                  const Divider(height: 22),
                  const Text('Open Swap Offers',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  ...swaps.map((sw) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                            'Room ${sw['currentRoom']} -> ${sw['desiredRoom']} (${sw['preference']})'),
                        subtitle: Text(
                            'By ${sw['name']} • Status: ${sw['status']}'),
                        trailing: (sw['status'] == 'Open' &&
                                sw['sid'] != s.uid)
                            ? TextButton(
                                onPressed: () async {
                                  final e = await s.acceptRoomSwap(sw);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  _snack(e ??
                                      'Swap matched! Waiting for Warden approval.');
                                },
                                child: const Text('Match Swap'),
                              )
                            : _statusBadge(sw['status'] ?? 'Open'),
                      )),
                ]),
          ),
        ),
      ),
    );
  }

  // --- LOST & FOUND SHEET ---
  void _openLostFoundSheet(Store s) {
    String type = 'Lost';
    final itemCtl = TextEditingController();
    final locCtl = TextEditingController();
    final posts = s.mods['lostfound']!.rows;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lost & Found Digital Board',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: type,
                    items: ['Lost', 'Found']
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => type = v!),
                    decoration: const InputDecoration(
                        labelText: 'Type',
                        prefixIcon: Icon(Icons.help_outline_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: itemCtl,
                      decoration: const InputDecoration(
                          labelText: 'Item Name',
                          prefixIcon: Icon(Icons.inventory_rounded))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: locCtl,
                      decoration: const InputDecoration(
                          labelText: 'Where Lost/Found',
                          prefixIcon: Icon(Icons.place_rounded))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFCA8A04),
                          minimumSize: const Size(0, 48)),
                      onPressed: () {
                        if (itemCtl.text.trim().isEmpty) return;
                        s.create(s.mods['lostfound']!, {
                          'type': type,
                          'item': itemCtl.text.trim(),
                          'location': locCtl.text.trim().isEmpty
                              ? 'Hostel Premises'
                              : locCtl.text.trim(),
                          'contact': _valOrDash(
                              s.currentStudent?['room'], s.uid),
                          'postedBy': s.currentStudent?['name'] ?? s.uid,
                          'date': s.todayStr(),
                          'status': 'Open',
                        });
                        Navigator.pop(ctx);
                        _snack('Posted to Lost & Found board!');
                      },
                      child: const Text('Post Item'),
                    ),
                  ),
                  const Divider(height: 22),
                  ...posts.map((p) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('[${p['type']}] ${p['item']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            '${p['location']} • Contact: ${p['contact']}'),
                        trailing: _statusBadge(p['status'] ?? 'Open'),
                      )),
                ]),
          ),
        ),
      ),
    );
  }

  // --- ANONYMOUS SHEET ---
  void _openAnonymousSheet(Store s) {
    String cat = 'Ragging';
    final locCtl = TextEditingController();
    final detailCtl = TextEditingController();
    final trackCtl = TextEditingController();
    Rec? tracked;
    String? trackErr;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Anonymous Whistleblower Box',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const Text(
                    'Your Student ID and name are NEVER stored. Goes directly to Admin.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: cat,
                    items: [
                      'Ragging',
                      'Harassment',
                      'Food Quality',
                      'Staff Misconduct',
                      'Safety'
                    ]
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => set(() => cat = v!),
                    decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.shield_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: locCtl,
                      decoration: const InputDecoration(
                          labelText: 'Floor / Location',
                          prefixIcon: Icon(Icons.place_rounded))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: detailCtl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                          labelText: 'Report Details',
                          prefixIcon: Icon(Icons.notes_rounded))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1E293B),
                          minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        if (detailCtl.text.trim().isEmpty) return;
                        final code = await s.submitAnonymousReport(
                            category: cat,
                            location: locCtl.text,
                            details: detailCtl.text);
                        if (ctx.mounted) Navigator.pop(ctx);
                        _snack(
                            'Submitted anonymously! Save Tracking Code: $code');
                      },
                      child: const Text('Submit Confidential Report'),
                    ),
                  ),
                  const Divider(height: 24),
                  const Text('Track Previous Anonymous Report',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                        child: TextField(
                            controller: trackCtl,
                            decoration: const InputDecoration(
                                hintText: 'ANON-XXXXXX',
                                prefixIcon: Icon(Icons.pin_rounded)))),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(80, 48)),
                      onPressed: () {
                        final found = s.trackAnonymousReport(trackCtl.text);
                        set(() {
                          tracked = found;
                          trackErr = found == null
                              ? 'No report found with that code'
                              : null;
                        });
                      },
                      child: const Text('Check'),
                    ),
                  ]),
                  if (trackErr != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(trackErr!,
                            style: const TextStyle(color: Colors.red))),
                  if (tracked != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        'Status: ${tracked!['status']}\n'
                        'Admin Reply: ${(tracked!['adminReply'] ?? '').isEmpty ? 'Pending review' : tracked!['adminReply']}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // --- ROOM ASSETS SHEET ---
  void _openAssetsSheet(Store s, Rec? stu) {
    final room = stu?['room'] ?? '';
    final assets = s.mods['assets']!.rows
        .where((a) =>
            a['sid'] == s.uid || (room.isNotEmpty && a['room'] == room))
        .toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Room Assets Handover',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Asset status update-এর জন্য Warden-কে জানাও।',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              if (assets.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No asset records yet.'),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: assets.length,
                    itemBuilder: (_, i) {
                      final a = assets[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Icon(Icons.inventory_2_rounded,
                                      color: Color(0xFF0F766E)),
                                  const SizedBox(width: 8),
                                  Text('Room ${a['room'] ?? '-'}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800)),
                                  const Spacer(),
                                  _statusBadge(a['status'] ?? 'Verified'),
                                ]),
                                const SizedBox(height: 8),
                                _kv('Bed/Mattress', a['bed'] ?? '-'),
                                _kv('Ceiling Fan', a['fan'] ?? '-'),
                                _kv('Tube Light', a['light'] ?? '-'),
                                _kv('Table/Chair', a['table'] ?? '-'),
                                _kv('Room Keys', a['keys'] ?? '-'),
                                if ((a['notes'] ?? '').isNotEmpty)
                                  _kv('Remarks', a['notes']!),
                              ]),
                        ),
                      );
                    },
                  ),
                ),
            ]),
      ),
    );
  }

  // --- AUTO CLEARANCE SHEET ---
  void _openClearanceSheet(Store s) {
    final existing = s.mods['clearance']!
        .rows
        .where((c) => c['sid'] == s.uid)
        .toList();
    Rec? result = existing.isNotEmpty ? existing.first : null;
    bool running = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('No-Dues Auto Clearance',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const Text('Payments, assets & complaints auto check করবে।',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        minimumSize: const Size(0, 48)),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                        running ? 'Running checks…' : 'Run Clearance Check'),
                    onPressed: running
                        ? null
                        : () async {
                            set(() => running = true);
                            final rec = await s.runAutoClearanceCheck();
                            if (ctx.mounted) {
                              set(() {
                                running = false;
                                result = rec;
                              });
                            }
                          },
                  ),
                ),
                if (result != null) ...[
                  const SizedBox(height: 14),
                  Card(
                    color: result!['status'] == 'Verified'
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF2F2),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result!['status'] == 'Verified'
                                  ? '✅ Cleared'
                                  : '❌ Blocked',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: result!['status'] == 'Verified'
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF991B1B),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _kv('Certificate', result!['certNo'] ?? '-'),
                            _kv('Dues', result!['duesCheck'] ?? '-'),
                            _kv('Assets', result!['assetsCheck'] ?? '-'),
                            _kv('Complaints',
                                result!['complaintsCheck'] ?? '-'),
                            _kv('Date', result!['date'] ?? '-'),
                          ]),
                    ),
                  ),
                ],
              ]),
        ),
      ),
    );
  }

  // --- NOTIFICATIONS ---
  void _openNotifications(Store s) {
    s.markAllNotifsRead();
    final list = s.myNotifications;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notifications',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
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
                              : _navy,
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

  // --- COMPLAINT DIALOG ---
  void _openComplaintDialog(Store s, Rec? stu) {
    String cat = 'Electrical';
    final issueCtl = TextEditingController();
    String? err;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Report Maintenance Issue'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                value: cat,
                items: [
                  'Electrical',
                  'Plumbing',
                  'WiFi',
                  'Cleaning',
                  'Other'
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => cat = v!),
                decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_rounded)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: issueCtl,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Issue Details',
                    prefixIcon: Icon(Icons.notes_rounded)),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(err!, style: const TextStyle(color: Colors.red)),
                ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (issueCtl.text.trim().isEmpty) {
                  set(() => err = 'Please describe the issue');
                  return;
                }
                s.create(s.mods['complaints']!, {
                  'sid': s.uid,
                  'name': stu?['name'] ?? s.uid,
                  'room': stu?['room'] ?? '-',
                  'category': cat,
                  'issue': issueCtl.text.trim(),
                  'date': s.todayStr(),
                  'status': 'Open',
                });
                Navigator.pop(ctx);
                _snack('Complaint submitted to warden!');
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  // --- CHANGE PASSWORD SHEET ---
  void _openChangePasswordSheet(Store s) {
    final oldPw = TextEditingController();
    final newPw = TextEditingController();
    final confirm = TextEditingController();
    bool obscure = true;
    String? err;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: _sheetConstraints,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Change Password',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: oldPw,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'Current Password',
                    prefixIcon: const Icon(Icons.lock_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(obscure
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded),
                      onPressed: () => set(() => obscure = !obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: newPw,
                  obscureText: obscure,
                  decoration: const InputDecoration(
                      labelText: 'New Password (min 6)',
                      prefixIcon: Icon(Icons.lock_reset_rounded)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: confirm,
                  obscureText: obscure,
                  decoration: const InputDecoration(
                      labelText: 'Confirm New Password',
                      prefixIcon: Icon(Icons.lock_outline_rounded)),
                ),
                if (err != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child:
                        Text(err!, style: const TextStyle(color: Colors.red)),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: _navy,
                        minimumSize: const Size(0, 48)),
                    onPressed: () async {
                      if (newPw.text.length < 6) {
                        set(() =>
                            err = 'New password must be at least 6 chars');
                        return;
                      }
                      if (newPw.text != confirm.text) {
                        set(() => err = 'Passwords do not match');
                        return;
                      }
                      final verify = await s.login(s.uid, oldPw.text);
                      if (verify != null) {
                        set(() => err = 'Current password is incorrect');
                        return;
                      }
                      try {
                        await s.setStudentPassword(s.uid, newPw.text);
                      } catch (_) {
                        set(() => err = 'Update failed. Check connection.');
                        return;
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      _snack('Password changed successfully!');
                    },
                    child: const Text('Update Password'),
                  ),
                ),
              ]),
        ),
      ),
    );
  }

  // --- HELPERS ---
  Widget _chip(String text, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyle(
                color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
      );

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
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

  String _valOrDash(String? v, [String fallback = '—']) =>
      (v == null || v.trim().isEmpty) ? fallback : v;

  Widget _statusBadge(String status) {
    const good = {
      'Paid',
      'Present',
      'Approved',
      'Verified',
      'Resolved',
      'Handed Over',
      'Returned',
      'Completed',
      'Recovered',
      'Assisted',
      'Claimed',
      'Active',
      'Available',
      'Action Taken'
    };
    const danger = {
      'Due',
      'Absent',
      'Rejected',
      'Blocked',
      'Issue Noted',
      'Full'
    };
    final Color bg;
    final Color fg;
    if (danger.contains(status)) {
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

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
