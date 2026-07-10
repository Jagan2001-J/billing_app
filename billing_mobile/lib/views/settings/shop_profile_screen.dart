import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/shop_profile.dart';
import '../../viewmodels/shop_viewmodel.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({super.key});

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _addressController;
  late final TextEditingController _footerController;
  late final TextEditingController _currencyController;
  String? _selectedLogoBase64;

  // Selections of mock store branding logo avatars
  static const List<Map<String, String>> _mockLogos = [
    {
      'name': 'Branding Logo A',
      'base64': 'iVBORw0KGgoAAAANSUhEUgAAADIAAAAyCAYAAAAeP4ixAAAACXBIWXMAAAsTAAALEwEAmpwYAAABJklEQVR4nO2WwQrCMBBEf8H//8vdg6egtE13TeyCgucWhTzMZtOCJtWapEmTJk2aNGlaLdADeoA1sAXWgB/oA+f0fT8C5sAO2CcX5A54A/PAm/bL3uW1V6M+vC9zU249911X42P0Tf0s13W/0bX4kEaQ1v0T/T13rK/xIf9N12t1nI17yD30GvoWfeG560LdE92vHnILfYbeQi+6H7qX3Lcecg99hp6hF90P3UvuW2f0XF6rGfU25uTeq9XpU249911Xo3vqZ7mu+42uxYc0grTun+jvuWN9jQ/5b7peq+Ns3EPuodfQt+gLz10X6p7ofvWQW+gz9BZ60f3QveS+9ZB76DP0DL3ofuhect86o+fyWs2otzEn916tTp9y67nvuhqj5/gHj8dCjC37j+EAAAAASUVORK5CYII='
    },
    {
      'name': 'Branding Logo B',
      'base64': 'iVBORw0KGgoAAAANSUhEUgAAADIAAAAyCAYAAAAeP4ixAAAACXBIWXMAAAsTAAALEwEAmpwYAAABKElEQVR4nO2WwQrCMBBEf8H//8vdg6egtE13TeyCgucWhTzMZtOCJtWapEmTJk2aNGlaLdADeoA1sAXWgB/oA+f0fT8C5sAO2CcX5A54A/PAm/bL3uW1V6M+vC9zU249911X42P0Tf0s13W/0bX4kEaQ1v0T/T13rK/xIf9N12t1nI17yD30GvoWfeG560LdE92vHnILfYbeQi+6H7qX3Lcecg99hp6hF90P3UvuW2f0XF6rGfU25uTeq9XpU249911Xo3vqZ7mu+42uxYc0grTun+jvuWN9jQ/5b7peq+Ns3EPuodfQt+gLz10X6p7ofvWQW+gz9BZ60f3QveS+9ZB76DP0DL3ofuhect86o+fyWs2otzEn916tTp9y67nvuhqj5/gHj8dq4z6w5a2z2AAAAABJRU5CYII='
    }
  ];

  @override
  void initState() {
    super.initState();
    final shopVM = Provider.of<ShopViewModel>(context, listen: false);
    final p = shopVM.profile;

    _nameController = TextEditingController(text: p?.shopName ?? '');
    _mobileController = TextEditingController(text: p?.mobileNumber ?? '');
    _addressController = TextEditingController(text: p?.address ?? '');
    _footerController = TextEditingController(text: p?.footerMessage ?? '');
    _currencyController = TextEditingController(text: p?.currencySymbol ?? '\$');
    _selectedLogoBase64 = p?.shopLogo;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _footerController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final shopVM = Provider.of<ShopViewModel>(context, listen: false);
      
      final profile = ShopProfile(
        id: 1,
        shopName: _nameController.text.trim(),
        mobileNumber: _mobileController.text.trim(),
        address: _addressController.text.trim(),
        footerMessage: _footerController.text.trim(),
        currencySymbol: _currencyController.text.trim().isEmpty ? '\$' : _currencyController.text.trim(),
        shopLogo: _selectedLogoBase64,
        printSetting: shopVM.profile?.printSetting ?? PrintSetting(printerType: 'THERMAL_80', printerConnection: 'WIFI', printerAddress: ''),
      );

      final success = await shopVM.updateProfile(profile);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Shop profile updated successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(shopVM.errorMessage ?? 'Failed to update profile'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shopVM = Provider.of<ShopViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Store Identity Details',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Shop Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Shop Name',
                          prefixIcon: Icon(Icons.storefront_rounded),
                        ),
                        validator: (val) => val == null || val.isEmpty ? 'Shop name is required' : null,
                      ),
                      const SizedBox(height: 16),

                      // Mobile Number
                      TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Mobile Number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Currency Symbol
                      TextFormField(
                        controller: _currencyController,
                        maxLength: 3,
                        decoration: const InputDecoration(
                          labelText: 'Currency Symbol (e.g. \$, ₹, £)',
                          prefixIcon: Icon(Icons.currency_bitcoin_rounded),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Address
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Store Address',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Footer message
                      TextFormField(
                        controller: _footerController,
                        decoration: const InputDecoration(
                          labelText: 'Invoice Footer message (optional)',
                          prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Logo select
                      Text('Receipt Brand Logo (Optional)', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ..._mockLogos.map((logo) {
                            final isSelected = _selectedLogoBase64 == logo['base64'];
                            return ChoiceChip(
                              label: Text(logo['name']!),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedLogoBase64 = selected ? logo['base64'] : null;
                                });
                              },
                            );
                          }).toList(),
                        ],
                      ),
                      if (_selectedLogoBase64 != null) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton.icon(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            label: const Text('Remove Logo', style: TextStyle(color: Colors.red, fontSize: 13)),
                            onPressed: () => setState(() => _selectedLogoBase64 = null),
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),

                      shopVM.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _saveProfile,
                              child: const Text('Save Details'),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
