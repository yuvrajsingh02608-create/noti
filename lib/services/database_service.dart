import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:pingwise/models/notification_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pingwise.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final fullPath = join(dbPath, filePath);

    return await openDatabase(
      fullPath,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app TEXT,
        title TEXT,
        body TEXT,
        priority TEXT,
        reason TEXT,
        action TEXT,
        emoji TEXT,
        timestamp INTEGER,
        isRead INTEGER DEFAULT 0,
        isSnoozed INTEGER DEFAULT 0
      )
    ''');
  }

  Future<int> insert(NotificationModel n) async {
    final db = await instance.database;
    return await db.insert('notifications', n.toMap());
  }

  Future<List<NotificationModel>> getByPriority(String priority) async {
    final db = await instance.database;
    final res = await db.query(
      'notifications',
      where: 'priority = ? AND isRead = 0 AND isSnoozed = 0',
      whereArgs: [priority],
      orderBy: 'timestamp DESC',
    );
    return res.map((json) => NotificationModel.fromMap(json)).toList();
  }

  Future<int> markRead(int id) async {
    final db = await instance.database;
    return await db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markSnoozed(int id) async {
    final db = await instance.database;
    return await db.update(
      'notifications',
      {'isSnoozed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, int>> getTodayStats() async {
    final db = await instance.database;
    final now = DateTime.now();
    final todayStart =
        DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;

    final totalRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE timestamp >= ?',
        [todayStart]);
    final importantRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE priority = ? AND isRead = 0 AND isSnoozed = 0 AND timestamp >= ?',
        ['IMPORTANT', todayStart]);
    final digestRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE priority = ? AND isRead = 0 AND isSnoozed = 0 AND timestamp >= ?',
        ['DIGEST', todayStart]);
    final spamRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE priority = ? AND isRead = 0 AND isSnoozed = 0 AND timestamp >= ?',
        ['SPAM', todayStart]);
    final readRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifications WHERE isRead = 1 AND timestamp >= ?',
        [todayStart]);

    final total = Sqflite.firstIntValue(totalRes) ?? 0;
    final important = Sqflite.firstIntValue(importantRes) ?? 0;
    final digest = Sqflite.firstIntValue(digestRes) ?? 0;
    final spam = Sqflite.firstIntValue(spamRes) ?? 0;
    final read = Sqflite.firstIntValue(readRes) ?? 0;

    return {
      'total': total,
      'important': important,
      'digest': digest,
      'spam': spam,
      'actionRate': total > 0 ? ((read / total) * 100).toInt() : 0,
    };
  }

  Future<int> deleteOlderThan7Days() async {
    final db = await instance.database;
    final sevenDaysAgo =
        DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch;
    return await db.delete(
      'notifications',
      where: 'timestamp < ?',
      whereArgs: [sevenDaysAgo],
    );
  }
}
