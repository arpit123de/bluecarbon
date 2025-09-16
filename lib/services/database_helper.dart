import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'bluecarbon.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pending_uploads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL,
        image_path TEXT NOT NULL,
        lat REAL NOT NULL,
        lon REAL NOT NULL,
        timestamp TEXT NOT NULL,
        retry_count INTEGER DEFAULT 0,
        status TEXT DEFAULT 'pending'
      )
    ''');
  }

  Future<int> insertPendingUpload({
    required int projectId,
    required String imagePath,
    required double lat,
    required double lon,
  }) async {
    final db = await database;
    return await db.insert(
      'pending_uploads',
      {
        'project_id': projectId,
        'image_path': imagePath,
        'lat': lat,
        'lon': lon,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<List<Map<String, dynamic>>> getPendingUploads() async {
    final db = await database;
    return await db.query(
      'pending_uploads',
      where: 'status = ? AND retry_count < ?',
      whereArgs: ['pending', 3],
      orderBy: 'timestamp ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllUploads() async {
    final db = await database;
    return await db.query(
      'pending_uploads',
      orderBy: 'timestamp DESC',
    );
  }

  Future<void> markUploadComplete(int id) async {
    final db = await database;
    await db.update(
      'pending_uploads',
      {'status': 'completed'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> incrementRetryCount(int id) async {
    final db = await database;
    await db.rawUpdate('''
      UPDATE pending_uploads 
      SET retry_count = retry_count + 1 
      WHERE id = ?
    ''', [id]);
  }
}