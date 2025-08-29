import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = 'movie_downloads.db';
  static const _databaseVersion = 1;

  static const table = 'downloads';
  
  static const columnId = 'id';
  static const columnTitle = 'title';
  static const columnType = 'type';
  static const columnEpisode = 'episode';
  static const columnSize = 'size';
  static const columnProgress = 'progress';
  static const columnDownloaded = 'downloaded';
  static const columnDateAdded = 'date_added';
  static const columnFilePath = 'file_path';
  static const columnDownloadUrl = 'download_url';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnTitle TEXT NOT NULL,
        $columnType TEXT NOT NULL,
        $columnEpisode TEXT,
        $columnSize TEXT NOT NULL,
        $columnProgress REAL DEFAULT 0,
        $columnDownloaded INTEGER DEFAULT 0,
        $columnDateAdded TEXT NOT NULL,
        $columnFilePath TEXT,
        $columnDownloadUrl TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertDownload(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(table, {
      columnTitle: row['title'],
      columnType: row['type'],
      columnEpisode: row['episode'] ?? '',
      columnSize: row['size'],
      columnDownloadUrl: row['videoUrl'],
      columnProgress: 0.0,
      columnDownloaded: 0,
      columnDateAdded: DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getActiveDownloads() async {
    final db = await database;
    return await db.query(
      table,
      where: '$columnDownloaded = ?',
      whereArgs: [0],
      orderBy: '$columnDateAdded DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getCompletedDownloads() async {
    final db = await database;
    return await db.query(
      table,
      where: '$columnDownloaded = ?',
      whereArgs: [1],
      orderBy: '$columnDateAdded DESC',
    );
  }

  Future<int> updateProgress(int id, double progress) async {
    final db = await database;
    return await db.update(
      table,
      {columnProgress: progress},
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<int> completeDownload(int id, String filePath) async {
    final db = await database;
    return await db.update(
      table,
      {
        columnDownloaded: 1,
        columnProgress: 1.0,
        columnFilePath: filePath,
      },
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteDownload(int id) async {
    final db = await database;
    return await db.delete(
      table,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }
}