import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'student.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ensure database initialization as per Checkpoint 1
  await DatabaseHelper.instance.database;
  runApp(const RecordsApp());
}

class RecordsApp extends StatelessWidget {
  const RecordsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Student Records',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF002060),
          useMaterial3: true,
        ),
        home: const StudentListPage(),
      );
}

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});
  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  final _dbh = DatabaseHelper.instance;
  List<Student> _students = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh({String? searchTerm}) async {
    final data = await _dbh.allStudents(searchTerm: searchTerm);
    if (!mounted) return;
    setState(() {
      _students = data;
      _loading = false;
    });
  }

  Future<void> _showStatistics() async {
    final stats = await _dbh.getStatistics();
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Statistics by Level'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: stats.map((stat) {
            return Text('Level ${stat['level']}: ${stat['n']} students');
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm({Student? existing}) async {
    final indexCtrl = TextEditingController(text: existing?.indexNo ?? '');
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    final progCtrl = TextEditingController(text: existing?.programme ?? '');
    final levelCtrl = TextEditingController(text: existing?.level.toString() ?? '100');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                existing == null ? 'Add Student' : 'Edit Student',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              TextField(
                controller: indexCtrl,
                decoration: const InputDecoration(labelText: 'Index number'),
              ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              TextField(
                controller: progCtrl,
                decoration: const InputDecoration(labelText: 'Programme'),
              ),
              TextField(
                controller: levelCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Level (100–400)'),
              ),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final student = Student(
                    id: existing?.id,
                    indexNo: indexCtrl.text.trim(),
                    fullName: nameCtrl.text.trim(),
                    programme: progCtrl.text.trim(),
                    level: int.tryParse(levelCtrl.text) ?? 100,
                    email: emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
                  );
                  if (existing == null) {
                    await _dbh.insertStudent(student);
                  } else {
                    await _dbh.updateStudent(student);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(existing == null ? 'Save' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
    // re-query the DB, then setState() inside _refresh
    _refresh(searchTerm: _searchController.text);
  }

  Future<void> _confirmDelete(Student s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${s.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _dbh.deleteStudent(s.id!);
      _refresh(searchTerm: _searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Records'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistics',
            onPressed: _showStatistics,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by full name...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                _refresh(searchTerm: val);
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _students.isEmpty
                    ? const Center(child: Text('No students found — tap +'))
                    : ListView.builder(
                        itemCount: _students.length,
                        itemBuilder: (context, i) {
                          final s = _students[i];
                          return ListTile(
                            leading: CircleAvatar(child: Text('${s.level ~/ 100}')),
                            title: Text(s.fullName),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${s.indexNo} — ${s.programme}'),
                                if (s.email != null) Text(s.email!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            onTap: () => _openForm(existing: s),
                            onLongPress: () => _confirmDelete(s),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
