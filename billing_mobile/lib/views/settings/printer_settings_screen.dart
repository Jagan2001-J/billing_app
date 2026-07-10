import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/shop_profile.dart';
import '../../viewmodels/shop_viewmodel.dart';

class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _printerType;
  late String _printerConnection;
  late final TextEditingController _addressController;
  late bool _printLogo;
  late bool _printFooter;

  @override
  void initState() {
    super.initState();
    final shopVM = Provider.of<ShopViewModel>(context, listen: false);
    final setting = shopVM.profile?.printSetting ?? PrintSetting(printerType: 'THERMAL_80', printerConnection: 'WIFI', printerAddress: '');
    
    _printerType = setting.printerType;
    _printerConnection = setting.printerConnection;
    _addressController = TextEditingController(text: setting.printerAddress);
    _printLogo = setting.printLogo;
    _printFooter = setting.printFooter;
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      final shopVM = Provider.of<ShopViewModel>(context, listen: false);
      
      final setting = PrintSetting(
        printerType: _printerType,
        printerConnection: _printerConnection,
        printerAddress: _addressController.text.trim(),
        printLogo: _printLogo,
        printFooter: _printFooter,
      );

      final success = await shopVM.updatePrinterSettings(setting);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Printer settings updated!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(shopVM.errorMessage ?? 'Failed to update printer settings'), backgroundColor: Colors.red),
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
        title: const Text('Printer Configurations'),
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
                        'Device Printer Preferences',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Dropdown: Printer Type
                      DropdownButtonFormField<String>(
                        value: _printerType,
                        decoration: const InputDecoration(
                          labelText: 'Printer Format / Size',
                          prefixIcon: Icon(Icons.aspect_ratio_rounded),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'THERMAL_58', child: Text('58mm Thermal Receipt Printer')),
                          DropdownMenuItem(value: 'THERMAL_80', child: Text('80mm Thermal Receipt Printer')),
                          DropdownMenuItem(value: 'A4', child: Text('Standard A4 / System Printer')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _printerType = val;
                              // Force WIFI or System printing for A4
                              if (val == 'A4') {
                                _printerConnection = 'WIFI';
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Dropdown: Connection method (visible if not A4)
                      if (_printerType != 'A4') ...[
                        DropdownButtonFormField<String>(
                          value: _printerConnection,
                          decoration: const InputDecoration(
                            labelText: 'Connection Port',
                            prefixIcon: Icon(Icons.settings_input_composite_rounded),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'BLUETOOTH', child: Text('Bluetooth Link')),
                            DropdownMenuItem(value: 'WIFI', child: Text('WiFi Network (TCP/IP)')),
                            DropdownMenuItem(value: 'USB', child: Text('USB Port Direct')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _printerConnection = val);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Address/IP Field
                      TextFormField(
                        controller: _addressController,
                        decoration: InputDecoration(
                          labelText: _printerConnection == 'WIFI'
                              ? 'Printer IP Address (e.g. 192.168.1.100)'
                              : _printerConnection == 'BLUETOOTH'
                                  ? 'Bluetooth MAC Address / Device Name'
                                  : 'USB Port ID / Location',
                          prefixIcon: Icon(
                            _printerConnection == 'WIFI'
                                ? Icons.wifi_tethering_rounded
                                : _printerConnection == 'BLUETOOTH'
                                    ? Icons.bluetooth_searching_rounded
                                    : Icons.usb_rounded,
                          ),
                        ),
                        validator: (val) {
                          if (_printerConnection == 'WIFI' && (val == null || val.isEmpty)) {
                            return 'Enter printer IP address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Checkboxes for print logo / footer
                      SwitchListTile(
                        title: const Text('Print Shop Logo'),
                        subtitle: const Text('Render base64 logo in print headers'),
                        value: _printLogo,
                        onChanged: (val) => setState(() => _printLogo = val),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Print Footer Message'),
                        subtitle: const Text('Print customized thank-you note at bottom'),
                        value: _printFooter,
                        onChanged: (val) => setState(() => _printFooter = val),
                      ),
                      const SizedBox(height: 32),

                      shopVM.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _saveSettings,
                              child: const Text('Save Configurations'),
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
