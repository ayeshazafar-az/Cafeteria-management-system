import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderLineItem {
  final String id;
  final String name;
  final double price;
  final int quantity;

  const OrderLineItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) => OrderLineItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        quantity: json['quantity'] as int? ?? 1,
      );
}

class CafeteriaOrder {
  final String id;
  final String tokenNumber;
  final String shopName;
  final List<OrderLineItem> items;
  final double totalAmount;
  final String paymentMethod;
  final String status; // 'Placed', 'Preparing', 'Ready', 'Completed', 'Cancelled'
  final DateTime createdAt;
  final int estimatedPrepMinutes;
  final int? rating;
  final String? reviewComment;

  const CafeteriaOrder({
    required this.id,
    required this.tokenNumber,
    required this.shopName,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    this.status = 'Placed',
    required this.createdAt,
    this.estimatedPrepMinutes = 10,
    this.rating,
    this.reviewComment,
  });

  CafeteriaOrder copyWith({
    String? status,
    int? rating,
    String? reviewComment,
  }) {
    return CafeteriaOrder(
      id: id,
      tokenNumber: tokenNumber,
      shopName: shopName,
      items: items,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt,
      estimatedPrepMinutes: estimatedPrepMinutes,
      rating: rating ?? this.rating,
      reviewComment: reviewComment ?? this.reviewComment,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tokenNumber': tokenNumber,
        'shopName': shopName,
        'items': items.map((e) => e.toJson()).toList(),
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'estimatedPrepMinutes': estimatedPrepMinutes,
        'rating': rating,
        'reviewComment': reviewComment,
      };

  factory CafeteriaOrder.fromJson(Map<String, dynamic> json) => CafeteriaOrder(
        id: json['id'] as String,
        tokenNumber: json['tokenNumber'] as String? ?? 'A-01',
        shopName: json['shopName'] as String? ?? 'Campus Cafeteria',
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: json['paymentMethod'] as String? ?? 'Cash on Pickup',
        status: json['status'] as String? ?? 'Placed',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        estimatedPrepMinutes: json['estimatedPrepMinutes'] as int? ?? 10,
        rating: json['rating'] as int?,
        reviewComment: json['reviewComment'] as String?,
      );
}

class OrderProvider extends ChangeNotifier {
  static const _ordersKey = 'real_cafeteria_orders_v1';

  final List<CafeteriaOrder> _orders = [];

  OrderProvider() {
    loadOrders();
  }

  List<CafeteriaOrder> get activeOrders => _orders.where((o) => o.status.toLowerCase() != 'completed' && o.status.toLowerCase() != 'cancelled').toList();

  List<CafeteriaOrder> get allOrders => List.unmodifiable(_orders);

  CafeteriaOrder? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _orders
        ..clear()
        ..addAll(
          decoded.map(
            (e) => CafeteriaOrder.fromJson(e as Map<String, dynamic>),
          ),
        );
      notifyListeners();
    }
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _ordersKey,
      jsonEncode(_orders.map((o) => o.toJson()).toList()),
    );
  }

  Future<CafeteriaOrder> placeOrder({
    required String shopName,
    required List<OrderLineItem> items,
    required double totalAmount,
    required String paymentMethod,
    int estimatedPrepMinutes = 10,
  }) async {
    final now = DateTime.now();
    final tokenNum = 'T-${(100 + _orders.length + 1)}';
    final newOrder = CafeteriaOrder(
      id: 'ord_${now.millisecondsSinceEpoch}',
      tokenNumber: tokenNum,
      shopName: shopName,
      items: items,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      status: 'Placed',
      createdAt: now,
      estimatedPrepMinutes: estimatedPrepMinutes,
    );

    _orders.insert(0, newOrder);
    await _saveOrders();
    notifyListeners();
    return newOrder;
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(status: newStatus);
    await _saveOrders();
    notifyListeners();
  }

  Future<void> addOrderReview({
    required String orderId,
    required int rating,
    String? reviewComment,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(
      rating: rating,
      reviewComment: reviewComment?.trim(),
    );
    await _saveOrders();
    notifyListeners();
  }

  Future<void> clearAllOrders() async {
    _orders.clear();
    await _saveOrders();
    notifyListeners();
  }
}
