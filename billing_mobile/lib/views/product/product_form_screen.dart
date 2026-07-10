import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/product.dart';
import '../../viewmodels/product_viewmodel.dart';
import '../../viewmodels/shop_viewmodel.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descController;
  String? _selectedImageBase64;

  // Build a selection of colored presets to represent mock Base64 catalog icons
  // avoiding complex platform-specific camera plugins during demo phase
  static const List<Map<String, String>> _mockImages = [
    {
      'name': 'Blue Tag',
      'base64': 'iVBORw0KGgoAAAANSUhEUgAAADIAAAAyCAYAAAAeP4ixAAAACXBIWXMAAAsTAAALEwEAmpwYAAABJklEQVR4nO2WwQrCMBBEf8H//8vdg6egtE13TeyCgucWhTzMZtOCJtWapEmTJk2aNGlaLdADeoA1sAXWgB/oA+f0fT8C5sAO2CcX5A54A/PAm/bL3uW1V6M+vC9zU249911X42P0Tf0s13W/0bX4kEaQ1v0T/T13rK/xIf9N12t1nI17yD30GvoWfeG560LdE92vHnILfYbeQi+6H7qX3Lcecg99hp6hF90P3UvuW2f0XF6rGfU25uTeq9XpU249911Xo3vqZ7mu+42uxYc0grTun+jvuWN9jQ/5b7peq+Ns3EPuodfQt+gLz10X6p7ofvWQW+gz9BZ60f3QveS+9ZB76DP0DL3ofuhect86o+fyWs2otzEn916tTp9y67nvuhqj5/gHj8dCjC37j+EAAAAASUVORK5CYII='
    },
    {
      'name': 'Green Box',
      'base64': 'iVBORw0KGgoAAAANSUhEUgAAADIAAAAyCAYAAAAeP4ixAAAACXBIWXMAAAsTAAALEwEAmpwYAAABKElEQVR4nO2WwQrCMBBEf8H//8vdg6egtE13TeyCgucWhTzMZtOCJtWapEmTJk2aNGlaLdADeoA1sAXWgB/oA+f0fT8C5sAO2CcX5A54A/PAm/bL3uW1V6M+vC9zU249911X42P0Tf0s13W/0bX4kEaQ1v0T/T13rK/xIf9N12t1nI17yD30GvoWfeG560LdE92vHnILfYbeQi+6H7qX3Lcecg99hp6hF90P3UvuW2f0XF6rGfU25uTeq9XpU249911Xo3vqZ7mu+42uxYc0grTun+jvuWN9jQ/5b7peq+Ns3EPuodfQt+gLz10X6p7ofvWQW+gz9BZ60f3QveS+9ZB76DP0DL3ofuhect86o+fyWs2otzEn916tTp9y67nvuhqj5/gHj8dq4z6w5a2z2AAAAABJRU5CYII='
    },
    {
      'name': 'Purple Cart',
      'base64': 'iVBORw0KGgoAAAANSUhEUgAAADIAAAAyCAYAAAAeP4ixAAAACXBIWXMAAAsTAAALEwEAmpwYAAABKUlEQVR4nO2WwQrCMBBEf8H//8vdg6egtE13TeyCgucWhTzMZtOCJtWapEmTJk2aNGlaLdADeoA1sAXWgB/oA+f0fT8C5sAO2CcX5A54A/PAm/bL3uW1V6M+vC9zU249911X42P0Tf0s13W/0bX4kEaQ1v0T/T13rK/xIf9N12t1nI17yD30GvoWfeG560LdE92vHnILfYbeQi+6H7qX3Lcecg99hp6hF90P3UvuW2f0XF6rGfU25uTeq9XpU249911Xo3vqZ7mu+42uxYc0grTun+jvuWN9jQ/5b7peq+Ns3EPuodfQt+gLz10X6p7ofvWQW+gz9BZ60f3QveS+9ZB76DP0DL3ofuhect86o+fyWs2otzEn916tTp9y67nvuhqj5/gHj8dtG1T/p6yD71QAAAABJRU5CYII='
    }
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(text: p?.sellingPrice.toString() ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _selectedImageBase64 = p?.imageBase64;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      final productVM = Provider.of<ProductViewModel>(context, listen: false);
      final price = double.tryParse(_priceController.text) ?? 0.0;
      
      final product = Product(
        name: _nameController.text.trim(),
        sellingPrice: price,
        description: _descController.text.trim(),
        imageBase64: _selectedImageBase64,
      );

      bool success;
      if (widget.product == null) {
        success = await productVM.addProduct(product);
      } else {
        success = await productVM.editProduct(widget.product!.id!, product);
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.product == null ? 'Product added successfully' : 'Product updated successfully')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(productVM.errorMessage ?? 'Failed to save product'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shopVM = Provider.of<ShopViewModel>(context);
    final productVM = Provider.of<ProductViewModel>(context);
    final currencySymbol = shopVM.profile?.currencySymbol ?? '\$';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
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
                        widget.product == null ? 'New Product Details' : 'Modify Product Details',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          prefixIcon: Icon(Icons.shopping_bag_outlined),
                        ),
                        validator: (val) => val == null || val.isEmpty ? 'Product name is required' : null,
                      ),
                      const SizedBox(height: 16),

                      // Price Field
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Selling Price ($currencySymbol)',
                          prefixIcon: const Icon(Icons.sell_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Selling price is required';
                          final p = double.tryParse(val);
                          if (p == null || p < 0) return 'Enter a valid positive price';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description Field
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Product Description (Optional)',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Mock Image Selector
                      Text('Product Thumbnail (Optional)', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ..._mockImages.map((img) {
                            final isSelected = _selectedImageBase64 == img['base64'];
                            return ChoiceChip(
                              label: Text(img['name']!),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedImageBase64 = selected ? img['base64'] : null;
                                });
                              },
                            );
                          }).toList(),
                        ],
                      ),
                      if (_selectedImageBase64 != null) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton.icon(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            label: const Text('Remove Selected Thumbnail', style: TextStyle(color: Colors.red, fontSize: 13)),
                            onPressed: () => setState(() => _selectedImageBase64 = null),
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),

                      productVM.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _saveProduct,
                              child: Text(widget.product == null ? 'Create Product' : 'Save Changes'),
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
