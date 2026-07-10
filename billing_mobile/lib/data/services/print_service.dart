import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/bill.dart';
import '../models/shop_profile.dart';

class PrintService {
  // Generates PDF Document for A4 print and sharing
  static Future<pw.Document> generateInvoicePdf(Bill bill, ShopProfile shop) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            cross: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                main: pw.MainAxisAlignment.between,
                children: [
                  pw.Column(
                    cross: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        shop.shopName,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#4F46E5'),
                        ),
                      ),
                      if (shop.address != null) pw.Text(shop.address!),
                      if (shop.mobileNumber != null) pw.Text('Tel: ${shop.mobileNumber!}'),
                    ],
                  ),
                  pw.Column(
                    cross: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.Text('Invoice #: ${bill.invoiceNumber}'),
                      pw.Text('Date: ${bill.createdAt?.toLocal().toString().substring(0, 16) ?? DateTime.now().toString().substring(0, 16)}'),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 1.5, color: PdfColors.grey300, height: 24),

              // Customer Info
              if (bill.customerName != null || bill.customerMobile != null) ...[
                pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                pw.SizedBox(height: 4),
                if (bill.customerName != null) pw.Text(bill.customerName!),
                if (bill.customerMobile != null) pw.Text('Mobile: ${bill.customerMobile!}'),
                pw.SizedBox(height: 16),
              ],

              // Table Headers
              pw.TableHelper.fromSource(
                border: pw.TableBorder.symmetric(
                  inside: const pw.BorderSide(color: PdfColors.grey200, width: 0.5),
                  outside: const pw.BorderSide(color: PdfColors.grey400, width: 1),
                ),
                headers: ['Item Description', 'Qty', 'Price', 'Amount'],
                data: bill.items.map((item) {
                  return [
                    item.productName,
                    item.quantity.toString(),
                    '${shop.currencySymbol}${item.price.toStringAsFixed(2)}',
                    '${shop.currencySymbol}${item.amount.toStringAsFixed(2)}',
                  ];
                }).toList(),
              ),

              pw.SizedBox(height: 20),

              // Totals
              pw.Row(
                main: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    cross: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Row(
                        children: [
                          pw.Text('Subtotal: ', style: pw.TextStyle(color: PdfColors.grey600)),
                          pw.SizedBox(width: 40),
                          pw.Text('${shop.currencySymbol}${bill.subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Row(
                        children: [
                          pw.Text('Grand Total: ', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#4F46E5'))),
                          pw.SizedBox(width: 40),
                          pw.Text('${shop.currencySymbol}${bill.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 1, color: PdfColors.grey200, height: 24),

              // Payment Info
              pw.Text('Payment Method: ${bill.paymentMethod}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
              if (bill.paymentMethod == 'MULTIPLE') ...[
                pw.Text('Cash Paid: ${shop.currencySymbol}${bill.cashAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10)),
                pw.Text('UPI Paid: ${shop.currencySymbol}${bill.upiAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10)),
                pw.Text('Card Paid: ${shop.currencySymbol}${bill.cardAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10)),
              ],
              
              pw.Spacer(),

              // Footer Message
              if (shop.footerMessage != null && shop.footerMessage!.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    shop.footerMessage!,
                    style: pw.TextStyle(fontStyle: pw.FontStyle.italic, color: PdfColors.grey500),
                  ),
                ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'Thank You for your business!',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey600),
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  // Generate ESC/POS byte commands for 58mm/80mm thermal receipt printing
  static List<int> generateThermalBytes(Bill bill, ShopProfile shop, bool is80mm) {
    final List<int> bytes = [];

    // ESC/POS commands
    const String esc = '\x1B';
    const String gs = '\x1D';
    const String init = '$esc@'; // Initialize printer
    const String center = '${esc}a1'; // Align Center
    const String left = '${esc}a0'; // Align Left
    const String right = '${esc}a2'; // Align Right
    const String doubleSize = '${esc}!0'; // Medium size
    const String normalSize = '${esc}!\x00'; // Normal size
    const String boldOn = '${esc}E\x01';
    const String boldOff = '${esc}E\x00';

    // Char counts for wrapping tables
    final int widthChars = is80mm ? 42 : 32;

    void addText(String text) {
      bytes.addAll(latin1.encode(text));
    }

    void addLineFeed() {
      bytes.addAll(latin1.encode('\n'));
    }

    void addDivider() {
      addText('-' * widthChars);
      addLineFeed();
    }

    // Begin Formatting
    bytes.addAll(init.codeUnits);
    bytes.addAll(center.codeUnits);
    
    // Header
    bytes.addAll(boldOn.codeUnits);
    bytes.addAll(doubleSize.codeUnits);
    addText(shop.shopName);
    addLineFeed();
    bytes.addAll(normalSize.codeUnits);
    bytes.addAll(boldOff.codeUnits);

    if (shop.address != null && shop.address!.isNotEmpty) {
      addText(shop.address!);
      addLineFeed();
    }
    if (shop.mobileNumber != null && shop.mobileNumber!.isNotEmpty) {
      addText('Mob: ${shop.mobileNumber!}');
      addLineFeed();
    }
    
    addDivider();
    bytes.addAll(left.codeUnits);
    addText('Invoice: ${bill.invoiceNumber}');
    addLineFeed();
    addText('Date: ${bill.createdAt?.toLocal().toString().substring(0, 16) ?? DateTime.now().toString().substring(0, 16)}');
    addLineFeed();
    
    if (bill.customerName != null && bill.customerName!.isNotEmpty) {
      addText('Cust: ${bill.customerName}');
      addLineFeed();
    }
    addDivider();

    // Table Headers
    bytes.addAll(boldOn.codeUnits);
    if (is80mm) {
      // 80mm Layout (42 chars): Description (18) Qty (4) Price (9) Total (11)
      addText('Item Description   Qty  Price    Total      ');
    } else {
      // 58mm Layout (32 chars): Description (14) Qty (3) Price (7) Total (8)
      addText('Item Description Qty Price  Total   ');
    }
    addLineFeed();
    bytes.addAll(boldOff.codeUnits);
    addDivider();

    // Items
    for (var item in bill.items) {
      String name = item.productName;
      if (is80mm) {
        if (name.length > 17) name = name.substring(0, 15) + '..';
        String qty = item.quantity.toString().padLeft(4);
        String price = '${shop.currencySymbol}${item.price.toStringAsFixed(1)}'.padLeft(9);
        String total = '${shop.currencySymbol}${item.amount.toStringAsFixed(1)}'.padLeft(11);
        addText('${name.padRight(18)}$qty$price$total');
      } else {
        if (name.length > 13) name = name.substring(0, 11) + '..';
        String qty = item.quantity.toString().padLeft(3);
        String price = '${shop.currencySymbol}${item.price.toStringAsFixed(1)}'.padLeft(7);
        String total = '${shop.currencySymbol}${item.amount.toStringAsFixed(1)}'.padLeft(8);
        addText('${name.padRight(14)}$qty$price$total');
      }
      addLineFeed();
    }

    addDivider();
    
    // Totals
    bytes.addAll(right.codeUnits);
    addText('Subtotal: ${shop.currencySymbol}${bill.subtotal.toStringAsFixed(2)}');
    addLineFeed();
    bytes.addAll(boldOn.codeUnits);
    addText('GRAND TOTAL: ${shop.currencySymbol}${bill.totalAmount.toStringAsFixed(2)}');
    addLineFeed();
    bytes.addAll(boldOff.codeUnits);
    
    bytes.addAll(left.codeUnits);
    addText('Pay Mode: ${bill.paymentMethod}');
    addLineFeed();
    if (bill.paymentMethod == 'MULTIPLE') {
      addText(' - Cash: ${shop.currencySymbol}${bill.cashAmount.toStringAsFixed(2)}');
      addLineFeed();
      addText(' - UPI: ${shop.currencySymbol}${bill.upiAmount.toStringAsFixed(2)}');
      addLineFeed();
      addText(' - Card: ${shop.currencySymbol}${bill.cardAmount.toStringAsFixed(2)}');
      addLineFeed();
    }
    
    addDivider();

    // Footer Message
    bytes.addAll(center.codeUnits);
    if (shop.footerMessage != null && shop.footerMessage!.isNotEmpty) {
      addText(shop.footerMessage!);
      addLineFeed();
    }
    bytes.addAll(boldOn.codeUnits);
    addText('Thank You!');
    addLineFeed();
    bytes.addAll(boldOff.codeUnits);

    // Paper Cut Feed
    bytes.addAll('\n\n\n\n\x1DV\x00'.codeUnits); // Cut command

    return bytes;
  }

  // Perform Wi-Fi Direct socket print
  static Future<bool> printViaWiFi(String ipAddress, List<int> bytes) async {
    try {
      final socket = await Socket.connect(ipAddress, 9100, timeout: const Duration(seconds: 5));
      socket.add(bytes);
      await socket.flush();
      await socket.close();
      return true;
    } catch (e) {
      if (kDebugMode) print('WiFi Printing Error: $e');
      return false;
    }
  }

  // Print using standard device printing manager (for A4 or AirPrint / system standard)
  static Future<bool> printViaSystemManager(Bill bill, ShopProfile shop) async {
    try {
      final pdfDoc = await generateInvoicePdf(bill, shop);
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfDoc.save(),
        name: 'Invoice-${bill.invoiceNumber}',
      );
      return true;
    } catch (e) {
      if (kDebugMode) print('System Printing Error: $e');
      return false;
    }
  }

  // Share Invoice PDF
  static Future<void> shareInvoice(Bill bill, ShopProfile shop) async {
    final pdfDoc = await generateInvoicePdf(bill, shop);
    await Printing.sharePdf(
      bytes: await pdfDoc.save(),
      filename: 'Invoice-${bill.invoiceNumber}.pdf',
    );
  }
}
