import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class AccountDBHelper {
  static const _databaseName = 'account.db';
  static const _databaseVersion = 1;

  static const table = 'account';
  
  static const columnId = 'id';
  static const columnName = 'name';
  static const columnEmail = 'email';
  static const columnDob = 'dob';
  static const columnPhone = 'phone';
  static const columnPassword = 'password';
  static const columnProfileImagePath = 'profile_image_path';

  // Singleton pattern
  AccountDBHelper._privateConstructor();
  static final AccountDBHelper instance = AccountDBHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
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
        $columnName TEXT NOT NULL,
        $columnEmail TEXT NOT NULL,
        $columnDob TEXT NOT NULL,
        $columnPhone TEXT NOT NULL,
        $columnPassword TEXT,
        $columnProfileImagePath TEXT
      )
    ''');

    // Insert initial account data
    await db.insert(table, {
      columnName: 'Nguyễn Văn A',
      columnEmail: 'user@gmail.com',
      columnDob: '01/06/2005',
      columnPhone: '0123456789',
      columnPassword: '',
    });
  }

  // Get account info
  Future<Map<String, dynamic>> getAccountInfo() async {
    final db = await instance.database;
    final results = await db.query(table, limit: 1);
    return results.isNotEmpty ? results.first : {};
  }

  // Update account info
  Future<int> updateAccountInfo(Map<String, dynamic> data) async {
    final db = await instance.database;
    
    // Remove empty password to avoid overwriting with empty string
    if (data.containsKey(columnPassword) && (data[columnPassword] == null || data[columnPassword].isEmpty)) {
      data.remove(columnPassword);
    }
    
    return await db.update(
      table,
      data,
      where: '$columnId = ?',
      whereArgs: [1], // Assuming you only have one account
    );
  }

  // Update profile image path
  Future<int> updateProfileImage(String? imagePath) async {
    final db = await instance.database;
    return await db.update(
      table,
      {columnProfileImagePath: imagePath},
      where: '$columnId = ?',
      whereArgs: [1],
    );
  }
}