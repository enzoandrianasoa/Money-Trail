import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestiondepense/core/supabase/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _EmptyAsyncStorage extends GotrueAsyncStorage {
  @override
  Future<String?> getItem({required String key}) async => null;

  @override
  Future<void> removeItem({required String key}) async {}

  @override
  Future<void> setItem({required String key, required String value}) async {}
}

void main() {
  test(
    'email confirmation callback succeeds without code_verifier in localStorage',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((request) async {
        if (request.uri.path.endsWith('/user')) {
          request.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode({
                'id': 'user-1',
                'aud': 'authenticated',
                'role': 'authenticated',
                'email': 'test@univ.mg',
                'app_metadata': {'provider': 'email'},
                'user_metadata': {},
                'created_at': '2026-12-12T00:00:00Z',
              }),
            );
        } else {
          request.response
            ..statusCode = 200
            ..write('{}');
        }
        await request.response.close();
      });

      const options = SupabaseConfig.authOptions;
      final client = GoTrueClient(
        url: 'http://127.0.0.1:${server.port}/auth/v1',
        asyncStorage: _EmptyAsyncStorage(),
        flowType: options.authFlowType,
      );
      addTearDown(client.dispose);

      expect(options.authFlowType, AuthFlowType.implicit);

      // With implicit flow, email confirmation redirects with fragment tokens
      // and succeeds even when localStorage has no PKCE code_verifier.
      final implicitUri = Uri.parse(
        'http://localhost:3000/#access_token=jwt&expires_in=3600&refresh_token=ref&token_type=bearer&type=signup',
      );
      final res = await client.getSessionFromUrl(implicitUri);
      expect(res.session.user.email, 'test@univ.mg');
    },
  );
}
