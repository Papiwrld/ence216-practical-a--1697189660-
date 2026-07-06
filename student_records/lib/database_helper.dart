import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'student.dart';

class DatabaseHelper {
  DatabaseHelper._(); // private constructor
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init(); // open only once
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'student_records.db'),
      version: 2, // Incremented for migration challenge
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students(
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            indexNo   TEXT NOT NULL UNIQUE,
            fullName  TEXT NOT NULL,
            programme TEXT NOT NULL,
            level     INTEGER NOT NULL,
            email     TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE students ADD COLUMN email TEXT');
        }
      },
    );
  }

  // CREATE
  Future<int> insertStudent(Student s) async {
    final db = await database;
    return db.insert(
      'students',
      s.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ
  Future<List<Student>> allStudents({String? searchTerm}) async {
    final db = await database;
    List<Map<String, Object?>> rows;

    if (searchTerm != null && searchTerm.isNotEmpty) {
      rows = await db.query(
        'students',
        where: 'fullName LIKE ?',
        whereArgs: ['%$searchTerm%'],
        orderBy: 'fullName ASC',
      );
    } else {
      rows = await db.query('students', orderBy: 'fullName ASC');
    }

    return rows.map(Student.fromMap).toList();
  }

  // UPDATE
  Future<int> updateStudent(Student s) async {
    final db = await database;
    return db.update(
      'students',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  // DELETE
  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // STATISTICS (Challenge)
  Future<List<Map<String, dynamic>>> getStatistics() async {
    final db = await database;
    return db.rawQuery('SELECT level, COUNT(*) AS n FROM students GROUP BY level');
  }
}
