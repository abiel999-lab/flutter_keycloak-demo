import 'package:flutter/material.dart';

import 'models/user_profile.dart';

class RoleHomePage extends StatefulWidget {
  final UserProfile user;

  const RoleHomePage({super.key, required this.user});

  @override
  State<RoleHomePage> createState() => _RoleHomePageState();
}

class _RoleHomePageState extends State<RoleHomePage> {
  late String _effectiveRole;
  late String _currentPreviewRole;
  late List<String> _availableRoles;

  @override
  void initState() {
    super.initState();
    _effectiveRole = _determineEffectiveRole(widget.user);
    _availableRoles = _determineAvailableRoles(widget.user);

    if (_availableRoles.isEmpty) {
      _availableRoles = ['guest'];
    }

    if (_availableRoles.contains(_effectiveRole)) {
      _currentPreviewRole = _effectiveRole;
    } else {
      _currentPreviewRole = _availableRoles.first;
    }
  }

  // Role utama = dari client roles
  String _determineEffectiveRole(UserProfile user) {
    final roles = user.clientRoles;

    if (roles.contains('admin')) return 'admin';
    if (roles.contains('staff')) return 'staff';
    if (roles.contains('student')) return 'student';
    if (roles.contains('guest')) return 'guest';

    return 'guest';
  }

  // Role yang boleh dipilih = role yang benar2 dimiliki user
  List<String> _determineAvailableRoles(UserProfile user) {
    final roles = <String>[];

    for (final r in user.clientRoles) {
      if (r == 'admin' || r == 'staff' || r == 'student' || r == 'guest') {
        roles.add(r);
      }
    }

    return roles.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home (Role-based UI)'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info user
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${widget.user.username}',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Email: ${widget.user.email}'),
                const SizedBox(height: 4),
                Text(
                    'Primary group (expected): ${widget.user.primaryGroupExpected}'),
                const SizedBox(height: 4),
                Text('Groups from token: ${widget.user.groups.join(", ")}'),
                const SizedBox(height: 4),
                Text(
                    'Client roles (flutter-app): ${widget.user.clientRoles.join(", ")}'),
                const SizedBox(height: 4),
                Text('Realm roles: ${widget.user.realmRoles.join(", ")}'),
                const SizedBox(height: 12),
                Text('Effective role: $_effectiveRole'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Preview UI as: '),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _currentPreviewRole,
                      items: _availableRoles
                          .map(
                            (role) => DropdownMenuItem<String>(
                          value: role,
                          child: Text(role),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _currentPreviewRole = value;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildRoleContent(_currentPreviewRole),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleContent(String role) {
    switch (role) {
      case 'admin':
        return _buildAdminUI();
      case 'staff':
        return _buildStaffUI();
      case 'student':
        return _buildStudentUI();
      case 'guest':
      default:
        return _buildGuestUI();
    }
  }

  // ---- UI per role ----

  Widget _buildAdminUI() {
    return Container(
      width: double.infinity,
      color: Colors.red.shade50,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Dashboard',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Admin: kelola user dan konfigurasi sistem.'),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.people),
                  title: Text('Manage Users'),
                ),
                ListTile(
                  leading: Icon(Icons.security),
                  title: Text('Roles & Permissions'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffUI() {
    return Container(
      width: double.infinity,
      color: Colors.blue.shade50,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Staff Workspace',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Staff: fitur-fitur staf / dosen.'),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.class_),
                  title: Text('Manage Classes'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentUI() {
    return Container(
      width: double.infinity,
      color: Colors.green.shade50,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Student Portal',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Student: akses jadwal, nilai, info kampus.'),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.schedule),
                  title: Text('My Schedule'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestUI() {
    return Container(
      width: double.infinity,
      color: Colors.grey.shade200,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Guest View',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Guest: hanya informasi umum.'),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.info),
                  title: Text('Public Info'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
