import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import 'models/user_profile.dart';
import 'role_home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keycloak Login Demo',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const KeycloakLoginPage(),
    );
  }
}

class KeycloakLoginPage extends StatefulWidget {
  const KeycloakLoginPage({super.key});

  @override
  State<KeycloakLoginPage> createState() => _KeycloakLoginPageState();
}

class _KeycloakLoginPageState extends State<KeycloakLoginPage> {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Konfigurasi Keycloak
  static const String _clientId = 'flutter-app';
  static const String _redirectUrl = 'com.example.flutterkeycloak://callback';
  static const String _issuer =
      'https://auth.studioimpactid.com/realms/petra-identity-dev';

  static const List<String> _scopes = <String>[
    'openid',
    'profile',
    'email',
  ];

  String _status = 'Sudah logout.';
  bool _isLoading = false;

  Future<void> _login() async {
    try {
      setState(() {
        _status = 'Proses login...';
        _isLoading = true;
      });

      final AuthorizationTokenResponse? result =
      await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          issuer: _issuer,
          scopes: _scopes,
        ),
      );

      if (result == null) {
        setState(() {
          _status = 'Login dibatalkan / gagal tanpa hasil';
          _isLoading = false;
        });
        return;
      }

      // Simpan token
      await _secureStorage.write(
          key: 'access_token', value: result.accessToken);
      await _secureStorage.write(
          key: 'refresh_token', value: result.refreshToken);
      await _secureStorage.write(key: 'id_token', value: result.idToken);

      // ✅ PENTING: decode ACCESS TOKEN, bukan ID TOKEN
      final String accessToken = result.accessToken!;
      final Map<String, dynamic> decoded = JwtDecoder.decode(accessToken);

      final String? email = decoded['email'] as String?;
      final String? username =
          decoded['preferred_username'] as String? ?? decoded['sub'];

      // groups dari token
      final List<String> groups =
          (decoded['groups'] as List?)?.map((e) => e.toString()).toList() ??
              [];

      // client roles dari token -> resource_access.flutter-app.roles
      final Map<String, dynamic> resourceAccess =
          (decoded['resource_access'] as Map?)?.map(
                (key, value) => MapEntry(key.toString(), value),
          ) ??
              {};

      final Map<String, dynamic> flutterAppAccess =
          (resourceAccess['flutter-app'] as Map?)?.map(
                (key, value) => MapEntry(key.toString(), value),
          ) ??
              {};

      final List<String> clientRoles =
          (flutterAppAccess['roles'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
              [];

      // realm roles (kalau dipakai)
      final Map<String, dynamic> realmAccess =
          (decoded['realm_access'] as Map?)?.map(
                (key, value) => MapEntry(key.toString(), value),
          ) ??
              {};
      final List<String> realmRoles =
          (realmAccess['roles'] as List?)?.map((e) => e.toString()).toList() ??
              [];

      // Hitung primary group expected dari EMAIL (sesuai aturanmu)
      final String primaryGroupExpected =
      _determinePrimaryGroupFromEmail(email ?? '');

      final user = UserProfile(
        username: username ?? 'unknown',
        email: email ?? '-',
        groups: groups,
        clientRoles: clientRoles,
        realmRoles: realmRoles,
        primaryGroupExpected: primaryGroupExpected,
        rawIdToken: result.idToken ?? '',
      );

      setState(() {
        _status = 'Login berhasil ✅';
        _isLoading = false;
      });

      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoleHomePage(user: user),
        ),
      );
    } catch (e) {
      setState(() {
        _status = 'Error saat login: $e';
        _isLoading = false;
      });
    }
  }

  // Aturan: email → primary group
  String _determinePrimaryGroupFromEmail(String email) {
    final lower = email.toLowerCase();

    if (lower.endsWith('@john.petra.ac.id') ||
        lower.endsWith('@alumni.petra.ac.id')) {
      return 'role-student';
    }

    if (lower.endsWith('@peter.petra.ac.id') ||
        lower.endsWith('@petra.ac.id')) {
      return 'role-staff';
    }

    return 'role-guest';
  }

  Future<void> _logout() async {
    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');
    await _secureStorage.delete(key: 'id_token');

    setState(() {
      _status = 'Sudah logout.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login dengan Keycloak'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Status: $_status',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: const Text('Login dengan Keycloak'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _logout,
                child: const Text('Logout'),
              ),
            ),
            if (_isLoading) ...[
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
