#!/bin/bash

# ============================================================================
# Ampersand Flutter Starter Template
# Scaffolds a Flutter project with clean architecture, Riverpod, GoRouter,
# Dio, localization, and test examples.
# ============================================================================

set -e

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC}   $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }

# ---------------------------------------------------------------------------
# Validate input
# ---------------------------------------------------------------------------
if [ -z "$1" ]; then
  echo "Usage: ampersand_flutter <project_name>"
  echo ""
  echo "Example: ampersand_flutter my_app"
  exit 1
fi

PROJECT_NAME="$1"
# Convert project name to PascalCase for class names
APP_CLASS=$(echo "$PROJECT_NAME" | sed -E 's/(^|_)([a-z])/\U\2/g')App

if [ -d "$PROJECT_NAME" ]; then
  echo "Error: Directory '$PROJECT_NAME' already exists."
  exit 1
fi

# ---------------------------------------------------------------------------
# 1. Create Flutter project
# ---------------------------------------------------------------------------
info "Creating Flutter project: $PROJECT_NAME"
flutter create "$PROJECT_NAME" --org com.ampersand
cd "$PROJECT_NAME"
PROJECT_DIR=$(pwd)

success "Flutter project created"

# ---------------------------------------------------------------------------
# 2. Update pubspec.yaml
# ---------------------------------------------------------------------------
info "Updating pubspec.yaml with dependencies..."

cat > pubspec.yaml << PUBSPEC
name: $PROJECT_NAME
description: "A Flutter project scaffolded with Ampersand Flutter Starter Template."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  flutter_riverpod: ^2.5.1
  dio: ^5.4.0
  freezed_annotation: ^2.4.1
  json_annotation: ^4.9.0
  go_router: ^13.2.0
  flutter_secure_storage: ^9.0.0
  intl: ^0.20.2
  cached_network_image: ^3.3.1
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  build_runner:
  freezed:
  json_serializable:
  mocktail: ^1.0.4
  flutter_lints: ^6.0.0

flutter:
  generate: true
  uses-material-design: true
PUBSPEC

success "pubspec.yaml updated"

# ---------------------------------------------------------------------------
# 3. Create config files
# ---------------------------------------------------------------------------
info "Creating config files..."

cat > l10n.yaml << 'L10N'
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
L10N

cat > analysis_options.yaml << 'ANALYSIS'
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    # prefer_single_quotes: true
ANALYSIS

success "Config files created"

# ---------------------------------------------------------------------------
# 4. Create directory structure
# ---------------------------------------------------------------------------
info "Creating directory structure..."

mkdir -p lib/core/theme
mkdir -p lib/core/network
mkdir -p lib/core/storage
mkdir -p lib/core/utils
mkdir -p lib/shared/widgets
mkdir -p lib/shared/models
mkdir -p lib/router
mkdir -p lib/l10n

# Feature: home
mkdir -p lib/features/home/domain/entities
mkdir -p lib/features/home/domain/repositories
mkdir -p lib/features/home/data/repositories
mkdir -p lib/features/home/presentation/providers
mkdir -p lib/features/home/presentation/screens
mkdir -p lib/features/home/presentation/widgets

# Feature: items
mkdir -p lib/features/items/domain/entities
mkdir -p lib/features/items/domain/repositories
mkdir -p lib/features/items/data/repositories
mkdir -p lib/features/items/presentation/providers
mkdir -p lib/features/items/presentation/screens
mkdir -p lib/features/items/presentation/widgets

# Feature: profile
mkdir -p lib/features/profile/presentation/providers
mkdir -p lib/features/profile/presentation/screens
mkdir -p lib/features/profile/presentation/widgets

# Tests
mkdir -p test/core/theme
mkdir -p test/core/utils
mkdir -p test/helpers
mkdir -p test/features/home/domain/entities
mkdir -p test/features/home/presentation/providers
mkdir -p test/features/home/presentation/screens
mkdir -p test/features/items/domain/entities
mkdir -p test/features/items/presentation/providers
mkdir -p test/features/items/presentation/screens
mkdir -p test/features/profile/presentation/providers
mkdir -p test/features/profile/presentation/screens

# Integration tests
mkdir -p integration_test/helpers

success "Directory structure created"

# ---------------------------------------------------------------------------
# 5. Core modules
# ---------------------------------------------------------------------------
info "Generating core modules..."

# --- core/theme/colors.dart ---
cat > lib/core/theme/colors.dart << 'DART'
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1A73E8);
  static const Color secondary = Color(0xFF34A853);
  static const Color error = Color(0xFFDC3545);
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color border = Color(0xFFDEE2E6);
}
DART

# --- core/theme/app_theme.dart ---
cat > lib/core/theme/app_theme.dart << 'DART'
import 'package:flutter/material.dart';
import 'colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );
}
DART

# --- core/network/api_routes.dart ---
cat > lib/core/network/api_routes.dart << 'DART'
class ApiRoutes {
  ApiRoutes._();

  static const String baseUrl = 'https://api.example.com/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // Items
  static const String items = '/items';
  static String itemDetail(String id) => '/items/$id';
}
DART

# --- core/network/dio_client.dart ---
cat > lib/core/network/dio_client.dart << DART
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_routes.dart';
import 'package:${PROJECT_NAME}/core/storage/secure_storage_service.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(secureStorageServiceProvider);
  return DioClient(storage);
});

class DioClient {
  late final Dio _dio;
  final SecureStorageService _storage;

  DioClient(this._storage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiRoutes.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer \$token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) {
    return _dio.put(path, data: data);
  }

  Future<Response> delete(String path, {dynamic data}) {
    return _dio.delete(path, data: data);
  }
}
DART

# --- core/storage/secure_storage_service.dart ---
cat > lib/core/storage/secure_storage_service.dart << 'DART'
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshTokenKey, value: token);

  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  Future<void> clearAll() => _storage.deleteAll();
}
DART

# --- core/utils/extensions.dart ---
cat > lib/core/utils/extensions.dart << DART
import 'package:flutter/material.dart';
import 'package:${PROJECT_NAME}/l10n/app_localizations.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
}

extension StringExtensions on String {
  String get capitalized =>
      isEmpty ? this : '\${this[0].toUpperCase()}\${substring(1)}';
}
DART

success "Core modules generated"

# ---------------------------------------------------------------------------
# 6. Localization
# ---------------------------------------------------------------------------
info "Generating localization files..."

cat > lib/l10n/app_en.arb << 'ARB'
{
  "@@locale": "en",

  "appTitle": "My App",

  "home": "Home",
  "items": "Items",
  "profile": "Profile",

  "search": "Search",
  "searchPlaceholder": "Search...",
  "noResultsFound": "No results found",

  "errorGeneric": "Error: {error}",
  "@errorGeneric": {
    "placeholders": {
      "error": { "type": "String" }
    }
  },

  "loading": "Loading...",
  "retry": "Retry",

  "settings": "Settings",
  "darkMode": "Dark Mode",
  "language": "Language",
  "about": "About",
  "version": "Version",

  "itemCount": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
  "@itemCount": {
    "placeholders": {
      "count": { "type": "int" }
    }
  }
}
ARB

cat > lib/l10n/app_es.arb << 'ARB'
{
  "@@locale": "es",

  "appTitle": "Mi App",

  "home": "Inicio",
  "items": "Elementos",
  "profile": "Perfil",

  "search": "Buscar",
  "searchPlaceholder": "Buscar...",
  "noResultsFound": "No se encontraron resultados",

  "errorGeneric": "Error: {error}",

  "loading": "Cargando...",
  "retry": "Reintentar",

  "settings": "Configuración",
  "darkMode": "Modo oscuro",
  "language": "Idioma",
  "about": "Acerca de",
  "version": "Versión",

  "itemCount": "{count, plural, =0{Sin elementos} =1{1 elemento} other{{count} elementos}}"
}
ARB

success "Localization files generated"

# ---------------------------------------------------------------------------
# 7. Shared widgets
# ---------------------------------------------------------------------------
info "Generating shared widgets..."

cat > lib/shared/widgets/main_shell.dart << DART
import 'package:flutter/material.dart';
import 'package:${PROJECT_NAME}/core/utils/extensions.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/screens/home_screen.dart';
import 'package:${PROJECT_NAME}/features/items/presentation/screens/items_screen.dart';
import 'package:${PROJECT_NAME}/features/profile/presentation/screens/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _screens = [
    HomeScreen(),
    ItemsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: context.l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_outlined),
            activeIcon: const Icon(Icons.list),
            label: context.l10n.items,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: context.l10n.profile,
          ),
        ],
      ),
    );
  }
}
DART

success "Shared widgets generated"

# ---------------------------------------------------------------------------
# 8. Router
# ---------------------------------------------------------------------------
info "Generating router..."

cat > lib/router/app_router.dart << DART
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/screens/item_detail_screen.dart';
import 'package:${PROJECT_NAME}/shared/widgets/main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => const MainShell(),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/items',
            name: 'items',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const SizedBox.shrink(),
          ),
        ],
      ),
      GoRoute(
        path: '/item/:itemId',
        name: 'itemDetail',
        builder: (context, state) {
          final item = state.extra as Item;
          return ItemDetailScreen(item: item);
        },
      ),
    ],
  );
});
DART

success "Router generated"

# ---------------------------------------------------------------------------
# 9. Feature: home
# ---------------------------------------------------------------------------
info "Generating home feature..."

# --- domain/entities/item.dart ---
cat > lib/features/home/domain/entities/item.dart << 'DART'
class Item {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;

  Item({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
  });
}
DART

# --- domain/repositories/home_repository.dart ---
cat > lib/features/home/domain/repositories/home_repository.dart << DART
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';

abstract class HomeRepository {
  Future<List<Item>> getItems();
}
DART

# --- data/repositories/mock_home_repository.dart ---
cat > lib/features/home/data/repositories/mock_home_repository.dart << DART
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';
import 'package:${PROJECT_NAME}/features/home/domain/repositories/home_repository.dart';

class MockHomeRepository implements HomeRepository {
  @override
  Future<List<Item>> getItems() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Item(id: '1', title: 'First Item', description: 'Description for the first item'),
      Item(id: '2', title: 'Second Item', description: 'Description for the second item'),
      Item(id: '3', title: 'Third Item', description: 'Description for the third item'),
      Item(id: '4', title: 'Fourth Item', description: 'Description for the fourth item'),
      Item(id: '5', title: 'Fifth Item', description: 'Description for the fifth item'),
    ];
  }
}
DART

# --- presentation/providers/home_provider.dart ---
cat > lib/features/home/presentation/providers/home_provider.dart << DART
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/features/home/data/repositories/mock_home_repository.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';
import 'package:${PROJECT_NAME}/features/home/domain/repositories/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return MockHomeRepository();
});

final homeItemsProvider = FutureProvider<List<Item>>((ref) async {
  final repo = ref.read(homeRepositoryProvider);
  return repo.getItems();
});

final selectedItemProvider = StateProvider<Item?>((ref) => null);
DART

# --- presentation/widgets/item_list_tile.dart ---
cat > lib/features/home/presentation/widgets/item_list_tile.dart << DART
import 'package:flutter/material.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';

class ItemListTile extends StatelessWidget {
  final Item item;
  final VoidCallback? onTap;

  const ItemListTile({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(item.title[0]),
      ),
      title: Text(item.title),
      subtitle: Text(item.description),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
DART

# --- presentation/screens/home_screen.dart ---
cat > lib/features/home/presentation/screens/home_screen.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:${PROJECT_NAME}/core/utils/extensions.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/providers/home_provider.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/widgets/item_list_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(homeItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.appTitle),
      ),
      body: itemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Text(context.l10n.noResultsFound),
            );
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ItemListTile(
                item: item,
                onTap: () => context.push(
                  '/item/\${item.id}',
                  extra: item,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text(context.l10n.errorGeneric(error.toString()))),
      ),
    );
  }
}
DART

# --- presentation/screens/item_detail_screen.dart ---
cat > lib/features/home/presentation/screens/item_detail_screen.dart << DART
import 'package:flutter/material.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';

class ItemDetailScreen extends StatelessWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              item.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
DART

success "Home feature generated"

# ---------------------------------------------------------------------------
# 10. Feature: items
# ---------------------------------------------------------------------------
info "Generating items feature..."

# --- domain/entities/product.dart ---
cat > lib/features/items/domain/entities/product.dart << 'DART'
class Product {
  final String id;
  final String name;
  final double price;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
  });
}
DART

# --- domain/repositories/items_repository.dart ---
cat > lib/features/items/domain/repositories/items_repository.dart << DART
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';

abstract class ItemsRepository {
  Future<List<Product>> getProducts();
}
DART

# --- data/repositories/mock_items_repository.dart ---
cat > lib/features/items/data/repositories/mock_items_repository.dart << DART
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';
import 'package:${PROJECT_NAME}/features/items/domain/repositories/items_repository.dart';

class MockItemsRepository implements ItemsRepository {
  @override
  Future<List<Product>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Product(id: '1', name: 'Widget Pro', price: 29.99, category: 'Tools'),
      Product(id: '2', name: 'Gadget Plus', price: 49.99, category: 'Electronics'),
      Product(id: '3', name: 'Service Basic', price: 9.99, category: 'Services'),
    ];
  }
}
DART

# --- presentation/providers/items_provider.dart ---
cat > lib/features/items/presentation/providers/items_provider.dart << DART
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/features/items/data/repositories/mock_items_repository.dart';
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';
import 'package:${PROJECT_NAME}/features/items/domain/repositories/items_repository.dart';

final itemsRepositoryProvider = Provider<ItemsRepository>((ref) {
  return MockItemsRepository();
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.read(itemsRepositoryProvider);
  return repo.getProducts();
});
DART

# --- presentation/screens/items_screen.dart ---
cat > lib/features/items/presentation/screens/items_screen.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/core/utils/extensions.dart';
import 'package:${PROJECT_NAME}/features/items/presentation/providers/items_provider.dart';

class ItemsScreen extends ConsumerWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.items),
      ),
      body: productsAsync.when(
        data: (products) {
          if (products.isEmpty) {
            return Center(
              child: Text(context.l10n.noResultsFound),
            );
          }

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(product.name[0]),
                ),
                title: Text(product.name),
                subtitle: Text(product.category),
                trailing: Text(
                  '\\\$\${product.price.toStringAsFixed(2)}',
                  style: context.textTheme.titleMedium,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text(context.l10n.errorGeneric(error.toString()))),
      ),
    );
  }
}
DART

success "Items feature generated"

# ---------------------------------------------------------------------------
# 11. Feature: profile
# ---------------------------------------------------------------------------
info "Generating profile feature..."

# --- presentation/providers/profile_provider.dart ---
cat > lib/features/profile/presentation/providers/profile_provider.dart << 'DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

final selectedLanguageProvider = StateProvider<String>((ref) => 'en');

final appLocaleProvider = Provider<Locale?>((ref) {
  final lang = ref.watch(selectedLanguageProvider);
  if (lang == 'system') return null;
  return Locale(lang);
});
DART

# --- presentation/screens/profile_screen.dart ---
cat > lib/features/profile/presentation/screens/profile_screen.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/core/utils/extensions.dart';
import 'package:${PROJECT_NAME}/features/profile/presentation/providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.profile),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                'U',
                style: context.textTheme.headlineMedium,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: Text(context.l10n.darkMode),
            secondary: const Icon(Icons.dark_mode),
            value: themeMode == ThemeMode.dark,
            onChanged: (value) {
              ref.read(themeModeProvider.notifier).state =
                  value ? ThemeMode.dark : ThemeMode.light;
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(context.l10n.language),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(context.l10n.about),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(context.l10n.version),
            subtitle: const Text('1.0.0 (1)'),
          ),
        ],
      ),
    );
  }
}
DART

success "Profile feature generated"

# ---------------------------------------------------------------------------
# 12. Main entry point
# ---------------------------------------------------------------------------
info "Generating main.dart..."

cat > lib/main.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/profile/presentation/providers/profile_provider.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: ${APP_CLASS}()));
}

class ${APP_CLASS} extends ConsumerWidget {
  const ${APP_CLASS}({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: '${PROJECT_NAME//_/ }',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
DART

success "main.dart generated"

# ---------------------------------------------------------------------------
# 13. Test helpers
# ---------------------------------------------------------------------------
info "Generating test files..."

cat > test/helpers/l10n_helpers.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/l10n/app_localizations.dart';

/// Wraps a widget with MaterialApp and l10n support for testing.
Widget buildTestApp(
  Widget child, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}
DART

# --- core/theme/app_theme_test.dart ---
cat > test/core/theme/app_theme_test.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses Material3', () {
      expect(AppTheme.light.useMaterial3, isTrue);
    });

    test('dark theme uses Material3', () {
      expect(AppTheme.dark.useMaterial3, isTrue);
    });

    test('light theme has light brightness', () {
      expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    });

    test('dark theme has dark brightness', () {
      expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    });

    test('app bar is center-titled', () {
      expect(AppTheme.light.appBarTheme.centerTitle, isTrue);
      expect(AppTheme.dark.appBarTheme.centerTitle, isTrue);
    });
  });
}
DART

# --- core/utils/extensions_test.dart ---
cat > test/core/utils/extensions_test.dart << DART
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/core/utils/extensions.dart';

void main() {
  group('StringExtensions', () {
    test('capitalized capitalizes first letter', () {
      expect('hello'.capitalized, 'Hello');
    });

    test('capitalized handles empty string', () {
      expect(''.capitalized, '');
    });

    test('capitalized handles single character', () {
      expect('a'.capitalized, 'A');
    });

    test('capitalized preserves already capitalized string', () {
      expect('Hello'.capitalized, 'Hello');
    });
  });
}
DART

# --- Entity tests ---
cat > test/features/home/domain/entities/item_test.dart << DART
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';

void main() {
  group('Item', () {
    test('can be created with required fields', () {
      final item = Item(
        id: '1',
        title: 'Test Item',
        description: 'A test description',
      );

      expect(item.id, '1');
      expect(item.title, 'Test Item');
      expect(item.description, 'A test description');
      expect(item.imageUrl, isNull);
    });

    test('can be created with optional imageUrl', () {
      final item = Item(
        id: '1',
        title: 'Test Item',
        description: 'A test description',
        imageUrl: 'https://example.com/image.png',
      );

      expect(item.imageUrl, 'https://example.com/image.png');
    });
  });
}
DART

cat > test/features/items/domain/entities/product_test.dart << DART
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';

void main() {
  group('Product', () {
    test('can be created with required fields', () {
      final product = Product(
        id: '1',
        name: 'Widget Pro',
        price: 29.99,
        category: 'Tools',
      );

      expect(product.id, '1');
      expect(product.name, 'Widget Pro');
      expect(product.price, 29.99);
      expect(product.category, 'Tools');
    });
  });
}
DART

# --- Provider tests ---
cat > test/features/home/presentation/providers/home_provider_test.dart << DART
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';
import 'package:${PROJECT_NAME}/features/home/domain/repositories/home_repository.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/providers/home_provider.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository mockRepo;
  late ProviderContainer container;

  final testItems = [
    Item(id: '1', title: 'First', description: 'Desc 1'),
    Item(id: '2', title: 'Second', description: 'Desc 2'),
  ];

  setUp(() {
    mockRepo = MockHomeRepository();
    container = ProviderContainer(
      overrides: [
        homeRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('homeItemsProvider', () {
    test('returns list of items on success', () async {
      when(() => mockRepo.getItems()).thenAnswer((_) async => testItems);

      final result = await container.read(homeItemsProvider.future);

      expect(result, hasLength(2));
      expect(result.first.title, 'First');
      expect(result.last.title, 'Second');
      verify(() => mockRepo.getItems()).called(1);
    });

    test('returns empty list when no items available', () async {
      when(() => mockRepo.getItems()).thenAnswer((_) async => []);

      final result = await container.read(homeItemsProvider.future);

      expect(result, isEmpty);
    });

    test('throws when repository fails', () async {
      when(() => mockRepo.getItems()).thenThrow(Exception('Network error'));

      expect(
        () => container.read(homeItemsProvider.future),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('selectedItemProvider', () {
    test('initial value is null', () {
      final selected = container.read(selectedItemProvider);
      expect(selected, isNull);
    });

    test('can be updated with an item', () {
      container.read(selectedItemProvider.notifier).state = testItems.first;

      final selected = container.read(selectedItemProvider);
      expect(selected?.id, '1');
    });

    test('can be reset to null', () {
      container.read(selectedItemProvider.notifier).state = testItems.first;
      container.read(selectedItemProvider.notifier).state = null;

      final selected = container.read(selectedItemProvider);
      expect(selected, isNull);
    });
  });
}
DART

cat > test/features/items/presentation/providers/items_provider_test.dart << DART
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';
import 'package:${PROJECT_NAME}/features/items/domain/repositories/items_repository.dart';
import 'package:${PROJECT_NAME}/features/items/presentation/providers/items_provider.dart';

class MockItemsRepository extends Mock implements ItemsRepository {}

void main() {
  late MockItemsRepository mockRepo;
  late ProviderContainer container;

  final testProducts = [
    Product(id: '1', name: 'Widget', price: 29.99, category: 'Tools'),
    Product(id: '2', name: 'Gadget', price: 49.99, category: 'Electronics'),
  ];

  setUp(() {
    mockRepo = MockItemsRepository();
    container = ProviderContainer(
      overrides: [
        itemsRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('productsProvider', () {
    test('returns list of products on success', () async {
      when(() => mockRepo.getProducts()).thenAnswer((_) async => testProducts);

      final result = await container.read(productsProvider.future);

      expect(result, hasLength(2));
      expect(result.first.name, 'Widget');
      verify(() => mockRepo.getProducts()).called(1);
    });

    test('returns empty list when no products available', () async {
      when(() => mockRepo.getProducts()).thenAnswer((_) async => []);

      final result = await container.read(productsProvider.future);

      expect(result, isEmpty);
    });

    test('throws when repository fails', () async {
      when(() => mockRepo.getProducts()).thenThrow(Exception('Network error'));

      expect(
        () => container.read(productsProvider.future),
        throwsA(isA<Exception>()),
      );
    });
  });
}
DART

cat > test/features/profile/presentation/providers/profile_provider_test.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/features/profile/presentation/providers/profile_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('themeModeProvider', () {
    test('default value is system', () {
      final mode = container.read(themeModeProvider);
      expect(mode, ThemeMode.system);
    });

    test('can be changed to dark', () {
      container.read(themeModeProvider.notifier).state = ThemeMode.dark;
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });
  });

  group('selectedLanguageProvider', () {
    test('default value is en', () {
      final lang = container.read(selectedLanguageProvider);
      expect(lang, 'en');
    });

    test('can be changed', () {
      container.read(selectedLanguageProvider.notifier).state = 'es';
      expect(container.read(selectedLanguageProvider), 'es');
    });
  });

  group('appLocaleProvider', () {
    test('returns Locale for selected language', () {
      final locale = container.read(appLocaleProvider);
      expect(locale, const Locale('en'));
    });

    test('returns null when set to system', () {
      container.read(selectedLanguageProvider.notifier).state = 'system';
      final locale = container.read(appLocaleProvider);
      expect(locale, isNull);
    });
  });
}
DART

# --- Screen tests ---
cat > test/features/home/presentation/screens/home_screen_test.dart << DART
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:${PROJECT_NAME}/features/home/domain/entities/item.dart';
import 'package:${PROJECT_NAME}/features/home/domain/repositories/home_repository.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/providers/home_provider.dart';
import 'package:${PROJECT_NAME}/features/home/presentation/screens/home_screen.dart';
import 'package:${PROJECT_NAME}/l10n/app_localizations.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository mockRepo;

  final testItems = [
    Item(id: '1', title: 'First Item', description: 'Desc 1'),
    Item(id: '2', title: 'Second Item', description: 'Desc 2'),
    Item(id: '3', title: 'Third Item', description: 'Desc 3'),
  ];

  setUp(() {
    mockRepo = MockHomeRepository();
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        homeRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(),
      ),
    );
  }

  group('HomeScreen', () {
    testWidgets('shows loading indicator initially', (tester) async {
      final completer = Completer<List<Item>>();
      when(() => mockRepo.getItems()).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildSubject());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(testItems);
      await tester.pumpAndSettle();
    });

    testWidgets('displays item list when data loads', (tester) async {
      when(() => mockRepo.getItems()).thenAnswer((_) async => testItems);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('First Item'), findsOneWidget);
      expect(find.text('Second Item'), findsOneWidget);
      expect(find.text('Third Item'), findsOneWidget);
    });

    testWidgets('renders correct number of list tiles', (tester) async {
      when(() => mockRepo.getItems()).thenAnswer((_) async => testItems);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsNWidgets(3));
    });

    testWidgets('shows error message on failure', (tester) async {
      when(() => mockRepo.getItems()).thenThrow(Exception('Network error'));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.textContaining('Error'), findsOneWidget);
    });
  });
}
DART

cat > test/features/items/presentation/screens/items_screen_test.dart << DART
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';
import 'package:${PROJECT_NAME}/features/items/domain/repositories/items_repository.dart';
import 'package:${PROJECT_NAME}/features/items/presentation/providers/items_provider.dart';
import 'package:${PROJECT_NAME}/features/items/presentation/screens/items_screen.dart';
import 'package:${PROJECT_NAME}/l10n/app_localizations.dart';

class MockItemsRepository extends Mock implements ItemsRepository {}

void main() {
  late MockItemsRepository mockRepo;

  final testProducts = [
    Product(id: '1', name: 'Widget Pro', price: 29.99, category: 'Tools'),
    Product(id: '2', name: 'Gadget Plus', price: 49.99, category: 'Electronics'),
  ];

  setUp(() {
    mockRepo = MockItemsRepository();
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        itemsRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ItemsScreen(),
      ),
    );
  }

  group('ItemsScreen', () {
    testWidgets('shows loading indicator initially', (tester) async {
      final completer = Completer<List<Product>>();
      when(() => mockRepo.getProducts()).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildSubject());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(testProducts);
      await tester.pumpAndSettle();
    });

    testWidgets('displays product list when data loads', (tester) async {
      when(() => mockRepo.getProducts()).thenAnswer((_) async => testProducts);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Widget Pro'), findsOneWidget);
      expect(find.text('Gadget Plus'), findsOneWidget);
    });

    testWidgets('shows error message on failure', (tester) async {
      when(() => mockRepo.getProducts()).thenThrow(Exception('Network error'));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.textContaining('Error'), findsOneWidget);
    });
  });
}
DART

cat > test/features/profile/presentation/screens/profile_screen_test.dart << DART
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/features/profile/presentation/screens/profile_screen.dart';
import 'package:${PROJECT_NAME}/l10n/app_localizations.dart';

void main() {
  Widget buildSubject() {
    return ProviderScope(
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProfileScreen(),
      ),
    );
  }

  group('ProfileScreen', () {
    testWidgets('shows profile title in app bar', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('shows dark mode toggle', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsOneWidget);
    });

    testWidgets('shows settings items', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Language'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Version'), findsOneWidget);
    });
  });
}
DART

# --- Smoke test ---
cat > test/widget_test.dart << DART
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:${PROJECT_NAME}/main.dart';

void main() {
  testWidgets('App starts without errors', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ${APP_CLASS}()),
    );
    await tester.pumpAndSettle();
  });
}
DART

success "Unit & widget tests generated"

# ---------------------------------------------------------------------------
# 14. Integration tests
# ---------------------------------------------------------------------------
info "Generating integration tests..."

cat > integration_test/helpers/fake_items_repository.dart << DART
import 'package:${PROJECT_NAME}/features/items/domain/entities/product.dart';
import 'package:${PROJECT_NAME}/features/items/domain/repositories/items_repository.dart';

class FakeItemsRepository implements ItemsRepository {
  @override
  Future<List<Product>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      Product(id: '1', name: 'Test Widget', price: 9.99, category: 'Tools'),
      Product(id: '2', name: 'Test Gadget', price: 14.99, category: 'Electronics'),
    ];
  }
}
DART

cat > integration_test/helpers/test_app.dart << DART
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:${PROJECT_NAME}/features/items/presentation/providers/items_provider.dart';
import 'package:${PROJECT_NAME}/main.dart';
import 'fake_items_repository.dart';

/// Launches the app with fake repositories for integration testing.
ProviderScope buildTestApp() {
  return ProviderScope(
    overrides: [
      itemsRepositoryProvider.overrideWithValue(FakeItemsRepository()),
    ],
    child: const ${APP_CLASS}(),
  );
}
DART

cat > integration_test/app_flow_test.dart << DART
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App navigation flow', () {
    testWidgets('app starts on the home screen', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('can navigate between tabs', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap Items tab
      await tester.tap(find.text('Items'));
      await tester.pumpAndSettle();

      // Tap Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsWidgets);

      // Tap Home tab to go back
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
    });
  });
}
DART

success "Integration tests generated"

# ---------------------------------------------------------------------------
# 15. Install dependencies & generate l10n
# ---------------------------------------------------------------------------
info "Installing dependencies..."
flutter pub get

info "Generating localization files..."
flutter gen-l10n

success "Dependencies installed and l10n generated"

# ---------------------------------------------------------------------------
# 16. Summary
# ---------------------------------------------------------------------------
echo ""
echo -e "${GREEN}=============================================${NC}"
echo -e "${GREEN}  Project '$PROJECT_NAME' created successfully!${NC}"
echo -e "${GREEN}=============================================${NC}"
echo ""
echo "Structure:"
echo "  lib/"
echo "    core/          - Theme, network, storage, utils"
echo "    features/"
echo "      home/        - List + detail pattern example"
echo "      items/       - Simple list pattern example"
echo "      profile/     - Settings screen pattern example"
echo "    shared/        - Shared widgets (MainShell)"
echo "    router/        - GoRouter configuration"
echo "    l10n/          - Localization (EN, ES)"
echo "    main.dart      - App entry point"
echo ""
echo "  test/            - Unit & widget tests"
echo "  integration_test/ - Integration tests"
echo ""
echo "Next steps:"
echo "  cd $PROJECT_NAME"
echo "  flutter test       # Run tests"
echo "  flutter run        # Run the app"
echo ""
