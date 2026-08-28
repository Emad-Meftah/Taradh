import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('store_debt.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE invoices ADD COLUMN notes TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE invoices ADD COLUMN holder_name TEXT');
          
          await db.execute('''
          CREATE TABLE invoice_items_new (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoice_id INTEGER NOT NULL,
            product_id INTEGER,
            custom_product_name TEXT,
            quantity INTEGER NOT NULL,
            price REAL NOT NULL,
            FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE,
            FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE RESTRICT
          )
          ''');
          
          await db.execute('''
          INSERT INTO invoice_items_new (id, invoice_id, product_id, custom_product_name, quantity, price)
          SELECT id, invoice_id, product_id, NULL, quantity, price FROM invoice_items
          ''');
          
          await db.execute('DROP TABLE invoice_items');
          await db.execute('ALTER TABLE invoice_items_new RENAME TO invoice_items');
        }
      },
      onConfigure: _onConfigure,
    );
  }

  Future _onConfigure(Database db) async {
    // Enable foreign key constraints
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE products (
  id $idType,
  name $textType,
  barcode TEXT,
  price $realType,
  stock $intType
  )
''');

    await db.execute('''
CREATE TABLE customers (
  id $idType,
  name $textType,
  phone TEXT,
  total_debt $realType
  )
''');

    await db.execute('''
CREATE TABLE invoices (
  id $idType,
  customer_id INTEGER,
  holder_name TEXT,
  total_amount $realType,
  date $textType,
  is_debt INTEGER NOT NULL,
  notes TEXT,
  FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE SET NULL
  )
''');

    await db.execute('''
CREATE TABLE invoice_items (
  id $idType,
  invoice_id INTEGER NOT NULL,
  product_id INTEGER,
  custom_product_name TEXT,
  quantity $intType,
  price $realType,
  FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE RESTRICT
  )
''');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
