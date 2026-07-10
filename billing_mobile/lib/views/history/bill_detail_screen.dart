import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../data/models/bill.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../viewmodels/shop_viewmodel.dart';

class BillDetailScreen extends StatelessWidget {
  final Bill bill;

  const BillDetailScreen({super.key, required this.bill});

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: const Text('Are you sure you want to permanently delete this billing invoice?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              final historyVM = Provider.of<HistoryViewModel>(context, listen: false);
              final success = await historyVM.deleteBill(bill.id!);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invoice deleted successfully')),
                );
                Navigator.pop(context); // Close details page
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final historyVM = Provider.of<HistoryViewModel>(context);
    final shopVM = Provider.of<ShopViewModel>(context);
    final shop = shopVM.profile;
    final currencySymbol = shop?.currencySymbol ?? '\$';
    final dateStr = bill.createdAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(bill.createdAt!.toLocal())
        : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(bill.invoiceNumber ?? 'Invoice Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Visual Receipt layout card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Store Header
                        Center(
                          child: Column(
                            children: [
                              Text(
                                shop?.shopName ?? 'POS Store',
                                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (shop?.address != null) Text(shop!.address!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              if (shop?.mobileNumber != null) Text('Mob: ${shop!.mobileNumber!}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(thickness: 1),
                        const SizedBox(height: 8),

                        // Bill Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.between,
                          children: [
                            Text('Invoice: ${bill.invoiceNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(dateStr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Customer: ${bill.customerName ?? "Walk-in Customer"}', style: const TextStyle(fontSize: 13)),
                        if (bill.customerMobile != null) Text('Mobile: ${bill.customerMobile}', style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 12),
                        const Divider(thickness: 1),

                        // Table Headers
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.between,
                            children: [
                              Expanded(flex: 3, child: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Expanded(child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Expanded(child: Text('Price', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Expanded(child: Text('Total', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            ],
                          ),
                        ),
                        const Divider(thickness: 0.5),

                        // Items list
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: bill.items.length,
                          itemBuilder: (context, index) {
                            final item = bill.items[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.between,
                                children: [
                                  Expanded(flex: 3, child: Text(item.productName, style: const TextStyle(fontSize: 13))),
                                  Expanded(child: Text('${item.quantity}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13))),
                                  Expanded(child: Text('$currencySymbol${item.price.toStringAsFixed(1)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 13))),
                                  Expanded(child: Text('$currencySymbol${item.amount.toStringAsFixed(1)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 13))),
                                ],
                              ),
                            );
                          },
                        ),
                        
                        const Divider(thickness: 1),

                        // Total Calculation Block
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal', style: TextStyle(fontSize: 13, color: Colors.grey)),
                            Text('$currencySymbol${bill.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('GRAND TOTAL', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                            Text('$currencySymbol${bill.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(thickness: 1),
                        
                        // Payment breakdown Details
                        Text('Payment Method: ${bill.paymentMethod}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        if (bill.paymentMethod == 'MULTIPLE') ...[
                          const SizedBox(height: 4),
                          Text(' - Cash: $currencySymbol${bill.cashAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                          Text(' - UPI: $currencySymbol${bill.upiAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                          Text(' - Card: $currencySymbol${bill.cardAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                        ],

                        const SizedBox(height: 20),
                        
                        // Footer Message
                        if (shop?.footerMessage != null && shop!.footerMessage!.isNotEmpty)
                          Center(
                            child: Text(
                              shop.footerMessage!,
                              style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.secondary),
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('Share PDF'),
                        onPressed: shop == null ? null : () => historyVM.shareInvoicePdf(bill, shop),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.print_rounded, size: 18),
                        label: const Text('Reprint Invoice'),
                        onPressed: shop == null ? null : () => historyVM.reprintBill(bill, shop),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
