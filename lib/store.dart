import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

typedef Rec = Map<String, String>;

class Field {
  final String key, label;
  final List<String>? options;
  final bool number;
  const Field(this.key, this.label, {this.options, this.number = false});
}

class Module {
  final String id, title, titleKey;
  final IconData icon;
  final List<Field> fields;
  final String Function(Rec) sub;
  final List<Rec> rows = [];
  Module(this.id, this.title, this.icon, this.fields, this.titleKey, this.sub);
}

String today() => DateTime.now().toString().substring(0, 10);
int n(String? s) => int.tryParse(s ?? '') ?? 0;

/// Data store backed by Cloud Firestore. Rows are cached in memory and kept in
/// sync with the cloud in real time, so every phone / browser sees the same data.
class Store extends ChangeNotifier {
  static final Store i = Store._();
  String role = '', uid = '';

  // Staff demo logins (change before real use)
  static const users = {'admin': 'admin123', 'warden': 'warden123', 'guard': 'guard123'};

  static const access = <String, List<String>>{
    'warden': ['students', 'rooms', 'attendance', 'complaints', 'notices', 'food'],
    'guard': ['visitors'],
  };

  late final Map<String, Module> mods;

  Store._() {
    final list = [
      Module('students', 'Students', Icons.school_rounded, const [
        Field('sid', 'Student ID'), Field('name', 'Name'),
        Field('age', 'Age', number: true),
        Field('gender', 'Gender', options: ['Male', 'Female']),
        Field('phone', 'Phone'), Field('address', 'Address'),
        Field('guardian', 'Guardian info'), Field('dept', 'Department'),
        Field('semester', 'Semester'), Field('room', 'Room no (optional)'),
      ], 'name', (r) => 'ID ${r['sid']} • ${r['dept']} • Room ${r['room']!.isEmpty ? '—' : r['room']}'),
      Module('requests', 'Registrations', Icons.how_to_reg_rounded, const [
        Field('sid', 'Student ID'), Field('name', 'Name'), Field('age', 'Age'), Field('gender', 'Gender'),
        Field('phone', 'Phone'), Field('address', 'Address'), Field('guardian', 'Guardian'),
        Field('dept', 'Department'), Field('semester', 'Semester'), Field('status', 'Status'),
      ], 'name', (r) => 'ID ${r['sid']} • ${r['dept']} • Sem ${r['semester']}'),
      Module('rooms', 'Rooms', Icons.meeting_room_rounded, const [
        Field('no', 'Room number'),
        Field('type', 'Type', options: ['Single', 'Double', 'Triple']),
        Field('total', 'Total seats', number: true),
        Field('free', 'Available seats', number: true),
      ], 'no', (r) => '${r['type']} • ${r['free']}/${r['total']} seats free'),
      Module('payments', 'Payments', Icons.payments_rounded, const [
        Field('student', 'Student name'), Field('month', 'Month'),
        Field('amount', 'Monthly fee', number: true),
        Field('due', 'Due amount', number: true),
        Field('status', 'Status', options: ['Paid', 'Unpaid']),
        Field('method', 'Method', options: ['Cash', 'bKash', 'Nagad', 'Card']),
        Field('date', 'Payment date'),
      ], 'student', (r) => '${r['month']} • ৳${r['amount']} • Due ৳${r['due']}'),
      Module('attendance', 'Attendance', Icons.fact_check_rounded, const [
        Field('who', 'Name'),
        Field('kind', 'Type', options: ['Student', 'Staff']),
        Field('date', 'Date'), Field('checkin', 'Check-in'), Field('checkout', 'Check-out'),
        Field('status', 'Status', options: ['Present', 'Absent']),
      ], 'who', (r) => '${r['kind']} • ${r['date']} • ${r['checkin']}–${r['checkout']}'),
      Module('food', 'Food', Icons.restaurant_rounded, const [
        Field('date', 'Date'),
        Field('meal', 'Meal', options: ['Breakfast', 'Lunch', 'Dinner']),
        Field('menu', 'Menu'), Field('cost', 'Cost', number: true),
        Field('status', 'Meal status', options: ['Served', 'Pending']),
      ], 'menu', (r) => '${r['date']} • ${r['meal']} • ৳${r['cost']}'),
      Module('staff', 'Staff', Icons.badge_rounded, const [
        Field('sid', 'Staff ID'), Field('name', 'Name'),
        Field('position', 'Position'), Field('phone', 'Phone'),
        Field('salary', 'Monthly salary', number: true),
        Field('days', 'Days present (of 26)', number: true),
      ], 'name', (r) => '${r['position']} • Payable ৳${(n(r['salary']) * n(r['days']) / 26).round()}'),
      Module('complaints', 'Complaints', Icons.report_problem_rounded, const [
        Field('student', 'Student'),
        Field('type', 'Type', options: ['Complaint', 'Maintenance', 'Room change']),
        Field('details', 'Details'),
        Field('status', 'Status', options: ['Pending', 'In progress', 'Resolved']),
        Field('solution', 'Solution'),
      ], 'details', (r) => '${r['student']} • ${r['type']}${r['solution']!.isEmpty ? '' : ' • ${r['solution']}'}'),
      Module('notices', 'Notice Board', Icons.campaign_rounded, const [
        Field('title', 'Title'), Field('date', 'Date'),
        Field('target', 'Target', options: ['Everyone', 'Students', 'Staff']),
        Field('pinned', 'Pin as urgent', options: ['No', 'Yes']),
        Field('expiry', 'Expiry date'), Field('body', 'Notice'),
      ], 'title', (r) => '${r['target']} • ${r['date']}${r['pinned'] == 'Yes' ? ' • 📌' : ''}\n${r['body']}'),
      Module('visitors', 'Visitors & Security', Icons.security_rounded, const [
        Field('name', 'Visitor name'), Field('phone', 'Phone'), Field('purpose', 'Purpose'),
        Field('visiting', 'Student visited'), Field('entry', 'Entry time'), Field('exit', 'Exit time'),
        Field('flag', 'Record type', options: ['Normal', 'Late entry', 'Night out', 'Incident']),
      ], 'name', (r) => 'For ${r['visiting']} • ${r['purpose']}'),
    ];
    mods = {for (final m in list) m.id: m};
  }

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  final _ready = Completer<void>();
  final _firstDone = <String>{};
  Future<void> get ready => _ready.future;

  String _pid(String s) => s.trim().replaceAll('/', '_');

  /// Call once after Firebase.initializeApp().
  void init() {
    _seedIfNeeded();
    for (final m in mods.values) {
      _db.collection(m.id).snapshots().listen((snap) {
        final list = snap.docs.map((d) {
          final r = <String, String>{for (final e in d.data().entries) e.key: '${e.value ?? ''}'};
          r['_id'] = d.id;
          return r;
        }).toList()
          ..sort((a, b) => n(a['ts']).compareTo(n(b['ts'])));
        m.rows
          ..clear()
          ..addAll(list);
        _firstDone.add(m.id);
        if (_firstDone.length == mods.length && !_ready.isCompleted) _ready.complete();
        notifyListeners();
      }, onError: (Object e) => debugPrint('Firestore error: $e'));
    }
  }

  /// First run only: put the demo data into an empty database.
  Future<void> _seedIfNeeded() async {
    try {
      final flag = _db.collection('meta').doc('seeded');
      if ((await flag.get()).exists) return;
      var ts = DateTime.now().millisecondsSinceEpoch;
      final seed = <String, List<Rec>>{
        'rooms': [
          {'no': '101', 'type': 'Double', 'total': '2', 'free': '1'},
          {'no': '102', 'type': 'Triple', 'total': '3', 'free': '3'},
        ],
        'students': [
          {
            'sid': '2024100000196', 'name': 'Md Fahim Rahman Khan', 'age': '21', 'gender': 'Male',
            'phone': '01700000000', 'address': 'Rampura, Dhaka', 'guardian': 'Father',
            'dept': 'CSE', 'semester': '6th', 'room': '101',
          }
        ],
        'requests': [
          {
            'sid': '2024200000089', 'name': 'Mayesha Mehjabin', 'age': '21', 'gender': 'Female',
            'phone': '01900000000', 'address': 'Dhaka', 'guardian': 'Mother',
            'dept': 'CSE', 'semester': '6th', 'status': 'Pending',
          }
        ],
        'payments': [
          {'student': 'Md Fahim Rahman Khan', 'month': 'October', 'amount': '3000', 'due': '0', 'status': 'Paid', 'method': 'bKash', 'date': '2026-10-05'},
          {'student': 'Md Fahim Rahman Khan', 'month': 'November', 'amount': '3000', 'due': '3000', 'status': 'Unpaid', 'method': 'Cash', 'date': ''},
        ],
        'food': [
          {'date': today(), 'meal': 'Lunch', 'menu': 'Rice, chicken curry, dal', 'cost': '80', 'status': 'Pending'}
        ],
        'notices': [
          {'title': 'Welcome to SEU Hostel', 'date': today(), 'target': 'Everyone', 'pinned': 'Yes', 'expiry': '', 'body': 'Gate closes at 10 PM.'}
        ],
        'staff': [
          {'sid': 'S01', 'name': 'Karim', 'position': 'Cook', 'phone': '01800000000', 'salary': '15000', 'days': '24'}
        ],
      };
      final batch = _db.batch();
      seed.forEach((col, rows) {
        for (var i = 0; i < rows.length; i++) {
          batch.set(_db.collection(col).doc('seed$i'), {...rows[i], 'ts': '${ts++}'});
        }
      });
      batch.set(_db.collection('passwords').doc('2024100000196'), {'p': 'student123'});
      batch.set(_db.collection('passwords').doc('2024200000089'), {'p': 'student123'});
      batch.set(flag, {'at': DateTime.now().toIso8601String()});
      await batch.commit();
    } catch (e) {
      debugPrint('Seed skipped: $e');
    }
  }

  void _save(Module m, Rec r) {
    final id = r['_id'];
    if (id == null) return;
    final data = {...r}..remove('_id');
    _db.collection(m.id).doc(id).set(data).catchError((Object e) => debugPrint('Save failed: $e'));
  }

  /// Adds a new record locally (instant) and to the cloud.
  void _create(Module m, Rec r) {
    r['_id'] = _db.collection(m.id).doc().id;
    r['ts'] = '${DateTime.now().millisecondsSinceEpoch}';
    m.rows.add(r);
    _save(m, r);
  }

  /// Call after editing a record in place, so the change goes to the cloud.
  void save(Module m, Rec r) {
    _save(m, r);
    notifyListeners();
  }

  Rec? get me {
    for (final r in mods['students']!.rows) {
      if (r['sid'] == uid) return r;
    }
    return null;
  }

  static const _netError = 'Cannot reach the server. Check your internet connection.';

  /// Returns an error message, or null when login succeeded.
  Future<String?> login(String u, String p) async {
    u = u.trim();
    if (users[u] == p) {
      role = u;
      uid = u;
      notifyListeners();
      return null;
    }
    if (u.isEmpty) return 'Wrong ID/username or password';
    try {
      await ready.timeout(const Duration(seconds: 8), onTimeout: () {});
      final d = await _db.collection('passwords').doc(_pid(u)).get();
      if (d.exists && d.data()?['p'] == p) {
        for (final r in mods['students']!.rows) {
          if (r['sid'] == u) {
            role = 'student';
            uid = u;
            notifyListeners();
            return null;
          }
        }
        for (final r in mods['requests']!.rows) {
          if (r['sid'] == u) return r['status'] == 'Rejected' ? 'Your registration was rejected' : 'Waiting for admin approval';
        }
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

  void touch() => notifyListeners();

  /// Student self-registration. Returns error or null.
  Future<String?> register(Rec r, String password) async {
    final id = r['sid']!.trim();
    if (id.isEmpty) return 'Student ID is required';
    final reqs = mods['requests']!;
    final old = reqs.rows.where((x) => x['sid'] == id).toList();
    bool taken;
    try {
      taken = (await _db.collection('passwords').doc(_pid(id)).get()).exists;
    } catch (_) {
      return _netError;
    }
    if (users.containsKey(id) || old.any((x) => x['status'] != 'Rejected') || (old.isEmpty && taken)) {
      return 'This Student ID is already registered';
    }
    for (final o in old) {
      reqs.rows.remove(o);
      if (o['_id'] != null) _db.collection('requests').doc(o['_id']).delete();
    }
    _db.collection('passwords').doc(_pid(id)).set({'p': password});
    _create(reqs, {...r, 'status': 'Pending'});
    notifyListeners();
    return null;
  }

  String? approve(Rec req, String room) {
    if (room.isNotEmpty) {
      final rm = _room(room);
      if (rm == null) return 'Room $room not found';
      if (n(rm['free']) <= 0) return 'Room $room is full';
      rm['free'] = '${n(rm['free']) - 1}';
      _save(mods['rooms']!, rm);
    }
    _create(mods['students']!, {
      for (final k in ['sid', 'name', 'age', 'gender', 'phone', 'address', 'guardian', 'dept', 'semester']) k: req[k] ?? '',
      'room': room,
    });
    req['status'] = 'Approved';
    _save(mods['requests']!, req);
    notifyListeners();
    return null;
  }

  void reject(Rec req) {
    req['status'] = 'Rejected';
    _save(mods['requests']!, req);
    notifyListeners();
  }

  List<Module> get visible => mods.values
      .where((m) => role == 'admin' || (access[role]?.contains(m.id) ?? false))
      .toList();

  Rec? _room(String no) {
    for (final r in mods['rooms']!.rows) {
      if (r['no'] == no) return r;
    }
    return null;
  }

  /// Returns an error message, or null on success.
  String? add(Module m, Rec r) {
    if (m.id == 'students') {
      if (r['room']!.isNotEmpty) {
        final room = _room(r['room']!);
        if (room == null) return 'Room ${r['room']} not found';
        if (n(room['free']) <= 0) return 'Room ${r['room']} is full';
        room['free'] = '${n(room['free']) - 1}';
        _save(mods['rooms']!, room);
      }
      // Admin-added students can log in with their ID as the default password
      final sid = r['sid']!.trim();
      if (sid.isNotEmpty) _defaultPassword(sid);
    }
    _create(m, r);
    notifyListeners();
    return null;
  }

  Future<void> _defaultPassword(String sid) async {
    try {
      final d = _db.collection('passwords').doc(_pid(sid));
      if (!(await d.get()).exists) await d.set({'p': sid});
    } catch (e) {
      debugPrint('Password not saved: $e');
    }
  }

  void remove(Module m, Rec r) {
    if (m.id == 'students') {
      final room = _room(r['room'] ?? '');
      if (room != null) {
        room['free'] = '${n(room['free']) + 1}';
        _save(mods['rooms']!, room);
      }
    }
    m.rows.remove(r);
    final id = r['_id'];
    if (id != null) _db.collection(m.id).doc(id).delete().catchError((Object e) => debugPrint('Delete failed: $e'));
    notifyListeners();
  }

  int _sum(String mod, String key, [bool Function(Rec)? where]) =>
      mods[mod]!.rows.where(where ?? (_) => true).fold(0, (a, r) => a + n(r[key]));

  Map<String, String> get stats => {
        'Students': '${mods['students']!.rows.length}',
        'Seats free': '${_sum('rooms', 'free')}/${_sum('rooms', 'total')}',
        'Total dues': '৳${_sum('payments', 'due', (r) => r['status'] == 'Unpaid')}',
        'Open complaints': '${mods['complaints']!.rows.where((r) => r['status'] != 'Resolved').length}',
        'Visitors logged': '${mods['visitors']!.rows.length}',
        'Staff': '${mods['staff']!.rows.length}',
        'Pending requests': '${mods['requests']!.rows.where((r) => r['status'] == 'Pending').length}',
      };
}
