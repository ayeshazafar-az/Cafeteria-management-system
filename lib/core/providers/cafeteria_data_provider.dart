import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String password;
  final String role; // 'student', 'vendor', 'admin'

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        password: json['password'] as String,
        role: json['role'] as String,
      );
}

class CafeteriaStall {
  final String id;
  final String ownerId;
  final String ownerName;
  final String name;
  final String category;
  final String description;
  final String cnic;
  final String status; // 'pending', 'approved', 'suspended'
  final bool isOpen;

  const CafeteriaStall({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.name,
    required this.category,
    required this.description,
    required this.cnic,
    this.status = 'pending',
    this.isOpen = true,
  });

  CafeteriaStall copyWith({
    String? name,
    String? category,
    String? description,
    String? status,
    bool? isOpen,
  }) {
    return CafeteriaStall(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      cnic: cnic,
      status: status ?? this.status,
      isOpen: isOpen ?? this.isOpen,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'name': name,
        'category': category,
        'description': description,
        'cnic': cnic,
        'status': status,
        'isOpen': isOpen,
      };

  factory CafeteriaStall.fromJson(Map<String, dynamic> json) => CafeteriaStall(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String,
        ownerName: json['ownerName'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        description: json['description'] as String? ?? '',
        cnic: json['cnic'] as String? ?? '',
        status: json['status'] as String? ?? 'pending',
        isOpen: json['isOpen'] as bool? ?? true,
      );
}

class CafeteriaMenuItem {
  final String id;
  final String stallId;
  final String stallName;
  final String name;
  final String description;
  final String category;
  final double price;
  final int prepMinutes;
  final bool inStock;

  const CafeteriaMenuItem({
    required this.id,
    required this.stallId,
    required this.stallName,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.prepMinutes,
    this.inStock = true,
  });

  CafeteriaMenuItem copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    int? prepMinutes,
    bool? inStock,
  }) {
    return CafeteriaMenuItem(
      id: id,
      stallId: stallId,
      stallName: stallName,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      inStock: inStock ?? this.inStock,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'stallId': stallId,
        'stallName': stallName,
        'name': name,
        'description': description,
        'category': category,
        'price': price,
        'prepMinutes': prepMinutes,
        'inStock': inStock,
      };

  factory CafeteriaMenuItem.fromJson(Map<String, dynamic> json) =>
      CafeteriaMenuItem(
        id: json['id'] as String,
        stallId: json['stallId'] as String,
        stallName: json['stallName'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
        prepMinutes: json['prepMinutes'] as int? ?? 10,
        inStock: json['inStock'] as bool? ?? true,
      );
}

class CafeteriaDataProvider extends ChangeNotifier {
  static const _usersKey = 'real_cafeteria_users_v1';
  static const _stallsKey = 'real_cafeteria_stalls_v1';
  static const _menuKey = 'real_cafeteria_menu_v1';
  static const _currentUserKey = 'real_cafeteria_current_user_v1';

  final List<AppUser> _users = [];
  final List<CafeteriaStall> _stalls = [];
  final List<CafeteriaMenuItem> _menuItems = [];
  AppUser? _currentUser;

  CafeteriaDataProvider() {
    loadAll();
  }

  AppUser? get currentUser => _currentUser;
  List<AppUser> get users => List.unmodifiable(_users);
  List<CafeteriaStall> get allStalls => List.unmodifiable(_stalls);
  List<CafeteriaStall> get pendingStalls =>
      _stalls.where((s) => s.status == 'pending').toList();
  List<CafeteriaStall> get approvedStalls =>
      _stalls.where((s) => s.status == 'approved').toList();
  List<CafeteriaMenuItem> get allMenuItems => List.unmodifiable(_menuItems);

  /// Only returns dishes belonging to Admin-approved stalls
  List<CafeteriaMenuItem> get liveStudentMenuItems {
    final approvedIds = approvedStalls.map((s) => s.id).toSet();
    return _menuItems.where((m) => approvedIds.contains(m.stallId)).toList();
  }

  CafeteriaStall? getStallForOwner(String ownerId) {
    try {
      return _stalls.firstWhere((s) => s.ownerId == ownerId);
    } catch (_) {
      return null;
    }
  }

  List<CafeteriaMenuItem> getMenuForStall(String stallId) {
    return _menuItems.where((m) => m.stallId == stallId).toList();
  }

  Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    final usersRaw = prefs.getString(_usersKey);
    if (usersRaw != null) {
      final decoded = jsonDecode(usersRaw) as List<dynamic>;
      _users
        ..clear()
        ..addAll(decoded.map((e) => AppUser.fromJson(e as Map<String, dynamic>)));
    }

    final stallsRaw = prefs.getString(_stallsKey);
    if (stallsRaw != null) {
      final decoded = jsonDecode(stallsRaw) as List<dynamic>;
      _stalls
        ..clear()
        ..addAll(
          decoded.map((e) => CafeteriaStall.fromJson(e as Map<String, dynamic>)),
        );
    }

    final menuRaw = prefs.getString(_menuKey);
    if (menuRaw != null) {
      final decoded = jsonDecode(menuRaw) as List<dynamic>;
      _menuItems
        ..clear()
        ..addAll(
          decoded.map(
            (e) => CafeteriaMenuItem.fromJson(e as Map<String, dynamic>),
          ),
        );
    }

    final currentUserId = prefs.getString(_currentUserKey);
    if (currentUserId != null) {
      try {
        _currentUser = _users.firstWhere((u) => u.id == currentUserId);
      } catch (_) {
        _currentUser = null;
      }
    }

    notifyListeners();
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(_users.map((u) => u.toJson()).toList()),
    );
    await prefs.setString(
      _stallsKey,
      jsonEncode(_stalls.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(
      _menuKey,
      jsonEncode(_menuItems.map((m) => m.toJson()).toList()),
    );
    if (_currentUser != null) {
      await prefs.setString(_currentUserKey, _currentUser!.id);
    } else {
      await prefs.remove(_currentUserKey);
    }
  }

  /// Register a new Student, Vendor, or Admin account
  Future<String?> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? stallName,
    String? stallCategory,
    String? stallDescription,
    String? cnic,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return 'An account with this email already exists.';
    }

    final userId = 'usr_${DateTime.now().millisecondsSinceEpoch}';
    final newUser = AppUser(
      id: userId,
      fullName: fullName.trim(),
      email: normalizedEmail,
      password: password,
      role: role,
    );
    _users.add(newUser);
    _currentUser = newUser;

    if (role == 'vendor' && stallName != null && stallName.trim().isNotEmpty) {
      final stall = CafeteriaStall(
        id: 'stl_${DateTime.now().millisecondsSinceEpoch}',
        ownerId: userId,
        ownerName: fullName.trim(),
        name: stallName.trim(),
        category: stallCategory ?? 'Fast Food',
        description: stallDescription?.trim() ?? '',
        cnic: cnic?.trim() ?? '',
        status: 'pending',
      );
      _stalls.add(stall);
    }

    await _saveAll();
    notifyListeners();
    return null;
  }

  /// Authenticate an existing registered user
  Future<AppUser?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final matched = _users.firstWhere(
        (u) =>
            u.email.toLowerCase() == normalizedEmail && u.password == password,
      );
      _currentUser = matched;
      await _saveAll();
      notifyListeners();
      return matched;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _saveAll();
    notifyListeners();
  }

  /// Super Admin updates a vendor stall status ('approved' or 'suspended')
  Future<void> updateStallStatus(String stallId, String newStatus) async {
    final index = _stalls.indexWhere((s) => s.id == stallId);
    if (index == -1) return;
    _stalls[index] = _stalls[index].copyWith(status: newStatus);
    await _saveAll();
    notifyListeners();
  }

  /// Vendor adds a real dish to their stall
  Future<void> addMenuItem({
    required String stallId,
    required String stallName,
    required String name,
    required String description,
    required String category,
    required double price,
    required int prepMinutes,
  }) async {
    final item = CafeteriaMenuItem(
      id: 'itm_${DateTime.now().millisecondsSinceEpoch}',
      stallId: stallId,
      stallName: stallName,
      name: name.trim(),
      description: description.trim(),
      category: category,
      price: price,
      prepMinutes: prepMinutes,
      inStock: true,
    );
    _menuItems.add(item);
    await _saveAll();
    notifyListeners();
  }

  /// Vendor updates an existing dish's details and price
  Future<void> updateMenuItem({
    required String itemId,
    required String name,
    required String description,
    required String category,
    required double price,
    required int prepMinutes,
  }) async {
    final index = _menuItems.indexWhere((m) => m.id == itemId);
    if (index == -1) return;
    _menuItems[index] = _menuItems[index].copyWith(
      name: name.trim(),
      description: description.trim(),
      category: category,
      price: price,
      prepMinutes: prepMinutes,
    );
    await _saveAll();
    notifyListeners();
  }

  /// Vendor toggles live stock status for a dish
  Future<void> toggleMenuItemStock(String itemId, bool inStock) async {
    final index = _menuItems.indexWhere((m) => m.id == itemId);
    if (index == -1) return;
    _menuItems[index] = _menuItems[index].copyWith(inStock: inStock);
    await _saveAll();
    notifyListeners();
  }

  /// Vendor deletes a dish
  Future<void> deleteMenuItem(String itemId) async {
    _menuItems.removeWhere((m) => m.id == itemId);
    await _saveAll();
    notifyListeners();
  }
}
