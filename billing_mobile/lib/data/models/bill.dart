class BillItem {
  final int? id;
  final int? productId;
  final String productName;
  final double price;
  final int quantity;
  final double amount;

  BillItem({
    this.id,
    this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.amount,
  });

  factory BillItem.fromJson(Map<String, dynamic> json) {
    return BillItem(
      id: json['id'],
      productId: json['productId'],
      productName: json['productName'] ?? '',
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      amount: (json['amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (productId != null) 'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'amount': amount,
    };
  }

  BillItem copyWith({
    int? id,
    int? productId,
    String? productName,
    double? price,
    int? quantity,
    double? amount,
  }) {
    return BillItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
    );
  }
}

class Bill {
  final int? id;
  final String? invoiceNumber;
  final String? customerName;
  final String? customerMobile;
  final double subtotal;
  final double totalAmount;
  final String paymentMethod; // CASH, UPI, CARD, MULTIPLE
  final double cashAmount;
  final double upiAmount;
  final double cardAmount;
  final DateTime? createdAt;
  final List<BillItem> items;

  Bill({
    this.id,
    this.invoiceNumber,
    this.customerName,
    this.customerMobile,
    required this.subtotal,
    required this.totalAmount,
    required this.paymentMethod,
    this.cashAmount = 0.0,
    this.upiAmount = 0.0,
    this.cardAmount = 0.0,
    this.createdAt,
    required this.items,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      customerName: json['customerName'],
      customerMobile: json['customerMobile'],
      subtotal: (json['subtotal'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'CASH',
      cashAmount: (json['cashAmount'] as num?)?.toDouble() ?? 0.0,
      upiAmount: (json['upiAmount'] as num?)?.toDouble() ?? 0.0,
      cardAmount: (json['cardAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      items: json['items'] != null
          ? (json['items'] as List).map((i) => BillItem.fromJson(i)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (invoiceNumber != null) 'invoiceNumber': invoiceNumber,
      'customerName': customerName,
      'customerMobile': customerMobile,
      'subtotal': subtotal,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'cashAmount': cashAmount,
      'upiAmount': upiAmount,
      'cardAmount': cardAmount,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}
