/// SQLite table names, schema version, and DDL definitions for StyliQ.
class DbSchema {
  DbSchema._();

  static const int currentVersion = 3;
  static const String databaseName = 'styliq_atelier.db';

  // Table names
  static const String userProfile = 'user_profile';
  static const String styleProfile = 'style_profile';
  static const String clothingCategories = 'clothing_categories';
  static const String clothingItems = 'clothing_items';
  static const String outfits = 'outfits';
  static const String outfitItems = 'outfit_items';
  static const String favorites = 'favorites';
  static const String notifications = 'notifications';
  static const String userPreferences = 'user_preferences';

  /// Creates the full v1 schema (used for migration tests from v1 -> v2).
  static const List<String> v1Statements = [
    '''
    CREATE TABLE IF NOT EXISTS $userProfile (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      handle TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      phone TEXT NOT NULL DEFAULT '',
      styling_bias TEXT NOT NULL DEFAULT 'Feminine',
      city TEXT NOT NULL DEFAULT 'Paris, France',
      avatar_path TEXT,
      is_guest INTEGER NOT NULL DEFAULT 0,
      is_authenticated INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $styleProfile (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      preferred_styles_json TEXT NOT NULL DEFAULT '[]',
      preferred_fits_json TEXT NOT NULL DEFAULT '[]',
      preferred_colors_json TEXT NOT NULL DEFAULT '[]',
      avoided_colors_json TEXT NOT NULL DEFAULT '[]',
      favorite_categories_json TEXT NOT NULL DEFAULT '[]',
      formality_level TEXT NOT NULL DEFAULT 'Smart Casual',
      climate_rigidity TEXT NOT NULL DEFAULT 'Balanced',
      silhouette_volume TEXT NOT NULL DEFAULT 'Relaxed',
      stylist_directives TEXT NOT NULL DEFAULT '',
      selected_occasion TEXT NOT NULL DEFAULT 'Work & Executive',
      atmospheric_filter_enabled INTEGER NOT NULL DEFAULT 1,
      moodboard_image_paths_json TEXT NOT NULL DEFAULT '[]',
      updated_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES $userProfile(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $clothingCategories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      slug TEXT NOT NULL UNIQUE,
      name_en TEXT NOT NULL,
      name_ar TEXT NOT NULL,
      parent_id INTEGER,
      sort_order INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (parent_id) REFERENCES $clothingCategories(id) ON DELETE SET NULL
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $clothingItems (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE,
      user_id INTEGER NOT NULL DEFAULT 1,
      category_id INTEGER NOT NULL,
      subcategory_id INTEGER,
      name TEXT NOT NULL,
      name_ar TEXT NOT NULL DEFAULT '',
      item_type TEXT NOT NULL DEFAULT '',
      color_name TEXT NOT NULL,
      color_name_ar TEXT NOT NULL DEFAULT '',
      color_hex TEXT NOT NULL DEFAULT '#C9A876',
      secondary_color TEXT NOT NULL DEFAULT '',
      brand TEXT NOT NULL DEFAULT '',
      size TEXT NOT NULL DEFAULT '',
      material TEXT NOT NULL DEFAULT '',
      material_ar TEXT NOT NULL DEFAULT '',
      pattern TEXT NOT NULL DEFAULT 'Solid',
      season TEXT NOT NULL DEFAULT 'All-Season',
      style TEXT NOT NULL DEFAULT 'Minimal Classic',
      occasion TEXT NOT NULL DEFAULT 'Everyday',
      edition TEXT NOT NULL DEFAULT 'ATELIER ARCHIVE',
      image_path TEXT NOT NULL,
      is_asset_image INTEGER NOT NULL DEFAULT 0,
      is_curated INTEGER NOT NULL DEFAULT 0,
      is_favorite INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES $userProfile(id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES $clothingCategories(id) ON DELETE RESTRICT,
      FOREIGN KEY (subcategory_id) REFERENCES $clothingCategories(id) ON DELETE SET NULL
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $outfits (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE,
      user_id INTEGER NOT NULL DEFAULT 1,
      title TEXT NOT NULL,
      title_ar TEXT NOT NULL DEFAULT '',
      subtitle TEXT NOT NULL DEFAULT '',
      subtitle_ar TEXT NOT NULL DEFAULT '',
      occasion TEXT NOT NULL DEFAULT 'Casual',
      season TEXT NOT NULL DEFAULT 'Autumn / Winter',
      style_tag TEXT NOT NULL DEFAULT 'Minimal Classic',
      palette_json TEXT NOT NULL DEFAULT '[]',
      match_pct INTEGER NOT NULL DEFAULT 95,
      cover_image_path TEXT NOT NULL DEFAULT 'assets/images/splash_cashmere.jpg',
      is_cover_asset INTEGER NOT NULL DEFAULT 1,
      is_saved INTEGER NOT NULL DEFAULT 0,
      is_todays_pick INTEGER NOT NULL DEFAULT 0,
      scheduled_date TEXT,
      notes TEXT NOT NULL DEFAULT '',
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES $userProfile(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $favorites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL DEFAULT 1,
      target_type TEXT NOT NULL CHECK (target_type IN ('clothing_item', 'outfit')),
      target_id INTEGER NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES $userProfile(id) ON DELETE CASCADE,
      UNIQUE (user_id, target_type, target_id)
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $userPreferences (
      pref_key TEXT PRIMARY KEY,
      pref_value TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
  ];

  /// Additional tables, columns, and indexes introduced in schema v2.
  static const List<String> v2Tables = [
    '''
    CREATE TABLE IF NOT EXISTS $outfitItems (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      outfit_id INTEGER NOT NULL,
      clothing_item_id INTEGER NOT NULL,
      slot_label TEXT NOT NULL DEFAULT 'PIECE',
      sort_order INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (outfit_id) REFERENCES $outfits(id) ON DELETE CASCADE,
      FOREIGN KEY (clothing_item_id) REFERENCES $clothingItems(id) ON DELETE CASCADE,
      UNIQUE (outfit_id, clothing_item_id)
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS $notifications (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL DEFAULT 1,
      category TEXT NOT NULL,
      tag TEXT NOT NULL,
      tag_ar TEXT NOT NULL DEFAULT '',
      title TEXT NOT NULL,
      title_ar TEXT NOT NULL DEFAULT '',
      body TEXT NOT NULL,
      body_ar TEXT NOT NULL DEFAULT '',
      time_label TEXT NOT NULL,
      time_label_ar TEXT NOT NULL DEFAULT '',
      is_read INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES $userProfile(id) ON DELETE CASCADE
    )
    ''',
  ];

  static const List<String> v2Indexes = [
    'CREATE INDEX IF NOT EXISTS idx_clothing_items_user ON $clothingItems(user_id)',
    'CREATE INDEX IF NOT EXISTS idx_clothing_items_category ON $clothingItems(category_id)',
    'CREATE INDEX IF NOT EXISTS idx_clothing_items_subcategory ON $clothingItems(subcategory_id)',
    'CREATE INDEX IF NOT EXISTS idx_clothing_items_favorite ON $clothingItems(is_favorite)',
    'CREATE INDEX IF NOT EXISTS idx_clothing_items_season ON $clothingItems(season)',
    'CREATE INDEX IF NOT EXISTS idx_clothing_items_style ON $clothingItems(style)',
    'CREATE INDEX IF NOT EXISTS idx_categories_parent ON $clothingCategories(parent_id)',
    'CREATE INDEX IF NOT EXISTS idx_outfits_user ON $outfits(user_id)',
    'CREATE INDEX IF NOT EXISTS idx_outfits_saved ON $outfits(is_saved)',
    'CREATE INDEX IF NOT EXISTS idx_outfit_items_outfit ON $outfitItems(outfit_id)',
    'CREATE INDEX IF NOT EXISTS idx_outfit_items_clothing ON $outfitItems(clothing_item_id)',
    'CREATE INDEX IF NOT EXISTS idx_favorites_user_target ON $favorites(user_id, target_type, target_id)',
    'CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON $notifications(user_id, is_read)',
  ];

  /// Columns and indexes introduced in schema v3: per-account ownership
  /// (`user_profile.firebase_uid`) plus the style onboarding flag and mood.
  static const List<String> v3Indexes = [
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_user_profile_firebase_uid ON $userProfile(firebase_uid)',
  ];
}
