import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../models/shop_profile.dart';
import '../repositories/bill_repository.dart';
import '../services/print_service.dart';

class HistoryViewModel extends ChangeNotifier {
  final BillRepository billRepository;

  bool _isLoading = false;
  String? _errorMessage;
  List<Bill> _bills = [];
  List<Bill> _searchResults = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Bill> get bills => _bills;
  List<Bill> get searchResults => _searchResults.isEmpty && _bills.isNotEmpty ? _bills : _searchResults;

  HistoryViewModel(this.billRepository) {
    fetchHistory();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> fetchHistory() async {
    _setLoading(true);
    _setError(null);
    try {
      _bills = await billRepository.getBillsHistory();
      _searchResults = [];
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Failed to load transaction history.');
    }
  }

  Future<void> searchBills(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _setLoading(true);
    try {
      _searchResults = await billRepository.searchBills(query);
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      // Local fallback search in case network fails
      _searchResults = _bills.where((b) {
        final matchesInvoice = b.invoiceNumber?.toLowerCase().contains(query.toLowerCase()) ?? false;
        final matchesCustomer = b.customerName?.toLowerCase().contains(query.toLowerCase()) ?? false;
        final matchesMobile = b.customerMobile?.toLowerCase().contains(query.toLowerCase()) ?? false;
        return matchesInvoice || matchesCustomer || matchesMobile;
      }).toList();
      notifyListeners();
    }
  }

  Future<bool> deleteBill(int id) async {
    _setLoading(true);
    _setError(null);
    try {
      await billRepository.deleteBill(id);
      await fetchHistory();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to delete the bill.');
      return false;
    }
  }

  // Reprint previous invoice
  Future<bool> reprintBill(Bill bill, ShopProfile shop) async {
    final connection = shop.printSetting.printerConnection;
    final printerType = shop.printSetting.printerType;

    if (printerType == 'A4') {
      return await PrintService.printViaSystemManager(bill, shop);
    } else {
      final is80mm = printerType == 'THERMAL_80';
      final bytes = PrintService.generateThermalBytes(bill, shop, is80mm);

      if (connection == 'WIFI') {
        if (shop.printSetting.printerAddress.isEmpty) return false;
        return await PrintService.printViaWiFi(shop.printSetting.printerAddress, bytes);
      } else {
        // Fallback layout PDF
        return await PrintService.printViaSystemManager(bill, shop);
      }
    }
  }

  // Share bill PDF
  Future<void> shareInvoicePdf(Bill bill, ShopProfile shop) async {
    await PrintService.shareInvoice(bill, shop);
  }
}
