// 学习数据单测共用辅助:内存 SQLite 初始化与打开
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:thinkcanvas/data/db/app_schema.dart';
import 'package:thinkcanvas/data/db/db_provider.dart';

/// 初始化 FFI(SQLite 原生库,用于桌面/CI 单测)
void initTestFfi() {
  sqfliteFfiInit();
}

/// 打开全新内存库(含全部表)
Future<Database> openInMemoryDb() {
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: appDbVersion,
      onCreate: (db, version) => createAllTables(db),
    ),
  );
}

/// 打开 v1 版本旧库(仅 chat 表),用于迁移测试
Future<Database> openV1Db(String path) {
  return databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, version) async {
        await db.execute(createChatTableSql);
        await db.execute(createChatIndexSql);
      },
    ),
  );
}

/// 以 v2 版本打开既有库文件(触发 onUpgrade 迁移)
Future<Database> openV2Db(String path) {
  return databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: appDbVersion,
      onCreate: (db, version) => createAllTables(db),
      onUpgrade: (db, oldVersion, newVersion) =>
          migrateDb(db, oldVersion, newVersion),
    ),
  );
}

/// 将内存库包装为 DbProvider 注入 DAO
DbProvider providerFor(Database db) => () async => db;
