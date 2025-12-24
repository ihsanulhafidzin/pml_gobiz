import 'package:flutter/material.dart';
import '../../services/user_service.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  final UserService _userService = UserService.instance;

  late Future<List<Map<String, dynamic>>> _futureUsers;

  @override
  void initState() {
    super.initState();
    _futureUsers = _userService.getUsers(); // langsung ambil
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar User")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureUsers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final users = (snapshot.data ?? [])
              .where(
                (u) => (u["role"]?.toString().toLowerCase() ?? "") != "admin",
              )
              .toList();

          if (users.isEmpty) {
            return const Center(child: Text("Belum ada user."));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text("ID")),
                DataColumn(label: Text("Name")),
                DataColumn(label: Text("Role")),
                DataColumn(label: Text("Password")),
                DataColumn(label: Text("Email")),
                DataColumn(label: Text("Company")),
              ],
              rows: users.map((u) {
                return DataRow(
                  cells: [
                    DataCell(Text(u["\$id"]?.toString() ?? "-")),
                    DataCell(Text(u["name"]?.toString() ?? "-")),
                    DataCell(Text(u["role"]?.toString() ?? "-")),
                    DataCell(Text(u["password"]?.toString() ?? "-")),
                    DataCell(Text(u["email"]?.toString() ?? "-")),

                    // ==========================
                    // FIX: ambil nama perusahaan dari relasi
                    // ==========================
                    DataCell(
                      Text(u["companyId"]?["companyName"]?.toString() ?? "-"),
                    ),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
