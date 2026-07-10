import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../viewmodels/shop_viewmodel.dart';
import 'bill_detail_screen.dart';

class BillHistoryScreen extends StatefulWidget {
  const BillHistoryScreen({super.key});

  @override
  State<BillHistoryScreen> createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends State<BillHistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HistoryViewModel>(context, listen: false).fetchHistory();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final historyVM = Provider.of<HistoryViewModel>(context);
    final shopVM = Provider.of<ShopViewModel>(context);
    final currencySymbol = shopVM.profile?.currencySymbol ?? '\$';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Logs History'),
      ),
      body: Column(
        children: [
          // Search Input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by Invoice #, Customer Name, Mobile...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          historyVM.searchBills('');
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                setState(() {});
                historyVM.searchBills(val);
              },
            ),
          ),

          // Invoices Lists
          Expanded(
            child: historyVM.isLoading
                ? const Center(child: CircularProgressIndicator())
                : historyVM.searchResults.isEmpty
                    ? const Center(child: Text('No invoices recorded', style: TextStyle(color: Colors.grey)))
                    : RefreshIndicator(
                        onRefresh: () async => historyVM.fetchHistory(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: historyVM.searchResults.length,
                          itemBuilder: (context, index) {
                            final bill = historyVM.searchResults[index];
                            final dateStr = bill.createdAt != null
                                ? DateFormat('dd MMM yyyy, hh:mm a').format(bill.createdAt!.toLocal())
                                : '';
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.08),
                                  child: Icon(Icons.receipt_rounded, color: theme.colorScheme.primary),
                                ),
                                title: Text(bill.invoiceNumber ?? 'Invoice', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(dateStr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Bill To: ${bill.customerName ?? "Walk-in Customer"}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$currencySymbol${bill.totalAmount.toStringAsFixed(2)}',
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      bill.paymentMethod,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BillDetailScreen(bill: bill),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
