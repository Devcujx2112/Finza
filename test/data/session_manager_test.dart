import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/network/session_manager.dart';
import 'package:flutter_test/flutter_test.dart';

class _Storage implements TokenStorage {
  String? token = 'token';
  DateTime? signedInAt = DateTime.utc(2026, 12, 24, 8);
  int cleared = 0;

  @override
  Future<String?> getAccessToken() async => token;

  @override
  Future<DateTime?> getSignedInAt() async => signedInAt;

  @override
  Future<void> clearTokens() async {
    cleared++;
    token = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Storage storage;
  late SessionManager session;
  late int loginVisits;
  late List<String?> sheets;
  late List<String> disputes;

  setUp(() {
    storage = _Storage();
    loginVisits = 0;
    sheets = <String?>[];
    disputes = <String>[];
    session = SessionManager(
      storage: storage,
      goToLogin: () async => loginVisits++,
      showReplaced: (device, time) => sheets.add(device),
      showDispute: ({deviceName, time, disputeUntil, required verifyBy}) async {
        disputes.add(verifyBy);
      },
    );
  });

  test('ends once however many reports arrive', () async {
    const data = {'deviceName': 'Pixel', 'time': '2026-12-24T09:00:00Z'};
    await Future.wait([
      session.endReplaced(data),
      session.endReplaced(data),
      session.end(SessionEndReason.rejected),
    ]);

    expect(storage.cleared, 1);
    expect(loginVisits, 1);
    expect(sheets.length, lessThanOrEqualTo(1));
  });

  test('a replaced session names the other device', () async {
    await session.endReplaced({
      'deviceName': 'Pixel',
      'time': '2026-12-24T09:00:00Z',
    });

    expect(sheets, ['Pixel']);
  });

  test('a rejected session shows no sheet', () async {
    await session.end(SessionEndReason.rejected);

    expect(loginVisits, 1);
    expect(sheets, isEmpty);
  });

  test('a report older than this sign-in is ignored', () async {
    await session.endReplaced({'time': '2026-12-23T09:00:00Z'});

    expect(storage.cleared, 0);
    expect(loginVisits, 0);
  });

  test('a report while signed out is ignored', () async {
    storage.token = null;
    await session.endReplaced({'deviceName': 'Pixel'});

    expect(storage.cleared, 0);
    expect(sheets, isEmpty);
  });

  test('canDispute keeps the token and shows the dispute sheet', () async {
    await session.endReplaced({
      'deviceName': 'Pixel',
      'time': '2026-12-24T09:00:00Z',
      'canDispute': true,
      'disputeUntil': '2026-12-24T09:15:00Z',
      'verifyBy': 'PASSWORD',
    });

    expect(disputes, ['PASSWORD']);
    expect(storage.cleared, 0);
    expect(loginVisits, 0);
    expect(sheets, isEmpty);
  });

  test('a second report while the dispute sheet is open is ignored', () async {
    const data = {
      'deviceName': 'Pixel',
      'time': '2026-12-24T09:00:00Z',
      'canDispute': true,
      'disputeUntil': '2026-12-24T09:15:00Z',
      'verifyBy': 'PASSWORD',
    };
    await Future.wait([session.endReplaced(data), session.endReplaced(data)]);

    expect(disputes.length, 1);
  });

  test('canDispute turning false ends the session as usual', () async {
    await session.endReplaced({
      'deviceName': 'Pixel',
      'time': '2026-12-24T09:00:00Z',
      'canDispute': false,
    });

    expect(disputes, isEmpty);
    expect(storage.cleared, 1);
    expect(loginVisits, 1);
    expect(sheets, ['Pixel']);
  });

  test('confirming ends the session without the replaced sheet', () async {
    await session.endConfirmed();

    expect(storage.cleared, 1);
    expect(loginVisits, 1);
    expect(sheets, isEmpty);
  });

  test('logging out clears the session once and shows no sheet', () async {
    await Future.wait([session.logout(), session.logout()]);

    expect(storage.cleared, 1);
    expect(loginVisits, 1);
    expect(sheets, isEmpty);
  });
}
