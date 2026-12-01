import '../demo_backend.dart';
import '../demo_clock.dart';
import '../demo_identity.dart';
import '../demo_types.dart';

/// Demo data: the resident's own records and account (lib/demo/README.md).
///
/// Resident Profile, Digital ID and wallet, Papeles, office records, identity
/// verification, notifications, support tickets, data requests, incident
/// reports, the Sakuna household list and shelter/relief records, pop-ups,
/// devices and contact changes. Every payload is shaped for the app's own
/// parser (named beside each builder). SYNTHETIC: the demo resident and their
/// household only, dates relative to today, no images, no real numbers.
/// Writes last until the app closes.
DemoReply? handleRecordsDemo(DemoRequest r) {
  if (r.path == '/id-types' && r.isGet) return const DemoReply(_idTypeNames);
  final s = r.segments;
  if (s.length < 2 || s.first != 'citizen') return null;
  return switch (s[1]) {
    'resident-profile' => _residentProfileRoute(r),
    'digital-id' => r.isGet && s.length == 2 ? DemoReply(_card()) : null,
    'wallet' => _walletRoute(r),
    'papeles' => _papelesRoute(r),
    'records' => r.isGet && s.length == 2 ? DemoReply(_records(), meta: const {'pending': false}) : null,
    'verification' => _verificationRoute(r),
    'notifications' => _notificationsRoute(r),
    'support' => _supportRoute(r),
    'data-requests' => _dataRequestsRoute(r),
    'help' => r.path == '/citizen/help/feedback' && r.method == 'POST' ? const DemoReply(<String, Object>{}) : null,
    'incidents' => _incidentsRoute(r),
    'sakuna' => _sakunaRoute(r),
    'popups' => _popupsRoute(r),
    'devices' => s.length == 2 && (r.method == 'POST' || r.method == 'DELETE') ? const DemoReply(<String, Object>{}) : null,
    'profile' => _profileRoute(r),
    _ => null,
  };
}

// ---- Shared --------------------------------------------------------------

String get _yr => '${DemoClock.now.year}';

String _seq(int n, [int width = 5]) => n.toString().padLeft(width, '0');

/// The demo resident's household, as every record here names them.
const _spouseName = '${DemoIdentity.spouseFirstName} ${DemoIdentity.spouseLastName}';
const _childName = '${DemoIdentity.childFirstName} ${DemoIdentity.lastName}';
const _childDob = '2016-02-09';
const _spouseDob = '1992-09-21';

DemoReply _notFound(String what) => DemoReply.error(
  404,
  code: 'NOT_FOUND',
  en: 'This $what could not be found.',
  fil: 'Hindi mahanap ang $what na ito.',
);

// ---- Resident Profile: GET/PUT /citizen/resident-profile ------------------
// ResidentProfileService.sync/_adoptServerRecord/_applyServerStatus; options
// from ResidentProfileOptions.

final Map<String, dynamic> _profileView = {
  'individual': <String, dynamic>{
    'ref': 'RES-2026-900001',
    'verification': 'Verified',
    'sex': DemoIdentity.sex,
    'dob': DemoIdentity.birthdate,
    'civil_status': DemoIdentity.civilStatus,
    'sitio': DemoIdentity.purok,
    'contact': DemoIdentity.mobile,
    'occupation': DemoIdentity.occupation,
    'education': 'High School',
    'income_range': '₱10,000–₱14,999',
    'livelihood': null,
    'tags': ['Registered Voter'],
  },
  'household': <String, dynamic>{
    'ref': 'HH-2026-900001',
    'sitio': DemoIdentity.purok,
    'address': DemoIdentity.address,
    'dwelling_type': 'Semi-Concrete',
    'housing_tenure': 'Owned',
    'electricity': 'Grid-Connected (Meralco/Coop)',
    'water': 'Piped / Communal System',
    'toilet': 'Water-Sealed (Own Use)',
  },
  'family': <String, dynamic>{
    'surname': DemoIdentity.lastName,
    'members': [
      {
        'ref': 'RES-2026-900002',
        'name': _spouseName,
        'sex': 'Female',
        'dob': _spouseDob,
        'civil_status': 'Married',
        'relation': 'Spouse',
        'occupation': 'Sari-sari store owner',
        'livelihood': null,
        'education': 'College',
        'contact': null,
      },
      {
        'ref': 'RES-2026-900003',
        'name': _childName,
        'sex': 'Male',
        'dob': _childDob,
        'civil_status': 'Single',
        'relation': 'Son',
        'occupation': 'Student',
        'livelihood': null,
        'education': 'Elementary',
        'contact': null,
      },
    ],
  },
  'submitted_at': DemoClock.iso(-45, hour: 10),
  'review': null,
  'registry_match': null,
};

DemoReply? _residentProfileRoute(DemoRequest r) {
  if (r.segments.length != 2) return null;
  if (r.isGet) return DemoReply(_profileView);
  if (r.method != 'PUT') return null;
  // ResidentProfileService._payloadFor: personal / household / family. The
  // server keeps what it is sent and puts the record back with the barangay.
  final body = r.body ?? const <String, dynamic>{};
  final individual = _profileView['individual'] as Map<String, dynamic>;
  final personal = body['personal'];
  if (personal is Map<String, dynamic>) {
    for (final k in ['sex', 'dob', 'civil_status', 'sitio', 'contact', 'occupation', 'education', 'income_range', 'tags']) {
      if (personal.containsKey(k)) individual[k] = personal[k];
    }
  }
  final household = body['household'];
  if (household is Map<String, dynamic>) {
    (_profileView['household'] as Map<String, dynamic>).addAll(household);
  }
  final family = body['family'];
  if (family is Map<String, dynamic>) {
    final members = <Map<String, dynamic>>[];
    var next = 4;
    for (final m in (family['members'] as List?) ?? const []) {
      if (m is! Map<String, dynamic>) continue;
      members.add({...m, 'ref': m['ref'] ?? 'RES-2026-9000${next++}'});
    }
    _profileView['family'] = {'surname': family['surname'] ?? DemoIdentity.lastName, 'members': members};
  }
  individual['verification'] = 'For Validation';
  _profileView['submitted_at'] = DemoClock.minutesAgo(0);
  _profileView['review'] = null;
  return DemoReply(_profileView);
}

// ---- Digital ID: GET /citizen/digital-id -----------------------------------
// DigitalIdCard.fromApi (requires account_no and qr).

Map<String, dynamic> _card() => {
  'account_no': DemoIdentity.accountNo,
  'name': DemoIdentity.fullName,
  'barangay': DemoIdentity.barangay,
  'purok': DemoIdentity.purok,
  'address': DemoIdentity.address,
  'birthdate': DemoIdentity.birthdate,
  'sex': DemoIdentity.sex,
  'civil_status': DemoIdentity.civilStatus,
  'status': 'Approved',
  'valid': true,
  'issued_at': DemoClock.ymd(-40),
  // The signed payload staff check at /verify-id/{payload}; the app only
  // draws it (test/support/wallet_fixture.dart's shape).
  'qr': 'PILID|${DemoIdentity.accountNo}|demo-signature',
  'photo_url': null,
};

// ---- Wallet: GET /citizen/wallet, PATCH /citizen/wallet/ids/{id},
// POST /citizen/wallet/ids/check/{session}/sync -----------------------------
// CitizenWallet.fromApi / WalletDocument.fromApi / WalletScanResult.

const _walletIdTypes = [
  {'key': 'philippine_national_id', 'name': 'Philippine National ID (PhilSys)', 'issuer': 'Philippine Statistics Authority'},
  {'key': 'philhealth', 'name': 'PhilHealth ID', 'issuer': 'Philippine Health Insurance Corporation'},
  {'key': 'sss', 'name': 'SSS ID', 'issuer': 'Social Security System'},
  {'key': 'drivers_license', 'name': "Driver's License", 'issuer': 'Land Transportation Office'},
  {'key': 'postal', 'name': 'Postal ID', 'issuer': 'Philippine Postal Corporation'},
  {'key': 'other', 'name': 'Other', 'issuer': null},
];

final Map<int, Map<String, dynamic>> _walletDocs = {
  41: {
    'id': 41,
    'id_kind': 'philippine_national_id',
    'name': 'Philippine National ID (PhilSys)',
    'issuer': 'Philippine Statistics Authority',
    'expires_on': null,
    'uploaded_at': DemoClock.iso(-42, hour: 8, minute: 15),
    'front_url': null,
    'back_url': null,
    'has_back': true,
    'document_status': 'checked_by_didit',
    'identity_check': 'checked',
    'checked_at': DemoClock.iso(-42, hour: 8, minute: 17),
    'check_source': 'didit',
    'number_last4': '0001',
    'agency_verification': 'not_available',
    'verified_at': DemoClock.iso(-42, hour: 8, minute: 17),
    'lgu_remarks': null,
    'id_number': null,
    'holder_name': DemoIdentity.fullName.toUpperCase(),
    'birthdate': DemoIdentity.birthdate,
    'sex': DemoIdentity.sex,
    'address': DemoIdentity.address,
    'details': <String, dynamic>{},
    'portrait_box': null,
  },
  42: {
    'id': 42,
    'id_kind': 'philhealth',
    'name': 'PhilHealth ID',
    'issuer': 'Philippine Health Insurance Corporation',
    'expires_on': null,
    'uploaded_at': DemoClock.iso(-30, hour: 14, minute: 5),
    'front_url': null,
    'back_url': null,
    'has_back': false,
    'document_status': 'verified_by_lgu',
    'identity_check': 'not_checked',
    'checked_at': null,
    'check_source': null,
    'number_last4': null,
    'agency_verification': 'not_available',
    'verified_at': DemoClock.iso(-28, hour: 10),
    'lgu_remarks': null,
    'id_number': '00-000000000-1',
    'holder_name': DemoIdentity.fullName.toUpperCase(),
    'birthdate': DemoIdentity.birthdate,
    'sex': DemoIdentity.sex,
    'address': DemoIdentity.address,
    'details': <String, dynamic>{},
    'portrait_box': null,
  },
};

Map<String, dynamic> _wallet() => {
  'identity': {
    'status': 'Verified',
    'source': 'didit',
    'decided_at': DemoClock.iso(-42, hour: 8, minute: 20),
    'checked_document': {
      'type': 'Identity Card',
      'issuing_country': 'Philippines',
      'number_last4': '0001',
      'checked_at': DemoClock.iso(-42, hour: 8, minute: 17),
    },
  },
  'residency': {'status': 'Approved', 'approval_revoked': false},
  'resident_id': {'state': 'active', 'suspended_because': null, 'card': _card()},
  'documents': _walletDocs.values.toList(),
  'id_types': _walletIdTypes,
  // No kind is scanned on Didit in the demo: adding an ID is the photo path.
  'didit_check': {'kinds': <String>[]},
  'sector_ids': <Object>[],
};

DemoReply? _walletRoute(DemoRequest r) {
  final s = r.segments;
  if (s.length == 2 && r.isGet) return DemoReply(_wallet());
  // PATCH /citizen/wallet/ids/{id}: the details the resident corrected, or
  // the portrait box (WalletService.updateDetails / setPortrait).
  if (s.length == 4 && s[2] == 'ids' && r.method == 'PATCH') {
    final doc = _walletDocs[int.tryParse(s[3])];
    if (doc == null) return _notFound('ID');
    final body = r.body ?? const <String, dynamic>{};
    for (final k in ['id_number', 'holder_name', 'birthdate', 'sex', 'address', 'expires_on', 'portrait_box']) {
      if (body.containsKey(k)) doc[k] = body[k];
    }
    if (body['details'] is Map<String, dynamic>) doc['details'] = body['details'];
    return DemoReply(doc);
  }
  // POST /citizen/wallet/ids (a photo upload, multipart): not kept by the demo.
  if (s.length == 3 && s[2] == 'ids' && r.method == 'POST') {
    return const DemoReply.error(
      422,
      code: 'DEMO_READ_ONLY',
      en: 'The demo does not keep ID photos. Your demo wallet already has two IDs.',
      fil: 'Hindi nag-iingat ng larawan ng ID ang demo. May dalawang ID na ang iyong demo wallet.',
    );
  }
  // POST /citizen/wallet/ids/check/{session}/sync: the scan's outcome.
  if (s.length == 6 && s[2] == 'ids' && s[3] == 'check' && s[5] == 'sync' && r.method == 'POST') {
    return DemoReply({'outcome': 'checked', 'reasons': <String>[], 'document': _walletDocs[41]});
  }
  return null;
}

// ---- Papeles: GET /citizen/papeles, GET .../{id}/download,
// POST .../{id}/archive (also how a wallet ID is removed) -------------------
// MasterFileService._fromPapeles; `category` is the origin tab (Dokyu/Tulong).

final List<Map<String, dynamic>> _papeles = [
  {
    'id': 51,
    'name': 'Barangay Clearance',
    'type': 'Barangay Clearance',
    'category': 'Dokyu',
    'file_type': 'pdf',
    'bytes': 184320,
    'uploaded_at': DemoClock.iso(-12, hour: 15, minute: 40),
    'status': 'Verified',
  },
  {
    'id': 52,
    'name': 'Certificate of Residency',
    'type': 'Certificate of Residency',
    'category': 'Dokyu',
    'file_type': 'pdf',
    'bytes': 162816,
    'uploaded_at': DemoClock.iso(-60, hour: 11, minute: 5),
    'status': 'Verified',
  },
  {
    'id': 53,
    'name': 'Medical Certificate',
    'type': 'Medical Certificate',
    'category': 'Tulong',
    'file_type': 'pdf',
    'bytes': 241664,
    'uploaded_at': DemoClock.iso(-3, hour: 9, minute: 20),
    'status': 'Pending Review',
  },
  {
    'id': 54,
    'name': 'Hospital Bill',
    'type': 'Hospital Bill',
    'category': 'Tulong',
    'file_type': 'pdf',
    'bytes': 98304,
    'uploaded_at': DemoClock.iso(-3, hour: 9, minute: 22),
    'status': 'Pending Review',
  },
  {
    'id': 55,
    'name': 'PSA Birth Certificate',
    'type': 'PSA Birth Certificate',
    'category': 'Supporting Documents',
    'file_type': 'pdf',
    'bytes': 315392,
    'uploaded_at': DemoClock.iso(-90, hour: 13),
    'status': 'Verified',
  },
];

int _nextPapelesId = 60;

DemoReply? _papelesRoute(DemoRequest r) {
  final s = r.segments;
  if (s.length == 2) {
    if (r.isGet) return DemoReply(_papeles);
    if (r.method == 'POST') {
      // MasterFileService.addToWallet (multipart: the name is not readable here).
      final row = {
        'id': _nextPapelesId++,
        'name': (r.body?['name'] as String?) ?? 'Supporting document',
        'type': 'Supporting document',
        'category': 'Supporting Documents',
        'file_type': 'pdf',
        'bytes': 120000,
        'uploaded_at': DemoClock.minutesAgo(0),
        'status': 'Pending Review',
      };
      _papeles.insert(0, row);
      return DemoReply(row);
    }
    return null;
  }
  if (s.length != 4) return null;
  final id = int.tryParse(s[2]);
  if (s[3] == 'download' && r.isGet) {
    if (!_papeles.any((p) => p['id'] == id)) return _notFound('document');
    // No file behind the demo: the app says it could not be opened.
    return const DemoReply({'url': null});
  }
  if (s[3] == 'archive' && r.method == 'POST') {
    final before = _papeles.length + _walletDocs.length;
    _papeles.removeWhere((p) => p['id'] == id);
    _walletDocs.remove(id);
    if (_papeles.length + _walletDocs.length == before) return _notFound('document');
    return const DemoReply({'archived': true});
  }
  return null;
}

// ---- Office records: GET /citizen/records ---------------------------------
// ResidentRecord.fromApi (type dokyu/tulong only).

List<Map<String, dynamic>> _records() => [
  {
    'ref': 'PIL-AST-$_yr-000017',
    'type': 'tulong',
    'service': 'Medical Assistance (AICS)',
    'service_key': null,
    'office': 'City Social Welfare and Development Office',
    'status': 'Completed',
    'date': DemoClock.ymd(-9),
    'amount': '3000.00',
    'purpose': 'Hospital bill',
    'reference': 'AICS-$_yr-0117',
    'from_office': true,
    'imported': true,
  },
  {
    'ref': 'PIL-AST-2025-000094',
    'type': 'tulong',
    'service': 'Food / Relief Assistance',
    'service_key': null,
    'office': 'City Social Welfare and Development Office',
    'status': 'Completed',
    'date': DemoClock.ymd(-390),
    'amount': null,
    'purpose': 'Typhoon relief',
    'reference': 'REL-2025-0412',
    'from_office': true,
    'imported': true,
  },
  {
    'ref': 'PIL-DOC-$_yr-000019',
    'type': 'dokyu',
    'service': 'Certificate of Residency',
    'service_key': null,
    'office': 'Barangay Dao',
    'status': 'Released',
    'date': DemoClock.ymd(-265),
    'amount': null,
    'purpose': 'Bank account opening',
    'reference': null,
    'from_office': true,
    'imported': false,
  },
];

// ---- Identity verification and ID types ------------------------------------
// GET /id-types: CitizenSessionService.idTypes (a list of names).
// GET /citizen/verification/id, POST .../session, .../session/{id}/sync:
// IdVerificationView.fromApi.

const _idTypeNames = [
  'Philippine National ID (PhilSys)',
  "Driver's License",
  'Passport',
  'UMID',
  'SSS ID',
  'PhilHealth ID',
  "Voter's ID",
  'Postal ID',
  'PRC ID',
  'Senior Citizen ID',
  'PWD ID',
];

Map<String, dynamic> _verificationView() => {
  'id_types': _idTypeNames,
  'can_submit': false,
  'submission': {
    'id_type': 'Philippine National ID (PhilSys)',
    'status': 'Accepted',
    'remarks': null,
    'submitted_at': DemoClock.iso(-42, hour: 8, minute: 15),
    'reviewed_at': DemoClock.iso(-42, hour: 8, minute: 20),
  },
  'identity': {
    'status': 'Verified',
    'reasons': <String>[],
    'awaiting_check': false,
    'updated_at': DemoClock.iso(-42, hour: 8, minute: 20),
  },
  'capture': 'hosted',
};

DemoReply? _verificationRoute(DemoRequest r) {
  final s = r.segments;
  if (r.path == '/citizen/verification/id') {
    if (r.isGet) return DemoReply(_verificationView());
    if (r.method == 'POST') {
      return const DemoReply.error(
        409,
        code: 'ALREADY_VERIFIED',
        en: 'Your identity is already verified.',
        fil: 'Beripikado na ang iyong pagkakakilanlan.',
      );
    }
    return null;
  }
  if (r.path == '/citizen/verification/session' && r.method == 'POST') {
    // Never opens the real Didit check: the demo resident is verified.
    return const DemoReply.error(
      409,
      code: 'ALREADY_VERIFIED',
      en: 'Your identity is already verified.',
      fil: 'Beripikado na ang iyong pagkakakilanlan.',
    );
  }
  if (s.length == 5 && s[2] == 'session' && s[4] == 'sync' && r.method == 'POST') {
    return DemoReply(_verificationView());
  }
  return null;
}

// ---- Notifications: GET /citizen/notifications, POST .../{id}/read,
// POST .../read-all ---------------------------------------------------------
// ServerNotification.fromApi; kind from `pill` (notification_feed _kindFor),
// destination from `link` (serverNotificationDestination).

const _day = 60 * 24;

final Set<int> _readNotifications = {1001, 1002, 1003, 1004, 1005};

List<Map<String, dynamic>> _notifications() {
  Map<String, dynamic> n(
    int id, {
    required String category,
    required String en,
    required String fil,
    required String bodyEn,
    required String bodyFil,
    required int minutesAgo,
    String? pill,
    String? ref,
    String? link,
  }) => {
    'id': id,
    'category': category,
    'title': {'en': en, 'fil': fil},
    'body': {'en': bodyEn, 'fil': bodyFil},
    'pill': pill,
    'ref': ref,
    'link': link,
    'unread': !_readNotifications.contains(id),
    'pinned': false,
    'popup': false,
    'time': DemoClock.minutesAgo(minutesAgo),
  };
  return [
    n(
      1009,
      category: 'dokyu',
      pill: 'Mark to Release',
      ref: 'PIL-DOC-$_yr-000118',
      link: '/citizen/document-requests/PIL-DOC-$_yr-000118',
      en: 'Ready to claim: certified copy of a birth certificate',
      fil: 'Handa nang kunin: certified copy ng birth certificate',
      bodyEn: 'Your copy is ready. Bring a valid ID to the Civil Registrar at Pilar City Hall.',
      bodyFil: 'Handa na ang iyong kopya. Magdala ng valid ID sa Civil Registrar sa Pilar City Hall.',
      minutesAgo: 35,
    ),
    n(
      1008,
      category: 'sakuna',
      pill: 'Processing',
      ref: 'INC-$_yr-00031',
      link: '/citizen/emergency?incident=INC-$_yr-00031',
      en: 'Responders are on the way',
      fil: 'Papunta na ang tulong',
      bodyEn: 'The City DRRM Office sent a team for the fallen tree you reported in Purok 3.',
      bodyFil: 'Nagpadala ang City DRRM Office ng team para sa natumbang punong iniulat mo sa Purok 3.',
      minutesAgo: 170,
    ),
    n(
      1007,
      category: 'dokyu',
      pill: 'Needs Requirements',
      ref: 'PIL-DOC-$_yr-000124',
      link: '/citizen/document-requests/PIL-DOC-$_yr-000124',
      en: 'Replace a document on your Barangay Certification request',
      fil: 'Palitan ang isang dokumento sa iyong kahilingan sa Barangay Certification',
      bodyEn: 'The photo of your ID cannot be read. Please upload a clearer one.',
      bodyFil: 'Hindi mabasa ang larawan ng iyong ID. Mag-upload ng mas malinaw.',
      minutesAgo: _day + 120,
    ),
    n(
      1006,
      category: 'support',
      ref: 'TKT-$_yr-0241',
      link: '/citizen/help/support',
      en: 'The office replied to your ticket',
      fil: 'Sumagot ang opisina sa iyong ticket',
      bodyEn: 'TKT-$_yr-0241: "Which phone are you using? We will look into it."',
      bodyFil: 'TKT-$_yr-0241: "Anong telepono ang gamit mo? Titingnan namin ito."',
      minutesAgo: 2 * _day + 300,
    ),
    n(
      1005,
      category: 'events',
      pill: 'Event',
      link: '/citizen/events',
      en: 'Reminder: an event you signed up for is coming up',
      fil: 'Paalala: malapit na ang event na pinag-sign-up-an mo',
      bodyEn: 'See the Events tab for the time and place.',
      bodyFil: 'Tingnan ang Events tab para sa oras at lugar.',
      minutesAgo: 3 * _day + 60,
    ),
    n(
      1004,
      category: 'sakuna',
      link: '/citizen/emergency',
      en: 'Gale warning: small sea craft should stay in port',
      fil: 'Babala sa malakas na hangin: manatili sa pantalan ang maliliit na bangka',
      bodyEn: 'Fisherfolk of Pilar, do not go out to sea until the warning is lifted.',
      bodyFil: 'Mga mangingisda ng Pilar, huwag munang pumalaot hanggang hindi inaalis ang babala.',
      minutesAgo: 5 * _day + 200,
    ),
    n(
      1003,
      category: 'tulong',
      pill: 'Completed',
      ref: 'PIL-AST-$_yr-000021',
      link: '/citizen/assistance-requests/PIL-AST-$_yr-000021',
      en: 'Your Financial Assistance was released',
      fil: 'Naibigay na ang iyong Financial Assistance',
      bodyEn: 'PIL-AST-$_yr-000021 is complete. Thank you.',
      bodyFil: 'Kumpleto na ang PIL-AST-$_yr-000021. Salamat.',
      minutesAgo: 9 * _day,
    ),
    n(
      1002,
      category: 'account',
      pill: 'Verified',
      link: '/citizen/profile#resident-profile',
      en: 'Your Resident Profile is verified',
      fil: 'Beripikado na ang iyong Resident Profile',
      bodyEn: 'Barangay Dao confirmed your household and family details.',
      bodyFil: 'Kinumpirma ng Barangay Dao ang detalye ng iyong sambahayan at pamilya.',
      minutesAgo: 38 * _day,
    ),
    n(
      1001,
      category: 'account',
      pill: 'Verified',
      ref: DemoIdentity.accountNo,
      link: '/citizen/profile',
      en: 'Your account is verified',
      fil: 'Beripikado na ang iyong account',
      bodyEn: 'You can now request documents and assistance from the City of Pilar.',
      bodyFil: 'Maaari ka nang humiling ng dokumento at tulong mula sa Lungsod ng Pilar.',
      minutesAgo: 40 * _day,
    ),
  ];
}

DemoReply? _notificationsRoute(DemoRequest r) {
  final s = r.segments;
  if (s.length == 2 && r.isGet) return DemoReply(_notifications());
  if (r.method != 'POST') return null;
  if (r.path == '/citizen/notifications/read-all') {
    for (final n in _notifications()) {
      _readNotifications.add(n['id'] as int);
    }
    return const DemoReply({'unread': 0});
  }
  if (s.length == 4 && s[3] == 'read') {
    final id = int.tryParse(s[2]);
    if (id == null) return _notFound('notification');
    _readNotifications.add(id);
    return const DemoReply({'unread': false});
  }
  return null;
}

// ---- Support tickets: GET/POST /citizen/support/tickets,
// GET .../{ref}, POST .../{ref}/reply ---------------------------------------
// SupportTicket.fromJson; status Submitted / Under Review / Completed /
// Cancelled (ticketStatusNote).

final List<Map<String, dynamic>> _tickets = [
  {
    'ref': 'TKT-$_yr-0241',
    'category': 'App Problem',
    'subject': 'The app logs me out after updating',
    'body': 'After the last update the app asked me to sign in again twice in one day.',
    'status': 'Under Review',
    'response': 'Which phone are you using? We will look into it.',
    'responded_at': DemoClock.iso(-2, hour: 11, minute: 10),
    'created_at': DemoClock.iso(-3, hour: 19, minute: 45),
    'attachment': null,
    'office': 'City ICT Office',
    'request_ref': null,
    'messages_count': 1,
    'messages': [
      {'from': 'staff', 'name': 'City ICT Office', 'body': 'Which phone are you using? We will look into it.', 'at': DemoClock.iso(-2, hour: 11, minute: 10)},
    ],
  },
  {
    'ref': 'TKT-$_yr-0214',
    'category': 'Dokyu',
    'subject': 'When can I claim my Barangay Clearance?',
    'body': 'I go out fishing early. Can I claim it in the afternoon?',
    'status': 'Completed',
    'response': 'Yes, the barangay hall releases documents until 5:00 PM on weekdays.',
    'responded_at': DemoClock.iso(-11, hour: 9, minute: 30),
    'created_at': DemoClock.iso(-12, hour: 6, minute: 5),
    'attachment': null,
    'office': 'Barangay Dao',
    'request_ref': 'PIL-DOC-$_yr-000102',
    'messages_count': 2,
    'messages': [
      {'from': 'staff', 'name': 'Barangay Dao', 'body': 'Yes, the barangay hall releases documents until 5:00 PM on weekdays.', 'at': DemoClock.iso(-11, hour: 9, minute: 30)},
      {'from': 'resident', 'body': 'Thank you po.', 'at': DemoClock.iso(-11, hour: 12, minute: 2)},
    ],
  },
];

int _nextTicket = 250;

Map<String, dynamic> _newTicket({
  required String category,
  required String subject,
  required String body,
  String? requestRef,
}) {
  final row = {
    'ref': 'TKT-$_yr-${_seq(_nextTicket++, 4)}',
    'category': category,
    'subject': subject,
    'body': body,
    'status': 'Submitted',
    'response': null,
    'responded_at': null,
    'created_at': DemoClock.minutesAgo(0),
    'attachment': null,
    'office': null,
    'request_ref': requestRef,
    'messages_count': 0,
    'messages': <Map<String, dynamic>>[],
  };
  _tickets.insert(0, row);
  return row;
}

DemoReply? _supportRoute(DemoRequest r) {
  final s = r.segments;
  if (s.length < 3 || s[2] != 'tickets') return null;
  if (s.length == 3) {
    if (r.isGet) return DemoReply(_tickets);
    if (r.method != 'POST') return null;
    // JSON, or multipart with an attachment (no readable fields here).
    final b = r.body ?? const <String, dynamic>{};
    return DemoReply(
      _newTicket(
        category: (b['category'] as String?) ?? 'Other',
        subject: (b['subject'] as String?) ?? 'Support request',
        body: (b['body'] as String?) ?? '',
        requestRef: b['request_ref'] as String?,
      ),
    );
  }
  final ticket = _tickets.where((t) => t['ref'] == s[3]).firstOrNull;
  if (s.length == 4 && r.isGet) return ticket == null ? _notFound('ticket') : DemoReply(ticket);
  if (s.length == 5 && s[4] == 'reply' && r.method == 'POST') {
    if (ticket == null) return _notFound('ticket');
    if (ticket['status'] == 'Cancelled') {
      return const DemoReply.error(
        409,
        code: 'TICKET_CLOSED',
        en: 'This ticket is closed. Start a new one if you still need help.',
        fil: 'Sarado na ang ticket na ito. Magsimula ng bago kung kailangan mo pa ng tulong.',
      );
    }
    final message = ((r.body?['message'] as String?) ?? '').trim();
    if (message.isNotEmpty) {
      (ticket['messages'] as List).add({'from': 'resident', 'body': message, 'at': DemoClock.minutesAgo(0)});
      ticket['messages_count'] = (ticket['messages'] as List).length;
      if (ticket['status'] == 'Completed') ticket['status'] = 'Submitted';
    }
    return DemoReply(ticket);
  }
  return null;
}

// ---- Data requests: GET/POST /citizen/data-requests -----------------------
// DataRequest.fromJson; kinds from AccountPrivacyService.

final List<Map<String, dynamic>> _dataRequests = [
  {
    'ref': 'DRQ-$_yr-0008',
    'kind': 'access',
    'detail': 'I would like to see what information the City holds about my household.',
    'status': 'Completed',
    'resolution': 'A summary of your records was sent to your email. Your Resident Profile shows the same.',
    'submitted_at': DemoClock.iso(-25, hour: 20, minute: 10),
    'resolved_at': DemoClock.iso(-21, hour: 14),
    'reason': null,
    'requested': null,
  },
];

int _nextDataRequest = 12;

DemoReply? _dataRequestsRoute(DemoRequest r) {
  if (r.segments.length != 2) return null;
  if (r.isGet) return DemoReply(_dataRequests);
  if (r.method != 'POST') return null;
  // JSON (a data request), or multipart (a name change with its proof).
  final b = r.body;
  final row = {
    'ref': 'DRQ-$_yr-${_seq(_nextDataRequest++, 4)}',
    'kind': b == null ? 'name_change' : (b['kind'] as String?) ?? 'access',
    'detail': (b?['detail'] as String?) ?? '',
    'status': 'Submitted',
    'resolution': null,
    'submitted_at': DemoClock.minutesAgo(0),
    'resolved_at': null,
    'reason': null,
    'requested': null,
  };
  _dataRequests.insert(0, row);
  return DemoReply(row);
}

// ---- Incident reports: GET /citizen/incidents, GET .../{ref},
// POST /citizen/incidents ---------------------------------------------------
// RequestsService._incidentFrom / _incidentDetailFrom (refs start INC-);
// statuses from IncidentLifecycle (incident_status.dart).

final List<Map<String, dynamic>> _incidents = [
  {
    'ref': 'INC-$_yr-00031',
    'title': 'Fallen coconut tree blocking the road',
    'type': 'Fallen Tree',
    'severity': 'Medium',
    'barangay': DemoIdentity.barangay,
    'sitio': DemoIdentity.purok,
    'description': 'A coconut tree fell across the road near the chapel. Tricycles cannot pass.',
    'status': 'Processing',
    'source': 'Mobile App',
    'reported': DemoClock.minutesAgo(215),
    'lat': 12.9247,
    'lng': 123.6731,
    'photos': <Object>[],
    'timeline': [
      {'status': 'Under Verification', 'verb': 'validate', 'at': DemoClock.minutesAgo(195)},
      {'status': 'Processing', 'verb': 'dispatch', 'at': DemoClock.minutesAgo(170)},
    ],
  },
  {
    'ref': 'INC-$_yr-00012',
    'title': 'Knee-deep flooding on the coastal road',
    'type': 'Flood',
    'severity': 'High',
    'barangay': DemoIdentity.barangay,
    'sitio': 'Purok 1',
    'description': 'High tide and heavy rain. Water is entering houses along the shore.',
    'status': 'Completed',
    'source': 'Mobile App',
    'reported': DemoClock.iso(-24, hour: 5, minute: 40),
    'lat': 12.9262,
    'lng': 123.6712,
    'photos': <Object>[],
    'timeline': [
      {'status': 'Under Verification', 'verb': 'validate', 'at': DemoClock.iso(-24, hour: 5, minute: 55)},
      {'status': 'Assigned', 'verb': 'assign', 'at': DemoClock.iso(-24, hour: 6, minute: 5)},
      {'status': 'Processing', 'verb': 'dispatch', 'at': DemoClock.iso(-24, hour: 6, minute: 20)},
      {'status': 'Completed', 'verb': 'resolve', 'at': DemoClock.iso(-24, hour: 11, minute: 30)},
    ],
  },
];

int _nextIncident = 40;

DemoReply? _incidentsRoute(DemoRequest r) {
  final s = r.segments;
  if (s.length == 2) {
    if (r.isGet) return DemoReply(_incidents);
    if (r.method != 'POST') return null;
    // JSON, or multipart with photos (no readable fields here).
    final b = r.body ?? const <String, dynamic>{};
    final uuid = b['client_uuid'];
    final again = uuid == null ? null : _incidents.where((i) => i['client_uuid'] == uuid).firstOrNull;
    if (again != null) return DemoReply(again);
    final row = <String, dynamic>{
      'ref': 'INC-$_yr-${_seq(_nextIncident++)}',
      'title': b['title'] ?? 'Incident report',
      'type': b['type'] ?? 'Other',
      'severity': b['severity'] ?? 'Medium',
      'barangay': b['barangay'] ?? DemoIdentity.barangay,
      'sitio': b['sitio'],
      'description': b['description'],
      'status': 'Submitted',
      'source': 'Mobile App',
      'reported': DemoClock.minutesAgo(0),
      'lat': b['lat'],
      'lng': b['lng'],
      'photos': <Object>[],
      'timeline': <Object>[],
      'client_uuid': uuid,
    };
    _incidents.insert(0, row);
    return DemoReply(row);
  }
  if (s.length == 3 && r.isGet) {
    final row = _incidents.where((i) => i['ref'] == s[2]).firstOrNull;
    return row == null ? _notFound('report') : DemoReply(row);
  }
  return null;
}

// ---- Sakuna: GET/PUT/DELETE /citizen/sakuna/household, GET .../records,
// POST .../records/report, POST .../relief/{ref}/acknowledge ----------------
// ShelterRecordsService (HouseholdList / ShelterRecords / ReliefItem).

Map<String, dynamic>? _household = {
  'barangay': DemoIdentity.barangay,
  'sitio': null,
  'purok': DemoIdentity.purok,
  'members': [
    {'name': DemoIdentity.fullName, 'relation': 'Head', 'sex': DemoIdentity.sex, 'dob': DemoIdentity.birthdate, 'vulnerability': null},
    {'name': _spouseName, 'relation': 'Spouse', 'sex': 'Female', 'dob': _spouseDob, 'vulnerability': null},
    {'name': _childName, 'relation': 'Son', 'sex': 'Male', 'dob': _childDob, 'vulnerability': 'Child (under 18)'},
  ],
  'updated_at': DemoClock.iso(-50, hour: 16),
};

const _center = 'Barangay Dao Covered Court';

final List<Map<String, dynamic>> _relief = [
  {
    'ref': 'REL-$_yr-00118',
    'operation': 'Typhoon response, round 1',
    'item': 'Family Food Pack',
    'quantity': 1,
    'unit': 'pack',
    'released_at': DemoClock.iso(-23, hour: 10),
    'where': _center,
    'acknowledgement': 'received',
    'acknowledged_at': DemoClock.iso(-23, hour: 12),
    'can_acknowledge': false,
  },
  {
    'ref': 'REL-$_yr-00131',
    'operation': 'Typhoon response, round 2',
    'item': 'Hygiene Kit',
    'quantity': 1,
    'unit': 'kit',
    'released_at': DemoClock.iso(-21, hour: 14),
    'where': _center,
    'acknowledgement': null,
    'acknowledged_at': null,
    'can_acknowledge': true,
  },
];

Map<String, dynamic> _shelterRecords() => {
  'enabled': true,
  'linked': true,
  'stays': [
    {
      'ref': 'EVF-$_yr-00042',
      'status': 'Completed',
      'center': _center,
      'checked_in': DemoClock.iso(-24, hour: 7, minute: 30),
      'checked_out': DemoClock.iso(-22, hour: 9),
      'member_count': 3,
      'members': [
        {'name': DemoIdentity.fullName, 'relation': 'Head'},
        {'name': _spouseName, 'relation': 'Spouse'},
        {'name': _childName, 'relation': 'Son'},
      ],
    },
  ],
  'relief': _relief,
};

DemoReply? _sakunaRoute(DemoRequest r) {
  final s = r.segments;
  if (s.length < 3) return null;
  if (s.length == 3 && s[2] == 'household') {
    switch (r.method) {
      case 'GET':
        return DemoReply({'enabled': true, 'household': _household});
      case 'PUT':
        final b = r.body ?? const <String, dynamic>{};
        _household = {
          'barangay': b['barangay'] ?? DemoIdentity.barangay,
          'sitio': b['sitio'],
          'purok': b['purok'],
          'members': b['members'] ?? <Object>[],
          'updated_at': DemoClock.minutesAgo(0),
        };
        return DemoReply({'enabled': true, 'household': _household});
      case 'DELETE':
        _household = null;
        return const DemoReply({'enabled': true, 'household': null});
    }
    return null;
  }
  if (s.length == 3 && s[2] == 'records' && r.isGet) return DemoReply(_shelterRecords());
  if (r.path == '/citizen/sakuna/records/report' && r.method == 'POST') {
    final b = r.body ?? const <String, dynamic>{};
    final ticket = _newTicket(
      category: 'Other',
      subject: 'Shelter or relief record: ${b['ref'] ?? ''}'.trim(),
      body: (b['message'] as String?) ?? '',
    );
    return DemoReply({'ticket': ticket['ref'], 'status': 'Submitted'});
  }
  if (s.length == 5 && s[2] == 'relief' && s[4] == 'acknowledge' && r.method == 'POST') {
    final item = _relief.where((i) => i['ref'] == s[3]).firstOrNull;
    if (item == null) return _notFound('relief record');
    item['acknowledgement'] = r.body?['received'] == false ? 'not_received' : 'received';
    item['acknowledged_at'] = DemoClock.minutesAgo(0);
    item['can_acknowledge'] = false;
    return DemoReply(item);
  }
  return null;
}

// ---- Pop-ups: GET /citizen/popups/active, POST .../{id}/seen|dismiss -------
// OccasionGreeting.fromApi: one welcome, shown once (no image).

const _welcomeId = 9001;
bool _welcomeSeen = false;

DemoReply? _popupsRoute(DemoRequest r) {
  final s = r.segments;
  if (r.path == '/citizen/popups/active' && r.isGet) {
    if (_welcomeSeen) return const DemoReply(null);
    return const DemoReply({
      'id': _welcomeId,
      'title': 'Welcome to the Pilar City Mobile demo',
      'message':
          'You are signed in as a sample resident of Barangay Dao. Look around: request a document, '
          'check your Digital ID, or read the latest from City Hall. Nothing here is sent to the City.',
      'type': 'custom',
      'type_label': {'en': 'Demo', 'fil': 'Demo'},
      'image_url': null,
      'birthday': false,
      'dismissible': true,
      'post_id': null,
      'button': null,
    });
  }
  if (s.length == 4 && (s[3] == 'seen' || s[3] == 'dismiss') && r.method == 'POST') {
    if (int.tryParse(s[2]) == _welcomeId) _welcomeSeen = true;
    return const DemoReply(<String, Object>{});
  }
  return null;
}

// ---- Account: POST /citizen/profile/contact, .../contact/verify,
// POST /citizen/profile/photo -----------------------------------------------
// CitizenSessionService.requestContactChange / verifyContactChange /
// uploadProfilePhoto (ProfilePhotoView.fromApi).

Map<String, String>? _pendingContact;

String _mask(String channel, String value) {
  if (channel == 'email') {
    final at = value.indexOf('@');
    return at <= 1 ? value : '${value[0]}***${value.substring(at)}';
  }
  final digits = value.replaceAll(RegExp(r'\D'), '');
  return digits.length < 4 ? value : '•••• ••• ${digits.substring(digits.length - 4)}';
}

DemoReply? _profileRoute(DemoRequest r) {
  if (r.method != 'POST') return null;
  if (r.path == '/citizen/profile/contact') {
    final channel = (r.body?['channel'] as String?) ?? 'email';
    final value = ((r.body?['value'] as String?) ?? '').trim();
    _pendingContact = {'channel': channel, 'value': value};
    return DemoReply({'destination': _mask(channel, value), 'channel': channel});
  }
  if (r.path == '/citizen/profile/contact/verify') {
    final code = ((r.body?['code'] as String?) ?? '').trim();
    final pending = _pendingContact;
    if (pending == null || code.isEmpty) {
      return const DemoReply.error(
        422,
        code: 'INVALID_CODE',
        en: 'That code is not right. Check it and try again.',
        fil: 'Mali ang code. Suriin at subukang muli.',
      );
    }
    _pendingContact = null;
    final key = pending['channel'] == 'mobile' ? 'mobile' : 'email';
    DemoBackend.applyProfileEdits({key: pending['value']});
    return DemoReply(DemoBackend.profile());
  }
  if (r.path == '/citizen/profile/photo') {
    return DemoReply({
      'url': null,
      'latest': {'status': 'Pending Review', 'remarks': null},
      'can_change': false,
      'next_change_at': DemoClock.iso(182),
      'change_months': 6,
    });
  }
  return null;
}
