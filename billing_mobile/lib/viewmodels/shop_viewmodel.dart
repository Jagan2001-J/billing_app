import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/constants.dart';
import '../models/shop_profile.dart';
import '../repositories/shop_repository.dart';

class ShopViewModel extends ChangeNotifier {
  final ShopRepository shopRepository;

  bool _isLoading = false;
  String? _errorMessage;
  ShopProfile? _profile;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ShopProfile? get profile => _profile;

  ShopViewModel(this.shopRepository) {
    fetchProfile();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    _setLoading(true);
    _setError(null);
    try {
      _profile = await shopRepository.getProfile();
      
      // Save print setting details locally in SharedPreferences for immediate native device access
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyPrinterType, _profile!.printSetting.printerType);
      await prefs.setString(AppConstants.keyPrinterConnection, _profile!.printSetting.printerConnection);
      await prefs.setString(AppConstants.keyPrinterAddress, _profile!.printSetting.printerAddress);
      await prefs.setBool(AppConstants.keyPrintLogo, _profile!.printSetting.printLogo);
      await prefs.setBool(AppConstants.keyPrintFooter, _profile!.printSetting.printFooter);
      
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Failed to load shop profile.');
    }
  }

  Future<bool> updateProfile(ShopProfile updatedProfile) async {
    _setLoading(true);
    _setError(null);
    try {
      _profile = await shopRepository.updateProfile(updatedProfile);
      
      // Sync local preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyPrinterType, _profile!.printSetting.printerType);
      await prefs.setString(AppConstants.keyPrinterConnection, _profile!.printSetting.printerConnection);
      await prefs.setString(AppConstants.keyPrinterAddress, _profile!.printSetting.printerAddress);
      await prefs.setBool(AppConstants.keyPrintLogo, _profile!.printSetting.printLogo);
      await prefs.setBool(AppConstants.keyPrintFooter, _profile!.printSetting.printFooter);

      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to update shop profile.');
      return false;
    }
  }

  // Locally updates printer configuration settings in settings screen
  Future<bool> updatePrinterSettings(PrintSetting printSetting) async {
    if (_profile == null) return false;
    final updatedProfile = _profile!.copyWith(printSetting: printSetting);
    return await updateProfile(updatedProfile);
  }
}
