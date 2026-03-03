import 'package:flutter_web_auth/flutter_web_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MicrosoftAuthService {
  static const String clientId = '9eb2c632-dd33-4fe9-aa99-ec4118b75759';
  static const String tenantId = 'organizations';
  static const String redirectUri = 'msauth://com.zetabox.constructionflutter/SDthMpLqJa6srROExT1TXNRWjrU%3D';
  static const String authority = 'https://login.microsoftonline.com/$tenantId';
  static const String authorizeEndpoint = '$authority/oauth2/v2.0/authorize';
  static const String tokenEndpoint = '$authority/oauth2/v2.0/token';
  static const String scopes = 'openid profile email offline_access User.Read';

  static Future<String?> signIn() async {
    try {
      print('Starting Microsoft sign-in process...');
      // Step 1: Get authorization code
      final String authorizationCode = await _getAuthorizationCode();
      print('Authorization code received: ${authorizationCode.isNotEmpty}');
      if (authorizationCode.isEmpty) {
        print('No authorization code received');
        return null;
      }

      // Step 2: Exchange code for tokens
      final token = await _getTokens(authorizationCode);
      print('Token exchange completed: ${token != null}');
      return token;
    } catch (e) {
      print('Microsoft sign in error: $e');
      print('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  static Future<String> _getAuthorizationCode() async {
    try {
      print('Generating state and nonce...');
      final state = base64Encode(DateTime.now().millisecondsSinceEpoch.toString().codeUnits);
      final nonce = base64Encode(DateTime.now().microsecondsSinceEpoch.toString().codeUnits);

      final authorizeUrl = Uri.parse(authorizeEndpoint).replace(queryParameters: {
        'client_id': clientId,
        'response_type': 'code',
        'redirect_uri': redirectUri,
        'scope': scopes,
        'state': state,
        'nonce': nonce,
        'prompt': 'select_account',
        'response_mode': 'query',
      });

      print('Authorization URL generated: ${authorizeUrl.toString()}');
      print('Attempting to authenticate with FlutterWebAuth...');

      final result = await FlutterWebAuth.authenticate(
        url: authorizeUrl.toString(),
        callbackUrlScheme: 'msauth',
      );

      print('FlutterWebAuth result received: $result');

      final code = Uri.parse(result).queryParameters['code'];
      if (code == null || code.isEmpty) {
        throw Exception('No authorization code received');
      }

      return code;
    } catch (e) {
      print('Error getting authorization code: $e');
      print('Error type: ${e.runtimeType}');
      print('Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  static Future<String?> _getTokens(String authorizationCode) async {
    try {
      final response = await http.post(
        Uri.parse(tokenEndpoint),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'client_id': clientId,
          'scope': scopes,
          'code': authorizationCode,
          'redirect_uri': redirectUri,
          'grant_type': 'authorization_code',
        },
      );

      if (response.statusCode != 200) {
        print('Token request failed: ${response.body}');
        return null;
      }

      final tokens = json.decode(response.body);
      final idToken = tokens['id_token'];
      final accessToken = tokens['access_token'];
      
      print('Received tokens:');
      print('ID Token: $idToken');
      print('Access Token: $accessToken');

      return idToken;
    } catch (e) {
      print('Error exchanging code for tokens: $e');
      return null;
    }
  }
}
