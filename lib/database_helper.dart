import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';// Database Helper
import 'models/trackpoint.dart';
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('track_points.db');
    return _database!;
  }

  // Initialize database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Create database tables
  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE track_points (
        id $idType,
        name $textType,
        description $textType,
        latitude $realType,
        longitude $realType,
        score $integerType CHECK(score >= 1 AND score <= 5),
        createdAt $textType
      )
    ''');

  }

  // CRUD Operations

  // Create - Insert a track point
  Future<TrackPoint> create(TrackPoint trackPoint) async {
    final db = await instance.database;
    final id = await db.insert('track_points', trackPoint.toMap());
    return trackPoint.copyWith(id: id);
  }

  // Read - Get single track point by ID
  Future<TrackPoint?> read(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'track_points',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return TrackPoint.fromMap(maps.first);
    }
    return null;
  }

  // Read - Get all track points
  Future<List<TrackPoint>> readAll() async {
    final db = await instance.database;
    const orderBy = 'createdAt DESC';
    final result = await db.query('track_points', orderBy: orderBy);
    return result.map((map) => TrackPoint.fromMap(map)).toList();
  }

  // Delete - Delete a track point by ID
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'track_points',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete - Delete all track points
  Future<int> deleteAll() async {
    final db = await instance.database;
    return await db.delete('track_points');
  }

  // Close database
  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}


  