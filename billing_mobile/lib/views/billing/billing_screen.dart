import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/product.dart';
import '../../viewmodels/billing_viewmodel.dart';
import '../../viewmodels/product_viewmodel.dart';
import '../../viewmodels/shop_viewmodel.dart';
import 'checkout_dialog.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductViewModel>(context, listen: false).fetchProducts();
      Provider.of<BillingViewModel>(context, listen: false).clearCart();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  void _showPriceOverrideDialog(int index, double currentPrice) {
    final controller = TextEditingController(text: currentPrice.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Override Unit Price'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Unit Price'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newPrice = double.tryParse(controller.text);
              if (newPrice != null) {
                Provider.of<BillingViewModel>(context, listen: false).updateItemPrice(index, newPrice);
              }
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productVM = Provider.of<ProductViewModel>(context);
    final billingVM = Provider.of<BillingViewModel>(context);
    final shopVM = Provider.of<ShopViewModel>(context);
    final currencySymbol = shopVM.profile?.currencySymbol ?? '\$';

    // Responsiveness Check (landscape vs portrait)
    final isTablet = MediaQuery.of(context).orientation == Orientation.landscape;

    // Left pane / Tab 1: Product Selector
    Widget buildCatalogPane() {
      return Column(
        children: [
          // Search Input
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search products by name...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => productVM.searchProducts(val),
            ),
          ),
          
          // Products grid
          Expanded(
            child: productVM.isLoading
                ? const Center(child: CircularProgressIndicator())
                : productVM.searchResults.isEmpty
                    ? const Center(child: Text('No products in catalog', style: TextStyle(color: Colors.grey)))
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 3 : 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.1,
                        ),
                        itemCount: productVM.searchResults.length,
                        itemBuilder: (context, index) {
                          final product = productVM.searchResults[index];
                          return Card(
                            elevation: 1,
                            child: InkWell(
                              onTap: () => billingVM.addProductToCart(product),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      product.description ?? '',
                                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.between,
                                      children: [
                                        Text(
                                          '$currencySymbol${product.sellingPrice.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                        const CircleAvatar(
                                          radius: 12,
                                          child: Icon(Icons.add, size: 14),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      );
    }

    // Right pane / Tab 2: Cart details and Checkout Action
    Widget buildCartPane() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cart Items List
          Expanded(
            child: billingVM.cartItems.isEmpty
                ? const Center(child: Text('Cart is empty. Select items to bill.', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: billingVM.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = billingVM.cartItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                          child: ListTile(
                            title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Row(
                              children: [
                                InkWell(
                                  onTap: () => _showPriceOverrideDialog(index, item.price),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3)),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '$currencySymbol${item.price.toStringAsFixed(2)}',
                                      style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600, fontSize: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                                  onPressed: () => billingVM.decrementQuantity(index),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 20),
                                  onPressed: () => billingVM.incrementQuantity(index),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$currencySymbol${item.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Bill Total Bottom bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(
                      '$currencySymbol${billingVM.totalAmount.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: billingVM.cartItems.isEmpty ? null : () => billingVM.clearCart(),
                        child: const Text('Clear Cart', style: TextStyle(color: Colors.red)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: billingVM.cartItems.isEmpty
                            ? null
                            : () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) => const CheckoutDialog(),
                                );
                              },
                        child: const Text('Checkout'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Invoice (POS)'),
        bottom: !isTablet
            ? TabBar(
                controller: _tabController,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.grid_view_rounded),
                    child: Text('Catalog (${productVM.products.length})'),
                  ),
                  Tab(
                    icon: const Icon(Icons.shopping_cart_rounded),
                    child: Text('Cart (${billingVM.cartItems.fold<int>(0, (p, item) => p + item.quantity)})'),
                  ),
                ],
              )
            : null,
      ),
      body: isTablet
          ? Row(
              children: [
                // Catalog Column (Left)
                Expanded(flex: 3, child: buildCatalogPane()),
                const VerticalDivider(width: 1),
                // Cart Column (Right)
                Expanded(flex: 2, child: buildCartPane()),
              ],
            )
          : TabBarView(
              controller: _tabController,
              children: [
                buildCatalogPane(),
                buildCartPane(),
              ],
            ),
    );
  }
}
