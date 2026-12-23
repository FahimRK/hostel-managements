import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

typedef Rec = Map<String, String>;

// ============================================================
// SHARED UI CONSTANTS & HELPERS (used by main.dart + student.dart)
// ============================================================
const Color ink = Color(0xFF0F172A);
const Color primary = Color(0xFF6366F1);
const Color primaryDark = Color(0xFF4F46E5);
const Color violet = Color(0xFF8B5CF6);
const Color mint = Color(0xFF10B981);
const Color coral = Color(0xFFF43F5E);
const Color amber = Color(0xFFF59E0B);
const Color sky = Color(0xFF0EA5E9);
const Color muted = Color(0xFF64748B);
const Color bg = Color(0xFFF8FAFC);
const Color navy = primaryDark;
const Color teal = mint;

const LinearGradient brandGradient = LinearGradient(
  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient darkBrandGradient = LinearGradient(
  colors: [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF8B5CF6)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient sosGradient = LinearGradient(
  colors: [Color(0xFFF43F5E), Color(0xFFE11D48)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient successGradient = LinearGradient(
  colors: [Color(0xFF10B981), Color(0xFF059669)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
LinearGradient gradientFor(Color c) => LinearGradient(
      colors: [c, Color.lerp(c, Colors.black, 0.22)!],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

const List<BoxShadow> softShadow = [
  BoxShadow(color: Color(0x0F0F172A), blurRadius: 24, offset: Offset(0, 8)),
];
const List<BoxShadow> strongShadow = [
  BoxShadow(color: Color(0x266366F1), blurRadius: 32, offset: Offset(0, 12)),
];

const BoxConstraints sheetConstraints = BoxConstraints(maxWidth: 620);
const RoundedRectangleBorder sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
);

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

bool isDateField(String k) => ['date', 'outDate', 'returnDate'].contains(k);
bool isTimeField(String k) =>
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

bool isValidSid(String v) => RegExp(r'^\d{13}$').hasMatch(v.trim());
bool isValidPhone(String v) => RegExp(r'^01[3-9]\d{8}$').hasMatch(v.trim());
const String sidError = 'Student ID must be exactly 13 digits';
const String phoneError = 'Enter a valid 11-digit phone number (01XXXXXXXXX)';

/// Search registered students by ID and pick one.
Future<Rec?> pickStudent(BuildContext context) {
  String q = '';
  return showDialog<Rec>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, set) {
        final list = Store.i.mods['students']!.rows
            .where((s) => (s['sid'] ?? '').contains(q.trim()))
            .toList();
        return AlertDialog(
          title: const Text('Select Student'),
          content: SizedBox(
            width: 420,
            height: 380,
            child: Column(children: [
              TextField(
                autofocus: true,
                keyboardType: TextInputType.number,
                onChanged: (v) => set(() => q = v),
                decoration: const InputDecoration(
                    hintText: 'Search Student ID',
                    prefixIcon: Icon(Icons.search_rounded)),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('No registered student found'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) => ListTile(
                          title: Text(list[i]['sid'] ?? ''),
                          subtitle: Text(
                              '${list[i]['name'] ?? ''} • Room ${(list[i]['room'] ?? '').isEmpty ? '-' : list[i]['room']}'),
                          onTap: () => Navigator.pop(d, list[i]),
                        ),
                      ),
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          ],
        );
      },
    ),
  );
}

// ============================================================
// DATA MODELS
// ============================================================
class FieldDef {
  final String key;
  final String label;
  final List<String>? options;
  final bool required;
  final bool multiline;
  const FieldDef(this.key, this.label,
      {this.options, this.required = true, this.multiline = false});
}

class Mod {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<String> roles;
  final List<String> canAdd;
  final List<String> canEdit;
  final List<String> canDelete;
  final List<FieldDef> fields;
  final List<Rec> rows = [];
  Mod({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.roles,
    required this.canAdd,
    required this.canEdit,
    required this.canDelete,
    required this.fields,
  });
}

// ============================================================
// STORE
// ============================================================
class Store extends ChangeNotifier {
  Store._() {
    _initMods();
  }
  static final Store i = Store._();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<StreamSubscription> _subs = [];
  static const String _netError =
      'Connection error. Please check internet and try again.';

  final Map<String, String> users = {
    'admin': 'admin123',
    'warden': 'warden123',
    'guard': 'guard123',
  };

  String role = '';
  String uid = '';
  bool ready = false;
  String? syncError;
  final Map<String, Mod> mods = {};
  final List<Rec> notifications = [];
  List<String> _availableIdCache = [];
  final Map<String, Rec> _last = {};
  // student ID -> own anonymous tracking codes (not part of the report itself)
  final Map<String, List<String>> _reportCodes = {};

  List<Rec> get myReports {
    final codes = _reportCodes[uid] ?? const <String>[];
    return mods['whistleblower']!
        .rows
        .where((r) => codes.contains(r['trackCode']))
        .toList();
  }

  List<String> get availableIds {
    return _availableIdCache.where((id) {
      final registered = mods['students']!.rows.any((r) => r['sid'] == id);
      final pending = mods['requests']!
          .rows
          .any((r) => r['sid'] == id && r['status'] != 'Rejected');
      return !registered && !pending;
    }).toList()
      ..sort();
  }

  List<Rec> getOccupantsOfRoom(String room) =>
      mods['students']!.rows.where((s) => s['room'] == room).toList();

  Map<String, List<Rec>> getRoomsWithOccupants() {
    final map = <String, List<Rec>>{};
    for (final room in mods['rooms']!.rows) {
      final num = room['room'] ?? '';
      if (num.isEmpty) continue;
      map[num] = getOccupantsOfRoom(num);
    }
    return map;
  }

  void _initMods() {
    final list = <Mod>[
      Mod(
        id: 'students',
        title: 'Students',
        icon: Icons.school_rounded,
        color: primaryDark,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Full Name'),
          FieldDef('dept', 'Department'),
          FieldDef('semester', 'Semester'),
          FieldDef('gender', 'Gender', options: ['Male', 'Female']),
          FieldDef('age', 'Age'),
          FieldDef('phone', 'Phone Number'),
          FieldDef('room', 'Room No', required: false),
          FieldDef('address', 'Home Address', multiline: true),
          FieldDef('guardian', 'Guardian Phone'),
          FieldDef('status', 'Status',
              options: ['Active', 'On Leave', 'Cleared']),
        ],
      ),
      Mod(
        id: 'requests',
        title: 'Registrations',
        icon: Icons.how_to_reg_rounded,
        color: const Color(0xFF2563EB),
        roles: ['admin'],
        canAdd: [],
        canEdit: ['admin'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Full Name'),
          FieldDef('dept', 'Department'),
          FieldDef('semester', 'Semester'),
          FieldDef('gender', 'Gender', options: ['Male', 'Female']),
          FieldDef('age', 'Age'),
          FieldDef('phone', 'Phone Number'),
          FieldDef('address', 'Home Address', multiline: true),
          FieldDef('guardian', 'Guardian Phone'),
          FieldDef('status', 'Status',
              options: ['Pending', 'Approved', 'Rejected']),
        ],
      ),
      Mod(
        id: 'rooms',
        title: 'Rooms',
        icon: Icons.meeting_room_rounded,
        color: mint,
        roles: ['admin', 'warden'],
        canAdd: ['admin'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('room', 'Room No'),
          FieldDef('floor', 'Floor'),
          FieldDef('capacity', 'Capacity'),
          FieldDef('occupied', 'Occupied'),
          FieldDef('type', 'Room Type', options: ['Standard', 'AC', 'Single']),
          FieldDef('status', 'Status',
              options: ['Available', 'Full', 'Maintenance']),
        ],
      ),
      Mod(
        id: 'payments',
        title: 'Payments',
        icon: Icons.payments_rounded,
        color: mint,
        roles: ['admin', 'warden'],
        canAdd: ['admin'],
        canEdit: ['admin'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('month', 'Billing Month'),
          FieldDef('amount', 'Amount (BDT)'),
          FieldDef('method', 'Method',
              options: ['bKash', 'Nagad', 'Bank', 'Cash']),
          FieldDef('status', 'Status', options: ['Paid', 'Due']),
          FieldDef('date', 'Date'),
        ],
      ),
      Mod(
        id: 'attendance',
        title: 'Attendance',
        icon: Icons.fact_check_rounded,
        color: primary,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'warden', 'guard'],
        canEdit: ['admin', 'warden', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status',
              options: ['Present', 'Late', 'Absent', 'On Leave']),
          FieldDef('time', 'Check-in Time'),
        ],
      ),
      Mod(
        id: 'notices',
        title: 'Notices',
        icon: Icons.campaign_rounded,
        color: amber,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin', 'warden'],
        fields: const [
          FieldDef('title', 'Notice Title'),
          FieldDef('category', 'Category',
              options: ['General', 'Urgent', 'Meal', 'Exam', 'Rule']),
          FieldDef('date', 'Date'),
          FieldDef('by', 'Posted By', options: ['Admin', 'Warden']),
          FieldDef('body', 'Notice Details', multiline: true),
        ],
      ),
      Mod(
        id: 'visitors',
        title: 'Visitors',
        icon: Icons.badge_rounded,
        color: violet,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'guard'],
        canEdit: ['admin', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('visitor', 'Visitor Name'),
          FieldDef('sid', 'Student ID'),
          FieldDef('relation', 'Relation'),
          FieldDef('phone', 'Visitor Phone'),
          FieldDef('inTime', 'In Time'),
          FieldDef('outTime', 'Out Time', required: false),
          FieldDef('status', 'Status', options: ['Inside', 'Checked Out']),
        ],
      ),
      Mod(
        id: 'complaints',
        title: 'Complaints',
        icon: Icons.build_circle_rounded,
        color: const Color(0xFFEA580C),
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('category', 'Category',
              options: ['Electrical', 'Plumbing', 'WiFi', 'Cleaning', 'Other']),
          FieldDef('issue', 'Issue Details', multiline: true),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status',
              options: ['Open', 'In Progress', 'Resolved']),
        ],
      ),
      Mod(
        id: 'sos',
        title: 'Emergency SOS',
        icon: Icons.sos_rounded,
        color: coral,
        roles: ['admin', 'warden', 'guard'],
        canAdd: [],
        canEdit: ['admin', 'warden', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('type', 'Emergency Type',
              options: ['Medical', 'Security', 'Fire/Hazard', 'Other']),
          FieldDef('note', 'Details', multiline: true, required: false),
          FieldDef('time', 'Alert Time'),
          FieldDef('status', 'Status',
              options: ['Active', 'Responded', 'Resolved']),
        ],
      ),
      Mod(
        id: 'gatepass',
        title: 'Digital Gate Pass',
        icon: Icons.qr_code_2_rounded,
        color: sky,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('destination', 'Destination'),
          FieldDef('reason', 'Reason'),
          FieldDef('outDate', 'Out Date'),
          FieldDef('returnDate', 'Return Date'),
          FieldDef('code', 'Pass Code'),
          FieldDef('status', 'Status', options: [
            'Pending',
            'Approved',
            'Exited',
            'Returned',
            'Rejected'
          ]),
        ],
      ),
      Mod(
        id: 'assets',
        title: 'Room Assets',
        icon: Icons.inventory_2_rounded,
        color: mint,
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('room', 'Room No'),
          FieldDef('sid', 'Student ID'),
          FieldDef('bed', 'Bed & Mattress', options: ['Good', 'Damaged']),
          FieldDef('fan', 'Ceiling Fan', options: ['Good', 'Damaged']),
          FieldDef('light', 'Tube Light', options: ['Good', 'Damaged']),
          FieldDef('table', 'Study Table/Chair',
              options: ['Good', 'Damaged']),
          FieldDef('keys', 'Room Keys',
              options: ['Handed Over', 'Missing']),
          FieldDef('notes', 'Remarks', required: false, multiline: true),
          FieldDef('status', 'Handover Status',
              options: ['Verified', 'Issue Noted']),
        ],
      ),
      Mod(
        id: 'parcels',
        title: 'Parcel Locker',
        icon: Icons.local_shipping_rounded,
        color: violet,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'guard'],
        canEdit: ['admin', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('courier', 'Courier (Daraz/Pathao/etc.)'),
          FieldDef('tracking', 'Tracking / Note', required: false),
          FieldDef('arrivedAt', 'Arrival Time'),
          FieldDef('status', 'Status', options: ['At Gate', 'Handed Over']),
        ],
      ),
      Mod(
        id: 'whistleblower',
        title: 'Anonymous Box',
        icon: Icons.shield_rounded,
        color: ink,
        roles: ['admin'],
        canAdd: [],
        canEdit: ['admin'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('trackCode', 'Tracking Code'),
          FieldDef('category', 'Category', options: [
            'Ragging',
            'Harassment',
            'Food Quality',
            'Staff Misconduct',
            'Safety'
          ]),
          FieldDef('location', 'Floor / Area'),
          FieldDef('details', 'Anonymous Report', multiline: true),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status',
              options: ['Received', 'Under Review', 'Action Taken', 'Closed']),
          FieldDef('adminReply', 'Admin Action Note',
              required: false, multiline: true),
        ],
      ),
      Mod(
        id: 'lostfound',
        title: 'Lost & Found',
        icon: Icons.find_in_page_rounded,
        color: amber,
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'warden', 'guard'],
        canEdit: ['admin', 'warden', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('type', 'Post Type', options: ['Lost', 'Found']),
          FieldDef('item', 'Item Name'),
          FieldDef('location', 'Location'),
          FieldDef('contact', 'Contact / Room'),
          FieldDef('postedBy', 'Posted By'),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status', options: ['Open', 'Claimed']),
        ],
      ),
      Mod(
        id: 'sick',
        title: 'Sick & Medicine',
        icon: Icons.medical_services_rounded,
        color: coral,
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('symptom', 'Symptoms / Condition'),
          FieldDef('need', 'Support Needed', options: [
            'Room Meal',
            'Medicine',
            'Doctor Call',
            'Hospital Escort'
          ]),
          FieldDef('note', 'Extra Note', required: false, multiline: true),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status',
              options: ['Pending', 'Assisted', 'Recovered']),
        ],
      ),
      Mod(
        id: 'laundry',
        title: 'Laundry & Facility',
        icon: Icons.local_laundry_service_rounded,
        color: sky,
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin', 'warden'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('facility', 'Facility', options: [
            'Washing Machine 1',
            'Washing Machine 2',
            'Iron Station',
            'Common TV/Game Room'
          ]),
          FieldDef('date', 'Date'),
          FieldDef('slot', 'Time Slot', options: [
            '08:00-09:00',
            '10:00-11:00',
            '14:00-15:00',
            '16:00-17:00',
            '18:00-19:00',
            '20:00-21:00'
          ]),
          FieldDef('status', 'Status',
              options: ['Booked', 'Completed', 'Cancelled']),
        ],
      ),
      Mod(
        id: 'studyroom',
        title: 'Study Room',
        icon: Icons.menu_book_rounded,
        color: primaryDark,
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin', 'warden'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('type', 'Entry Type',
              options: ['Seat Reservation', 'Quiet Hours Report']),
          FieldDef('seat', 'Seat / Floor', options: [
            'Seat A1',
            'Seat A2',
            'Seat A3',
            'Seat B1',
            'Seat B2',
            'Seat B3',
            'Quiet Zone'
          ]),
          FieldDef('date', 'Date'),
          FieldDef('slot', 'Time Slot',
              options: ['09:00-12:00', '14:00-17:00', '19:00-22:00', '22:00-01:00']),
          FieldDef('note', 'Note', required: false),
          FieldDef('status', 'Status',
              options: ['Active', 'Completed', 'Cancelled']),
        ],
      ),
      Mod(
        id: 'roomswap',
        title: 'Room Swap',
        icon: Icons.swap_horiz_rounded,
        color: violet,
        roles: ['admin', 'warden'],
        canAdd: [],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Requester ID'),
          FieldDef('name', 'Requester Name'),
          FieldDef('currentRoom', 'Current Room'),
          FieldDef('desiredRoom', 'Desired Room / Floor'),
          FieldDef('preference', 'Lifestyle',
              options: ['Quiet', 'Early Bird', 'Night Owl', 'Any']),
          FieldDef('partnerSid', 'Swap Partner ID', required: false),
          FieldDef('status', 'Status',
              options: ['Open', 'Matched', 'Approved', 'Rejected']),
        ],
      ),
      Mod(
        id: 'clearance',
        title: 'No-Dues Clearance',
        icon: Icons.verified_rounded,
        color: mint,
        roles: ['admin', 'warden'],
        canAdd: [],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('duesCheck', 'Dues Check',
              options: ['Clear', 'Pending Due']),
          FieldDef('assetsCheck', 'Assets Check',
              options: ['Clear', 'Damaged Item']),
          FieldDef('complaintsCheck', 'Complaints Check',
              options: ['Clear', 'Open Issue']),
          FieldDef('certNo', 'Certificate No'),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status',
              options: ['Verified', 'Blocked', 'Pending']),
        ],
      ),
    ];
    for (final m in list) {
      mods[m.id] = m;
    }
  }

  String _pid(String sid) => sid.trim().replaceAll('/', '_');
  String todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String nowTimeStr() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _hashPassword(String sid, String password) {
    final input = 'SEU_HOSTEL_V1:${sid.trim()}:$password';
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    var h3 = 0x517cc1b7;
    for (final c in input.codeUnits) {
      h1 = ((h1 * 31) + c) & 0xFFFFFFFF;
      h2 = ((h2 * 131) ^ c) & 0xFFFFFFFF;
      h3 = ((h3 * 65599) + c) & 0xFFFFFFFF;
    }
    return 'h1:${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}'
        '${h3.toRadixString(16).padLeft(8, '0')}';
  }

  String _maskPhone(String p) {
    final clean = p.trim();
    if (clean.length < 6) return '***';
    return '${clean.substring(0, 3)}****${clean.substring(clean.length - 3)}';
  }

  Future<void> init() async {
    if (ready) return;
    try {
      for (final m in mods.values) {
        final sub = _db.collection(m.id).snapshots().listen(
          (snap) {
            m.rows
              ..clear()
              ..addAll(snap.docs.map((d) {
                final rec = <String, String>{'_id': d.id};
                d.data().forEach((k, v) => rec[k] = '${v ?? ''}');
                return rec;
              }));
            for (final r in m.rows) {
              _last['${m.id}/${r['_id']}'] = Map<String, String>.from(r);
            }
            syncError = null;
            notifyListeners();
          },
          onError: (_) {
            syncError = _netError;
            notifyListeners();
          },
        );
        _subs.add(sub);
      }
      final nSub = _db.collection('notifications').snapshots().listen(
        (snap) {
          notifications
            ..clear()
            ..addAll(snap.docs.map((d) {
              final rec = <String, String>{'_id': d.id};
              d.data().forEach((k, v) => rec[k] = '${v ?? ''}');
              return rec;
            }));
          notifications
              .sort((a, b) => (b['ts'] ?? '').compareTo(a['ts'] ?? ''));
          notifyListeners();
        },
        onError: (_) {},
      );
      _subs.add(nSub);
      final idSub = _db.collection('available_ids').snapshots().listen(
        (snap) {
          _availableIdCache = snap.docs
              .map((d) => d.data()['sid']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .toList();
          notifyListeners();
        },
        onError: (_) {},
      );
      _subs.add(idSub);
      final repSub = _db.collection('my_reports').snapshots().listen(
        (snap) {
          _reportCodes.clear();
          for (final d in snap.docs) {
            _reportCodes[d.id] =
                List<String>.from(d.data()['codes'] ?? const []);
          }
          notifyListeners();
        },
        onError: (_) {},
      );
      _subs.add(repSub);
      await _seedDemoIfEmpty();
    } catch (_) {
      syncError = _netError;
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _seedDemoIfEmpty() async {
    try {
      final stuCheck = await _db
          .collection('students')
          .where('sid', isEqualTo: '2211221122')
          .limit(1)
          .get();
      if (stuCheck.docs.isEmpty) {
        await _db.collection('students').add({
          'sid': '2211221122',
          'name': 'Demo Student',
          'dept': 'CSE',
          'semester': '8th',
          'gender': 'Male',
          'age': '22',
          'phone': '01711223344',
          'room': '101',
          'address': 'Dhaka, Bangladesh',
          'guardian': '01811223344',
          'status': 'Active',
        });
        await setStudentPassword('2211221122', '123456');
      }
      final roomCheck = await _db.collection('rooms').limit(1).get();
      if (roomCheck.docs.isEmpty) {
        await _db.collection('rooms').add({
          'room': '101',
          'floor': '1st',
          'capacity': '2',
          'occupied': '1',
          'type': 'Standard',
          'status': 'Available',
        });
        await _db.collection('rooms').add({
          'room': '201',
          'floor': '2nd',
          'capacity': '2',
          'occupied': '0',
          'type': 'AC',
          'status': 'Available',
        });
      }
      final noticeCheck = await _db.collection('notices').limit(1).get();
      if (noticeCheck.docs.isEmpty) {
        await _db.collection('notices').add({
          'title': 'Welcome to SEU Smart Hostel',
          'category': 'General',
          'date': todayStr(),
          'by': 'Admin',
          'body':
              'Use the Smart Hub for Digital Gate Pass, SOS Alerts, Parcel Logs, Laundry Slots, Study Room Booking, and Auto No-Dues Clearance.',
        });
      }
      final idCheck = await _db.collection('available_ids').limit(1).get();
      if (idCheck.docs.isEmpty) {
        final demoIds = [
          '2211221123', '2211221124', '2211221125',
          '2211221126', '2211221127', '2211221128',
          '2211221129', '2211221130', '2211221131',
          '2211221132', '2211221133', '2211221134',
          '2211221135', '2211221136', '2211221137',
        ];
        for (final id in demoIds) {
          await _db.collection('available_ids').doc(id).set({'sid': id});
        }
      }
    } catch (_) {}
  }

  Future<String?> login(String u, String p) async {
    u = u.trim();
    if (users[u] == p) {
      role = u;
      uid = u;
      notifyListeners();
      return null;
    }
    if (u.isEmpty || p.isEmpty) return 'Enter ID/username and password';
    try {
      final pwSnap = await _db.collection('passwords').doc(_pid(u)).get();
      final saved = pwSnap.data()?['p']?.toString() ?? '';
      if (!pwSnap.exists || (saved != _hashPassword(u, p) && saved != p)) {
        return 'Wrong ID/username or password';
      }
      if (mods['students']!.rows.any((r) => r['sid'] == u)) {
        role = 'student';
        uid = u;
        notifyListeners();
        return null;
      }
      final stuQuery = await _db
          .collection('students')
          .where('sid', isEqualTo: u)
          .limit(1)
          .get();
      if (stuQuery.docs.isNotEmpty) {
        role = 'student';
        uid = u;
        notifyListeners();
        return null;
      }
      final reqQuery = await _db
          .collection('requests')
          .where('sid', isEqualTo: u)
          .limit(1)
          .get();
      if (reqQuery.docs.isNotEmpty) {
        final st = reqQuery.docs.first.data()['status'];
        return st == 'Rejected'
            ? 'Your registration was rejected'
            : 'Waiting for admin approval';
      }
    } catch (_) {
      return _netError;
    }
    return 'Wrong ID/username or password';
  }

  void logout() {
    role = '';
    uid = '';
    notifyListeners();
  }

  Future<void> setStudentPassword(String sid, String newPass) async {
    await _db.collection('passwords').doc(_pid(sid)).set({
      'p': _hashPassword(sid, newPass.trim()),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<({String? error, String? otp, String? maskedPhone})>
      requestPasswordOtp(String sid, String phone) async {
    sid = sid.trim();
    phone = phone.trim();
    if (sid.isEmpty || phone.isEmpty) {
      return (
        error: 'Enter both Student ID and registered Phone number',
        otp: null,
        maskedPhone: null
      );
    }
    try {
      final stuQuery = await _db
          .collection('students')
          .where('sid', isEqualTo: sid)
          .limit(1)
          .get();
      if (stuQuery.docs.isEmpty) {
        return (
          error: 'No active student found with ID $sid',
          otp: null,
          maskedPhone: null
        );
      }
      final savedPhone =
          (stuQuery.docs.first.data()['phone'] ?? '').toString().trim();
      if (savedPhone != phone) {
        return (
          error: 'Phone number does not match our records',
          otp: null,
          maskedPhone: null
        );
      }
      final code = (100000 + Random.secure().nextInt(900000)).toString();
      final expiresAt =
          DateTime.now().add(const Duration(minutes: 2)).millisecondsSinceEpoch;
      await _db.collection('otp_codes').doc(_pid(sid)).set({
        'otp': code,
        'exp': expiresAt,
        'phone': savedPhone,
      });
      return (error: null, otp: code, maskedPhone: _maskPhone(savedPhone));
    } catch (_) {
      return (error: _netError, otp: null, maskedPhone: null);
    }
  }

  Future<String?> verifyOtpAndResetPassword(
      String sid, String enteredOtp, String newPass) async {
    sid = sid.trim();
    enteredOtp = enteredOtp.trim();
    newPass = newPass.trim();
    if (enteredOtp.length != 6) return 'Enter the 6-digit OTP code';
    if (newPass.length < 6) {
      return 'New password must be at least 6 characters';
    }
    try {
      final docRef = _db.collection('otp_codes').doc(_pid(sid));
      final snap = await docRef.get();
      if (!snap.exists) return 'No active OTP found. Please request a new one.';
      final data = snap.data()!;
      final savedOtp = '${data['otp'] ?? ''}';
      final exp = (data['exp'] as num?)?.toInt() ?? 0;
      if (DateTime.now().millisecondsSinceEpoch > exp) {
        await docRef.delete();
        return 'OTP expired (2 min limit). Please request a new one.';
      }
      if (savedOtp != enteredOtp) {
        return 'Invalid OTP code. Please try again.';
      }
      await setStudentPassword(sid, newPass);
      await docRef.delete();
      return null;
    } catch (_) {
      return _netError;
    }
  }

  Future<String?> register(Rec r, String password) async {
    final id = (r['sid'] ?? '').trim();
    if (!isValidSid(id)) return sidError;
    if (users.containsKey(id)) return 'This ID is reserved';
    if ((r['name'] ?? '').trim().isEmpty) return 'Full Name is required';
    if ((r['phone'] ?? '').trim().isEmpty) return 'Phone Number is required';
    if (!isValidPhone(r['phone'] ?? '') ||
        !isValidPhone(r['guardian'] ?? '')) {
      return phoneError;
    }
    if (password.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    try {
      final existingStu = await _db
          .collection('students')
          .where('sid', isEqualTo: id)
          .limit(1)
          .get();
      if (existingStu.docs.isNotEmpty) {
        return 'This Student ID is already registered and active.';
      }
      final existingReq =
          await _db.collection('requests').where('sid', isEqualTo: id).get();
      if (existingReq.docs.any((d) => d.data()['status'] != 'Rejected')) {
        return 'A registration request with this Student ID already exists.';
      }
      for (final d in existingReq.docs) {
        await _db.collection('requests').doc(d.id).delete();
      }
      await setStudentPassword(id, password);
      create(mods['requests']!, {...r, 'status': 'Pending'});
      try {
        await _db.collection('available_ids').doc(id).delete();
      } catch (_) {}
      addNotif(
        target: 'admin',
        title: 'New Registration Request',
        body: '${r['name']} ($id) applied for hostel admission.',
      );
      return null;
    } catch (_) {
      return _netError;
    }
  }

  Rec? get currentStudent {
    if (role != 'student') return null;
    for (final r in mods['students']!.rows) {
      if (r['sid'] == uid) return r;
    }
    return null;
  }

  List<Mod> get visibleMods =>
      mods.values.where((m) => m.roles.contains(role)).toList();

  List<Rec> get myNotifications => notifications.where((n) {
        final t = n['target'] ?? '';
        return t == 'all' ||
            t == role ||
            t == uid ||
            (_reportCodes[uid]?.contains(t) ?? false);
      }).toList();

  // 'all' / role notifications are shared, so read state is kept per user
  bool _isRead(Rec n) {
    if (n['read'] == 'true') return true; // old records
    final list = (n['readBy'] ?? '').replaceAll('[', '').replaceAll(']', '');
    return list.split(', ').contains(uid);
  }

  int get unreadNotifCount => myNotifications.where((n) => !_isRead(n)).length;

  Future<void> markAllNotifsRead() async {
    for (final n in myNotifications) {
      if (!_isRead(n) && n['_id'] != null) {
        try {
          await _db
              .collection('notifications')
              .doc(n['_id'])
              .update({
            'readBy': FieldValue.arrayUnion([uid])
          });
        } catch (_) {}
      }
    }
  }

  void addNotif({
    required String target,
    required String title,
    required String body,
    bool urgent = false,
  }) {
    _db.collection('notifications').add({
      'target': target,
      'title': title,
      'body': body,
      'time': '${todayStr()} ${nowTimeStr()}',
      'ts': DateTime.now().millisecondsSinceEpoch.toString(),
      'read': 'false',
      'urgent': urgent ? 'true' : 'false',
    }).ignore();
  }

  void create(Mod m, Rec r) {
    final data = Map<String, String>.from(r)..remove('_id');
    final byStudent = role == 'student';
    _db.collection(m.id).add(data).then((_) {
      _notifyCreated(m, data, byStudent);
    }).catchError((_) {
      syncError = _netError;
      notifyListeners();
    });
  }

  void _toStaff(List<String> targets, String title, String body) {
    for (final t in targets) {
      addNotif(target: t, title: title, body: body);
    }
  }

  // SOS, gate pass request, sick request, anonymous report and noise report
  // already send their own notification where they are submitted.
  void _notifyCreated(Mod m, Rec d, bool byStudent) {
    final sid = (d['sid'] ?? '').trim();
    final name = d['name'] ?? sid;
    const staff = ['admin', 'warden'];
    if (m.id == 'notices') {
      addNotif(
          target: 'all',
          title: 'Notice: ${d['title'] ?? ''}',
          body: d['body'] ?? '');
      return;
    }
    if (m.id == 'lostfound') {
      addNotif(
          target: 'all',
          title: '${d['type']} item: ${d['item']}',
          body: 'Location: ${d['location']}');
      return;
    }
    if (byStudent) {
      if (m.id == 'complaints') {
        _toStaff(staff, 'New Complaint: ${d['category']}',
            '$name (Room ${d['room']}): ${d['issue']}');
      } else if (m.id == 'laundry') {
        _toStaff(staff, 'Laundry Booking: $name',
            '${d['facility']}, ${d['date']} ${d['slot']}');
      } else if (m.id == 'studyroom' && d['type'] == 'Seat Reservation') {
        _toStaff(staff, 'Study Seat Booking: $name',
            '${d['seat']}, ${d['date']} ${d['slot']}');
      } else if (m.id == 'roomswap') {
        _toStaff(staff, 'Room Swap Request: $name',
            '${d['currentRoom']} to ${d['desiredRoom']}');
      }
      return;
    }
    if (sid.isEmpty) return;
    final msg = <String, List<String>>{
      'parcels': [
        'Parcel Arrived at Main Gate',
        'Your ${d['courier'] ?? 'courier'} parcel is waiting at the security desk.'
      ],
      'payments': [
        'Payment ${d['status']}',
        '${d['month']}: BDT ${d['amount']}'
      ],
      'attendance': ['Attendance: ${d['status']}', 'Date: ${d['date']}'],
      'visitors': [
        'Visitor: ${d['visitor']}',
        '${d['relation']}, in at ${d['inTime']}'
      ],
      'complaints': ['Complaint Logged', '${d['category']}: ${d['issue']}'],
      'gatepass': [
        'Gate Pass ${d['status']}',
        'Pass ${d['code']} for ${d['destination']}'
      ],
      'assets': ['Room Asset Record: ${d['status']}', 'Room ${d['room']}'],
      'sick': ['Sick Record: ${d['status']}', '${d['symptom']}'],
      'laundry': [
        'Laundry Slot ${d['status']}',
        '${d['facility']}, ${d['date']} ${d['slot']}'
      ],
      'studyroom': [
        'Study Room ${d['status']}',
        '${d['seat']}, ${d['date']} ${d['slot']}'
      ],
    }[m.id];
    if (msg != null) addNotif(target: sid, title: msg[0], body: msg[1]);
  }

  void _notifyUpdated(Mod m, Rec old, Rec d) {
    if (m.id == 'notices') {
      if (old['title'] != d['title'] || old['body'] != d['body']) {
        addNotif(
            target: 'all',
            title: 'Notice Updated: ${d['title'] ?? ''}',
            body: d['body'] ?? '');
      }
      return;
    }
    final status = d['status'] ?? '';
    if (m.id == 'whistleblower') {
      if (status != old['status'] || old['adminReply'] != d['adminReply']) {
        addNotif(
          target: d['trackCode'] ?? '',
          title: 'Anonymous Report: $status',
          body: d['adminReply'] ?? '',
        );
      }
      return;
    }
    final sid = (d['sid'] ?? '').trim();
    // no notification for the user's own action
    if (sid.isEmpty || sid == uid || status == old['status']) return;
    if (m.id == 'students' || m.id == 'requests') {
      return;
    }
    if (m.id == 'roomswap') {
      // 'Approved' is sent by approveRoomSwap()
      if (status == 'Matched' || status == 'Rejected') {
        addNotif(
            target: sid,
            title: 'Room Swap $status',
            body: 'Your request for ${d['desiredRoom']} is now $status.');
      }
      return;
    }
    addNotif(
      target: sid,
      title: '${m.title}: $status',
      body: m.id == 'gatepass'
          ? 'Your pass ${d['code']} for ${d['destination']} is now $status.'
          : 'Your record status changed to $status.',
    );
    if (m.id == 'gatepass' && status == 'Approved') {
      addNotif(
        target: 'guard',
        title: 'Approved Gate Pass: ${d['code']}',
        body: '${d['name']} (Room ${d['room']}) approved to exit.',
      );
    }
  }

  void save(Mod m, Rec r) {
    final id = r['_id'];
    if (id == null || id.isEmpty) {
      create(m, r);
      return;
    }
    final data = Map<String, String>.from(r)..remove('_id');
    final old = _last['${m.id}/$id'];
    if (old != null) _notifyUpdated(m, old, data);
    _db.collection(m.id).doc(id).set(data).catchError((_) {
      syncError = _netError;
      notifyListeners();
    });
  }

  void remove(Mod m, Rec r) {
    final id = r['_id'];
    if (id != null && id.isNotEmpty) {
      m.rows.removeWhere((row) => row['_id'] == id);
      notifyListeners();
      _db.collection(m.id).doc(id).delete().catchError((_) {
        syncError = _netError;
        notifyListeners();
      });
    } else {
      m.rows.remove(r);
      notifyListeners();
    }
  }

  Future<void> removeStudent(Rec stu) async {
    updateStudentRoom(stu, '');
    final sid = (stu['sid'] ?? '').trim();
    if (sid.isNotEmpty) {
      try {
        await _db.collection('passwords').doc(_pid(sid)).delete();
      } catch (_) {}
    }
    remove(mods['students']!, stu);
  }

  String? createStudentDirectly(Rec stu) {
    final sid = (stu['sid'] ?? '').trim();
    if (!isValidSid(sid)) return sidError;
    if (!isValidPhone(stu['phone'] ?? '') ||
        !isValidPhone(stu['guardian'] ?? '')) {
      return phoneError;
    }
    if (mods['students']!.rows.any((r) => r['sid'] == sid)) {
      return 'Student ID $sid already exists';
    }
    final assignedRoom = (stu['room'] ?? '').trim();
    stu['room'] = '';
    final err = updateStudentRoom(stu, assignedRoom);
    if (err != null) return err;
    create(mods['students']!, stu);
    setStudentPassword(sid, sid).catchError((_) {
      syncError = 'Password set failed for $sid — ask admin to reset';
      notifyListeners();
    });
    return null;
  }

  String? updateStudentRoom(Rec stu, String newRoom) {
    newRoom = newRoom.trim();
    final oldRoom = (stu['room'] ?? '').trim();
    if (newRoom == oldRoom) return null;
    if (newRoom.isNotEmpty) {
      final matches =
          mods['rooms']!.rows.where((r) => r['room'] == newRoom).toList();
      if (matches.isEmpty) return 'Room $newRoom does not exist';
      final target = matches.first;
      final cap = int.tryParse(target['capacity'] ?? '1') ?? 1;
      final occ = int.tryParse(target['occupied'] ?? '0') ?? 0;
      if (occ >= cap) return 'Room $newRoom is already full ($occ/$cap)';
      target['occupied'] = '${occ + 1}';
      target['status'] = (occ + 1 >= cap) ? 'Full' : 'Available';
      save(mods['rooms']!, target);
    }
    if (oldRoom.isNotEmpty) {
      final oldMatches =
          mods['rooms']!.rows.where((r) => r['room'] == oldRoom).toList();
      if (oldMatches.isNotEmpty) {
        final prev = oldMatches.first;
        final occ = (int.tryParse(prev['occupied'] ?? '1') ?? 1) - 1;
        prev['occupied'] = '${occ < 0 ? 0 : occ}';
        prev['status'] = 'Available';
        save(mods['rooms']!, prev);
      }
    }
    stu['room'] = newRoom;
    return null;
  }

  String? approveRegistration(Rec req, String roomNo) {
    final newStu = <String, String>{
      'sid': req['sid'] ?? '',
      'name': req['name'] ?? '',
      'dept': req['dept'] ?? '',
      'semester': req['semester'] ?? '',
      'gender': req['gender'] ?? 'Male',
      'age': req['age'] ?? '20',
      'phone': req['phone'] ?? '',
      'room': '',
      'address': req['address'] ?? '',
      'guardian': req['guardian'] ?? '',
      'status': 'Active',
    };
    if (mods['students']!.rows.any((r) => r['sid'] == newStu['sid'])) {
      return 'Student ID ${newStu['sid']} already exists';
    }
    final err = updateStudentRoom(newStu, roomNo);
    if (err != null) return err;
    create(mods['students']!, newStu);
    req['status'] = 'Approved';
    save(mods['requests']!, req);
    addNotif(
      target: newStu['sid']!,
      title: 'Hostel Registration Approved',
      body:
          'Welcome! You have been assigned Room ${roomNo.trim().isEmpty ? 'TBD' : roomNo.trim()}.',
    );
    return null;
  }

  void rejectRegistration(Rec req) {
    req['status'] = 'Rejected';
    save(mods['requests']!, req);
  }

  Future<void> triggerSos(String type, String note) async {
    final stu = currentStudent;
    final name = stu?['name'] ?? uid;
    final room =
        (stu?['room']?.isNotEmpty == true) ? stu!['room']! : 'Unknown';
    create(mods['sos']!, {
      'sid': uid,
      'name': name,
      'room': room,
      'type': type,
      'note': note.trim().isEmpty ? 'Immediate help needed!' : note.trim(),
      'time': '${todayStr()} ${nowTimeStr()}',
      'status': 'Active',
    });
    for (final target in ['admin', 'warden', 'guard']) {
      addNotif(
        target: target,
        title: 'URGENT SOS: $type ($name)',
        body: 'Room $room needs immediate assistance! ${note.trim()}',
        urgent: true,
      );
    }
  }

  Future<String?> requestGatePass({
    required String destination,
    required String reason,
    required String outDate,
    required String returnDate,
  }) async {
    if (destination.trim().isEmpty || reason.trim().isEmpty) {
      return 'Destination and reason are required';
    }
    final stu = currentStudent;
    final code = 'GP-${1000 + Random().nextInt(9000)}';
    create(mods['gatepass']!, {
      'sid': uid,
      'name': stu?['name'] ?? uid,
      'room': (stu?['room']?.isNotEmpty == true) ? stu!['room']! : '-',
      'destination': destination.trim(),
      'reason': reason.trim(),
      'outDate': outDate.trim().isEmpty ? todayStr() : outDate.trim(),
      'returnDate': returnDate.trim().isEmpty ? todayStr() : returnDate.trim(),
      'code': code,
      'status': 'Pending',
    });
    _toStaff(['admin', 'warden'], 'Gate Pass Request (${stu?['name'] ?? uid})',
        'Destination: ${destination.trim()} ($code)');
    return null;
  }

  void updateGatePassStatus(Rec r, String newStatus) {
    r['status'] = newStatus;
    save(mods['gatepass']!, r);
  }

  Future<String> submitAnonymousReport({
    required String category,
    required String location,
    required String details,
  }) async {
    final code = 'ANON-${100000 + Random.secure().nextInt(900000)}';
    create(mods['whistleblower']!, {
      'trackCode': code,
      'category': category,
      'location': location.trim().isEmpty ? 'Unspecified' : location.trim(),
      'details': details.trim(),
      'date': todayStr(),
      'status': 'Received',
      'adminReply': 'Pending admin review',
    });
    if (role == 'student') {
      _db.collection('my_reports').doc(_pid(uid)).set({
        'codes': FieldValue.arrayUnion([code])
      }, SetOptions(merge: true)).catchError((_) {});
    }
    addNotif(
      target: 'admin',
      title: 'Confidential Anonymous Report',
      body:
          'Category: $category at ${location.trim().isEmpty ? 'Unspecified' : location.trim()}. Code: $code',
      urgent: true,
    );
    return code;
  }

  Rec? trackAnonymousReport(String code) {
    final clean = code.trim().toUpperCase();
    for (final r in mods['whistleblower']!.rows) {
      if ((r['trackCode'] ?? '').toUpperCase() == clean) return r;
    }
    return null;
  }

  Future<void> submitSickRequest({
    required String symptom,
    required String need,
    required String note,
  }) async {
    final stu = currentStudent;
    create(mods['sick']!, {
      'sid': uid,
      'name': stu?['name'] ?? uid,
      'room': (stu?['room']?.isNotEmpty == true) ? stu!['room']! : '-',
      'symptom': symptom.trim(),
      'need': need,
      'note': note.trim(),
      'date': '${todayStr()} ${nowTimeStr()}',
      'status': 'Pending',
    });
    for (final t in ['warden', 'admin']) {
      addNotif(
        target: t,
        title: 'Sick Assistance: ${stu?['name'] ?? uid}',
        body: 'Room ${stu?['room'] ?? '-'} needs $need ($symptom).',
        urgent: true,
      );
    }
  }

  Future<String?> bookLaundrySlot({
    required String facility,
    required String date,
    required String slot,
  }) async {
    if (date.trim().isEmpty) return 'Date is required';
    final conflict = mods['laundry']!.rows.any((r) =>
        r['facility'] == facility &&
        r['date'] == date &&
        r['slot'] == slot &&
        r['status'] == 'Booked');
    if (conflict) return '$facility is already booked for $slot on $date.';
    final stu = currentStudent;
    create(mods['laundry']!, {
      'sid': uid,
      'name': stu?['name'] ?? uid,
      'facility': facility,
      'date': date,
      'slot': slot,
      'status': 'Booked',
    });
    return null;
  }

  Future<String?> bookStudyRoom({
    required String type,
    required String seat,
    required String date,
    required String slot,
    required String note,
  }) async {
    if (type == 'Seat Reservation') {
      final conflict = mods['studyroom']!.rows.any((r) =>
          r['type'] == 'Seat Reservation' &&
          r['seat'] == seat &&
          r['date'] == date &&
          r['slot'] == slot &&
          r['status'] == 'Active');
      if (conflict) return '$seat is already reserved for $slot on $date.';
    } else if (note.trim().isEmpty) {
      return 'Please describe the noise issue.';
    }
    final stu = currentStudent;
    create(mods['studyroom']!, {
      'sid': uid,
      'name': stu?['name'] ?? uid,
      'type': type,
      'seat': seat,
      'date': date,
      'slot': slot,
      'note': note.trim(),
      'status': 'Active',
    });
    if (type == 'Quiet Hours Report') {
      _toStaff(['admin', 'warden'], 'Quiet Hours Noise Report',
          'Reported by ${stu?['name'] ?? uid}: ${note.trim()}');
    }
    return null;
  }

  Future<String?> requestRoomSwap({
    required String desiredRoom,
    required String preference,
  }) async {
    final stu = currentStudent;
    if (stu == null || (stu['room'] ?? '').isEmpty) {
      return 'You must have an assigned room to request a swap.';
    }
    create(mods['roomswap']!, {
      'sid': uid,
      'name': stu['name'] ?? uid,
      'currentRoom': stu['room'] ?? '',
      'desiredRoom': desiredRoom.trim(),
      'preference': preference,
      'partnerSid': '',
      'status': 'Open',
    });
    return null;
  }

  Future<String?> acceptRoomSwap(Rec swapRec) async {
    final me = currentStudent;
    if (me == null || (me['room'] ?? '').isEmpty) {
      return 'You need an assigned room to match a swap.';
    }
    if (swapRec['sid'] == uid) return 'You cannot swap with your own request.';
    if (swapRec['status'] != 'Open') return 'This swap request is no longer open.';
    swapRec['partnerSid'] = uid;
    swapRec['status'] = 'Matched';
    save(mods['roomswap']!, swapRec);
    addNotif(
      target: 'warden',
      title: 'Mutual Room Swap Matched',
      body: '${swapRec['sid']} and $uid agreed to swap rooms. Ready for approval.',
    );
    return null;
  }

  String? approveRoomSwap(Rec swapRec) {
    final s1List = mods['students']!
        .rows
        .where((s) => s['sid'] == swapRec['sid'])
        .toList();
    final s2List = mods['students']!
        .rows
        .where((s) => s['sid'] == swapRec['partnerSid'])
        .toList();
    if (s1List.isEmpty || s2List.isEmpty) {
      return 'Both students must be active to complete a mutual swap.';
    }
    final s1 = s1List.first;
    final s2 = s2List.first;
    final r1 = s1['room'] ?? '';
    final r2 = s2['room'] ?? '';
    if (r1 == r2) return 'Both students are already in the same room.';
    s1['room'] = r2;
    s2['room'] = r1;
    save(mods['students']!, s1);
    save(mods['students']!, s2);
    swapRec['status'] = 'Approved';
    save(mods['roomswap']!, swapRec);
    addNotif(
        target: s1['sid']!,
        title: 'Room Swap Approved',
        body: 'Your new room is $r2.');
    addNotif(
        target: s2['sid']!,
        title: 'Room Swap Approved',
        body: 'Your new room is $r1.');
    return null;
  }

  Future<Rec> runAutoClearanceCheck() async {
    final stu = currentStudent;
    final room = stu?['room'] ?? '';
    final hasDue = mods['payments']!
        .rows
        .any((p) => p['sid'] == uid && p['status'] != 'Paid');
    final hasDamagedAsset = mods['assets']!.rows.any((a) =>
        (a['sid'] == uid || (room.isNotEmpty && a['room'] == room)) &&
        (a['bed'] == 'Damaged' ||
            a['fan'] == 'Damaged' ||
            a['light'] == 'Damaged' ||
            a['table'] == 'Damaged' ||
            a['keys'] == 'Missing'));
    final hasOpenComplaint = mods['complaints']!
        .rows
        .any((c) => c['sid'] == uid && c['status'] != 'Resolved');
    final allClear = !hasDue && !hasDamagedAsset && !hasOpenComplaint;
    final certNo =
        allClear ? 'SEU-CLR-${10000 + Random().nextInt(90000)}' : 'BLOCKED';
    final existing =
        mods['clearance']!.rows.where((c) => c['sid'] == uid).toList();
    final rec = <String, String>{
      if (existing.isNotEmpty && existing.first['_id'] != null)
        '_id': existing.first['_id']!,
      'sid': uid,
      'name': stu?['name'] ?? uid,
      'room': room,
      'duesCheck': hasDue ? 'Pending Due' : 'Clear',
      'assetsCheck': hasDamagedAsset ? 'Damaged Item' : 'Clear',
      'complaintsCheck': hasOpenComplaint ? 'Open Issue' : 'Clear',
      'certNo': certNo,
      'date': todayStr(),
      'status': allClear ? 'Verified' : 'Blocked',
    };
    save(mods['clearance']!, rec);
    if (allClear) {
      addNotif(
        target: 'admin',
        title: 'Auto-Clearance Verified',
        body:
            '${stu?['name'] ?? uid} ($uid) passed all No-Dues checks ($certNo).',
      );
    }
    return rec;
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
