import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nimbasms_flutter/nimbasms_flutter.dart';

void main() {
  late http.Request sent;

  Future<T> capture<T>(Future<T> Function() body, {int status = 200}) {
    return http.runWithClient(
      body,
      () => MockClient((request) async {
        sent = request;
        return http.Response('{}', status);
      }),
    );
  }

  test('direct mode sends the account credentials', () async {
    final client = NimbaSMS(serviceId: 'sid', secret: 'token');
    await capture(client.getAccountDetails);
    expect(sent.url.toString(), 'https://api.nimbasms.com/v1/accounts');
    expect(sent.headers['Authorization'], 'Basic c2lkOnRva2Vu');
  });

  test('server mode never sends account credentials', () async {
    final client = NimbaSMS.viaServer(url: 'https://api.example.com/nimba/');
    await capture(client.getAccountDetails);
    expect(sent.url.toString(), 'https://api.example.com/nimba/accounts');
    expect(sent.headers.keys, isNot(contains('Authorization')));
  });

  test('server mode asks for fresh headers on each request', () async {
    var calls = 0;
    final client = NimbaSMS.viaServer(
      url: 'https://api.example.com/nimba',
      headers: () async => {'Authorization': 'Bearer ${++calls}'},
    );
    for (final expected in ['Bearer 1', 'Bearer 2']) {
      await capture(() => client.createVerification(to: '1'), status: 201);
      expect(sent.headers['Authorization'], expected);
    }
    expect(sent.headers['Content-Type'], startsWith('application/json'));
  });

  test('identifiers stay in one path segment', () async {
    final client = NimbaSMS(serviceId: 'sid', secret: 'token');
    await capture(() => client.getMessageById('../accounts?x=1'));
    expect(sent.url.toString(),
        'https://api.nimbasms.com/v1/messages/..%2Faccounts%3Fx%3D1');
    for (final id in ['', '.', '..']) {
      expect(() => client.getMessageById(id), throwsArgumentError);
    }
  });
}
