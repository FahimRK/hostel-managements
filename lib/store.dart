import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

typedef Rec = Map<String, String>;

enum FieldKind { text, number, date, time, studentPicker, roomPicker }

class Field {
  final String key, label;
  final List<String>? options;
  final FieldKind kind;
  const Field(this.key, this.label, {this.options, this.kind = FieldKind.text});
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

String nowTime() {
  final now = DateTime.now();
  return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
}

String currentMonth() {
  const m = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  final now = DateTime.now();
  return '${m[now.month - 1]} ${now.year}';
}

int n(String? s) => int.tryParse(s ?? '') ?? 0;

class Store extends ChangeNotifier {
  static final Store i = Store._();
  String role = '', uid = '';

  static const users = {
    'admin': 'admin123',
    'warden': 'warden123',
    'guard': 'guard123',
  };

  static const access = <String, List<String>>{
    'warden': ['students', 'rooms', 'attendance', 'complaints', 'notices', 'food'],
    'guard': ['visitors', 'attendance'],
  };

  late final Map<String, Module> mods;

  Store._() {
    final list = [
      Module('students', 'Students', Icons.school_rounded, const [
        Field('sid', 'Student ID'),
        Field('name', 'Name'),
        Field('age', 'Age', kind: FieldKind.number),
        Field('gender', 'Gender', options: ['Male', 'Female']),
        Field('phone', 'Phone'),
        Field('address', 'Address'),
        Field('guardian', 'Guardian info'),
        Field('dept', 'Department'),
        Field('semester', 'Semester'),
        Field('room', 'Room no (optional)', kind: FieldKind.roomPicker),
      ], 'name', (r) => 'ID ${r['sid']} • ${r['dept']} • Room ${r['room']!.isEmpty ? '—' : r['room']}'),
      Module('requests', 'Registrations', Icons.how_to_reg_rounded, const [
        Field('sid', 'Student ID'),
        Field('name', 'Name'),
        Field('age', 'Age'),
        Field('gender', 'Gender'),
        Field('phone', 'Phone'),
        Field('address', 'Address'),
        Field('guardian', 'Guardian'),
        Field('dept', 'Department'),
        Field('semester', 'Semester'),
        Field('status', 'Status'),
      ], 'name', (r) => 'ID ${r['sid']} • ${r['dept']} • Sem ${r['semester']}'),
      Module('rooms', 'Rooms', Icons.meeting_room_rounded, const [
        Field('no', 'Room number'),
        Field('type', 'Type', options: ['Single', 'Double', 'Triple']),
        Field('rent', 'Monthly rent (৳)', kind: FieldKind.number),
        Field('total', 'Total seats', kind: FieldKind.number),
        Field('free', 'Available seats', kind: FieldKind.number),
      ], 'no', (r) => '${r['type']} • Rent ৳${r['rent'] ?? '0'} • ${r['free']}/${r['total']} seats free'),
      Module('payments', 'Payments', Icons.payments_rounded, const [
        Field('student', 'Student (ID - Name)', kind: FieldKind.studentPicker),
        Field('month', 'Month'),
        Field('amount', 'Monthly fee', kind: FieldKind.number),
        Field('due', 'Due amount', kind: FieldKind.number),
        Field('status', 'Status', options: ['Paid', 'Unpaid']),
        Field('method', 'Method', options: ['Cash', 'bKash', 'Nagad', 'Card']),
        Field('date', 'Payment date', kind: FieldKind.date),
      ], 'student', (r) => '${r['month']} • ৳${r['amount']} • Due ৳${r['due']}'),
      Module('attendance', 'Attendance', Icons.fact_check_rounded, const [
        Field('kind', 'Role', options: ['Student', 'Staff', 'Security']),
        Field('who', 'Person (ID - Name)', kind: FieldKind.studentPicker),
        Field('date', 'Date', kind: FieldKind.date),
        Field('checkin', 'Check-in time', kind: FieldKind.time),
        Field('checkout', 'Check-out time', kind: FieldKind.time),
        Field('status', 'Status', options: ['Present', 'Absent']),
      ], 'who', (r) => '${r['kind']} • ${r['date']} • ${r['checkin']}–${r['checkout']!.isEmpty ? 'Active' : r['checkout']}'),
      Module('food', 'Food & Meals', Icons.restaurant_rounded, const [
        Field('student', 'Student (ID - Name)', kind: FieldKind.studentPicker),
        Field('date', 'Date', kind: FieldKind.date),
        Field('meal', 'Meal', options: ['Breakfast', 'Lunch', 'Dinner']),
        Field('menu', 'Food items'),
        Field('cost', 'Cost (৳)', kind: FieldKind.number),
        Field('status', 'Payment status', options: ['Unpaid', 'Paid']),
        Field('method', 'Payment method', options: ['Cash', 'bKash', 'Nagad', 'Card']),
      ], 'menu', (r) => '${r['student']} • ${r['meal']} (${r['date']}) • ৳${r['cost']}'),
      Module('staff', 'Staff', Icons.badge_rounded, const [
        Field('sid', 'Staff ID'),
        Field('name', 'Name'),
        Field('position', 'Position'),
        Field('phone', 'Phone'),
        Field('salary', 'Monthly salary', kind: FieldKind.number),
        Field('days', 'Days present (of 26)', kind: FieldKind.number),
      ], 'name', (r) => '${r['position']} • Payable ৳${(n(r['salary']) * n(r['days']) / 26).round()}'),
      Module('complaints', 'Complaints', Icons.report_problem_rounded, const [
        Field('student', 'Student (ID - Name)', kind: FieldKind.studentPicker),
        Field('type', 'Type', options: ['Complaint', 'Maintenance', 'Room change']),
        Field('details', 'Details'),
        Field('status', 'Status', options: ['Pending', 'In progress', 'Resolved']),
        Field('solution', 'Solution'),
      ], 'details', (r) => '${r['student']} • ${r['type']}${r['solution']!.isEmpty ? '' : ' • ${r['solution']}'}'),
      Module('notices', 'Notice Board', Icons.campaign_rounded, const [
        Field('title', 'Title'),
        Field('date', 'Date', kind: FieldKind.date),
        Field('target', 'Target', options: ['Everyone', 'Students', 'Staff']),
        Field('pinned', 'Pin as urgent', options: ['No', 'Yes']),
        Field('expiry', 'Expiry date', kind: FieldKind.date),
        Field('body', 'Notice details'),
      ], 'title', (r) => '${r['target']} • ${r['date']}${r['pinned'] == 'Yes' ? ' • 📌' : ''}\n${r['body']}'),
      Module('visitors', 'Visitors & Security', Icons.security_rounded, const [
        Field('name', 'Visitor name'),
        Field('phone', 'Phone'),
        Field('purpose', 'Purpose'),
        Field('visiting', 'Student visited', kind: FieldKind.studentPicker),
        Field('date', 'Visit date', kind: FieldKind.date),
        Field('entry', 'Entry time', kind: FieldKind.time),
        Field('exit', 'Exit time (leave blank if inside)', kind: FieldKind.time),
        Field('flag', 'Record type', options: ['Normal', 'Late entry', 'Night out', 'Incident']),
      ], 'name', (r) => 'Visiting ${r['visiting']} • In: ${r['entry']} • Out: ${r['exit']!.isEmpty ? 'Inside' : r['exit']}'),
    ];
    mods = {for (final m in list) m.id: m};
  }

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  final _ready = Completer<void>();
  final _firstDone = <String>{};
  Future<void> get ready => _ready.future;

  String _pid(String s) => s.trim().replaceAll('/', '_');

  void init() {
    _seedIfNeeded();
    for (final m in mods.values) {
      _db.collection(m.id).snapshots().listen((snap) {
        final list = snap.docs.map((d) {
          final r = <String, String>{for (final e in d.data().entries) e.key: '${e.value ?? ''}'};
          r['_id'] = d.id;
          return r;
        }).toList()
          ..sort((a, b) => n(b['ts']).compareTo(n(a['ts'])));
        m.rows
          ..clear()
          ..addAll(list);
        _firstDone.add(m.id);
        if (_firstDone.length == mods.length && !_ready.isCompleted) _ready.complete();
        notifyListeners();
      }, onError: (Object e) => debugPrint('Firestore error: $e'));
    }
  }

  Future<void> _seedIfNeeded() async {
    try {
      final flag = _db.collection('meta').doc('seeded_v3');
      if ((await flag.get()).exists) return;
      var ts = DateTime.now().millisecondsSinceEpoch;
      final seed = <String, List<Rec>>{
        'rooms': [
          {'no': '101', 'type': 'Double', 'rent': '3500', 'total': '2', 'free': '1'},
          {'no': '102', 'type': 'Triple', 'rent': '3000', 'total': '3', 'free': '3'},
        ],
        'students': [
          {
            'sid': '2211221122',
            'name': 'Md Fahim Rahman Khan',
            'age': '21',
            'gender': 'Male',
            'phone': '01700000000',
            'address': 'Rampura, Dhaka',
            'guardian': 'Father',
            'dept': 'CSE',
            'semester': '6th',
            'room': '101',
          }
        ],
        'requests': [
          {
            'sid': '2024200000089',
            'name': 'Mayesha Mehjabin',
            'age': '21',
            'gender': 'Female',
            'phone': '01900000000',
            'address': 'Dhaka',
            'guardian': 'Mother',
            'dept': 'CSE',
            'semester': '6th',
            'status': 'Pending',
          }
        ],
        'payments': [
          {'student': '2211221122 - Md Fahim Rahman Khan', 'month': 'October 2026', 'amount': '3500', 'due': '0', 'status': 'Paid', 'method': 'bKash', 'date': '2026-10-05'},
          {'student': '2211221122 - Md Fahim Rahman Khan', 'month': 'November 2026', 'amount': '3500', 'due': '3500', 'status': 'Unpaid', 'method': 'Cash', 'date': ''},
        ],
        'food': [
          {'student': '2211221122 - Md Fahim Rahman Khan', 'date': today(), 'meal': 'Lunch', 'menu': 'Rice, chicken curry, dal', 'cost': '80', 'status': 'Unpaid', 'method': 'Cash'}
        ],
        'notices': [
          {'title': 'Welcome to SEU Hostel', 'date': today(), 'target': 'Everyone', 'pinned': 'Yes', 'expiry': '', 'body': 'Gate closes at 10:00 PM sharp every night. Contact the warden for late entry.'}
        ],
        'staff': [
          {'sid': 'S01', 'name': 'Karim', 'position': 'Cook', 'phone': '01800000000', 'salary': '15000', 'days': '24'}
        ],
      };
      final batch = _db.batch();
      seed.forEach((col, rows) {
        for (var i = 0; i < rows.length; i++) {
          batch.set(_db.collection(col).doc('seed_v3_$i'), {...rows[i], 'ts': '${ts++}'});
        }
      });
      batch.set(_db.collection('passwords').doc('2211221122'), {'p': '123456'});
      batch.set(_db.collection('passwords').doc('2024200000089'), {'p': '123456'});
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

  void _create(Module m, Rec r) {
    r['_id'] = _db.collection(m.id).doc().id;
    r['ts'] = '${DateTime.now().millisecondsSinceEpoch}';
    m.rows.insert(0, r);
    _save(m, r);
  }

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

  bool matchesStudent(String? fieldVal, Rec student) {
    if (fieldVal == null || fieldVal.isEmpty) return false;
    final f = fieldVal.trim().toLowerCase();
    final sid = (student['sid'] ?? '').trim().toLowerCase();
    final name = (student['name'] ?? '').trim().toLowerCase();
    return f == sid || f == name || f.startsWith('$sid -') || f.contains(sid);
  }

  List<String> get registeredStudentLabels =>
      mods['students']!.rows.map((s) => '${s['sid']} - ${s['name']}').toList();

  List<String> get allPersonLabels => [
        ...mods['students']!.rows.map((s) => '${s['sid']} - ${s['name']} (Student)'),
        ...mods['staff']!.rows.map((s) => '${s['sid']} - ${s['name']} (Staff/Security)'),
      ];

  static const _netError = 'Cannot reach the server. Check your internet connection.';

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
      if (!pwSnap.exists || pwSnap.data()?['p'] != p) {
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

  Future<String> getStudentPassword(String sid) async {
    try {
      final d = await _db.collection('passwords').doc(_pid(sid)).get();
      return d.data()?['p']?.toString() ?? sid;
    } catch (_) {
      return 'Unavailable';
    }
  }

  Future<void> setStudentPassword(String sid, String newPass) async {
    await _db.collection('passwords').doc(_pid(sid)).set({'p': newPass.trim()});
  }

  Future<String?> register(Rec r, String password) async {
    final id = r['sid']!.trim();
    if (id.isEmpty) return 'Student ID is required';
    if (users.containsKey(id)) return 'This ID is reserved';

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
      await _db.collection('passwords').doc(_pid(id)).set({'p': password});
      _create(mods['requests']!, {...r, 'status': 'Pending'});
      notifyListeners();
      return null;
    } catch (_) {
      return _netError;
    }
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
      for (final k in ['sid', 'name', 'age', 'gender', 'phone', 'address', 'guardian', 'dept', 'semester'])
        k: req[k] ?? '',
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

  List<Rec> studentsInRoom(String roomNo) =>
      mods['students']!.rows.where((s) => (s['room'] ?? '').trim() == roomNo.trim()).toList();

  String? updateStudentRoom(Rec student, String newRoom) {
    final oldRoom = (student['room'] ?? '').trim();
    newRoom = newRoom.trim();
    if (oldRoom == newRoom) return null;

    if (newRoom.isNotEmpty) {
      final target = _room(newRoom);
      if (target == null) return 'Room $newRoom not found';
      if (n(target['free']) <= 0) return 'Room $newRoom is full';
      target['free'] = '${n(target['free']) - 1}';
      _save(mods['rooms']!, target);
    }
    if (oldRoom.isNotEmpty) {
      final prev = _room(oldRoom);
      if (prev != null) {
        prev['free'] = '${n(prev['free']) + 1}';
        _save(mods['rooms']!, prev);
      }
    }
    student['room'] = newRoom;
    _save(mods['students']!, student);
    notifyListeners();
    return null;
  }

  int generateMonthlyBills(String monthLabel) {
    int created = 0;
    for (final stu in mods['students']!.rows) {
      final roomNo = (stu['room'] ?? '').trim();
      if (roomNo.isEmpty) continue;
      final rm = _room(roomNo);
      final rent = n(rm?['rent']);
      if (rent <= 0) continue;

      final label = '${stu['sid']} - ${stu['name']}';
      final alreadyBilled = mods['payments']!.rows.any(
            (p) => matchesStudent(p['student'], stu) && (p['month'] ?? '').toLowerCase() == monthLabel.toLowerCase(),
          );
      if (!alreadyBilled) {
        _create(mods['payments']!, {
          'student': label,
          'month': monthLabel,
          'amount': '$rent',
          'due': '$rent',
          'status': 'Unpaid',
          'method': 'Cash',
          'date': '',
        });
        created++;
      }
    }
    if (created > 0) notifyListeners();
    return created;
  }

  String? add(Module m, Rec r) {
    if (m.id == 'rooms') {
      final no = (r['no'] ?? '').trim();
      if (no.isEmpty) return 'Room number is required';
      if (_room(no) != null) return 'Room $no already exists';
      final tot = n(r['total']);
      if (tot <= 0) return 'Total seats must be at least 1';
      if ((r['free'] ?? '').trim().isEmpty) {
        r['free'] = '$tot';
      }
    }
    if (m.id == 'visitors') {
      r['status'] = (r['exit'] ?? '').trim().isEmpty ? 'Inside' : 'Visited';
    }
    if (m.id == 'students') {
      final sid = r['sid']!.trim();
      if (sid.isEmpty) return 'Student ID is required';
      if (mods['students']!.rows.any((s) => s['sid'] == sid)) {
        return 'Student ID $sid already exists';
      }
      if (r['room']!.isNotEmpty) {
        final room = _room(r['room']!);
        if (room == null) return 'Room ${r['room']} not found';
        if (n(room['free']) <= 0) return 'Room ${r['room']} is full';
        room['free'] = '${n(room['free']) - 1}';
        _save(mods['rooms']!, room);
      }
      _defaultPassword(sid);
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

  /// Role-filtered notifications:
  /// - Guard: Visitors/Security + Notices (No payment notifications)
  /// - Warden: Food/Meals + Notices (No payment notifications)
  /// - Student: Notices + Personal Payments + Personal Meals
  /// - Admin: Notices + Payments
  List<Rec> get notifications {
    final list = <Rec>[];
    if (role == 'guard') {
      for (final v in mods['visitors']!.rows.take(15)) {
        final visited = (v['status'] == 'Visited' || (v['exit'] ?? '').isNotEmpty);
        list.add({
          'type': 'Security',
          'title': '${v['name']} (${visited ? 'Visited ✓' : 'Inside'})',
          'body': 'Visiting ${v['visiting']} • Entry: ${v['entry']}${visited ? ' • Exit: ${v['exit']}' : ''}',
          'date': v['date'] ?? today(),
        });
      }
      for (final nItem in mods['notices']!.rows) {
        if (nItem['target'] != 'Students') {
          list.add({
            'type': 'Notice',
            'title': nItem['title'] ?? 'Notice',
            'body': nItem['body'] ?? '',
            'date': nItem['date'] ?? '',
          });
        }
      }
    } else if (role == 'warden') {
      for (final fItem in mods['food']!.rows.take(15)) {
        list.add({
          'type': 'Food',
          'title': '${fItem['meal']}: ${fItem['menu']} (${fItem['status']})',
          'body': 'Student: ${fItem['student']} • Cost: ৳${fItem['cost']}',
          'date': fItem['date'] ?? today(),
        });
      }
      for (final nItem in mods['notices']!.rows) {
        if (nItem['target'] != 'Students') {
          list.add({
            'type': 'Notice',
            'title': nItem['title'] ?? 'Notice',
            'body': nItem['body'] ?? '',
            'date': nItem['date'] ?? '',
          });
        }
      }
    } else if (role == 'student' && me != null) {
      for (final nItem in mods['notices']!.rows) {
        if (nItem['target'] != 'Staff') {
          list.add({
            'type': 'Notice',
            'title': nItem['title'] ?? 'Notice',
            'body': nItem['body'] ?? '',
            'date': nItem['date'] ?? '',
          });
        }
      }
      for (final fItem in mods['food']!.rows) {
        if (matchesStudent(fItem['student'], me!)) {
          list.add({
            'type': 'Food',
            'title': '${fItem['meal']} — ৳${fItem['cost']} (${fItem['status']})',
            'body': 'Items: ${fItem['menu']}',
            'date': fItem['date'] ?? today(),
          });
        }
      }
      for (final pItem in mods['payments']!.rows) {
        if (matchesStudent(pItem['student'], me!)) {
          list.add({
            'type': pItem['status'] == 'Paid' ? 'Payment Receipt' : 'Payment Due',
            'title': '${pItem['month']} — ৳${pItem['amount']} (${pItem['status']})',
            'body': pItem['status'] == 'Paid'
                ? 'Paid via ${pItem['method']} on ${pItem['date']}'
                : 'Due amount: ৳${pItem['due']}',
            'date': pItem['date']!.isEmpty ? today() : pItem['date']!,
          });
        }
      }
    } else {
      for (final nItem in mods['notices']!.rows) {
        list.add({
          'type': 'Notice',
          'title': nItem['title'] ?? 'Notice',
          'body': nItem['body'] ?? '',
          'date': nItem['date'] ?? '',
        });
      }
      for (final pItem in mods['payments']!.rows.take(15)) {
        list.add({
          'type': 'Payment',
          'title': '${pItem['student']} • ${pItem['month']}',
          'body': 'Amount: ৳${pItem['amount']} • Status: ${pItem['status']}',
          'date': pItem['date']!.isEmpty ? today() : pItem['date']!,
        });
      }
    }
    return list;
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
