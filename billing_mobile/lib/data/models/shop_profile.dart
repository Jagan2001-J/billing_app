class PrintSetting {
  final String printerType; // THERMAL_58, THERMAL_80, A4
  final String printerConnection; // BLUETOOTH, USB, WIFI
  final String printerAddress; // IP, MAC, or USB ID
  final bool printLogo;
  final bool printFooter;

  PrintSetting({
    required this.printerType,
    required this.printerConnection,
    required this.printerAddress,
    this.printLogo = true,
    this.printFooter = true,
  });

  factory PrintSetting.fromJson(Map<String, dynamic> json) {
    return PrintSetting(
      printerType: json['printerType'] ?? 'THERMAL_80',
      printerConnection: json['printerConnection'] ?? 'WIFI',
      printerAddress: json['printerAddress'] ?? '',
      printLogo: json['printLogo'] ?? true,
      printFooter: json['printFooter'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'printerType': printerType,
      'printerConnection': printerConnection,
      'printerAddress': printerAddress,
      'printLogo': printLogo,
      'printFooter': printFooter,
    };
  }

  PrintSetting copyWith({
    String? printerType,
    String? printerConnection,
    String? printerAddress,
    bool? printLogo,
    bool? printFooter,
  }) {
    return PrintSetting(
      printerType: printerType ?? this.printerType,
      printerConnection: printerConnection ?? this.printerConnection,
      printerAddress: printerAddress ?? this.printerAddress,
      printLogo: printLogo ?? this.printLogo,
      printFooter: printFooter ?? this.printFooter,
    );
  }
}

class ShopProfile {
  final int? id;
  final String shopName;
  final String? shopLogo; // Base64 String
  final String? mobileNumber;
  final String? address;
  final String? footerMessage;
  final String currencySymbol;
  final PrintSetting printSetting;

  ShopProfile({
    this.id,
    required this.shopName,
    this.shopLogo,
    this.mobileNumber,
    this.address,
    this.footerMessage,
    this.currencySymbol = '\$',
    required this.printSetting,
  });

  factory ShopProfile.fromJson(Map<String, dynamic> json) {
    return ShopProfile(
      id: json['id'],
      shopName: json['shopName'] ?? 'My Shop',
      shopLogo: json['shopLogo'],
      mobileNumber: json['mobileNumber'],
      address: json['address'],
      footerMessage: json['footerMessage'],
      currencySymbol: json['currencySymbol'] ?? '\$',
      printSetting: json['printSetting'] != null 
          ? PrintSetting.fromJson(json['printSetting'])
          : PrintSetting(printerType: 'THERMAL_80', printerConnection: 'WIFI', printerAddress: ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'shopName': shopName,
      'shopLogo': shopLogo,
      'mobileNumber': mobileNumber,
      'address': address,
      'footerMessage': footerMessage,
      'currencySymbol': currencySymbol,
      'printSetting': printSetting.toJson(),
    };
  }

  ShopProfile copyWith({
    int? id,
    String? shopName,
    String? shopLogo,
    String? mobileNumber,
    String? address,
    String? footerMessage,
    String? currencySymbol,
    PrintSetting? printSetting,
  }) {
    return ShopProfile(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      shopLogo: shopLogo ?? this.shopLogo,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      address: address ?? this.address,
      footerMessage: footerMessage ?? this.footerMessage,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      printSetting: printSetting ?? this.printSetting,
    );
  }
}
