import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../data/models/bill.dart';
import '../../data/services/print_service.dart';
import '../../viewmodels/shop_viewmodel.dart';

class PrintPreviewScreen extends StatelessWidget {
  final Bill bill;

  const PrintPreviewScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    final shopVM = Provider.of<ShopViewModel>(context);
    final shop = shopVM.profile;

    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice ${bill.invoiceNumber ?? ""}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Dashboard',
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: shop == null
          ? const Center(child: Text('Loading shop details...'))
          : PdfPreview(
              build: (format) async {
                final pdf = await PrintService.generateInvoicePdf(bill, shop);
                return pdf.save();
              },
              allowPrinting: true,
              allowSharing: true,
              canChangePageFormat: false,
              actions: [
                PdfPreviewAction(
                  icon: const Icon(Icons.share_rounded),
                  onPressed: (context, layoutFn, format) async {
                    await PrintService.shareInvoice(bill, shop);
                  },
                )
              ],
              onPrinted: (context) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Print job sent successfully'), backgroundColor: Colors.green),
                );
              },
            ),
    );
  }
}
