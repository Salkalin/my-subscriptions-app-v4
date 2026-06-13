import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const _databaseName = 'my_subscriptions.db';
  static const _databaseVersion = 13;

  Database? _database;

  Future<Database> get database async {
    final existingDatabase = _database;
    if (existingDatabase != null) return existingDatabase;

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    final openedDatabase = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );

    _database = openedDatabase;
    return openedDatabase;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE app_meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        seen_onboarding INTEGER NOT NULL,
        is_logged_in INTEGER NOT NULL,
        phone TEXT,
        display_name TEXT,
        profile_email TEXT,
        profile_birth_date TEXT,
        profile_age INTEGER,
        auth_passcode TEXT NOT NULL DEFAULT '123456',
        wallet_balance REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        notify_7_days INTEGER NOT NULL,
        notify_3_days INTEGER NOT NULL,
        notify_1_day INTEGER NOT NULL,
        sound_notifications INTEGER NOT NULL,
        face_id_enabled INTEGER NOT NULL,
        timezone TEXT NOT NULL,
        auto_top_up_enabled INTEGER NOT NULL,
        auto_top_up_threshold REAL NOT NULL,
        auto_top_up_amount REAL NOT NULL,
        theme_mode TEXT NOT NULL,
        accent_color_value INTEGER NOT NULL,
        background_color_value INTEGER NOT NULL,
        profile_subscriptions_visibility TEXT NOT NULL,
        profile_achievements_visibility TEXT NOT NULL,
        profile_points_visibility TEXT NOT NULL,
        profile_challenge_visibility TEXT NOT NULL,
        profile_show_points INTEGER NOT NULL,
        profile_show_challenge INTEGER NOT NULL,
        biometric_enabled INTEGER NOT NULL,
        tariff_plan TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE subscription_categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE subscriptions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL,
        period TEXT NOT NULL,
        next_payment_date INTEGER NOT NULL,
        is_active INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE wallet_transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date INTEGER NOT NULL,
        type TEXT NOT NULL,
        subscription_id TEXT,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE app_notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        is_read INTEGER NOT NULL,
        type TEXT NOT NULL,
        source_key TEXT,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE purchased_rewards (
        id TEXT PRIMARY KEY,
        reward_id TEXT NOT NULL,
        title TEXT NOT NULL,
        points_cost INTEGER NOT NULL,
        activation_code TEXT NOT NULL,
        purchased_at INTEGER NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE profile_friend_states (
        friend_key TEXT PRIMARY KEY,
        relation TEXT NOT NULL,
        is_hidden INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE merchant_subscriptions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        period TEXT NOT NULL,
        subscribers INTEGER NOT NULL,
        earned REAL NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_subscriptions_next_payment_date '
      'ON subscriptions(next_payment_date)',
    );

    await db.execute(
      'CREATE INDEX idx_transactions_date ON wallet_transactions(date)',
    );

    await db.execute(
      'CREATE INDEX idx_notifications_created_at ON app_notifications(created_at)',
    );


    await db.execute(
      'CREATE INDEX idx_purchased_rewards_purchased_at '
      'ON purchased_rewards(purchased_at)',
    );

    await db.execute(
      'CREATE INDEX idx_profile_friend_states_updated_at '
      'ON profile_friend_states(updated_at)',
    );
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE user_profile ADD COLUMN display_name TEXT',
      );
    }

    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE user_settings '
        'ADD COLUMN accent_color_value INTEGER NOT NULL DEFAULT 4294538006',
      );
    }

    if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE user_settings '
        'ADD COLUMN background_color_value INTEGER NOT NULL DEFAULT 4294506483',
      );
    }

    if (oldVersion < 5) {
      await db.execute(
        'ALTER TABLE user_profile ADD COLUMN profile_email TEXT',
      );
      await db.execute(
        'ALTER TABLE user_profile ADD COLUMN profile_age INTEGER',
      );
    }

    if (oldVersion < 6) {
      await db.execute(
        'ALTER TABLE user_profile ADD COLUMN profile_birth_date TEXT',
      );
    }

    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS purchased_rewards (
          id TEXT PRIMARY KEY,
          reward_id TEXT NOT NULL,
          title TEXT NOT NULL,
          points_cost INTEGER NOT NULL,
          activation_code TEXT NOT NULL,
          purchased_at INTEGER NOT NULL,
          sort_order INTEGER NOT NULL
        )
      ''');
      await db.execute(
        'CREATE INDEX idx_purchased_rewards_purchased_at '
        'ON purchased_rewards(purchased_at)',
      );
    }

    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE profile_friend_states (
          friend_key TEXT PRIMARY KEY,
          relation TEXT NOT NULL,
          is_hidden INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          sort_order INTEGER NOT NULL
        )
      ''');
      await db.execute(
        'CREATE INDEX idx_profile_friend_states_updated_at '
        'ON profile_friend_states(updated_at)',
      );
    }

    if (oldVersion < 9) {
      await db.execute(
        "ALTER TABLE user_settings ADD COLUMN profile_subscriptions_visibility TEXT NOT NULL DEFAULT 'Друзья'",
      );
      await db.execute(
        "ALTER TABLE user_settings ADD COLUMN profile_achievements_visibility TEXT NOT NULL DEFAULT 'Все'",
      );
      await db.execute(
        'ALTER TABLE user_settings ADD COLUMN profile_show_points INTEGER NOT NULL DEFAULT 1',
      );
      await db.execute(
        'ALTER TABLE user_settings ADD COLUMN profile_show_challenge INTEGER NOT NULL DEFAULT 1',
      );
    }

    if (oldVersion < 10) {
      await db.execute(
        "ALTER TABLE user_profile ADD COLUMN auth_passcode TEXT NOT NULL DEFAULT '123456'",
      );
    }

    if (oldVersion < 11) {
      await db.execute(
        "ALTER TABLE user_settings ADD COLUMN tariff_plan TEXT NOT NULL DEFAULT 'basic'",
      );
    }


    if (oldVersion < 12) {
      await db.execute(
        'ALTER TABLE user_settings ADD COLUMN sound_notifications INTEGER NOT NULL DEFAULT 1',
      );
    }

    if (oldVersion < 13) {
      await db.execute(
        "ALTER TABLE user_settings ADD COLUMN profile_points_visibility TEXT NOT NULL DEFAULT 'Все'",
      );
      await db.execute(
        "ALTER TABLE user_settings ADD COLUMN profile_challenge_visibility TEXT NOT NULL DEFAULT 'Друзья'",
      );
      await db.execute(
        'ALTER TABLE user_settings ADD COLUMN biometric_enabled INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future<void> close() async {
    final existingDatabase = _database;
    if (existingDatabase == null) return;

    await existingDatabase.close();
    _database = null;
  }
}
