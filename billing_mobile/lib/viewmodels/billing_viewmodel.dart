import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../models/product.dart';
import '../models/shop_profile.dart';
import '../repositories/bill_repository.dart';
import '../services/print_service.dart';

class BillingViewModel extends ChangeNotifier {
  final BillRepository billRepository;

  final List<BillItem> _cartItems = [];
  String? _customerName;
  String? _customerMobile;

  String _paymentMethod = 'CASH'; // CASH, UPI, CARD, MULTIPLE
  double _cashPaid = 0.0;
  double _upiPaid = 0.0;
  double _cardPaid = 0.0;

  bool _isLoading = false;
  String? _errorMessage;
  Bill? _lastCheckedOutBill;

  List<BillItem> get cartItems => _cartItems;
  String? get customerName => _customerName;
  String? get customerMobile => _customerMobile;
  
  String get paymentMethod => _paymentMethod;
  double get cashPaid => _cashPaid;
  double get upiPaid => _upiPaid;
  double get cardPaid => _cardPaid;
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Bill? get lastCheckedOutBill => _lastCheckedOutBill;

  double get subtotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalAmount => subtotal;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  // Cart operations
  void addProductToCart(Product product) {
    final index = _cartItems.indexWhere((item) => item.productId == product.id);
    if (index >= 0) {
      // Increment quantity
      final existing = _cartItems[index];
      final newQty = existing.quantity + 1;
      _cartItems[index] = existing.copyWith(
        quantity: newQty,
        amount: existing.price * newQty,
      );
    } else {
      // Add new
      _cartItems.add(
        BillItem(
          productId: product.id,
          productName: product.name,
          price: product.sellingPrice,
          quantity: 1,
          amount: product.sellingPrice,
        ),
      );
    }
    notifyListeners();
  }

  void incrementQuantity(int index) {
    final item = _cartItems[index];
    final newQty = item.quantity + 1;
    _cartItems[index] = item.copyWith(
      quantity: newQty,
      amount: item.price * newQty,
    );
    notifyListeners();
  }

  void decrementQuantity(int index) {
    final item = _cartItems[index];
    if (item.quantity > 1) {
      final newQty = item.quantity - 1;
      _cartItems[index] = item.copyWith(
        quantity: newQty,
        amount: item.price * newQty,
      );
    } else {
      _cartItems.removeAt(index);
    }
    notifyListeners();
  }

  void removeProduct(int index) {
    _cartItems.removeAt(index);
    notifyListeners();
  }

  void updateItemPrice(int index, double newPrice) {
    if (newPrice < 0) return;
    final item = _cartItems[index];
    _cartItems[index] = item.copyWith(
      price: newPrice,
      amount: newPrice * item.quantity,
    );
    notifyListeners();
  }

  void updateCustomerDetails(String? name, String? mobile) {
    _customerName = name;
    _customerMobile = mobile;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    // Auto populate default payments if single mode
    if (method == 'CASH') {
      _cashPaid = totalAmount;
      _upiPaid = 0.0;
      _cardPaid = 0.0;
    } else if (method == 'UPI') {
      _cashPaid = 0.0;
      _upiPaid = totalAmount;
      _cardPaid = 0.0;
    } else if (method == 'CARD') {
      _cashPaid = 0.0;
      _upiPaid = 0.0;
      _cardPaid = totalAmount;
    } else if (method == 'MULTIPLE') {
      _cashPaid = 0.0;
      _upiPaid = 0.0;
      _cardPaid = 0.0;
    }
    notifyListeners();
  }

  void updateMultiplePaymentSplit(double cash, double upi, double card) {
    _cashPaid = cash;
    _upiPaid = upi;
    _cardPaid = card;
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _customerName = null;
    _customerMobile = null;
    _paymentMethod = 'CASH';
    _cashPaid = 0.0;
    _upiPaid = 0.0;
    _cardPaid = 0.0;
    _lastCheckedOutBill = null;
    notifyListeners();
  }

  // Saves bill to REST backend and prints automatically
  Future<Bill?> checkout(ShopProfile shop) async {
    if (_cartItems.isEmpty) {
      _errorMessage = 'Cart is empty';
      notifyListeners();
      return null;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      final bill = Bill(
        customerName: _customerName?.trim().isEmpty == true ? null : _customerName,
        customerMobile: _customerMobile?.trim().isEmpty == true ? null : _customerMobile,
        subtotal: subtotal,
        totalAmount: totalAmount,
        paymentMethod: _paymentMethod,
        cashAmount: _cashPaid,
        upiAmount: _upiPaid,
        cardAmount: _cardPaid,
        items: _cartItems,
      );

      final savedBill = await billRepository.createBill(bill);
      _lastCheckedOutBill = savedBill;
      
      // Attempt Automatic Print based on shop configuration
      await printBill(savedBill, shop);

      _setLoading(false);
      return savedBill;
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Failed to process checkout. Please try again.';
      notifyListeners();
      return null;
    }
  }

  // Print function
  Future<bool> printBill(Bill bill, ShopProfile shop) async {
    final connection = shop.printSetting.printerConnection;
    final printerType = shop.printSetting.printerType;

    if (printerType == 'A4') {
      return await PrintService.printViaSystemManager(bill, shop);
    } else {
      // Thermal printer 58mm/80mm
      final is80mm = printerType == 'THERMAL_80';
      final bytes = PrintService.generateThermalBytes(bill, shop, is80mm);

      if (connection == 'WIFI') {
        if (shop.printSetting.printerAddress.isEmpty) return false;
        return await PrintService.printViaWiFi(shop.printSetting.printerAddress, bytes);
      } else {
        // Bluetooth and USB direct printing require platform integrations.
        // We trigger native system print layout fallback if connection is set to local.
        return await PrintService.printViaSystemManager(bill, shop);
      }
    }
  }
}
