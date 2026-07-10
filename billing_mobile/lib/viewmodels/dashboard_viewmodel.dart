import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../repositories/bill_repository.dart';

class DashboardViewModel extends ChangeNotifier {
  final BillRepository billRepository;

  bool _isLoading = false;
  String? _errorMessage;
  double _todaySales = 0.0;
  int _totalBillsToday = 0;
  List<Bill> _recentBills = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get todaySales => _todaySales;
  int get totalBillsToday => _totalBillsToday;
  List<Bill> get recentBills => _recentBills;

  DashboardViewModel(this.billRepository) {
    fetchStats();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> fetchStats() async {
    _setLoading(true);
    _setError(null);
    try {
      final stats = await billRepository.getDashboardStats();
      _todaySales = (stats['todaySales'] as num?)?.toDouble() ?? 0.0;
      _totalBillsToday = (stats['totalBillsToday'] as num?)?.toInt() ?? 0;
      
      final List recentData = stats['recentBills'] ?? [];
      _recentBills = recentData.map((b) => Bill.fromJson(b)).toList();
      
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Failed to fetch dashboard statistics.');
    }
  }

  // Backup and Restore
  Future<Map<String, dynamic>?> exportBackup() async {
    _setLoading(true);
    _setError(null);
    try {
      final data = await billRepository.exportBackup();
      _setLoading(false);
      return data;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to export backup data.');
      return null;
    }
  }

  Future<bool> restoreBackup(Map<String, dynamic> backupData) async {
    _setLoading(true);
    _setError(null);
    try {
      await billRepository.restoreBackup(backupData);
      await fetchStats();
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to restore backup database.');
      return false;
    }
  }
}
