import 'package:flutter/material.dart';
import 'store.dart';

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
          backgroundColor: bg,
          body: SafeArea(
            top: false,
            child: Column(children: [
              _topBar(s, unread),
              Expanded(
                child: desktop
                    ? Row(children: [
                        NavigationRail(
                          selectedIndex: _tab,
                          onDestinationSelected: (i) =>
                              setState(() => _tab = i),
                          labelType: NavigationRailLabelType.all,
                          backgroundColor: Colors.white,
                          indicatorColor: primary.withAlpha(28),
                          selectedIconTheme:
                              const IconThemeData(color: primary),
                          selectedLabelTextStyle: const TextStyle(
                              color: primary, fontWeight: FontWeight.w700),
                          destinations: List.generate(
                            labels.length,
                            (i) => NavigationRailDestination(
                              icon: Icon(icons[i]),
                              selectedIcon: Icon(icons[i], color: primary),
                              label: Text(labels[i]),
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: content),
                      ])
                    : content,
              ),
            ]),
          ),
          bottomNavigationBar: desktop
              ? null
              : NavigationBar(
                  backgroundColor: Colors.white,
                  indicatorColor: primary.withAlpha(30),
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

  Widget _topBar(Store s, int unread) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(children: [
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
          Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: () => _openNotifications(s),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: softShadow),
                  child: const Icon(Icons.notifications_rounded,
                      color: ink, size: 20),
                ),
              ),
              if (unread > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    decoration: const BoxDecoration(
                        color: coral, shape: BoxShape.circle),
                    child: Text('$unread',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: s.logout,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: softShadow),
              child: const Icon(Icons.logout_rounded, color: ink, size: 20),
            ),
          ),
        ]),
      ),
    );
  }

  // ---------- DASHBOARD ----------
  Widget _buildDashboard(Store s, Rec? stu) {
    // newest first
    final notices = [...s.mods['notices']!.rows]
      ..sort((a, b) => (b['date'] ?? '').compareTo(a['date'] ?? ''));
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
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: darkBrandGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: strongShadow,
          ),
          child: Stack(
            children: [
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(20)),
                ),
              ),
              Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome, ${stu?['name'] ?? s.uid}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      _chip('ID: ${s.uid}', Colors.white.withAlpha(40),
                          Colors.white),
                      _chip(
                          'Room: ${_valOrDash(stu?['room'], 'Unassigned')}',
                          Colors.white.withAlpha(40),
                          Colors.white),
                      if (myParcels > 0)
                        _chip('$myParcels Parcel', Colors.white.withAlpha(40),
                            Colors.white),
                    ]),
                  ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // SOS
        InkWell(
          onTap: _openSosSheet,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: sosGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: coral.withAlpha(80),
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
              const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Emergency SOS',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 16)),
                      Text('Tap to alert staff immediately',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ]),
          ),
        ),
        if (activePass.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                gradient: successGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: mint.withAlpha(60),
                      blurRadius: 20,
                      offset: const Offset(0, 8))
                ]),
            child: Row(children: [
              const Icon(Icons.verified_rounded,
                  color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gate Pass: ${activePass.first['code']}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              fontSize: 14)),
                      Text('To ${activePass.first['destination']}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white70)),
                    ]),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 20),
        const Text('Notice Board',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3)),
        const SizedBox(height: 10),
        if (notices.isEmpty)
          const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No notices published yet.',
                  style: TextStyle(color: muted)))
        else
          ...notices.map((n) {
            final cats = {
              'Urgent': coral,
              'Exam': primary,
              'Meal': amber,
              'Rule': violet,
              'General': mint,
            };
            final accent = cats[n['category']] ?? mint;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: softShadow),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Material(
                  color: Colors.white,
                  shape: Border(left: BorderSide(color: accent, width: 5)),
                  child: ExpansionTile(
                          shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                  Radius.circular(0))),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: accent.withAlpha(30),
                                borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.campaign_rounded,
                                color: accent, size: 18),
                          ),
                          title: Text(n['title'] ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14)),
                          subtitle: Text(
                            '${n['category'] ?? 'General'} • ${n['date'] ?? ''}',
                            style: const TextStyle(
                                fontSize: 11, color: muted),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          children: [
                            Align(
                                alignment: Alignment.centerLeft,
                                child: Text(n['body'] ?? '',
                                    style: const TextStyle(
                                        fontSize: 13, height: 1.5))),
                          ],
                        ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _chip(String text, Color bgColor, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyle(
                color: fg, fontWeight: FontWeight.w700, fontSize: 11)),
      );

  // ---------- SMART HUB ----------
  Widget _buildSmartHub(Store s, Rec? stu) {
    final items = [
      ('Emergency SOS', 'Alert staff', Icons.sos_rounded, coral, _openSosSheet),
      ('Gate Pass', 'Night-out leave', Icons.qr_code_2_rounded, sky,
          () => _openGatePassSheet(s)),
      ('Parcels', 'Courier log', Icons.local_shipping_rounded, violet,
          () => _openParcelSheet(s)),
      ('Sick & Meds', 'Medical help', Icons.medical_services_rounded, coral,
          () => _openSickSheet(s)),
      ('Laundry', 'Book slot', Icons.local_laundry_service_rounded, sky,
          () => _openLaundrySheet(s)),
      ('Study Room', 'Seat booking', Icons.menu_book_rounded, primaryDark,
          () => _openStudyRoomSheet(s)),
      ('Room Swap', 'Exchange room', Icons.swap_horiz_rounded, violet,
          () => _openRoomSwapSheet(s)),
      ('Lost & Found', 'Item board', Icons.find_in_page_rounded, amber,
          () => _openLostFoundSheet(s)),
      ('Anonymous', 'Private report', Icons.shield_rounded, ink,
          () => _openAnonymousSheet(s)),
      ('Assets', 'Room checklist', Icons.inventory_2_rounded, mint,
          () => _openAssetsSheet(s, stu)),
      ('Clearance', 'No-dues cert', Icons.verified_rounded, mint,
          () => _openClearanceSheet(s)),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridCols(context),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemCount: items.length,
      itemBuilder: (_, idx) {
        final item = items[idx];
        return InkWell(
          onTap: item.$5,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: gradientFor(item.$4),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: item.$4.withAlpha(60),
                    blurRadius: 20,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                      color: Colors.white.withAlpha(60),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(item.$3, color: Colors.white, size: 20),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: Colors.white,
                            height: 1.15)),
                    Text(item.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: Colors.white70, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- RECORDS ----------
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
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3)),
        const SizedBox(height: 10),
        if (pays.isEmpty)
          const Padding(
              padding: EdgeInsets.all(14),
              child: Text('No payment records yet.',
                  style: TextStyle(color: muted)))
        else
          ...pays.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: softShadow),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: (p['status'] == 'Paid' ? mint : coral)
                            .withAlpha(30),
                        borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.payments_rounded,
                        color: p['status'] == 'Paid' ? mint : coral,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${p['month']} — ৳${p['amount']}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14)),
                          Text('${p['method']} • ${p['date']}',
                              style: const TextStyle(
                                  color: muted, fontSize: 11)),
                        ]),
                  ),
                  _statusBadge(p['status'] ?? 'Due'),
                ]),
              )),
        const SizedBox(height: 20),
        const Text('My Attendance',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3)),
        const SizedBox(height: 10),
        if (att.isEmpty)
          const Padding(
              padding: EdgeInsets.all(14),
              child: Text('No attendance records yet.',
                  style: TextStyle(color: muted)))
        else
          ...att.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: softShadow),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.fact_check_rounded,
                        color: primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['date'] ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14)),
                          Text('Time: ${a['time'] ?? '-'}',
                              style: const TextStyle(
                                  color: muted, fontSize: 11)),
                        ]),
                  ),
                  _statusBadge(a['status'] ?? 'Present'),
                ]),
              )),
      ],
    );
  }

  // ---------- COMPLAINTS ----------
  Widget _buildComplaints(Store s, Rec? stu) {
    final list =
        s.mods['complaints']!.rows.where((c) => c['sid'] == s.uid).toList();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        onPressed: () => _openComplaintDialog(s, stu),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Report Issue',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('My Complaints',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3)),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No complaints submitted.',
                    style: TextStyle(color: muted)))
          else
            ...list.map((c) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: softShadow),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: Text(
                                '${c['category']} (Room ${c['room']})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 14)),
                          ),
                          _statusBadge(c['status'] ?? 'Open'),
                        ]),
                        const SizedBox(height: 4),
                        Text(c['issue'] ?? '',
                            style: const TextStyle(fontSize: 12)),
                        Text(c['date'] ?? '',
                            style:
                                const TextStyle(color: muted, fontSize: 11)),
                      ]),
                )),
        ],
      ),
    );
  }

  // ---------- PROFILE ----------
  Widget _buildProfile(Store s, Rec? stu) {
    final displayName = _valOrDash(stu?['name'], s.uid);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: softShadow),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    gradient: brandGradient,
                    borderRadius: BorderRadius.circular(16)),
                child: Text(displayName[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900)),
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
                          'ID: ${s.uid} • ${_valOrDash(stu?['dept'], 'Student')}',
                          style: const TextStyle(color: muted, fontSize: 12)),
                    ]),
              ),
            ]),
            const SizedBox(height: 20),
            _kv('Room No', _valOrDash(stu?['room'], 'Unassigned')),
            _kv('Phone', _valOrDash(stu?['phone'])),
            _kv('Guardian', _valOrDash(stu?['guardian'])),
            _kv('Address', _valOrDash(stu?['address'])),
            const SizedBox(height: 18),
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
                  style: FilledButton.styleFrom(backgroundColor: coral),
                  onPressed: s.logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout'),
                ),
              ),
            ]),
          ]),
        ),
      ],
    );
  }

  // ---------- SOS SHEET ----------
  void _openSosSheet() {
    String type = 'Medical';
    final noteCtl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        gradient: sosGradient,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.sos_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('Emergency SOS',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ]),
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
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: sosGradient,
                        borderRadius: BorderRadius.circular(16)),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          await Store.i.triggerSos(type, noteCtl.text);
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack('SOS Alert sent!');
                        },
                        child: const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.sos_rounded, color: Colors.white),
                              SizedBox(width: 8),
                              Text('SEND URGENT SOS',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
        ),
      ),
    );
  }

  // ---------- GATE PASS ----------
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
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(sky),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.qr_code_2_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Digital Gate Pass',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  const SizedBox(height: 14),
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
                            style: const TextStyle(color: coral))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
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
                          _snack('Gate Pass sent to Warden!');
                        }
                      },
                      child: const Text('Request Pass'),
                    ),
                  ),
                  if (myPasses.isNotEmpty) ...[
                    const Divider(height: 24),
                    const Text('My Passes',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    ...myPasses.map((g) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${g['code']} • ${g['destination']}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                          subtitle: Text('${g['outDate']} → ${g['returnDate']}',
                              style: const TextStyle(fontSize: 11)),
                          trailing: _statusBadge(g['status'] ?? 'Pending'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- PARCEL ----------
  void _openParcelSheet(Store s) {
    final parcels =
        s.mods['parcels']!.rows.where((p) => p['sid'] == s.uid).toList();
    showModalBottomSheet(
      context: context,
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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      gradient: gradientFor(violet),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.local_shipping_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Text('My Parcels',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 12),
              if (parcels.isEmpty)
                const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No parcels logged for your ID yet.',
                        style: TextStyle(color: muted)))
              else
                ...parcels.map((p) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        const Icon(Icons.local_shipping_rounded,
                            color: violet, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p['courier'] ?? 'Courier',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                                Text('Arrived: ${p['arrivedAt']}',
                                    style: const TextStyle(
                                        color: muted, fontSize: 11)),
                              ]),
                        ),
                        _statusBadge(p['status'] ?? 'At Gate'),
                      ]),
                    )),
            ]),
      ),
    );
  }

  // ---------- SICK ----------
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
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(coral),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.medical_services_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Sick Request',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                      controller: symptom,
                      decoration: const InputDecoration(
                          labelText: 'Symptoms',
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
                          labelText: 'Note', prefixIcon: Icon(Icons.notes_rounded))),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: coral))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: coral),
                      onPressed: () async {
                        if (symptom.text.trim().isEmpty) {
                          set(() => err = 'Please enter symptoms');
                          return;
                        }
                        await s.submitSickRequest(
                            symptom: symptom.text,
                            need: need,
                            note: note.text);
                        if (ctx.mounted) Navigator.pop(ctx);
                        _snack('Request sent to Warden!');
                      },
                      child: const Text('Request Help'),
                    ),
                  ),
                  if (mySick.isNotEmpty) ...[
                    const Divider(height: 20),
                    ...mySick.map((x) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${x['need']} — ${x['symptom']}',
                              style: const TextStyle(fontSize: 13)),
                          subtitle: Text(x['date'] ?? '',
                              style: const TextStyle(fontSize: 11)),
                          trailing: _statusBadge(x['status'] ?? 'Pending'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- LAUNDRY ----------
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
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(sky),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.local_laundry_service_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Laundry Booking',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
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
                            style: const TextStyle(color: coral))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: sky),
                      onPressed: () async {
                        final e = await s.bookLaundrySlot(
                            facility: facility,
                            date: dateCtl.text.trim(),
                            slot: slot);
                        if (e != null) {
                          set(() => err = e);
                        } else {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack('Slot booked!');
                        }
                      },
                      child: const Text('Confirm Booking'),
                    ),
                  ),
                  if (myBookings.isNotEmpty) ...[
                    const Divider(height: 20),
                    ...myBookings.map((b) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${b['facility']} (${b['slot']})',
                              style: const TextStyle(fontSize: 13)),
                          subtitle: Text(b['date'] ?? '',
                              style: const TextStyle(fontSize: 11)),
                          trailing: _statusBadge(b['status'] ?? 'Booked'),
                        )),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- STUDY ROOM ----------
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
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(primaryDark),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.menu_book_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Study Room',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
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
                      'Seat A1', 'Seat A2', 'Seat A3',
                      'Seat B1', 'Seat B2', 'Seat B3', 'Quiet Zone'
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
                        onPressed: () => pickDateInto(ctx, dateCtl),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: slot,
                    items: [
                      '09:00-12:00', '14:00-17:00',
                      '19:00-22:00', '22:00-01:00'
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
                          labelText: 'Notes',
                          prefixIcon: Icon(Icons.notes_rounded))),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: coral))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: primaryDark),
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
                              ? 'Seat reserved!'
                              : 'Report sent!');
                        }
                      },
                      child: Text(type == 'Seat Reservation'
                          ? 'Reserve Seat'
                          : 'Submit Report'),
                    ),
                  ),
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- ROOM SWAP ----------
  void _openRoomSwapSheet(Store s) {
    final desired = TextEditingController();
    String pref = 'Quiet';
    String? err;
    final swaps = s.mods['roomswap']!.rows;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(violet),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.swap_horiz_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Room Swap',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                      controller: desired,
                      decoration: const InputDecoration(
                          labelText: 'Desired Room',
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
                        labelText: 'Preference',
                        prefixIcon: Icon(Icons.tune_rounded)),
                  ),
                  if (err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(err!,
                            style: const TextStyle(color: coral))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: violet),
                      onPressed: () async {
                        if (desired.text.trim().isEmpty) {
                          set(() => err = 'Enter desired room');
                          return;
                        }
                        final e = await s.requestRoomSwap(
                            desiredRoom: desired.text, preference: pref);
                        if (e != null) {
                          set(() => err = e);
                        } else {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _snack('Swap posted!');
                        }
                      },
                      child: const Text('Post Request'),
                    ),
                  ),
                  const Divider(height: 22),
                  const Text('Open Offers',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  ...swaps.map((sw) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                            '${sw['currentRoom']} → ${sw['desiredRoom']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        subtitle: Text('${sw['name']} • ${sw['preference']}',
                            style: const TextStyle(fontSize: 11)),
                        trailing: (sw['status'] == 'Open' &&
                                sw['sid'] != s.uid)
                            ? TextButton(
                                onPressed: () async {
                                  final e = await s.acceptRoomSwap(sw);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  _snack(e ??
                                      'Matched! Waiting for approval.');
                                },
                                child: const Text('Match'),
                              )
                            : _statusBadge(sw['status'] ?? 'Open'),
                      )),
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- LOST & FOUND ----------
  void _openLostFoundSheet(Store s) {
    String type = 'Lost';
    final itemCtl = TextEditingController();
    final locCtl = TextEditingController();
    final posts = s.mods['lostfound']!.rows;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(amber),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.find_in_page_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Lost & Found',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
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
                          labelText: 'Location',
                          prefixIcon: Icon(Icons.place_rounded))),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: amber),
                      onPressed: () {
                        if (itemCtl.text.trim().isEmpty) return;
                        s.create(s.mods['lostfound']!, {
                          'type': type,
                          'item': itemCtl.text.trim(),
                          'location': locCtl.text.trim().isEmpty
                              ? 'Hostel Premises'
                              : locCtl.text.trim(),
                          'contact':
                              _valOrDash(s.currentStudent?['room'], s.uid),
                          'postedBy': s.currentStudent?['name'] ?? s.uid,
                          'date': s.todayStr(),
                          'status': 'Open',
                        });
                        Navigator.pop(ctx);
                        _snack('Posted!');
                      },
                      child: const Text('Post Item'),
                    ),
                  ),
                  const Divider(height: 22),
                  ...posts.take(10).map((p) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('[${p['type']}] ${p['item']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        subtitle: Text(
                            '${p['location']} • ${p['contact']}',
                            style: const TextStyle(fontSize: 11)),
                        trailing: _statusBadge(p['status'] ?? 'Open'),
                      )),
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- ANONYMOUS ----------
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
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          gradient: gradientFor(ink),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.shield_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Anonymous Box',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 4),
                  const Text('Staff cannot see your name or ID on this report.',
                      style: TextStyle(color: muted, fontSize: 12)),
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
                        prefixIcon: Icon(Icons.category_rounded)),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: locCtl,
                      decoration: const InputDecoration(
                          labelText: 'Location',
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
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: ink),
                      onPressed: () async {
                        if (detailCtl.text.trim().isEmpty) return;
                        final code = await s.submitAnonymousReport(
                            category: cat,
                            location: locCtl.text,
                            details: detailCtl.text);
                        if (ctx.mounted) Navigator.pop(ctx);
                        _snack('Saved! Code: $code');
                      },
                      child: const Text('Submit Anonymously'),
                    ),
                  ),
                  const Divider(height: 24),
                  if (s.myReports.isNotEmpty) ...[
                    const Text('My Reports',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    ...s.myReports.map((r) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title:
                              Text('${r['category']} • ${r['trackCode']}'),
                          subtitle: Text('Reply: ${r['adminReply'] ?? ''}'),
                          trailing: _statusBadge(r['status'] ?? ''),
                        )),
                    const Divider(height: 24),
                  ],
                  const Text('Track Report',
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
                          minimumSize: const Size(80, 50)),
                      onPressed: () {
                        final found = s.trackAnonymousReport(trackCtl.text);
                        set(() {
                          tracked = found;
                          trackErr = found == null ? 'Not found' : null;
                        });
                      },
                      child: const Text('Check'),
                    ),
                  ]),
                  if (trackErr != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(trackErr!,
                            style: const TextStyle(color: coral))),
                  if (tracked != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        'Status: ${tracked!['status']}\nReply: ${(tracked!['adminReply'] ?? '').isEmpty ? 'Pending' : tracked!['adminReply']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ]),
          ),
        ),
      ),
    );
  }

  // ---------- ROOM ASSETS ----------
  void _openAssetsSheet(Store s, Rec? stu) {
    final room = stu?['room'] ?? '';
    final assets = s.mods['assets']!.rows
        .where((a) =>
            a['sid'] == s.uid || (room.isNotEmpty && a['room'] == room))
        .toList();
    showModalBottomSheet(
      context: context,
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
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      gradient: gradientFor(mint),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.inventory_2_rounded,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Text('Room Assets',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 12),
              if (assets.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No asset records yet.',
                        style: TextStyle(color: muted)))
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: assets.length,
                    itemBuilder: (_, i) {
                      final a = assets[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text('Room ${a['room'] ?? '-'}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13)),
                                const Spacer(),
                                _statusBadge(a['status'] ?? 'Verified'),
                              ]),
                              const SizedBox(height: 8),
                              _kv('Bed', a['bed'] ?? '-'),
                              _kv('Fan', a['fan'] ?? '-'),
                              _kv('Light', a['light'] ?? '-'),
                              _kv('Table', a['table'] ?? '-'),
                              _kv('Keys', a['keys'] ?? '-'),
                              if ((a['notes'] ?? '').isNotEmpty)
                                _kv('Notes', a['notes']!),
                            ]),
                      );
                    },
                  ),
                ),
            ]),
      ),
    );
  }

  // ---------- CLEARANCE ----------
  void _openClearanceSheet(Store s) {
    final existing =
        s.mods['clearance']!.rows.where((c) => c['sid'] == s.uid).toList();
    Rec? result = existing.isNotEmpty ? existing.first : null;
    bool running = false;
    showModalBottomSheet(
      context: context,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        gradient: gradientFor(mint),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.verified_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('No-Dues Clearance',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: mint),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(running ? 'Running…' : 'Run Auto Check'),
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
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: result!['status'] == 'Verified'
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(14)),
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
                                    ? mint
                                    : coral),
                          ),
                          const SizedBox(height: 8),
                          _kv('Certificate', result!['certNo'] ?? '-'),
                          _kv('Dues', result!['duesCheck'] ?? '-'),
                          _kv('Assets', result!['assetsCheck'] ?? '-'),
                          _kv('Complaints', result!['complaintsCheck'] ?? '-'),
                        ]),
                  ),
                ],
              ]),
        ),
      ),
    );
  }

  // ---------- NOTIFICATIONS ----------
  void _openNotifications(Store s) {
    s.markAllNotifsRead();
    final list = s.myNotifications;
    showModalBottomSheet(
      context: context,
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
                            borderRadius: BorderRadius.circular(14)),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    gradient: gradientFor(
                                        urgent ? coral : primary),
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
                                              color: muted, fontSize: 11)),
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

  // ---------- COMPLAINT ----------
  void _openComplaintDialog(Store s, Rec? stu) {
    String cat = 'Electrical';
    final issueCtl = TextEditingController();
    String? err;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Report Issue'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                value: cat,
                items: ['Electrical', 'Plumbing', 'WiFi', 'Cleaning', 'Other']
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
                    labelText: 'Details',
                    prefixIcon: Icon(Icons.notes_rounded)),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(err!, style: const TextStyle(color: coral)),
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
                _snack('Complaint submitted!');
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- CHANGE PASSWORD ----------
  void _openChangePasswordSheet(Store s) {
    final oldPw = TextEditingController();
    final newPw = TextEditingController();
    final confirm = TextEditingController();
    bool obscure = true;
    String? err;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: sheetConstraints,
      shape: sheetShape,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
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
                    child: const Icon(Icons.lock_reset_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('Change Password',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ]),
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
                      labelText: 'New Password',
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
                    child: Text(err!, style: const TextStyle(color: coral)),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () async {
                      if (newPw.text.length < 6) {
                        set(() => err = 'Min 6 characters');
                        return;
                      }
                      if (newPw.text != confirm.text) {
                        set(() => err = 'Passwords do not match');
                        return;
                      }
                      final verify = await s.login(s.uid, oldPw.text);
                      if (verify != null) {
                        set(() => err = 'Wrong current password');
                        return;
                      }
                      try {
                        await s.setStudentPassword(s.uid, newPw.text);
                      } catch (_) {
                        set(() => err = 'Failed. Check connection.');
                        return;
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      _snack('Password changed!');
                    },
                    child: const Text('Update Password'),
                  ),
                ),
              ]),
        ),
      ),
    );
  }

  // ---------- HELPERS ----------
  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          SizedBox(
              width: 90,
              child: Text(k,
                  style: const TextStyle(color: muted, fontSize: 11))),
          Expanded(
              child: Text(v,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 12))),
        ]),
      );

  String _valOrDash(String? v, [String fallback = '—']) =>
      (v == null || v.trim().isEmpty) ? fallback : v;

  Widget _statusBadge(String status) {
    const good = {
      'Paid', 'Present', 'Approved', 'Verified', 'Resolved',
      'Handed Over', 'Returned', 'Completed', 'Recovered', 'Assisted',
      'Claimed', 'Active', 'Available', 'Action Taken'
    };
    const danger = {
      'Cancelled', 'Due', 'Absent', 'Rejected', 'Blocked', 'Issue Noted', 'Full'
    };
    final Color bgC, fgC;
    if (danger.contains(status)) {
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration:
          BoxDecoration(color: bgC, borderRadius: BorderRadius.circular(20)),
      child: Text(status,
          style: TextStyle(
              color: fgC, fontWeight: FontWeight.w700, fontSize: 10)),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
