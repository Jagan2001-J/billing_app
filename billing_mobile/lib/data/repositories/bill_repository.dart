import '../../core/network/api_client.dart';
import '../../core/constants/constants.dart';
import '../models/bill.dart';

class BillRepository {
  final ApiClient apiClient;

  BillRepository(this.apiClient);

  Future<Bill> createBill(Bill bill) async {
    final response = await apiClient.post(
      AppConstants.pathBills,
      data: bill.toJson(),
    );
    return Bill.fromJson(response.data);
  }

  Future<List<Bill>> getBillsHistory() async {
    final response = await apiClient.get(AppConstants.pathBillsHistory);
    final List data = response.data;
    return data.map((item) => Bill.fromJson(item)).toList();
  }

  Future<List<Bill>> searchBills(String query) async {
    final response = await apiClient.get(
      AppConstants.pathBillsSearch,
      queryParameters: {'query': query},
    );
    final List data = response.data;
    return data.map((item) => Bill.fromJson(item)).toList();
  }

  Future<void> deleteBill(int id) async {
    await apiClient.delete('${AppConstants.pathBills}/$id');
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await apiClient.get(AppConstants.pathDashboardStats);
    return response.data;
  }

  // Backup and Restore
  Future<Map<String, dynamic>> exportBackup() async {
    final response = await apiClient.get(AppConstants.pathBackupExport);
    return response.data;
  }

  Future<void> restoreBackup(Map<String, dynamic> backupData) async {
    await apiClient.post(AppConstants.pathBackupRestore, data: backupData);
  }
}
