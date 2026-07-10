import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../viewmodels/shop_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../billing/billing_screen.dart';
import '../product/product_list_screen.dart';
import '../history/bill_history_screen.dart';
import '../settings/settings_screen.dart';
import '../login/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh stats when loading screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DashboardViewModel>(context, listen: false).fetchStats();
      Provider.of<ShopViewModel>(context, listen: false).fetchProfile();
    });
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to log out of the billing session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthViewModel>(context, listen: false).logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashVM = Provider.of<DashboardViewModel>(context);
    final shopVM = Provider.of<ShopViewModel>(context);
    final currencySymbol = shopVM.profile?.currencySymbol ?? '\$';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Billing Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => dashVM.fetchStats(),
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: theme.colorScheme.primary),
              currentAccountPicture: CircleAvatar(
                backgroundColor: theme.colorScheme.onPrimary,
                child: Icon(Icons.point_of_sale, size: 40, color: theme.colorScheme.primary),
              ),
              accountName: Text(
                shopVM.profile?.shopName ?? 'POS Store',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(shopVM.profile?.mobileNumber ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.point_of_sale_rounded),
              title: const Text('New Invoice (POS)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const BillingScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.category_rounded),
              title: const Text('Products Catalog'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductListScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_edu_rounded),
              title: const Text('Invoice History'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const BillHistoryScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: const Text('App Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
            ),
            const Divider(),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
              onTap: _confirmLogout,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: dashVM.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => dashVM.fetchStats(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Metrics Cards
                    Row(
                      children: [
                        // Sales Card
                        Expanded(
                          child: Card(
                            elevation: 4,
                            shadowColor: theme.colorScheme.primary.withOpacity(0.1),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: [
                                    theme.colorScheme.primary.withOpacity(0.08),
                                    theme.colorScheme.primary.withOpacity(0.02),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                    child: Icon(Icons.currency_exchange_rounded, color: theme.colorScheme.primary),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text('TODAY\'S SALES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$currencySymbol${dashVM.todaySales.toStringAsFixed(2)}',
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Bills count Card
                        Expanded(
                          child: Card(
                            elevation: 4,
                            shadowColor: theme.colorScheme.secondary.withOpacity(0.1),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: [
                                    theme.colorScheme.secondary.withOpacity(0.08),
                                    theme.colorScheme.secondary.withOpacity(0.02),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: theme.colorScheme.secondary.withOpacity(0.1),
                                    child: Icon(Icons.receipt_long_rounded, color: theme.colorScheme.secondary),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text('TOTAL INVOICES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${dashVM.totalBillsToday}',
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions
                    Text('Quick Actions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      childAspectRatio: 2.2,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildActionCard(
                          context,
                          'New Invoice',
                          Icons.add_shopping_cart_rounded,
                          theme.colorScheme.primary,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BillingScreen())),
                        ),
                        _buildActionCard(
                          context,
                          'Catalog',
                          Icons.inventory_2_outlined,
                          Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductListScreen())),
                        ),
                        _buildActionCard(
                          context,
                          'History Logs',
                          Icons.assignment_rounded,
                          Colors.purple,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BillHistoryScreen())),
                        ),
                        _buildActionCard(
                          context,
                          'Settings',
                          Icons.tune_rounded,
                          Colors.teal,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Recent Bills Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.between,
                      children: [
                        Text('Recent Transactions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BillHistoryScreen())),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Recent Bills list
                    dashVM.recentBills.isEmpty
                        ? Container(
                            height: 150,
                            decoration: BoxDecoration(
                              color: theme.cardTheme.color,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text('No transactions recorded today', style: TextStyle(color: Colors.grey)),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: dashVM.recentBills.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final bill = dashVM.recentBills[index];
                              final timeStr = bill.createdAt != null 
                                  ? DateFormat('hh:mm a').format(bill.createdAt!.toLocal())
                                  : '';
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                    child: Icon(
                                      bill.paymentMethod == 'CASH' 
                                          ? Icons.payments_rounded 
                                          : bill.paymentMethod == 'UPI' 
                                              ? Icons.qr_code_2_rounded
                                              : Icons.credit_card_rounded,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  title: Text(bill.invoiceNumber ?? 'Invoice', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('$timeStr • ${bill.customerName ?? "Walk-in Customer"}', style: const TextStyle(fontSize: 12)),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$currencySymbol${bill.totalAmount.toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
