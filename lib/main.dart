import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'models/admin_model.dart';
import 'models/user_model.dart';
import 'services/admin_services.dart';
import 'services/api_services.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// MAIN APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale locale = const Locale('id');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'API Method Tester',
      locale: locale,
      supportedLocales: const [
        Locale('id'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(
        onLanguageChanged: (value) {
          setState(() {
            locale = Locale(value);
          });
        },
      ),
    );
  }
}

// ==========================================
// PAGE 1 - USER & ADMIN LIST
// ==========================================

class HomeScreen extends StatefulWidget {
  final Function(String) onLanguageChanged;

  const HomeScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<User>> futureUsers;
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    futureUsers = ApiService.getUsers();
    futureAdmins = AdminService.getAdmins();
  }

  void refreshData() {
    setState(() {
      futureUsers = ApiService.getUsers();
      futureAdmins = AdminService.getAdmins();
    });
  }

  Future<void> _confirmAndDeleteAdmin(Admin admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Admin?'),
        content: Text(
          'Yakin ingin menghapus Admin "${admin.name}" (ID: ${admin.id})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await AdminService.deleteAdmin(admin.id);
      refreshData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Admin ID ${admin.id} berhasil dihapus'
                  : 'Admin ID ${admin.id} tidak ditemukan',
            ),
          ),
        );
      }
    }
  }

  void _showUserDetail(User user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detail User',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            _buildDetailRow('ID User', user.id.toString()),
            _buildDetailRow('Nama', user.name),
            _buildDetailRow('Email', user.email),
            _buildDetailRow('Kota', user.city),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ApiTesterScreen(
                        initialEntity: 'User',
                        initialId: user.id,
                      ),
                    ),
                  ).then((_) => refreshData());
                },
                icon: const Icon(Icons.api),
                label: const Text('Kelola di API Tester (GET / PUT / PATCH / DELETE)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdminDetail(Admin admin) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.indigo.shade100,
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.indigo,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detail Admin',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.indigo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        admin.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            _buildDetailRow('ID Admin', admin.id.toString()),
            _buildDetailRow('Nama', admin.name),
            _buildDetailRow('Email', admin.email),
            _buildDetailRow('Departemen', admin.department),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ApiTesterScreen(
                            initialEntity: 'Admin',
                            initialId: admin.id,
                          ),
                        ),
                      ).then((_) => refreshData());
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('Cek via ID'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _confirmAndDeleteAdmin(admin);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Admin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('API Method Tester'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(
                icon: Icon(Icons.people),
                text: 'Daftar User',
              ),
              Tab(
                icon: Icon(Icons.admin_panel_settings),
                text: 'Daftar Admin',
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'Lokasi File JSON',
              onPressed: () async {
                final userPath = await ApiService.getJsonFilePath();
                final adminPath = await AdminService.getJsonFilePath();
                if (context.mounted) {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Informasi NIM & File JSON'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nilai N (3 Digit NIM): ${ApiService.nimN}\n'
                            'ID User Baru (1000 + N): ${ApiService.baseUserId}\n'
                            'ID Admin Awal (2000 + N): ${AdminService.baseAdminId}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const Divider(height: 20),
                          const Text(
                            'Lokasi JSON User:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          SelectableText(
                            userPath,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Lokasi JSON Admin:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          SelectableText(
                            adminPath,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Tutup'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.restore),
              tooltip: 'Reset Data JSON ke Awal',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Reset Data JSON?'),
                    content: const Text(
                      'Kembalikan data User dan Admin ke daftar awal?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Batal'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await ApiService.resetToDefault();
                  await AdminService.resetToDefault();
                  refreshData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data User & Admin berhasil di-reset'),
                      ),
                    );
                  }
                }
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.language),
              onSelected: widget.onLanguageChanged,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'id',
                  child: Text('Bahasa Indonesia'),
                ),
                const PopupMenuItem(
                  value: 'en',
                  child: Text('English'),
                ),
              ],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ApiTesterScreen(),
              ),
            ).then((_) => refreshData());
          },
          icon: const Icon(Icons.api),
          label: const Text('Test API'),
        ),
        body: TabBarView(
          children: [
            // TAB 1: DAFTAR USER
            FutureBuilder<List<User>>(
              future: futureUsers,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 50),
                        const SizedBox(height: 12),
                        Text(language.errorMessage),
                        ElevatedButton(
                          onPressed: refreshData,
                          child: Text(language.retry),
                        ),
                      ],
                    ),
                  );
                }

                final users = snapshot.data ?? [];
                if (users.isEmpty) {
                  return Center(child: Text(language.noData));
                }

                return RefreshIndicator(
                  onRefresh: () async => refreshData(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text(
                              user.name.isNotEmpty
                                  ? user.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            user.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'ID: ${user.id} • ${user.email}\nKota: ${user.city}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showUserDetail(user),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            // TAB 2: DAFTAR ADMIN
            FutureBuilder<List<Admin>>(
              future: futureAdmins,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 50),
                        const SizedBox(height: 12),
                        Text(language.errorMessage),
                        ElevatedButton(
                          onPressed: refreshData,
                          child: Text(language.retry),
                        ),
                      ],
                    ),
                  );
                }

                final admins = snapshot.data ?? [];
                if (admins.isEmpty) {
                  return Center(child: Text(language.noData));
                }

                return RefreshIndicator(
                  onRefresh: () async => refreshData(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    itemCount: admins.length,
                    itemBuilder: (context, index) {
                      final admin = admins[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.indigo.shade100,
                            child: const Icon(
                              Icons.admin_panel_settings,
                              color: Colors.indigo,
                            ),
                          ),
                          title: Text(
                            admin.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'ID: ${admin.id} • ${admin.email}\nDept: ${admin.department}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            tooltip: 'Hapus Admin',
                            onPressed: () => _confirmAndDeleteAdmin(admin),
                          ),
                          onTap: () => _showAdminDetail(admin),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 2 - API METHOD TESTER (USER & ADMIN)
// ==========================================

class ApiTesterScreen extends StatefulWidget {
  final String initialEntity;
  final int? initialId;

  const ApiTesterScreen({
    super.key,
    this.initialEntity = 'User',
    this.initialId,
  });

  @override
  State<ApiTesterScreen> createState() => _ApiTesterScreenState();
}

class _ApiTesterScreenState extends State<ApiTesterScreen> {
  late String selectedEntity;
  String selectedMethod = 'GET';

  final idController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final cityController = TextEditingController();

  bool isLoading = false;
  dynamic result;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    selectedEntity = widget.initialEntity;
    if (widget.initialId != null) {
      idController.text = widget.initialId.toString();
    }
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    emailController.dispose();
    cityController.dispose();
    super.dispose();
  }

  List<DropdownMenuItem<String>> get _methodItems {
    if (selectedEntity == 'Admin') {
      return const [
        DropdownMenuItem(
          value: 'GET',
          child: Text('GET - Detail Admin (by ID)'),
        ),
        DropdownMenuItem(
          value: 'DELETE',
          child: Text('DELETE - Hapus Admin (by ID)'),
        ),
      ];
    }

    return const [
      DropdownMenuItem(
        value: 'GET',
        child: Text('GET - Detail User (by ID)'),
      ),
      DropdownMenuItem(
        value: 'POST',
        child: Text('POST - Tambah User (ID: 1000 + N)'),
      ),
      DropdownMenuItem(
        value: 'PUT',
        child: Text('PUT - Ganti Nama & Email User'),
      ),
      DropdownMenuItem(
        value: 'PATCH',
        child: Text('PATCH - Tambah "- Flutter Developer"'),
      ),
      DropdownMenuItem(
        value: 'DELETE',
        child: Text('DELETE - Hapus User (by ID)'),
      ),
    ];
  }

  Future<void> sendRequest() async {
    final id = int.tryParse(idController.text.trim());

    if (selectedMethod != 'POST' && id == null) {
      showMessage('Masukkan ID $selectedEntity yang valid');
      return;
    }

    if (selectedEntity == 'User') {
      if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
          nameController.text.trim().isEmpty) {
        showMessage('Nama tidak boleh kosong');
        return;
      }

      if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
          emailController.text.trim().isEmpty) {
        showMessage('Email tidak boleh kosong');
        return;
      }
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      dynamic response;

      if (selectedEntity == 'Admin') {
        switch (selectedMethod) {
          case 'GET':
            final admin = await AdminService.getAdmin(id!);
            response = admin.toJson();
            break;
          case 'DELETE':
            final success = await AdminService.deleteAdmin(id!);
            response = {
              'success': success,
              'id': id,
              'message': success
                  ? 'Admin dengan ID $id berhasil dihapus'
                  : 'Admin dengan ID $id tidak ditemukan',
            };
            break;
        }
      } else {
        switch (selectedMethod) {
          case 'GET':
            final user = await ApiService.getUser(id!);
            response = user.toJson();
            break;

          case 'POST':
            final created = await ApiService.createUser(
              nameController.text.trim(),
              emailController.text.trim(),
              city: cityController.text.trim().isEmpty
                  ? 'Indonesia'
                  : cityController.text.trim(),
            );
            response = created.toJson();
            break;

          case 'PUT':
            final updated = await ApiService.updateUser(
              id!,
              nameController.text.trim(),
              emailController.text.trim(),
            );
            response = updated.toJson();
            break;

          case 'PATCH':
            final patched = await ApiService.patchUser(
              id!,
              nameController.text.trim(),
            );
            response = patched.toJson();
            break;

          case 'DELETE':
            final success = await ApiService.deleteUser(id!);
            response = {
              'success': success,
              'id': id,
              'message': success
                  ? 'User dengan ID $id berhasil dihapus'
                  : 'User dengan ID $id tidak ditemukan',
            };
            break;
        }
      }

      setState(() {
        result = response;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUser = selectedEntity == 'User';
    final isGet = selectedMethod == 'GET';
    final isPost = selectedMethod == 'POST';
    final isPut = selectedMethod == 'PUT';
    final isPatch = selectedMethod == 'PATCH';

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Method Tester'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request Configuration',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih target model (User / Admin) dan operasi yang dijalankan.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // TARGET MODEL SELECTOR
            const Text(
              'Target Model',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'User',
                  icon: Icon(Icons.person),
                  label: Text('User (1000 + N)'),
                ),
                ButtonSegment(
                  value: 'Admin',
                  icon: Icon(Icons.admin_panel_settings),
                  label: Text('Admin (2000 + N)'),
                ),
              ],
              selected: {selectedEntity},
              onSelectionChanged: (selection) {
                setState(() {
                  selectedEntity = selection.first;
                  selectedMethod = 'GET';
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),

            // METHOD DROPDOWN
            const Text(
              'HTTP Method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.api),
              ),
              items: _methodItems,
              onChanged: (value) {
                setState(() {
                  selectedMethod = value!;
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),

            // ID INPUT
            if (!isPost) ...[
              Text(
                '$selectedEntity ID',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: isUser
                      ? 'Contoh: 1 atau ${ApiService.baseUserId}'
                      : 'Contoh: ${AdminService.baseAdminId}',
                  prefixIcon: const Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // NAME INPUT (USER ONLY: POST, PUT, PATCH)
            if (isUser && (isPost || isPut || isPatch)) ...[
              Text(
                isPatch ? 'Name (Opsional untuk PATCH)' : 'Name',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: isPatch
                      ? 'Kosongkan untuk pakai nama lama + "- Flutter Developer"'
                      : 'Masukkan nama User',
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // EMAIL INPUT (USER ONLY: POST, PUT)
            if (isUser && (isPost || isPut)) ...[
              const Text(
                'Email',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan email User',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // CITY INPUT (USER ONLY: POST)
            if (isUser && isPost) ...[
              const Text(
                'City',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: Jakarta (default: Indonesia)',
                  prefixIcon: Icon(Icons.location_city),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // INFORMATION BOX
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                !isUser
                    ? (isGet
                        ? 'GET Admin: Mengambil detail Admin berdasarkan ID (mulai dari ${AdminService.baseAdminId}).'
                        : 'DELETE Admin: Menghapus data Admin berdasarkan ID.')
                    : isGet
                        ? 'GET User: Mengambil detail User berdasarkan ID.'
                        : isPost
                            ? 'POST User: Menambahkan User baru dengan ID otomatis mulai dari ${ApiService.baseUserId} (1000 + N).'
                            : isPut
                                ? 'PUT User: Mengganti nama dan email User.'
                                : isPatch
                                    ? 'PATCH User: Menambahkan akhiran " - Flutter Developer" pada nama User.'
                                    : 'DELETE User: Menghapus data User berdasarkan ID.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),

            // SEND BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : sendRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  isLoading ? 'Sending Request...' : 'Send Request',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // RESPONSE RESULT
            if (result != null || errorMessage != null) ...[
              const Text(
                'Response Result',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: errorMessage != null
                      ? Colors.red.withOpacity(0.08)
                      : Colors.green.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: errorMessage != null ? Colors.red : Colors.green,
                  ),
                ),
                child: SelectableText(
                  errorMessage != null
                      ? errorMessage!
                      : const JsonEncoder.withIndent('  ').convert(result),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}