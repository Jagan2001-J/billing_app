import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/billing_viewmodel.dart';
import '../../viewmodels/shop_viewmodel.dart';
import 'print_preview_screen.dart';

class CheckoutDialog extends StatefulWidget {
  const CheckoutDialog({super.key});

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  
  // Splits inputs for multiple payment methods
  final _cashSplitController = TextEditingController();
  final _upiSplitController = TextEditingController();
  final _cardSplitController = TextEditingController();

  double _totalSplit = 0.0;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _cashSplitController.dispose();
    _upiSplitController.dispose();
    _cardSplitController.dispose();
    super.dispose();
  }

  void _calculateSplits(double totalBillAmount) {
    final cash = double.tryParse(_cashSplitController.text) ?? 0.0;
    final upi = double.tryParse(_upiSplitController.text) ?? 0.0;
    final card = double.tryParse(_cardSplitController.text) ?? 0.0;
    
    setState(() {
      _totalSplit = cash + upi + card;
    });
  }

  void _performCheckout(BillingViewModel billingVM, ShopViewModel shopVM) async {
    if (_formKey.currentState!.validate()) {
      if (billingVM.paymentMethod == 'MULTIPLE') {
        final cash = double.tryParse(_cashSplitController.text) ?? 0.0;
        final upi = double.tryParse(_upiSplitController.text) ?? 0.0;
        final card = double.tryParse(_cardSplitController.text) ?? 0.0;

        if ((cash + upi + card) < billingVM.totalAmount) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Split amounts must match or exceed total invoice amount'), backgroundColor: Colors.red),
          );
          return;
        }
        billingVM.updateMultiplePaymentSplit(cash, upi, card);
      }

      billingVM.updateCustomerDetails(_nameController.text.trim(), _mobileController.text.trim());

      final shopProfile = shopVM.profile;
      if (shopProfile == null) return;

      final savedBill = await billingVM.checkout(shopProfile);
      if (savedBill != null && mounted) {
        // Close Checkout dialog
        Navigator.pop(context);
        
        // Show success and proceed to Print Preview Screen
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice saved successfully!'), backgroundColor: Colors.green),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PrintPreviewScreen(bill: savedBill),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(billingVM.errorMessage ?? 'Checkout failed. Verify API connection.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final billingVM = Provider.of<BillingViewModel>(context);
    final shopVM = Provider.of<ShopViewModel>(context);
    final currencySymbol = shopVM.profile?.currencySymbol ?? '\$';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 450),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Checkout Details', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),

                // Customer Name (Optional)
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name (Optional)',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),

                // Customer Mobile (Optional)
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Customer Mobile (Optional)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 20),

                // Payment Method Selector
                Text('Select Payment Mode', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: billingVM.paymentMethod,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.payment),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'CASH', child: Text('Cash Payment')),
                    DropdownMenuItem(value: 'UPI', child: Text('UPI / QR Scan')),
                    DropdownMenuItem(value: 'CARD', child: Text('Card Swipe')),
                    DropdownMenuItem(value: 'MULTIPLE', child: Text('Multiple Splits')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      billingVM.setPaymentMethod(val);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // If MULTIPLE split option is selected
                if (billingVM.paymentMethod == 'MULTIPLE') ...[
                  Text(
                    'Split amounts (Total Invoice: $currencySymbol${billingVM.totalAmount.toStringAsFixed(2)})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cashSplitController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Cash Paid'),
                          onChanged: (_) => _calculateSplits(billingVM.totalAmount),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _upiSplitController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'UPI Paid'),
                          onChanged: (_) => _calculateSplits(billingVM.totalAmount),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _cardSplitController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Card Paid'),
                          onChanged: (_) => _calculateSplits(billingVM.totalAmount),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Allocated: $currencySymbol${_totalSplit.toStringAsFixed(2)} / $currencySymbol${billingVM.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _totalSplit >= billingVM.totalAmount ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                const Divider(),
                const SizedBox(height: 12),
                
                // Invoice checkout buttons
                billingVM.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () => _performCheckout(billingVM, shopVM),
                            child: const Text('Collect & Print'),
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
