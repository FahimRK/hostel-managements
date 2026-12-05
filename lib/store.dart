import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

typedef Rec = Map<String, String>;

class FieldDef {
  final String key;
  final String label;
  final List<String>? options;
  final bool required;
  final bool multiline;

  const FieldDef(
    this.key,
    this.label, {
    this.options,
    this.required = true,
    this.multiline = false,
  });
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

class Store extends ChangeNotifier {
  Store._() {
    _initMods();
  }

  static final Store i = Store._();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<StreamSubscription> _subs = [];

  static const String _netError = 'Connection error. Please check internet and try again.';

  // Staff demo credentials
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

  void _initMods() {
    final list = <Mod>[
      // --- 8 Core Modules ---
      Mod(
        id: 'students',
        title: 'Students',
        icon: Icons.school_rounded,
        color: const Color(0xFF0F2942),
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
          FieldDef('status', 'Status', options: ['Active', 'On Leave', 'Cleared']),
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
          FieldDef('status', 'Status', options: ['Pending', 'Approved', 'Rejected']),
        ],
      ),
      Mod(
        id: 'rooms',
        title: 'Rooms',
        icon: Icons.meeting_room_rounded,
        color: const Color(0xFF0D9488),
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
          FieldDef('status', 'Status', options: ['Available', 'Full', 'Maintenance']),
        ],
      ),
      Mod(
        id: 'payments',
        title: 'Payments',
        icon: Icons.payments_rounded,
        color: const Color(0xFF059669),
        roles: ['admin', 'warden'],
        canAdd: ['admin'],
        canEdit: ['admin'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('month', 'Billing Month'),
          FieldDef('amount', 'Amount (BDT)'),
          FieldDef('method', 'Method', options: ['bKash', 'Nagad', 'Bank', 'Cash']),
          FieldDef('status', 'Status', options: ['Paid', 'Due']),
          FieldDef('date', 'Date'),
        ],
      ),
      Mod(
        id: 'attendance',
        title: 'Attendance',
        icon: Icons.fact_check_rounded,
        color: const Color(0xFF4F46E5),
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'warden', 'guard'],
        canEdit: ['admin', 'warden', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status', options: ['Present', 'Late', 'Absent', 'On Leave']),
          FieldDef('time', 'Check-in Time'),
        ],
      ),
      Mod(
        id: 'notices',
        title: 'Notices',
        icon: Icons.campaign_rounded,
        color: const Color(0xFFD97706),
        roles: ['admin', 'warden', 'guard'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin', 'warden'],
        fields: const [
          FieldDef('title', 'Notice Title'),
          FieldDef('category', 'Category', options: ['General', 'Urgent', 'Meal', 'Exam', 'Rule']),
          FieldDef('date', 'Date'),
          FieldDef('by', 'Posted By', options: ['Admin', 'Warden']),
          FieldDef('body', 'Notice Details', multiline: true),
        ],
      ),
      Mod(
        id: 'visitors',
        title: 'Visitors',
        icon: Icons.badge_rounded,
        color: const Color(0xFF7C3AED),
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
          FieldDef('category', 'Category', options: ['Electrical', 'Plumbing', 'WiFi', 'Cleaning', 'Other']),
          FieldDef('issue', 'Issue Details', multiline: true),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status', options: ['Open', 'In Progress', 'Resolved']),
        ],
      ),

      // --- 11 Unique Smart Modules ---
      Mod(
        id: 'sos',
        title: 'Emergency SOS',
        icon: Icons.sos_rounded,
        color: const Color(0xFFDC2626),
        roles: ['admin', 'warden', 'guard'],
        canAdd: [],
        canEdit: ['admin', 'warden', 'guard'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('type', 'Emergency Type', options: ['Medical', 'Security', 'Fire/Hazard', 'Other']),
          FieldDef('note', 'Details', multiline: true, required: false),
          FieldDef('time', 'Alert Time'),
          FieldDef('status', 'Status', options: ['Active', 'Responded', 'Resolved']),
        ],
      ),
      Mod(
        id: 'gatepass',
        title: 'Digital Gate Pass',
        icon: Icons.qr_code_2_rounded,
        color: const Color(0xFF0284C7),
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
          FieldDef('status', 'Status', options: ['Pending', 'Approved', 'Exited', 'Returned', 'Rejected']),
        ],
      ),
      Mod(
        id: 'assets',
        title: 'Room Assets',
        icon: Icons.inventory_2_rounded,
        color: const Color(0xFF0F766E),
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
          FieldDef('table', 'Study Table/Chair', options: ['Good', 'Damaged']),
          FieldDef('keys', 'Room Keys', options: ['Handed Over', 'Missing']),
          FieldDef('notes', 'Remarks', required: false, multiline: true),
          FieldDef('status', 'Handover Status', options: ['Verified', 'Issue Noted']),
        ],
      ),
      Mod(
        id: 'parcels',
        title: 'Parcel Locker',
        icon: Icons.local_shipping_rounded,
        color: const Color(0xFF9333EA),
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
        color: const Color(0xFF1E293B),
        roles: ['admin'],
        canAdd: [],
        canEdit: ['admin'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('trackCode', 'Tracking Code'),
          FieldDef('category', 'Category', options: ['Ragging', 'Harassment', 'Food Quality', 'Staff Misconduct', 'Safety']),
          FieldDef('location', 'Floor / Area'),
          FieldDef('details', 'Anonymous Report', multiline: true),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status', options: ['Received', 'Under Review', 'Action Taken', 'Closed']),
          FieldDef('adminReply', 'Admin Action Note', required: false, multiline: true),
        ],
      ),
      Mod(
        id: 'lostfound',
        title: 'Lost & Found',
        icon: Icons.find_in_page_rounded,
        color: const Color(0xFFCA8A04),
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
        color: const Color(0xFFE11D48),
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('symptom', 'Symptoms / Condition'),
          FieldDef('need', 'Support Needed', options: ['Room Meal', 'Medicine', 'Doctor Call', 'Hospital Escort']),
          FieldDef('note', 'Extra Note', required: false, multiline: true),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status', options: ['Pending', 'Assisted', 'Recovered']),
        ],
      ),
      Mod(
        id: 'laundry',
        title: 'Laundry & Facility',
        icon: Icons.local_laundry_service_rounded,
        color: const Color(0xFF0891B2),
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin', 'warden'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('facility', 'Facility', options: ['Washing Machine 1', 'Washing Machine 2', 'Iron Station', 'Common TV/Game Room']),
          FieldDef('date', 'Date'),
          FieldDef('slot', 'Time Slot', options: ['08:00-09:00', '10:00-11:00', '14:00-15:00', '16:00-17:00', '18:00-19:00', '20:00-21:00']),
          FieldDef('status', 'Status', options: ['Booked', 'Completed', 'Cancelled']),
        ],
      ),
      Mod(
        id: 'studyroom',
        title: 'Study Room',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF3730A3),
        roles: ['admin', 'warden'],
        canAdd: ['admin', 'warden'],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin', 'warden'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('type', 'Entry Type', options: ['Seat Reservation', 'Quiet Hours Report']),
          FieldDef('seat', 'Seat / Floor', options: ['Seat A1', 'Seat A2', 'Seat A3', 'Seat B1', 'Seat B2', 'Seat B3', 'Quiet Zone']),
          FieldDef('date', 'Date'),
          FieldDef('slot', 'Time Slot', options: ['09:00-12:00', '14:00-17:00', '19:00-22:00', '22:00-01:00']),
          FieldDef('note', 'Note', required: false),
          FieldDef('status', 'Status', options: ['Active', 'Completed', 'Resolved']),
        ],
      ),
      Mod(
        id: 'roomswap',
        title: 'Room Swap',
        icon: Icons.swap_horiz_rounded,
        color: const Color(0xFF6D28D9),
        roles: ['admin', 'warden'],
        canAdd: [],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Requester ID'),
          FieldDef('name', 'Requester Name'),
          FieldDef('currentRoom', 'Current Room'),
          FieldDef('desiredRoom', 'Desired Room / Floor'),
          FieldDef('preference', 'Lifestyle', options: ['Quiet', 'Early Bird', 'Night Owl', 'Any']),
          FieldDef('partnerSid', 'Swap Partner ID', required: false),
          FieldDef('status', 'Status', options: ['Open', 'Matched', 'Approved', 'Rejected']),
        ],
      ),
      Mod(
        id: 'clearance',
        title: 'No-Dues Clearance',
        icon: Icons.verified_rounded,
        color: const Color(0xFF15803D),
        roles: ['admin', 'warden'],
        canAdd: [],
        canEdit: ['admin', 'warden'],
        canDelete: ['admin'],
        fields: const [
          FieldDef('sid', 'Student ID'),
          FieldDef('name', 'Student Name'),
          FieldDef('room', 'Room No'),
          FieldDef('duesCheck', 'Dues Check', options: ['Clear', 'Pending Due']),
          FieldDef('assetsCheck', 'Assets Check', options: ['Clear', 'Damaged Item']),
          FieldDef('complaintsCheck', 'Complaints Check', options: ['Clear', 'Open Issue']),
          FieldDef('certNo', 'Certificate No'),
          FieldDef('date', 'Date'),
          FieldDef('status', 'Status', options: ['Verified', 'Blocked', 'Pending']),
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
          notifications.sort((a, b) => (b['ts'] ?? '').compareTo(a['ts'] ?? ''));
          notifyListeners();
        },
        onError: (_) {},
      );
      _subs.add(nSub);

      await _seedDemoIfEmpty();
    } catch (_) {
      syncError = _netError;
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _seedDemoIfEmpty() async {
    try {
      final stuCheck = await _db.collection('students').where('sid', isEqualTo: '2211221122').limit(1).get();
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
          'body': 'Use the Smart Hub for Digital Gate Pass, SOS Alerts, Parcel Logs, Laundry Slots, Study Room Booking, and Auto No-Dues Clearance.',
        });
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

      final stuQuery = await _db.collection('students').where('sid', isEqualTo: u).limit(1).get();
      if (stuQuery.docs.isNotEmpty) {
        role = 'student';
        uid = u;
        notifyListeners();
        return null;
      }

      final reqQuery = await _db.collection('requests').where('sid', isEqualTo: u).limit(1).get();
      if (reqQuery.docs.isNotEmpty) {
        final st = reqQuery.docs.first.data()['status'];
        return st == 'Rejected' ? 'Your registration was rejected' : 'Waiting for admin approval';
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

  Future<({String? error, String? otp, String? maskedPhone})> requestPasswordOtp(
    String sid,
    String phone,
  ) async {
    sid = sid.trim();
    phone = phone.trim();
    if (sid.isEmpty || phone.isEmpty) {
      return (error: 'Enter both Student ID and registered Phone number', otp: null, maskedPhone: null);
    }
    try {
      final stuQuery = await _db.collection('students').where('sid', isEqualTo: sid).limit(1).get();
      if (stuQuery.docs.isEmpty) {
        return (error: 'No active student found with ID $sid', otp: null, maskedPhone: null);
      }
      final savedPhone = (stuQuery.docs.first.data()['phone'] ?? '').toString().trim();
      if (savedPhone != phone) {
        return (error: 'Phone number does not match our records', otp: null, maskedPhone: null);
      }

      final code = (100000 + Random.secure().nextInt(900000)).toString();
      final expiresAt = DateTime.now().add(const Duration(minutes: 2)).millisecondsSinceEpoch;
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

  Future<String?> verifyOtpAndResetPassword(String sid, String enteredOtp, String newPass) async {
    sid = sid.trim();
    enteredOtp = enteredOtp.trim();
    newPass = newPass.trim();
    if (enteredOtp.length != 6) return 'Enter the 6-digit OTP code';
    if (newPass.length < 6) return 'New password must be at least 6 characters';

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
    if (id.isEmpty) return 'Student ID is required';
    if (users.containsKey(id)) return 'This ID is reserved';
    if ((r['name'] ?? '').trim().isEmpty) return 'Full Name is required';
    if ((r['phone'] ?? '').trim().isEmpty) return 'Phone Number is required';
    if (password.trim().length < 6) return 'Password must be at least 6 characters';

    try {
      final existingStu = await _db.collection('students').where('sid', isEqualTo: id).limit(1).get();
      if (existingStu.docs.isNotEmpty) {
        return 'This Student ID is already registered and active.';
      }
      final existingReq = await _db.collection('requests').where('sid', isEqualTo: id).get();
      if (existingReq.docs.any((d) => d.data()['status'] != 'Rejected')) {
        return 'A registration request with this Student ID already exists.';
      }
      for (final d in existingReq.docs) {
        await _db.collection('requests').doc(d.id).delete();
      }
      await setStudentPassword(id, password);
      create(mods['requests']!, {...r, 'status': 'Pending'});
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

  List<Mod> get visibleMods => mods.values.where((m) => m.roles.contains(role)).toList();

  List<Rec> get myNotifications => notifications.where((n) {
        final t = n['target'] ?? '';
        return t == 'all' || t == role || t == uid;
      }).toList();

  int get unreadNotifCount => myNotifications.where((n) => n['read'] != 'true').length;

  Future<void> markAllNotifsRead() async {
    for (final n in myNotifications) {
      if (n['read'] != 'true' && n['_id'] != null) {
        try {
          await _db.collection('notifications').doc(n['_id']).update({'read': 'true'});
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
    });
  }

  void create(Mod m, Rec r) {
    final data = Map<String, String>.from(r)..remove('_id');
    _db.collection(m.id).add(data);
    if (m.id == 'notices') {
      addNotif(target: 'all', title: 'Notice: ${data['title'] ?? ''}', body: data['body'] ?? '');
    } else if (m.id == 'parcels' && (data['sid'] ?? '').isNotEmpty) {
      addNotif(
        target: data['sid']!,
        title: 'Parcel Arrived at Main Gate',
        body: 'Your ${data['courier'] ?? 'courier'} parcel is waiting at the security desk.',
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
    _db.collection(m.id).doc(id).set(data);
  }

  void remove(Mod m, Rec r) {
    final id = r['_id'];
    if (id != null && id.isNotEmpty) {
      _db.collection(m.id).doc(id).delete();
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
    if (sid.isEmpty) return 'Student ID is required';
    if (mods['students']!.rows.any((r) => r['sid'] == sid)) {
      return 'Student ID $sid already exists';
    }
    final assignedRoom = (stu['room'] ?? '').trim();
    stu['room'] = '';
    final err = updateStudentRoom(stu, assignedRoom);
    if (err != null) return err;

    create(mods['students']!, stu);
    setStudentPassword(sid, sid);
    return null;
  }

  String? updateStudentRoom(Rec stu, String newRoom) {
    newRoom = newRoom.trim();
    final oldRoom = (stu['room'] ?? '').trim();
    if (newRoom == oldRoom) return null;

    if (newRoom.isNotEmpty) {
      final matches = mods['rooms']!.rows.where((r) => r['room'] == newRoom).toList();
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
      final oldMatches = mods['rooms']!.rows.where((r) => r['room'] == oldRoom).toList();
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
    final err = updateStudentRoom(newStu, roomNo);
    if (err != null) return err;

    create(mods['students']!, newStu);
    req['status'] = 'Approved';
    save(mods['requests']!, req);
    addNotif(
      target: newStu['sid']!,
      title: 'Hostel Registration Approved',
      body: 'Welcome! You have been assigned Room ${roomNo.trim().isEmpty ? 'TBD' : roomNo.trim()}.',
    );
    return null;
  }

  void rejectRegistration(Rec req) {
    req['status'] = 'Rejected';
    save(mods['requests']!, req);
  }

  // --- 11 Smart Unique Feature Actions ---

  Future<void> triggerSos(String type, String note) async {
    final stu = currentStudent;
    final name = stu?['name'] ?? uid;
    final room = (stu?['room']?.isNotEmpty == true) ? stu!['room']! : 'Unknown';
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
    addNotif(
      target: 'warden',
      title: 'Gate Pass Request (${stu?['name'] ?? uid})',
      body: 'Destination: ${destination.trim()} ($code)',
    );
    return null;
  }

  void updateGatePassStatus(Rec r, String newStatus) {
    r['status'] = newStatus;
    save(mods['gatepass']!, r);
    addNotif(
      target: r['sid'] ?? '',
      title: 'Gate Pass $newStatus',
      body: 'Your pass ${r['code']} for ${r['destination']} is now $newStatus.',
    );
    if (newStatus == 'Approved') {
      addNotif(
        target: 'guard',
        title: 'Approved Gate Pass: ${r['code']}',
        body: '${r['name']} (Room ${r['room']}) approved to exit.',
      );
    }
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
    addNotif(
      target: 'admin',
      title: 'Confidential Anonymous Report',
      body: 'Category: $category at ${location.trim().isEmpty ? 'Unspecified' : location.trim()}. Code: $code',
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
    if (conflict) {
      return '$facility is already booked for $slot on $date.';
    }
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
      if (conflict) {
        return '$seat is already reserved for $slot on $date.';
      }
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
      addNotif(
        target: 'warden',
        title: 'Quiet Hours Noise Report',
        body: 'Reported by ${stu?['name'] ?? uid}: ${note.trim()}',
      );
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
    final s1List = mods['students']!.rows.where((s) => s['sid'] == swapRec['sid']).toList();
    final s2List = mods['students']!.rows.where((s) => s['sid'] == swapRec['partnerSid']).toList();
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
    addNotif(target: s1['sid']!, title: 'Room Swap Approved', body: 'Your new room is $r2.');
    addNotif(target: s2['sid']!, title: 'Room Swap Approved', body: 'Your new room is $r1.');
    return null;
  }

  Future<Rec> runAutoClearanceCheck() async {
    final stu = currentStudent;
    final room = stu?['room'] ?? '';

    final hasDue = mods['payments']!.rows.any((p) => p['sid'] == uid && p['status'] != 'Paid');
    final hasDamagedAsset = mods['assets']!.rows.any((a) =>
        (a['sid'] == uid || (room.isNotEmpty && a['room'] == room)) &&
        (a['bed'] == 'Damaged' ||
            a['fan'] == 'Damaged' ||
            a['light'] == 'Damaged' ||
            a['table'] == 'Damaged' ||
            a['keys'] == 'Missing'));
    final hasOpenComplaint = mods['complaints']!.rows.any((c) => c['sid'] == uid && c['status'] != 'Resolved');

    final allClear = !hasDue && !hasDamagedAsset && !hasOpenComplaint;
    final certNo = allClear ? 'SEU-CLR-${10000 + Random().nextInt(90000)}' : 'BLOCKED';

    final existing = mods['clearance']!.rows.where((c) => c['sid'] == uid).toList();
    final rec = <String, String>{
      if (existing.isNotEmpty && existing.first['_id'] != null) '_id': existing.first['_id']!,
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
        body: '${stu?['name'] ?? uid} ($uid) passed all No-Dues checks ($certNo).',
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
```[cite: 3]

---

### ২. `lib/student.dart` (সম্পূর্ণ কোড)

```dart
import 'package:flutter/material.dart';
import 'store.dart';

const Color _navy = Color(0xFF0F2942);
const Color _teal = Color(0xFF0D9488);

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

        final pages = [
          _buildDashboard(s, stu),
          _buildSmartHub(s, stu),
          _buildFinanceAndAttendance(s),
          _buildComplaints(s, stu),
          _buildProfile(s, stu),
        ];

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6FA),
          appBar: AppBar(
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            title: const Text('SEU Smart Hostel', style: TextStyle(fontWeight: FontWeight.w800)),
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
                        decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle),
                        child: Text(
                          '$unread',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                tooltip: 'Logout',
                onPressed: s.logout,
              ),
            ],
          ),
          body: pages[_tab],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.auto_awesome_rounded), label: 'Smart Hub'),
              NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Records'),
              NavigationDestination(icon: Icon(Icons.build_rounded), label: 'Issues'),
              NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }

  // --- TAB 1: DASHBOARD ---
  Widget _buildDashboard(Store s, Rec? stu) {
    final notices = s.mods['notices']!.rows;
    final myParcels = s.mods['parcels']!.rows.where((p) => p['sid'] == s.uid && p['status'] == 'At Gate').length;
    final activePass = s.mods['gatepass']!.rows.where((g) => g['sid'] == s.uid && g['status'] == 'Approved').toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_navy, Color(0xFF1E3A5F)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Welcome, ${stu?['name'] ?? s.uid}',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              _chip('ID: ${s.uid}', Colors.white24, Colors.white),
              _chip('Room: ${_valOrDash(stu?['room'], 'Unassigned')}', _teal, Colors.white),
              if (myParcels > 0) _chip('$myParcels Parcel at Gate', const Color(0xFF9333EA), Colors.white),
            ]),
          ]),
        ),
        const SizedBox(height: 14),

        // Emergency SOS Panic Card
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
                child: Icon(Icons.sos_rounded, color: Colors.white),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    'Emergency SOS Panic Button',
                    style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF991B1B), fontSize: 16),
                  ),
                  Text(
                    'Tap to alert Admin, Warden & Guard immediately',
                    style: TextStyle(color: Color(0xFFB91C1C), fontSize: 12),
                  ),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: Color(0xFFDC2626)),
            ]),
          ),
        ),

        // Approved Digital Gate Pass Banner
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
              const Icon(Icons.verified_rounded, color: Color(0xFF059669), size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    'Approved Gate Pass: ${activePass.first['code']}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF065F46)),
                  ),
                  Text(
                    'To ${activePass.first['destination']} • Show at Main Gate',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF047857)),
                  ),
                ]),
              ),
            ]),
          ),
        ],

        const SizedBox(height: 18),
        const Text('Hostel Notice Board', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
        const SizedBox(height: 8),
        if (notices.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No notices published yet.')))
        else
          ...notices.map((n) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ExpansionTile(
                  leading: const Icon(Icons.campaign_rounded, color: Color(0xFFD97706)),
                  title: Text(n['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${n['category'] ?? 'General'} • ${n['date'] ?? ''} • By ${n['by'] ?? 'Admin'}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Align(alignment: Alignment.centerLeft, child: Text(n['body'] ?? '')),
                  ],
                ),
              )),
      ],
    );
  }

  // --- TAB 2: SMART HUB (All 11 Unique Features) ---
  Widget _buildSmartHub(Store s, Rec? stu) {
    final items = [
      ('Emergency SOS', 'Urgent alert to staff', Icons.sos_rounded, const Color(0xFFDC2626), _openSosSheet),
      ('Digital Gate Pass', 'Night-out & home leave', Icons.qr_code_2_rounded, const Color(0xFF0284C7), () => _openGatePassSheet(s)),
      ('Parcel Locker', 'Courier arrival log', Icons.local_shipping_rounded, const Color(0xFF9333EA), () => _openParcelSheet(s)),
      ('Sick & Medicine', 'Room meal / doctor help', Icons.medical_services_rounded, const Color(0xFFE11D48), () => _openSickSheet(s)),
      ('Laundry & Facility', 'Book 1-hr time slot', Icons.local_laundry_service_rounded, const Color(0xFF0891B2), () => _openLaundrySheet(s)),
      ('Study Room', 'Seat & quiet hours', Icons.menu_book_rounded, const Color(0xFF3730A3), () => _openStudyRoomSheet(s)),
      ('Room Swap', 'Mutual room exchange', Icons.swap_horiz_rounded, const Color(0xFF6D28D9), () => _openRoomSwapSheet(s)),
      ('Lost & Found', 'Hostel lost/found board', Icons.find_in_page_rounded, const Color(0xFFCA8A04), () => _openLostFoundSheet(s)),
      ('Anonymous Box', 'Private ragging report', Icons.shield_rounded, const Color(0xFF1E293B), () => _openAnonymousSheet(s)),
      ('Room Assets', 'Handover checklist', Icons.inventory_2_rounded, const Color(0xFF0F766E), () => _openAssetsSheet(s, stu)),
      ('No-Dues Clearance', 'Auto clearance cert', Icons.verified_rounded, const Color(0xFF15803D), () => _openClearanceSheet(s)),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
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
                Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Text(
                  item.$2,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- TAB 3: PAYMENTS & ATTENDANCE ---
  Widget _buildFinanceAndAttendance(Store s) {
    final pays = s.mods['payments']!.rows.where((p) => p['sid'] == s.uid).toList();
    final att = s.mods['attendance']!.rows.where((a) => a['sid'] == s.uid).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('My Payments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
        const SizedBox(height: 8),
        if (pays.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('No payment records yet.')))
        else
          ...pays.map((p) => Card(
                child: ListTile(
                  leading: Icon(
                    Icons.payments_rounded,
                    color: p['status'] == 'Paid' ? const Color(0xFF059669) : const Color(0xFFDC2626),
                  ),
                  title: Text('${p['month']} — ৳${p['amount']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${p['method']} • ${p['date']}'),
                  trailing: _statusBadge(p['status'] ?? 'Due'),
                ),
              )),
        const SizedBox(height: 18),
        const Text('My Attendance', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
        const SizedBox(height: 8),
        if (att.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('No attendance records yet.')))
        else
          ...att.map((a) => Card(
                child: ListTile(
                  leading: const Icon(Icons.fact_check_rounded, color: Color(0xFF4F46E5)),
                  title: Text(a['date'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Time: ${a['time'] ?? '-'}'),
                  trailing: _statusBadge(a['status'] ?? 'Present'),
                ),
              )),
      ],
    );
  }

  // --- TAB 4: COMPLAINTS ---
  Widget _buildComplaints(Store s, Rec? stu) {
    final list = s.mods['complaints']!.rows.where((c) => c['sid'] == s.uid).toList();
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
          const Text('My Maintenance Complaints', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _navy)),
          const SizedBox(height: 8),
          if (list.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No complaints submitted.')))
          else
            ...list.map((c) => Card(
                  child: ListTile(
                    title: Text('${c['category']} (Room ${c['room']})', style: const TextStyle(fontWeight: FontWeight.w700)),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: _navy,
                  child: Text(
                    displayName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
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
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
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

  // --- SMART FEATURE MODALS ---

  void _openSosSheet() {
    String type = 'Medical';
    final noteCtl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Trigger Emergency SOS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFFDC2626))),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              items: ['Medical', 'Security', 'Fire/Hazard', 'Other']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => set(() => type = v!),
              decoration: const InputDecoration(labelText: 'Emergency Type', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Quick Note (optional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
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

  void _openGatePassSheet(Store s) {
    final dest = TextEditingController();
    final reason = TextEditingController();
    final outDate = TextEditingController(text: s.todayStr());
    final retDate = TextEditingController(text: s.todayStr());
    final myPasses = s.mods['gatepass']!.rows.where((g) => g['sid'] == s.uid).toList();
    String? err;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Night-Out / Home-Leave Digital Gate Pass', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(controller: dest, decoration: const InputDecoration(labelText: 'Destination', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: reason, decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: outDate, decoration: const InputDecoration(labelText: 'Out Date', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: retDate, decoration: const InputDecoration(labelText: 'Return Date', border: OutlineInputBorder()))),
              ]),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _navy),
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
                const Text('My Gate Passes', style: TextStyle(fontWeight: FontWeight.w700)),
                ...myPasses.map((g) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${g['code']} • ${g['destination']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${g['outDate']} to ${g['returnDate']}'),
                      trailing: _statusBadge(g['status'] ?? 'Pending'),
                    )),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  void _openParcelSheet(Store s) {
    final parcels = s.mods['parcels']!.rows.where((p) => p['sid'] == s.uid).toList();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Parcel & Courier Locker Log', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (parcels.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No parcels logged for your ID yet.'))
          else
            ...parcels.map((p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_shipping_rounded, color: Color(0xFF9333EA)),
                  title: Text(p['courier'] ?? 'Courier', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Arrived: ${p['arrivedAt']} • ${p['tracking'] ?? ''}'),
                  trailing: _statusBadge(p['status'] ?? 'At Gate'),
                )),
        ]),
      ),
    );
  }

  void _openSickSheet(Store s) {
    final symptom = TextEditingController();
    final note = TextEditingController();
    String need = 'Room Meal';
    String? err;
    final mySick = s.mods['sick']!.rows.where((x) => x['sid'] == s.uid).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Sick Leave & Medicine Request', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(controller: symptom, decoration: const InputDecoration(labelText: 'Symptoms (e.g. Fever)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: need,
                items: ['Room Meal', 'Medicine', 'Doctor Call', 'Hospital Escort']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => need = v!),
                decoration: const InputDecoration(labelText: 'Assistance Needed', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(controller: note, decoration: const InputDecoration(labelText: 'Medicine / Extra Note', border: OutlineInputBorder())),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
                  onPressed: () async {
                    if (symptom.text.trim().isEmpty) {
                      set(() => err = 'Please enter your symptoms');
                      return;
                    }
                    await s.submitSickRequest(symptom: symptom.text, need: need, note: note.text);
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

  void _openLaundrySheet(Store s) {
    String facility = 'Washing Machine 1';
    String slot = '16:00-17:00';
    final dateCtl = TextEditingController(text: s.todayStr());
    String? err;
    final myBookings = s.mods['laundry']!.rows.where((l) => l['sid'] == s.uid).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Laundry & Facility Slot Booking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: facility,
                items: ['Washing Machine 1', 'Washing Machine 2', 'Iron Station', 'Common TV/Game Room']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => facility = v!),
                decoration: const InputDecoration(labelText: 'Facility', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(controller: dateCtl, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: slot,
                items: ['08:00-09:00', '10:00-11:00', '14:00-15:00', '16:00-17:00', '18:00-19:00', '20:00-21:00']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => slot = v!),
                decoration: const InputDecoration(labelText: 'Time Slot', border: OutlineInputBorder()),
              ),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0891B2)),
                  onPressed: () async {
                    final e = await s.bookLaundrySlot(facility: facility, date: dateCtl.text.trim(), slot: slot);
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

  void _openStudyRoomSheet(Store s) {
    String type = 'Seat Reservation';
    String seat = 'Seat A1';
    String slot = '19:00-22:00';
    final note = TextEditingController();
    String? err;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Study Room & Quiet Hours', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: type,
                items: ['Seat Reservation', 'Quiet Hours Report']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => type = v!),
                decoration: const InputDecoration(labelText: 'Mode', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: seat,
                items: ['Seat A1', 'Seat A2', 'Seat A3', 'Seat B1', 'Seat B2', 'Seat B3', 'Quiet Zone']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => seat = v!),
                decoration: const InputDecoration(labelText: 'Seat / Area', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: slot,
                items: ['09:00-12:00', '14:00-17:00', '19:00-22:00', '22:00-01:00']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => slot = v!),
                decoration: const InputDecoration(labelText: 'Time Slot', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(controller: note, decoration: const InputDecoration(labelText: 'Notes / Noise Details', border: OutlineInputBorder())),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF3730A3)),
                  onPressed: () async {
                    final e = await s.bookStudyRoom(type: type, seat: seat, date: s.todayStr(), slot: slot, note: note.text);
                    if (e != null) {
                      set(() => err = e);
                    } else {
                      if (ctx.mounted) Navigator.pop(ctx);
                      _snack(type == 'Seat Reservation' ? 'Study seat reserved!' : 'Quiet Hours report sent to Warden!');
                    }
                  },
                  child: Text(type == 'Seat Reservation' ? 'Reserve Seat' : 'Submit Noise Report'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _openRoomSwapSheet(Store s) {
    final desired = TextEditingController();
    String pref = 'Quiet';
    String? err;
    final swaps = s.mods['roomswap']!.rows;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Roommate Compatibility & Swap Market', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(controller: desired, decoration: const InputDecoration(labelText: 'Desired Room / Floor (e.g. 2nd Floor AC)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: pref,
                items: ['Quiet', 'Early Bird', 'Night Owl', 'Any']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => pref = v!),
                decoration: const InputDecoration(labelText: 'Roommate Lifestyle Preference', border: OutlineInputBorder()),
              ),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF6D28D9)),
                  onPressed: () async {
                    if (desired.text.trim().isEmpty) {
                      set(() => err = 'Enter your desired room or floor');
                      return;
                    }
                    final e = await s.requestRoomSwap(desiredRoom: desired.text, preference: pref);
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
              const Text('Open Swap Offers', style: TextStyle(fontWeight: FontWeight.w700)),
              ...swaps.map((sw) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Room ${sw['currentRoom']} -> ${sw['desiredRoom']} (${sw['preference']})'),
                    subtitle: Text('By ${sw['name']} • Status: ${sw['status']}'),
                    trailing: (sw['status'] == 'Open' && sw['sid'] != s.uid)
                        ? TextButton(
                            onPressed: () async {
                              final e = await s.acceptRoomSwap(sw);
                              if (ctx.mounted) Navigator.pop(ctx);
                              _snack(e ?? 'Swap matched! Waiting for Warden approval.');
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

  void _openLostFoundSheet(Store s) {
    String type = 'Lost';
    final itemCtl = TextEditingController();
    final locCtl = TextEditingController();
    final posts = s.mods['lostfound']!.rows;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Lost & Found Digital Board', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: type,
                items: ['Lost', 'Found'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => set(() => type = v!),
                decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(controller: itemCtl, decoration: const InputDecoration(labelText: 'Item Name', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: locCtl, decoration: const InputDecoration(labelText: 'Where Lost/Found', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFCA8A04)),
                  onPressed: () {
                    if (itemCtl.text.trim().isEmpty) return;
                    s.create(s.mods['lostfound']!, {
                      'type': type,
                      'item': itemCtl.text.trim(),
                      'location': locCtl.text.trim().isEmpty ? 'Hostel Premises' : locCtl.text.trim(),
                      'contact': _valOrDash(s.currentStudent?['room'], s.uid),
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
                    title: Text('[${p['type']}] ${p['item']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${p['location']} • Contact: ${p['contact']}'),
                    trailing: _statusBadge(p['status'] ?? 'Open'),
                  )),
            ]),
          ),
        ),
      ),
    );
  }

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
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Anonymous Whistleblower Box', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const Text(
                'Your Student ID and name are NEVER stored. Goes directly to Admin.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: cat,
                items: ['Ragging', 'Harassment', 'Food Quality', 'Staff Misconduct', 'Safety']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => set(() => cat = v!),
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(controller: locCtl, decoration: const InputDecoration(labelText: 'Floor / Location', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: detailCtl, maxLines: 3, decoration: const InputDecoration(labelText: 'Report Details', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1E293B)),
                  onPressed: () async {
                    if (detailCtl.text.trim().isEmpty) return;
                    final code = await s.submitAnonymousReport(category: cat, location: locCtl.text, details: detailCtl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                    _snack('Submitted anonymously! Save Tracking Code: $code');
                  },
                  child: const Text('Submit Confidential Report'),
                ),
              ),
              const Divider(height: 24),
              const Text('Track Previous Anonymous Report', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: trackCtl, decoration: const InputDecoration(hintText: 'ANON-XXXXXX', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    final found = s.trackAnonymousReport(trackCtl.text);
                    set(() {
                      tracked = found;
                      trackErr = found == null ? 'No report found with that code' : null;
                    });
                  },
                  child: const Text('Check'),
                ),
              ]),
              if (trackErr != null)
                Padding(padding: const EdgeInsets.only(top: 8), child: Text(trackErr!, style: const TextStyle(color: Colors.red))),
              if (tracked != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                  child: Text('Status: ${tracked!['status']}\nAdmin Action: ${tracked!['adminReply'] ?? 'Pending'}'),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  void _openAssetsSheet(Store s, Rec? stu) {
    final room = stu?['room'] ?? '';
    final list = s.mods['assets']!.rows.where((a) => a['sid'] == s.uid || (room.isNotEmpty && a['room'] == room)).toList();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            'Room Handover & Asset Checklist (Room ${_valOrDash(room, 'N/A')})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            const Text('No room handover checklist logged yet by Warden.')
          else
            ...list.map((a) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _kv('Bed & Mattress', a['bed'] ?? 'Good'),
                      _kv('Ceiling Fan', a['fan'] ?? 'Good'),
                      _kv('Tube Light', a['light'] ?? 'Good'),
                      _kv('Study Table/Chair', a['table'] ?? 'Good'),
                      _kv('Room Keys', a['keys'] ?? 'Handed Over'),
                      _kv('Status', a['status'] ?? 'Verified'),
                    ]),
                  ),
                )),
        ]),
      ),
    );
  }

  void _openClearanceSheet(Store s) {
    Rec? latest;
    for (final c in s.mods['clearance']!.rows) {
      if (c['sid'] == s.uid) latest = c;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Smart Digital No-Dues Clearance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const Text(
              'Auto-verifies unpaid fees, room assets, and open complaints.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 14),
            if (latest != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: latest!['status'] == 'Verified' ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: latest!['status'] == 'Verified' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    latest!['status'] == 'Verified'
                        ? 'VERIFIED CLEARANCE CERTIFICATE'
                        : 'CLEARANCE BLOCKED — RESOLVE ITEMS BELOW',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: latest!['status'] == 'Verified' ? const Color(0xFF065F46) : const Color(0xFF991B1B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _kv('Certificate No', latest!['certNo'] ?? '-'),
                  _kv('Dues Check', latest!['duesCheck'] ?? '-'),
                  _kv('Assets Check', latest!['assetsCheck'] ?? '-'),
                  _kv('Complaints Check', latest!['complaintsCheck'] ?? '-'),
                ]),
              ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF15803D)),
                icon: const Icon(Icons.verified_rounded),
                label: const Text('Run Auto-Clearance Verification'),
                onPressed: () async {
                  final res = await s.runAutoClearanceCheck();
                  set(() => latest = res);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _openComplaintDialog(Store s, Rec? stu) {
    String cat = 'Electrical';
    final issue = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Submit Complaint', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: cat,
              items: ['Electrical', 'Plumbing', 'WiFi', 'Cleaning', 'Other']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => set(() => cat = v!),
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(controller: issue, maxLines: 3, decoration: const InputDecoration(labelText: 'Describe the issue', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _navy),
                onPressed: () {
                  if (issue.text.trim().isEmpty) return;
                  s.create(s.mods['complaints']!, {
                    'sid': s.uid,
                    'name': stu?['name'] ?? s.uid,
                    'room': _valOrDash(stu?['room'], '-'),
                    'category': cat,
                    'issue': issue.text.trim(),
                    'date': s.todayStr(),
                    'status': 'Open',
                  });
                  s.addNotif(target: 'warden', title: 'New Complaint ($cat)', body: 'Room ${stu?['room'] ?? '-'}: ${issue.text.trim()}');
                  Navigator.pop(ctx);
                  _snack('Complaint submitted!');
                },
                child: const Text('Submit Complaint'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _openChangePasswordSheet(Store s) {
    final p1 = TextEditingController();
    final p2 = TextEditingController();
    String? err;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Update Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(controller: p1, obscureText: true, decoration: const InputDecoration(labelText: 'New Password (min 6 chars)', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: p2, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm Password', border: OutlineInputBorder())),
            if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _navy),
                onPressed: () async {
                  if (p1.text.trim().length < 6) {
                    set(() => err = 'Password must be at least 6 characters');
                    return;
                  }
                  if (p1.text != p2.text) {
                    set(() => err = 'Passwords do not match');
                    return;
                  }
                  await s.setStudentPassword(s.uid, p1.text.trim());
                  if (ctx.mounted) Navigator.pop(ctx);
                  _snack('Password updated securely!');
                },
                child: const Text('Save Password'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _openNotifications(Store s) {
    s.markAllNotifsRead();
    final list = s.myNotifications;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No notifications yet.'))
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: list.length,
                itemBuilder: (_, idx) {
                  final n = list[idx];
                  return ListTile(
                    leading: Icon(
                      n['urgent'] == 'true' ? Icons.warning_rounded : Icons.notifications_active_rounded,
                      color: n['urgent'] == 'true' ? const Color(0xFFDC2626) : _navy,
                    ),
                    title: Text(n['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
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

  String _valOrDash(String? v, [String fallback = '—']) => (v != null && v.trim().isNotEmpty) ? v.trim() : fallback;

  Widget _chip(String text, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Widget _statusBadge(String status) {
    final good = [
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
    ].contains(status);
    final bad = ['Due', 'Absent', 'Rejected', 'Blocked', 'Active', 'Open', 'Pending'].contains(status);
    final bg = good ? const Color(0xFFDCFCE7) : (bad ? const Color(0xFFFEF3C7) : const Color(0xFFE2E8F0));
    final fg = good ? const Color(0xFF166534) : (bad ? const Color(0xFF92400E) : const Color(0xFF334155));
    return _chip(status, bg, fg);
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          SizedBox(width: 130, child: Text(k, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
```[cite: 2]

এই ৩টি ফাইল (`main.dart`, `store.dart`, `student.dart`) আর `lib/firebase_config.dart` একসাথে রাখলেই ওয়েব বিল্ড ও সব ফিচার কাজ করবে[cite: 1, 2, 3, 4]। কোনো অংশে বাগ বা বিল্ড এরর পেলে এরর মেসেজটি দিলে সাথে সাথে ঠিক করে দিচ্ছি।
