import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'data/content_demo.dart';
import 'data/records_demo.dart';
import 'data/services_demo.dart';
import 'demo_identity.dart';
import 'demo_types.dart';

/// An API server inside the app, for the demo account (lib/demo/README.md).
///
/// Answers the same routes as the real backend with Pilar demo data, so every
/// screen runs its real code: the same parsers, the same states, the same
/// errors. Nothing leaves the phone.
///
/// A route no handler knows answers an empty list (GET) or an empty object
/// (a write), so a screen the demo does not cover shows its empty state, never
/// an error - and never a 401, which would sign the demo out.
class DemoBackend {
  DemoBackend._();

  /// Where the demo's [ApiClient] points. `.invalid` can never resolve, so
  /// nothing sent here can reach a real server by mistake.
  static const baseUrl = 'https://demo.pilar.invalid/api/v1';

  static const _handlers = <DemoHandler>[_auth, handleServicesDemo, handleRecordsDemo, handleContentDemo];

  static http.Client client() => MockClient((request) async {
    final uri = request.url;
    // The live-update counters beside the API (services/live_updates.dart):
    // no news, ever.
    if (!uri.path.startsWith('/api/v1')) return http.Response('', 404);

    final path = uri.pathSegments.skip(2).map(Uri.decodeComponent).join('/');
    Map<String, dynamic>? body;
    final contentType = request.headers['content-type'] ?? '';
    if (request.body.isNotEmpty && contentType.contains('json')) {
      try {
        final decoded = jsonDecode(request.body);
        if (decoded is Map<String, dynamic>) body = decoded;
      } catch (_) {
        // Not JSON: treated as no body.
      }
    }
    final demo = DemoRequest(method: request.method, path: '/$path', query: uri.queryParameters, body: body);

    DemoReply? reply;
    for (final handler in _handlers) {
      reply = handler(demo);
      if (reply != null) break;
    }
    reply ??= DemoReply(demo.isGet ? const <Object>[] : const <String, Object>{});

    // A beat of latency, so loading states show as they would on a phone.
    await Future<void>.delayed(const Duration(milliseconds: 180));

    final envelope = reply.errorCode != null
        ? {
            'error': {
              'code': reply.errorCode,
              'message': {'en': reply.errorEn, 'fil': reply.errorFil},
            },
          }
        : {'data': reply.data, 'meta': ?reply.meta};
    return http.Response(
      jsonEncode(envelope),
      reply.status,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  });

  /// Sign-in, sign-out and the resident's own profile.
  static DemoReply? _auth(DemoRequest r) {
    if (r.path == '/auth/citizen/login' && r.method == 'POST') {
      final id = (r.body?['identifier'] ?? '').toString().trim().toLowerCase();
      final password = (r.body?['password'] ?? '').toString();
      if (id != DemoIdentity.loginIdentifier || password != DemoIdentity.loginPassword) {
        return const DemoReply.error(
          422,
          code: 'INVALID_CREDENTIALS',
          en: 'This is the demo: use the demo account button.',
          fil: 'Ito ang demo: gamitin ang button ng demo account.',
        );
      }
      return const DemoReply({'token': DemoIdentity.token, 'account_no': DemoIdentity.accountNo});
    }
    if (r.path == '/auth/logout') return const DemoReply(<String, Object>{});
    // New accounts and password resets need a real backend: the demo says so
    // rather than pretending to send a code.
    if (r.method == 'POST' &&
        const {
          '/auth/citizen/email/send-code',
          '/auth/citizen/email/verify-code',
          '/auth/citizen/register',
          '/auth/citizen/verify',
        }.contains(r.path)) {
      return const DemoReply.error(
        422,
        code: 'DEMO_ONLY',
        en: "Registration isn't open in this demo. Use \"Try the demo account\" on the Sign In screen.",
        fil: 'Hindi pa bukas ang pagpaparehistro sa demo na ito. Gamitin ang "Try the demo account" sa Sign In.',
      );
    }
    if (r.path == '/auth/citizen/password/forgot' || r.path == '/auth/citizen/password/reset') {
      return const DemoReply.error(
        422,
        code: 'DEMO_ONLY',
        en: 'Password reset is not available in this demo. Use "Try the demo account" on the Sign In screen.',
        fil: 'Hindi magagamit ang pag-reset ng password sa demo na ito. Gamitin ang "Try the demo account" sa Sign In.',
      );
    }
    if (r.path == '/citizen/password') {
      return const DemoReply.error(
        422,
        code: 'DEMO_ACCOUNT',
        en: "The demo account's password can't be changed.",
        fil: 'Hindi mapapalitan ang password ng demo account.',
      );
    }
    if (r.path == '/citizen/profile') {
      // A PUT echoes the edits back, as the server does; they last until the
      // app closes (the demo keeps nothing).
      if (r.method == 'PUT' && r.body != null) _profileEdits.addAll(r.body!);
      return DemoReply(profile());
    }
    return null;
  }

  static final Map<String, dynamic> _profileEdits = {};

  /// Changes to the profile made through another route (a verified contact
  /// change); [profile] returns them from then on, until the app closes.
  static void applyProfileEdits(Map<String, dynamic> edits) => _profileEdits.addAll(edits);

  /// GET /citizen/profile for the demo resident: approved, identity verified,
  /// full access (Dokyu and Tulong open).
  static Map<String, dynamic> profile() => {
    'account_no': DemoIdentity.accountNo,
    'name': DemoIdentity.fullName,
    'first_name': DemoIdentity.firstName,
    'middle_name': DemoIdentity.middleName,
    'last_name': DemoIdentity.lastName,
    'suffix': '',
    'email': DemoIdentity.email,
    'mobile': DemoIdentity.mobile,
    'barangay': DemoIdentity.barangay,
    'purok': DemoIdentity.purok,
    'address': DemoIdentity.address,
    'birthdate': DemoIdentity.birthdate,
    'sex': DemoIdentity.sex,
    'civil_status': DemoIdentity.civilStatus,
    'occupation': DemoIdentity.occupation,
    'profile_completeness': 100,
    'status': 'Approved',
    'identity_status': 'Verified',
    'access_level': 'Verified',
    'identity_locked': true,
    'photo': null,
    ..._profileEdits,
  };
}
