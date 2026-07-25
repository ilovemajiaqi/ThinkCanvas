// DAO 数据库连接注入器
// 生产环境默认用 LocalDb 单例;单测可注入 sqflite_common_ffi 内存库
import 'package:sqflite/sqflite.dart';

import '../../core/harness/local_db.dart';

typedef DbProvider = Future<Database> Function();

/// 默认连接:全局 LocalDb 单例
DbProvider defaultDbProvider() => () => LocalDb().db;
