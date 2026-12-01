import '../../content/privacy_policy_v1.dart';
import '../demo_clock.dart';
import '../demo_identity.dart';
import '../demo_types.dart';

/// Demo data: the City's public content (lib/demo/README.md).
///
/// Events (and the resident's registrations and reminders), Balita (with
/// likes and comments kept in memory), banners, site content, the
/// directory, hotlines, barangays, Sakuna alerts and evacuation centres.
/// SYNTHETIC: every date is relative to today ([DemoClock]); no real
/// official is named; every local phone number is fake and says so; 911 is
/// the real national emergency number. Each payload is in the shape the
/// app's own parser reads (named beside each handler).
DemoReply? handleContentDemo(DemoRequest r) =>
    _events(r) ?? _balita(r) ?? _siteContent(r) ?? _directory(r) ?? _sakuna(r) ?? _banners(r);

// ============================================================== shared

DemoReply _notFound() => const DemoReply.error(
  404,
  code: 'NOT_FOUND',
  en: 'Not found in the demo.',
  fil: 'Hindi ito makita sa demo.',
);

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "Dec 5" for [days] from today, for text written into a post.
String _md(int days) {
  final d = DemoClock.day(days);
  return '${_months[d.month - 1]} ${d.day}';
}

/// "08:00".
String _hm(int hour, [int minute = 0]) => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// "8:00 AM".
String _clock(int hour, [int minute = 0]) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:${minute.toString().padLeft(2, '0')} ${hour < 12 ? 'AM' : 'PM'}';
}

int? _int(String? v) => v == null ? null : int.tryParse(v);

// ============================================================== events
//
// GET /events (?upcoming=1, ?from, ?to)     EventItem.fromApi
// GET /events/{key}                         EventItem.fromApi / EventRegistrationService.summary
// GET /citizen/event-registrations          EventRegistration.fromApi
// POST|DELETE /citizen/events/{key}/registration
// GET /citizen/event-reminders              a list of event keys (EventDetailBody)
// POST|DELETE /citizen/events/{key}/reminder

class _Event {
  const _Event({
    required this.key,
    required this.title,
    required this.days,
    required this.start,
    required this.end,
    required this.venue,
    required this.category,
    required this.description,
    this.image,
    this.barangay,
    this.balitaPostId,
    this.capacity,
    this.registered = -1,
  });

  final String key;
  final String title;

  /// Days from today (negative: past).
  final int days;

  /// [hour, minute].
  final List<int> start;
  final List<int> end;
  final String venue;
  final String category;
  final String description;
  final String? image;
  final String? barangay;
  final int? balitaPostId;

  /// Places; null for no limit.
  final int? capacity;

  /// Others registered (the demo resident not counted); -1 when the event
  /// takes no registrations.
  final int registered;

  bool get takesRegistrations => registered >= 0;

  String get startsAt => DemoClock.iso(days, hour: start[0], minute: start[1]);
  String get endsAt => DemoClock.iso(days, hour: end[0], minute: end[1]);
  DateTime get endTime => DemoClock.day(days).add(Duration(hours: end[0], minutes: end[1]));
}

const _medicalMission = 'evt-medical-dental-mission';
const _treePlanting = 'evt-tree-planting';
const _jobFair = 'evt-livelihood-job-fair';

final _eventList = <_Event>[
  const _Event(
    key: _treePlanting,
    title: 'Tree Planting Activity',
    days: -40,
    start: [6, 0],
    end: [10, 0],
    venue: 'Mangrove area, Barangay Calongay',
    category: 'Community',
    description:
        'Residents, students and City volunteers planted mangrove propagules along the coast to protect the '
        'shoreline from storm surges. Participants receive an e-certificate of participation.',
    capacity: 60,
    registered: 51,
  ),
  const _Event(
    key: 'evt-barangay-assembly-dao',
    title: 'Barangay Assembly Day',
    days: -20,
    start: [9, 0],
    end: [12, 0],
    venue: 'Barangay Hall, Dao',
    category: 'Governance',
    barangay: DemoIdentity.barangay,
    description:
        "The semestral barangay assembly: the Punong Barangay's report on projects and the barangay budget, "
        'followed by an open forum for residents.',
  ),
  const _Event(
    key: _medicalMission,
    title: 'Libreng Medical at Dental Mission',
    days: 4,
    start: [8, 0],
    end: [15, 0],
    venue: 'Rural Health Unit, Poblacion',
    category: 'Health',
    image: 'assets/images/Event 1.png',
    balitaPostId: 103,
    description:
        'Free check-ups, blood pressure and blood sugar screening, tooth extraction and basic medicines for '
        'residents of every barangay. Registering helps the City Health Office prepare enough medicines.',
    capacity: 150,
    registered: 86,
  ),
  const _Event(
    key: 'evt-coastal-cleanup',
    title: 'Coastal Clean-up Drive',
    days: 6,
    start: [6, 0],
    end: [9, 0],
    venue: 'Pilar Port, Poblacion',
    category: 'Community',
    image: 'assets/images/Eventt 1.2.png',
    description:
        'Join the City DRRM Office and volunteers in clearing plastic and debris along the port and the '
        'shoreline. Gloves and sacks are provided; wear closed shoes and bring your own water bottle.',
    capacity: 80,
    registered: 34,
  ),
  const _Event(
    key: 'evt-paskuhan-tree-lighting',
    title: 'Paskuhan sa Pilar: Christmas Tree Lighting',
    days: 11,
    start: [18, 0],
    end: [21, 0],
    venue: 'Pilar Town Plaza',
    category: 'Community',
    image: 'assets/images/Event 1.3.png',
    description:
        "The lighting of the City's Christmas tree, with performances by schools and barangays and food stalls "
        'by local vendors. Open to everyone; no registration needed.',
  ),
  const _Event(
    key: 'evt-mayors-cup-finals',
    title: "Mayor's Cup Basketball Finals",
    days: 18,
    start: [16, 0],
    end: [20, 0],
    venue: 'Pilar Sports Complex',
    category: 'Sports',
    image: 'assets/images/Event 2.jpg',
    description:
        "The championship game of this year's inter-barangay basketball league, with the awarding of the "
        "season's winners after the final buzzer. Free admission.",
  ),
  const _Event(
    key: _jobFair,
    title: 'Livelihood and Job Fair',
    days: 25,
    start: [8, 0],
    end: [17, 0],
    venue: 'Pilar City Hall Grounds',
    category: 'Livelihood',
    image: 'assets/images/Event 3.png',
    balitaPostId: 107,
    description:
        'Employers, government agencies and the PESO meet job seekers in one place, with on-the-spot interviews '
        'and livelihood program sign-ups. Bring copies of your résumé and a valid ID.',
    registered: 212,
  ),
];

_Event? _event(String key) {
  for (final e in _eventList) {
    if (e.key == key) return e;
  }
  return null;
}

/// The demo resident's registrations, by event key (cancelled ones kept, as
/// the server keeps them).
final Map<String, Map<String, dynamic>> _registrations = {
  _medicalMission: {
    'event_key': _medicalMission,
    'code': 'PLR7K2QD',
    'registered_at': DemoClock.iso(-1, hour: 19, minute: 12),
    'cancelled_at': null,
    'attended': null,
    'certificate': null,
  },
  _treePlanting: {
    'event_key': _treePlanting,
    'code': 'TRE4M9XA',
    'registered_at': DemoClock.iso(-45, hour: 10, minute: 5),
    'cancelled_at': null,
    'attended': true,
    'certificate': _treePlantingCertificate(),
  },
};

/// The events the resident asked to be reminded of.
final Set<String> _reminders = {_medicalMission};

Map<String, dynamic> _treePlantingCertificate() {
  final year = DemoClock.day(-40).year;
  final control = 'EVT-$year-900001';
  final event = _event(_treePlanting)!;
  return {
    'control_number': control,
    'verify_url': 'https://demo.pilar.invalid/verify/$control',
    'title': 'Certificate of Participation',
    'issued_on': DemoClock.ymd(-38),
    'holder_names': [DemoIdentity.fullName],
    'event': {'title': event.title, 'date': DemoClock.ymd(event.days), 'venue': event.venue},
    'document': {
      'control_number': control,
      'serial': 'DEMO-TREE-0001',
      'issued_on': DemoClock.ymd(-38),
      'field_values': {
        'cert_title': 'Certificate of Participation',
        'cert_subtitle': event.title,
        'applicant': DemoIdentity.fullName,
        'event_date': DemoClock.ymd(event.days),
        'venue': event.venue,
      },
    },
  };
}

bool _activeRegistration(String key) {
  final row = _registrations[key];
  return row != null && row['cancelled_at'] == null;
}

Map<String, dynamic>? _registrationBlock(_Event e) {
  if (!e.takesRegistrations) return null;
  final count = e.registered + (_activeRegistration(e.key) ? 1 : 0);
  final full = e.capacity != null && count >= e.capacity!;
  final past = !DemoClock.now.isBefore(e.endTime);
  return {
    'enabled': true,
    'open': !full && !past,
    'capacity': e.capacity,
    // Closes when the event starts (the server's default).
    'closes_at': null,
    'count': count,
    'full': full,
  };
}

Map<String, dynamic> _eventRow(_Event e) => {
  'key': e.key,
  'title': e.title,
  'name': e.title,
  'date': DemoClock.ymd(e.days),
  'time': _clock(e.start[0], e.start[1]),
  'start_time': _hm(e.start[0], e.start[1]),
  'end_time': _hm(e.end[0], e.end[1]),
  'starts_at': e.startsAt,
  'ends_at': e.endsAt,
  'timezone': 'Asia/Manila',
  'venue': e.venue,
  'barangay': e.barangay,
  'category': e.category,
  'recurrence': null,
  'description': e.description,
  'image_asset': e.image,
  'image_url': null,
  'balita_post_id': e.balitaPostId,
  'registration': _registrationBlock(e),
};

DemoReply? _events(DemoRequest r) {
  if (r.path == '/events' && r.isGet) {
    final now = DemoClock.now;
    final upcoming = r.query['upcoming'] == '1' || r.query['upcoming'] == 'true';
    final from = r.query['from'];
    final to = r.query['to'];
    final rows = [
      for (final e in _eventList)
        if ((!upcoming || now.isBefore(e.endTime)) &&
            (from == null || DemoClock.ymd(e.days).compareTo(from) >= 0) &&
            (to == null || DemoClock.ymd(e.days).compareTo(to) <= 0))
          _eventRow(e),
    ];
    return DemoReply(rows, meta: {'page': 1, 'last_page': 1, 'per_page': rows.length, 'total': rows.length});
  }
  if (r.matches('/events/*') && r.isGet) {
    final e = _event(r.segments[1]);
    return e == null ? _notFound() : DemoReply(_eventRow(e));
  }
  if (r.path == '/citizen/event-registrations' && r.isGet) {
    final rows = [for (final row in _registrations.values) Map<String, dynamic>.of(row)];
    return DemoReply(rows, meta: {'page': 1, 'last_page': 1, 'per_page': rows.length, 'total': rows.length});
  }
  if (r.path == '/citizen/event-reminders' && r.isGet) {
    return DemoReply([..._reminders]);
  }
  if (r.matches('/citizen/events/*/registration')) return _registration(r, r.segments[2]);
  if (r.matches('/citizen/events/*/reminder')) {
    final key = r.segments[2];
    if (_event(key) == null) return _notFound();
    if (r.method == 'POST') {
      _reminders.add(key);
      return DemoReply({'event_key': key, 'reminder': true});
    }
    if (r.method == 'DELETE') {
      _reminders.remove(key);
      return DemoReply({'event_key': key, 'reminder': false});
    }
  }
  return null;
}

DemoReply? _registration(DemoRequest r, String key) {
  final e = _event(key);
  if (e == null) return _notFound();
  if (r.method == 'POST') {
    final block = _registrationBlock(e);
    if (_activeRegistration(key)) return DemoReply(Map<String, dynamic>.of(_registrations[key]!));
    if (block == null || block['open'] != true) {
      if (block != null && block['full'] == true) {
        return const DemoReply.error(
          409,
          code: 'EVENT_FULL',
          en: 'Every place for this event is taken.',
          fil: 'Puno na ang lahat ng puwesto para sa kaganapang ito.',
        );
      }
      return const DemoReply.error(
        422,
        code: 'REGISTRATION_CLOSED',
        en: 'Registration for this event is closed.',
        fil: 'Sarado na ang pagpaparehistro para sa kaganapang ito.',
      );
    }
    // A cancelled registration is reused, code and all.
    final row = _registrations[key] ??
        {
          'event_key': key,
          'code': _codeFor(key),
          'attended': null,
          'certificate': null,
        };
    row['registered_at'] = DemoClock.minutesAgo(0);
    row['cancelled_at'] = null;
    _registrations[key] = row;
    // Registering turns the day-before reminder on, as on the server.
    _reminders.add(key);
    return DemoReply(Map<String, dynamic>.of(row));
  }
  if (r.method == 'DELETE') {
    final row = _registrations[key];
    if (row != null) row['cancelled_at'] = DemoClock.minutesAgo(0);
    return DemoReply({'event_key': key, 'cancelled': true});
  }
  return null;
}

/// Eight characters from the server's alphabet (A-Z and 2-9), the same for
/// an event every time.
String _codeFor(String key) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  var h = 7;
  final out = StringBuffer();
  for (var i = 0; i < 8; i++) {
    for (final c in key.codeUnits) {
      h = (h * 31 + c + i) & 0x7fffffff;
    }
    out.write(alphabet[h % alphabet.length]);
  }
  return out.toString();
}

// ============================================================== balita
//
// GET /announcements (?page, ?per_page)                Announcement.fromAnnouncementApi
// GET /announcements/{id}                              Announcement.fromAnnouncementApi
// POST /citizen/announcements/{id}/like                {liked, likes} (BalitaService.toggleLike)
// GET|POST /citizen/announcements/{id}/comments        PostComment.fromApi
// DELETE /citizen/announcements/{id}/comments/{cid}

class _Post {
  _Post({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.publishedAt,
    required this.likes,
    this.author = 'City Government of Pilar',
    this.barangay,
    this.eventKey,
    this.likedByMe = false,
    this.shares = 0,
    List<Map<String, dynamic>> comments = const [],
  }) : comments = [...comments];

  final int id;
  final String title;
  final String body;
  final String category;
  final String publishedAt;
  final String author;
  final String? barangay;
  final String? eventKey;
  final int shares;
  int likes;
  bool likedByMe;
  final List<Map<String, dynamic>> comments;
}

int _nextCommentId = 5001;

Map<String, dynamic> _comment(String author, String body, String at, {bool mine = false}) => {
  'id': _nextCommentId++,
  'author': author,
  'body': body,
  'mine': mine,
  'created_at': at,
};

/// Built on first use, so "2 hours ago" is counted from when the demo
/// started.
final List<_Post> _posts = [
  _Post(
    id: 102,
    title: 'Rainfall advisory: light to moderate rains expected',
    author: 'City DRRM Office',
    category: 'Advisory',
    publishedAt: DemoClock.minutesAgo(110),
    likes: 41,
    likedByMe: true,
    shares: 18,
    body:
        'Light to moderate rains are expected over Pilar in the next 24 to 36 hours. No evacuation is needed. '
        'Keep drainage canals clear, secure loose items outside your home, and follow updates in the Emergency '
        'tab. Fisherfolk with small boats are advised to check sea conditions before going out.',
    comments: [
      _comment('Nestor V.', 'Salamat sa abiso. Ingat po ang lahat.', DemoClock.minutesAgo(80)),
    ],
  ),
  _Post(
    id: 103,
    title: 'Libreng Medical at Dental Mission',
    category: 'Health',
    eventKey: _medicalMission,
    publishedAt: DemoClock.iso(-1, hour: 15, minute: 30),
    likes: 128,
    shares: 46,
    body:
        'The City Health Office, with volunteer doctors and dentists, holds a free medical and dental mission at '
        'the Rural Health Unit on ${_md(4)}. Register in the Events tab so we can prepare enough medicines. '
        'Senior citizens, persons with disability and pregnant women are served first.',
    comments: [
      _comment('Ana R.', 'Kasama po ba ang bunot ng ngipin para sa mga bata?', DemoClock.iso(-1, hour: 16, minute: 4)),
      _comment(
        DemoIdentity.fullName,
        'Nakapag-register na po ako sa Events tab. Salamat sa City Health Office!',
        DemoClock.iso(-1, hour: 19, minute: 15),
        mine: true,
      ),
      _comment('Liza P.', 'Pwede po bang isama ang lola ko kahit hindi naka-register?', DemoClock.iso(0, hour: 7, minute: 42)),
    ],
  ),
  _Post(
    id: 104,
    title: 'Road repair on the Dao barangay road',
    author: 'City Engineering Office',
    category: 'Public Service',
    barangay: DemoIdentity.barangay,
    publishedAt: DemoClock.iso(-2, hour: 8, minute: 30),
    likes: 23,
    shares: 5,
    body:
        'Concreting of a section of the barangay road near the Dao Elementary School runs from ${_md(1)} to '
        '${_md(14)}. One lane stays open; expect short delays between 7:00 AM and 5:00 PM. Please slow down and '
        'follow the flaggers.',
    comments: [
      _comment('Carlo M.', 'Salamat po! Matagal na naming hinihintay ito.', DemoClock.iso(-2, hour: 9, minute: 10)),
      _comment('Nena V.', 'Sana po may ilaw din sa gabi sa bahaging iyon.', DemoClock.iso(-2, hour: 12, minute: 48)),
    ],
  ),
  _Post(
    id: 101,
    title: 'City Hall office hours on holidays',
    category: 'Public Service',
    publishedAt: DemoClock.iso(-3, hour: 10),
    likes: 64,
    shares: 12,
    body:
        'City Hall offices close on regular holidays and on special non-working days. On those days you can still '
        'file Dokyu and Tulong requests in this app; they are processed on the next working day. The DRRM Office '
        'and the Rural Health Unit keep their emergency services open around the clock.',
    comments: [
      _comment('Joy D.', 'Malaking tulong po ang app para sa amin na nasa malayong barangay.', DemoClock.iso(-3, hour: 11, minute: 2)),
    ],
  ),
  _Post(
    id: 107,
    title: 'Livelihood and Job Fair at City Hall',
    author: 'Public Employment Service Office',
    category: 'Livelihood',
    eventKey: _jobFair,
    publishedAt: DemoClock.iso(-4, hour: 14),
    likes: 94,
    shares: 37,
    body:
        'Looking for work? Employers and government agencies will hold on-the-spot interviews at the City Hall '
        'grounds on ${_md(25)}. Bring copies of your résumé and a valid ID. Livelihood program sign-ups are open '
        'at the same venue.',
    comments: [
      _comment('Mark A.', 'May mga trabaho po ba para sa fresh graduates?', DemoClock.iso(-4, hour: 15, minute: 20)),
      _comment('Grace L.', 'Salamat sa pagkakataon!', DemoClock.iso(-3, hour: 8, minute: 5)),
    ],
  ),
  _Post(
    id: 105,
    title: 'City scholarship applications are open',
    category: 'Community',
    publishedAt: DemoClock.iso(-5, hour: 9),
    likes: 187,
    shares: 59,
    body:
        "The City Scholarship Program is accepting applications from incoming and current college students who "
        "live in Pilar. Get the form at the Mayor's Office or your barangay hall and submit it by ${_md(20)}. "
        'Bring your certificate of enrollment or acceptance, your latest grades and a barangay certificate of '
        'residency.',
    comments: [
      _comment('Pia S.', 'Pwede po ba ang mga nasa senior high pa lang?', DemoClock.iso(-5, hour: 10, minute: 30)),
      _comment('Ben C.', 'Salamat po sa City!', DemoClock.iso(-4, hour: 18, minute: 12)),
    ],
  ),
  _Post(
    id: 106,
    title: 'Reminder: business permit renewal and real property tax',
    author: "City Treasurer's Office",
    category: 'Governance',
    publishedAt: DemoClock.iso(-7, hour: 9, minute: 15),
    likes: 35,
    shares: 9,
    body:
        "Business permit renewals and real property tax payments for the coming year are accepted at the "
        "Treasurer's Office and the BPLO, 8:00 AM to 5:00 PM on working days. Pay early to avoid the January "
        "queue, and bring last year's permit or official receipt.",
    comments: [
      _comment('Rose B.', 'Pwede na po bang magbayad online?', DemoClock.iso(-6, hour: 13, minute: 40)),
    ],
  ),
];

_Post? _post(int? id) {
  for (final p in _posts) {
    if (p.id == id) return p;
  }
  return null;
}

Map<String, dynamic> _postRow(_Post p) {
  final e = p.eventKey == null ? null : _event(p.eventKey!);
  return {
    'id': p.id,
    'title': p.title,
    'body': p.body,
    'author': p.author,
    'barangay': p.barangay,
    'category': p.category,
    'image_url': null,
    'media': const <Object>[],
    'event': e == null
        ? null
        : {
            'key': e.key,
            'date': DemoClock.ymd(e.days),
            'time': '${_clock(e.start[0], e.start[1])} – ${_clock(e.end[0], e.end[1])}',
            'venue': e.venue,
          },
    'published_at': p.publishedAt,
    'created_at': p.publishedAt,
    'likes': p.likes,
    'liked_by_me': p.likedByMe,
    'comments_count': p.comments.length,
    'shares': p.shares,
  };
}

DemoReply? _balita(DemoRequest r) {
  if (r.path == '/announcements' && r.isGet) {
    final sorted = [..._posts]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    final perPage = (_int(r.query['per_page']) ?? 20).clamp(1, 100);
    final page = (_int(r.query['page']) ?? 1).clamp(1, 1000);
    final last = sorted.isEmpty ? 1 : (sorted.length + perPage - 1) ~/ perPage;
    final rows = sorted.skip((page - 1) * perPage).take(perPage).map(_postRow).toList();
    return DemoReply(rows, meta: {'page': page, 'last_page': last, 'per_page': perPage, 'total': sorted.length});
  }
  if (r.matches('/announcements/*') && r.isGet) {
    final p = _post(_int(r.segments[1]));
    return p == null ? _notFound() : DemoReply(_postRow(p));
  }
  final s = r.segments;
  if (s.length < 4 || s[0] != 'citizen' || s[1] != 'announcements') return null;
  final p = _post(_int(s[2]));
  if (p == null) return _notFound();

  if (s.length == 4 && s[3] == 'like' && r.method == 'POST') {
    p.likedByMe = !p.likedByMe;
    p.likes += p.likedByMe ? 1 : -1;
    if (p.likes < 0) p.likes = 0;
    return DemoReply({'liked': p.likedByMe, 'likes': p.likes});
  }
  if (s.length == 4 && s[3] == 'comments') {
    if (r.isGet) {
      final rows = [for (final c in p.comments) Map<String, dynamic>.of(c)];
      return DemoReply(rows, meta: {'page': 1, 'last_page': 1, 'per_page': 50, 'total': rows.length});
    }
    if (r.method == 'POST') {
      final body = (r.body?['body'] ?? '').toString().trim();
      if (body.isEmpty) {
        return const DemoReply.error(
          422,
          code: 'VALIDATION_ERROR',
          en: 'Write a comment first.',
          fil: 'Sumulat muna ng komento.',
        );
      }
      final c = _comment(DemoIdentity.fullName, body, DemoClock.minutesAgo(0), mine: true);
      p.comments.add(c);
      return DemoReply(Map<String, dynamic>.of(c));
    }
  }
  if (s.length == 5 && s[3] == 'comments' && r.method == 'DELETE') {
    final id = _int(s[4]);
    final i = p.comments.indexWhere((c) => c['id'] == id);
    if (i < 0) return _notFound();
    if (p.comments[i]['mine'] != true) {
      return const DemoReply.error(
        403,
        code: 'FORBIDDEN',
        en: 'You can delete only your own comments.',
        fil: 'Ang sarili mo lamang na komento ang maaari mong burahin.',
      );
    }
    p.comments.removeAt(i);
    return const DemoReply({'deleted': true});
  }
  return null;
}

// ============================================================== banners
//
// GET /banners    LiveBanner.fromApi (theme names from LiveBanner.colors,
//                 routes from LiveBanner.action)

DemoReply? _banners(DemoRequest r) {
  if (r.path != '/banners' || !r.isGet) return null;
  return const DemoReply([
    {
      'id': 1,
      'title': 'Libreng Medical at Dental Mission',
      'subtitle': 'Free check-ups and dental care at the Rural Health Unit. Register in Events.',
      'cta_label': 'See events',
      'cta_route': 'citizen.events',
      'theme': 'from-emerald-600 to-teal-800',
    },
    {
      'id': 2,
      'title': 'Request documents from home',
      'subtitle': 'Certificates and civil registry copies through Dokyu, tracked in the app.',
      'cta_label': 'Open Dokyu',
      'cta_route': 'citizen.document-requests',
      'theme': 'from-purple-600 to-navy-900',
    },
    {
      'id': 3,
      'title': 'Balita from the City',
      'subtitle': 'Advisories, programs and notices from the City of Pilar.',
      'cta_label': 'Read Balita',
      'cta_route': 'citizen.announcements',
      'theme': 'from-gold-500 to-orange-700',
    },
  ]);
}

// ============================================================== site content
//
// GET /site-content/privacy    PublishedDocument.fromJson: the City's
//                              published version 1, bundled in the app
// GET /site-content/terms      PublishedDocument.fromJson (demo text)
// GET /site-content/faqs       HelpFaq.fromJson rows under `sections`
// GET /site-content/tutorials  none published: an empty `sections`
// GET /site-content/support    SupportChannel.fromJson rows under `channels`

DemoReply? _siteContent(DemoRequest r) {
  if (!r.matches('/site-content/*') || !r.isGet) return null;
  return switch (r.segments[1]) {
    // The real published policy: the same text the app already ships, so a
    // copy saved from the demo is still the City's own.
    'privacy' => DemoReply(bundledPrivacyPolicy),
    'terms' => DemoReply(_terms()),
    'faqs' => const DemoReply({'sections': _faqs}),
    'tutorials' => const DemoReply({'sections': <Object>[]}),
    'support' => const DemoReply({
      'intro': 'DEMO: these are not real contact details.',
      'channels': [
        {
          'key': 'phone',
          'label': 'Call the ICT Office',
          'label_fil': 'Tawagan ang ICT Office',
          'value': '(056) 000 0199 (demo number)',
        },
        {'key': 'email', 'label': 'Email Support', 'label_fil': 'Mag-email sa Support', 'value': 'support@pilar-demo.invalid'},
      ],
      'office_hours': 'Monday to Friday, 8:00 AM to 5:00 PM',
      'office_hours_fil': 'Lunes hanggang Biyernes, 8:00 AM hanggang 5:00 PM',
    }),
    _ => _notFound(),
  };
}

Map<String, dynamic> _terms() => {
  'version': 1,
  'title': 'Terms and Conditions (demo text)',
  'effective_date': DemoClock.ymd(-60),
  'last_updated': DemoClock.iso(-60, hour: 9),
  'intro':
      'DEMO TEXT. This is placeholder text for the demo account, not the City of Pilar\'s published Terms and '
      'Conditions. Sign out of the demo to read the real ones.',
  'sections': [
    {
      'heading': '1. Using the app',
      'body': 'The app lets residents of Pilar request documents and assistance, follow City news and events, and '
          'reach emergency services. Use it only for your own requests or those you are authorised to make.',
    },
    {
      'heading': '2. Your account',
      'body': 'Keep your sign-in details private. The information you give must be true and complete; false '
          'information may lead to a request being refused.',
    },
    {
      'heading': '3. The demo account',
      'body': 'Everything shown while signed in to the demo is invented. Nothing you do in the demo is sent to the '
          'City or kept after the app closes.',
    },
  ],
};

const _faqs = [
  {
    'q': 'How do I request a document online?',
    'a': 'Open Dokyu, choose the document, fill in the form and attach the requirements. You can track the request '
        'in the app and are told when it is ready.',
    'q_fil': 'Paano humiling ng dokumento online?',
    'a_fil': 'Buksan ang Dokyu, piliin ang dokumento, punan ang form at ilakip ang mga kailangan. Masusubaybayan mo '
        'ang kahilingan sa app at sasabihan ka kapag handa na ito.',
    'category': 'Dokyu',
  },
  {
    'q': 'How do I register for an event?',
    'a': 'Open the event in the Events tab and tap Register. Show your registration code at the venue.',
    'q_fil': 'Paano magparehistro sa isang kaganapan?',
    'a_fil': 'Buksan ang kaganapan sa Events tab at pindutin ang Magparehistro. Ipakita ang iyong code sa lugar ng '
        'kaganapan.',
    'category': 'Events',
  },
  {
    'q': 'Where do I see emergency alerts and evacuation centers?',
    'a': 'In the Emergency tab: alerts for your barangay, hotlines and the evacuation centers on a map.',
    'q_fil': 'Saan makikita ang mga emergency alert at evacuation center?',
    'a_fil': 'Sa Emergency tab: ang mga alert para sa iyong barangay, mga hotline at ang mga evacuation center sa mapa.',
    'category': 'Sakuna',
  },
];

// ============================================================== directory
//
// GET /directory    DirectoryScreen._loadOffices (office, official_name,
//                   position, contact, email) and WhereToClaimCard, which
//                   matches `office` against a request's office name, so
//                   the names are the catalogue's own (office_logo.dart).
// GET /barangays    BarangayInfo.fromApi

const _demoPhone = '(demo)';

List<Map<String, dynamic>> _offices() {
  const rows = [
    ('Office of the Municipal Mayor', 'City Mayor', '0101'),
    ('Office of the Municipal Civil Registrar', 'Civil Registrar', '0102'),
    ('Municipal Social Welfare and Development Office', 'Social Welfare and Development Officer', '0103'),
    ('Municipal Health Office', 'City Health Officer', '0104'),
    ('Municipal Disaster Risk Reduction and Management Office', 'DRRM Officer', '0105'),
    ("Municipal Treasurer's Office", 'City Treasurer', '0106'),
    ('Business Permits and Licensing Office', 'Office Head', '0107'),
    ('Municipal Public Employment Service Office', 'PESO Manager', '0108'),
    ('Municipal Agriculture Office', 'City Agriculturist', '0109'),
    ("Municipal Assessor's Office", 'City Assessor', '0110'),
    ('Office for Senior Citizens Affairs', 'Office Head', '0111'),
    ('Persons with Disability Affairs Office', 'Office Head', '0112'),
    ('Municipal Planning & Development Office', 'Planning and Development Coordinator', '0113'),
  ];
  return [
    for (final (office, position, n) in rows)
      {
        'office': office,
        'official_name': null,
        'position': position,
        'contact': '(056) 000 $n $_demoPhone',
        'email': null,
        'address': 'Pilar City Hall, Poblacion',
        'hours': 'Mon–Fri, 8:00 AM – 5:00 PM',
      },
    for (final (office, contact, email, barangay) in _lineAgencies)
      {
        'office': office,
        'official_name': null,
        'position': 'National agency, local office',
        'contact': contact,
        'email': email,
        'address': 'Brgy. $barangay, Pilar, Sorsogon',
        'hours': null,
      },
  ];
}

/// The national agencies' local offices in Pilar, with their REAL numbers:
/// from lgu-pilarsor.ph/services ("Local Line Agencies"), read 2026-12-01 at
/// the owner's direction. That site is not on a .gov.ph domain; confirm each
/// number with the office before a release. Contact persons are left out (no
/// real person's name in the demo).
const _lineAgencies = [
  ('Department of the Interior and Local Government', '0930 108 3758', 'dilg5pilar@gmail.com', 'Banuyo (Pob.)'),
  ("Public Attorney's Office", '0920 530 1185', 'pao_pilar@yahoo.com', 'Banuyo (Pob.)'),
  ('Postal Corp.', '0912 153 4826', null, 'Banuyo (Pob.)'),
  ('Municipal Agrarian Reform Office', '0917 149 3826', 'maropilar.sor@gmail.com', 'Banuyo (Pob.)'),
  ('COMELEC Office', '0948 799 5791', 'oeo_comelec_pilarsorsogon@gmail.com', 'Banuyo (Pob.)'),
  ('Pilar Water District Office', '0946 292 8265', 'pilarwaterdistrict@yahoo.com', 'Marifosque (Pob.)'),
  ('Pilar MPP-PNP Maritime Group', '0998 970 7303', 'marpol_sorsogon@yahoo.com', 'Binanuahan (Pob.)'),
  ('Municipal Trial Court', '0919 335 2931', 'mtc2plrOOO@judiciary.gov.ph', 'Binanuahan (Pob.)'),
];

Map<String, dynamic> _dao() => {
  'name': DemoIdentity.barangay,
  'punong_barangay': 'Hon. Demo Captain',
  'barangay_secretary': 'Demo Secretary',
  'contact': '0917 000 0215 (demo number)',
  'seal_url': null,
  'officials': {'punong_barangay': 'Hon. Demo Captain', 'barangay_secretary': 'Demo Secretary'},
  'history': {
    'summary': 'DEMO PROFILE: a coastal barangay of Pilar whose families live mostly on fishing and farming.',
    'today':
        'Demo text. Barangay Dao is home to fishing families along the coast and farms further inland. Its barangay '
        'hall, elementary school and chapel sit near the main road.',
    'facts': [
      {'value': '7', 'label': 'Puroks (demo)'},
      {'value': '1', 'label': 'Elementary school'},
    ],
    'livelihood': {
      'items': ['Fishing', 'Rice and coconut farming', 'Small stores'],
      'note': 'Demo text.',
    },
    'landmarks': [
      {'name': 'Dao Barangay Hall', 'location': 'Along the main road'},
      {'name': 'Dao Elementary School', 'location': 'Near the barangay hall'},
      {'name': 'Barangay chapel', 'location': 'Purok 3'},
    ],
  },
  'officials_roster': [
    {'name': 'Hon. Demo Captain', 'position': 'Punong Barangay'},
    {'name': 'Hon. Demo Kagawad A', 'position': 'Barangay Kagawad', 'committee': 'Health and Sanitation'},
    {'name': 'Hon. Demo Kagawad B', 'position': 'Barangay Kagawad', 'committee': 'Peace and Order'},
    {'name': 'Hon. Demo Kagawad C', 'position': 'Barangay Kagawad', 'committee': 'Fisheries and Agriculture'},
    {'name': 'Hon. Demo Kagawad D', 'position': 'Barangay Kagawad', 'committee': 'Infrastructure'},
    {'name': 'Hon. Demo SK Chairperson', 'position': 'SK Chairperson', 'committee': 'Youth and Sports'},
    {'name': 'Demo Secretary', 'position': 'Barangay Secretary'},
    {'name': 'Demo Treasurer', 'position': 'Barangay Treasurer'},
  ],
};

DemoReply? _directory(DemoRequest r) {
  if (r.path == '/directory' && r.isGet) return DemoReply(_offices());
  if (r.path == '/barangays' && r.isGet) {
    return DemoReply([
      for (final name in DemoIdentity.barangays) name == DemoIdentity.barangay ? _dao() : {'name': name},
    ]);
  }
  return null;
}

// ============================================================== sakuna
//
// GET /hotlines         _loadHotlines (office, contact, position)
// GET /sakuna/centers   _loadEvacuationCenters (name, barangay, capacity,
//                       services, address, status, lat, lng)
// GET /alerts           PublicAlert.fromJson ({fil, en} title and body)

const _hotlines = [
  {'office': 'National Emergency Hotline', 'contact': '911', 'position': 'Police, fire and ambulance, nationwide'},
  {'office': 'City DRRM Office', 'contact': '(056) 000 0105 (demo number)', 'position': 'Rescue and evacuation, 24/7'},
  {'office': 'Pilar Police Station', 'contact': '(056) 000 0117 (demo number)', 'position': 'Desk officer'},
  {'office': 'Pilar Fire Station', 'contact': '(056) 000 0160 (demo number)', 'position': 'Fire and rescue'},
  {'office': 'Rural Health Unit Ambulance', 'contact': '0917 000 0104 (demo number)', 'position': 'Medical emergencies'},
  {'office': 'Coast Guard Sub-Station Pilar', 'contact': '0917 000 0120 (demo number)', 'position': 'Sea emergencies'},
  // Real (lgu-pilarsor.ph/services, 2026-12-01; see _lineAgencies).
  {'office': 'Pilar MPP-PNP Maritime Group', 'contact': '0998 970 7303', 'position': 'Police at sea'},
  {'office': 'City Hall Trunkline', 'contact': '(056) 000 0100 (demo number)', 'position': 'Office hours'},
];

/// Spread inland of the town centre (about 12.92 N, 123.67 E), away from
/// the coast to its west.
const _centers = [
  {
    'name': 'Pilar Central School Gymnasium',
    'barangay': 'Lourdes',
    'address': 'Near the town plaza',
    'capacity': 400,
    'services': ['Water', 'Restrooms', 'First aid', 'Kitchen'],
    'status': 'Archived',
    'lat': 12.9248,
    'lng': 123.6779,
  },
  {
    'name': 'Dao Elementary School',
    'barangay': DemoIdentity.barangay,
    'address': 'Main road, Purok 2',
    'capacity': 180,
    'services': ['Water', 'Restrooms'],
    'status': 'Archived',
    'lat': 12.9402,
    'lng': 123.6931,
  },
  {
    'name': 'Calongay Covered Court',
    'barangay': 'Calongay',
    'address': 'Beside the barangay hall',
    'capacity': 150,
    'services': ['Water', 'Restrooms'],
    'status': 'Archived',
    'lat': 12.9163,
    'lng': 123.7046,
  },
  {
    'name': 'Pilar National High School',
    'barangay': 'San Rafael',
    'address': 'Provincial road',
    'capacity': 350,
    'services': ['Water', 'Restrooms', 'First aid', 'Generator'],
    'status': 'Archived',
    'lat': 12.9321,
    'lng': 123.7108,
  },
  {
    'name': 'Banuyo Multi-Purpose Hall',
    'barangay': 'Banuyo (Pob.)',
    'address': 'Barangay center',
    'capacity': 120,
    'services': ['Water', 'Restrooms'],
    'status': 'Archived',
    'lat': 12.9563,
    'lng': 123.6884,
  },
];

DemoReply? _sakuna(DemoRequest r) {
  if (!r.isGet) return null;
  if (r.path == '/hotlines') return const DemoReply(_hotlines);
  if (r.path == '/sakuna/centers') {
    return DemoReply(_centers, meta: {'page': 1, 'last_page': 1, 'per_page': 100, 'total': _centers.length});
  }
  if (r.path == '/alerts') {
    // Municipality-wide, so it is in force for any barangay asked about.
    return DemoReply([
      {
        'ref': 'ALERT-DEMO-0001',
        'type': 'Rainfall',
        'level': 'Advisory',
        'title': {
          'en': 'Rainfall advisory: light to moderate rains',
          'fil': 'Abiso sa ulan: mahina hanggang katamtamang pag-ulan',
        },
        'body': {
          'en': 'Light to moderate rains are expected in the next 24 to 36 hours. No evacuation is needed; keep '
              'drainage clear and follow updates here.',
          'fil': 'Inaasahan ang mahina hanggang katamtamang pag-ulan sa susunod na 24 hanggang 36 na oras. Hindi '
              'kailangang lumikas; panatilihing malinis ang mga kanal at sundan ang mga abiso rito.',
        },
        'barangays': const <String>[],
        'published_at': DemoClock.minutesAgo(120),
        'expires_at': DemoClock.iso(1, hour: 18),
      },
    ]);
  }
  return null;
}
