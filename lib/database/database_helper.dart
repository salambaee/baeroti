import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'database_baeroti.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        price BIGINT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerName TEXT NOT NULL,
        customerPhone TEXT,
        latitude VARCHAR(50) NOT NULL,
        longitude VARCHAR(50) NOT NULL,
        quantity INTEGER NOT NULL,
        product_id INTEGER NOT NULL
      )
    ''');

    await db.insert('products', {
      'name': 'Roti Tawar',
      'description': 'Roti tawar lembut dan segar',
      'price': 5000
    });

    await db.insert('products', {
      'name': 'Roti Coklat',
      'description': 'Roti manis dengan isi coklat',
      'price': 8000
    });

    await db.insert('products', {
      'name': 'Kue Keju',
      'description': 'Kue lembut dengan topping keju',
      'price': 12000
    });

    await db.insert('products', {
      'name': 'Roti Manis',
      'description': 'Roti manis dengan selai di dalamnya',
      'price': 7000
    });

    await db.insert('products', {
      'name': 'Donat Coklat',
      'description': 'Donat empuk dengan lapisan coklat',
      'price': 6000
    });
  }

  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('products', product);
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await database;
    return await db.query('products');
  }

  Future<int> updateProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.update(
      'products',
      product,
      where: 'id = ?',
      whereArgs: [product['id']],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertOrder(Map<String, dynamic> order) async {
    final db = await database;
    return await db.insert('orders', order);
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT o.id, o.customer_name, o.customer_phone, o.latitude, o.longitude,
             o.quantity, p.name AS product_name, p.price
      FROM orders o
      INNER JOIN products p ON o.product_id = p.id
    ''');
  }

}