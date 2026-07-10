package com.bill.app.billin_app.mapper;

import com.bill.app.billin_app.entity.*;
import com.bill.app.billin_app.dto.*;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Collections;
import java.util.stream.Collectors;

@Component
public class AppMapper {

    // --- Product Mapping ---
    public ProductDTO toProductDTO(Product product) {
        if (product == null) return null;
        return ProductDTO.builder()
                .id(product.getId())
                .name(product.getName())
                .sellingPrice(product.getSellingPrice())
                .description(product.getDescription())
                .imageBase64(product.getImageBase64())
                .build();
    }

    public Product toProduct(ProductDTO dto) {
        if (dto == null) return null;
        return Product.builder()
                .id(dto.getId())
                .name(dto.getName())
                .sellingPrice(dto.getSellingPrice())
                .description(dto.getDescription())
                .imageBase64(dto.getImageBase64())
                .isDeleted(false)
                .build();
    }

    // --- PrintSetting Mapping ---
    public PrintSettingDTO toPrintSettingDTO(PrintSetting setting) {
        if (setting == null) return null;
        return PrintSettingDTO.builder()
                .printerType(setting.getPrinterType())
                .printerConnection(setting.getPrinterConnection())
                .printerAddress(setting.getPrinterAddress())
                .printLogo(setting.getPrintLogo())
                .printFooter(setting.getPrintFooter())
                .build();
    }

    public PrintSetting toPrintSetting(PrintSettingDTO dto) {
        if (dto == null) return null;
        return PrintSetting.builder()
                .printerType(dto.getPrinterType())
                .printerConnection(dto.getPrinterConnection())
                .printerAddress(dto.getPrinterAddress())
                .printLogo(dto.getPrintLogo() != null ? dto.getPrintLogo() : true)
                .printFooter(dto.getPrintFooter() != null ? dto.getPrintFooter() : true)
                .build();
    }

    // --- Shop Mapping ---
    public ShopDTO toShopDTO(Shop shop) {
        if (shop == null) return null;
        return ShopDTO.builder()
                .id(shop.getId())
                .shopName(shop.getShopName())
                .shopLogo(shop.getShopLogo())
                .mobileNumber(shop.getMobileNumber())
                .address(shop.getAddress())
                .footerMessage(shop.getFooterMessage())
                .currencySymbol(shop.getCurrencySymbol())
                .printSetting(toPrintSettingDTO(shop.getPrintSetting()))
                .build();
    }

    public Shop toShop(ShopDTO dto) {
        if (dto == null) return null;
        return Shop.builder()
                .id(dto.getId() != null ? dto.getId() : 1L)
                .shopName(dto.getShopName())
                .shopLogo(dto.getShopLogo())
                .mobileNumber(dto.getMobileNumber())
                .address(dto.getAddress())
                .footerMessage(dto.getFooterMessage())
                .currencySymbol(dto.getCurrencySymbol() != null ? dto.getCurrencySymbol() : "$")
                .printSetting(toPrintSetting(dto.getPrintSetting()))
                .build();
    }

    // --- BillItem Mapping ---
    public BillItemDTO toBillItemDTO(BillItem item) {
        if (item == null) return null;
        return BillItemDTO.builder()
                .id(item.getId())
                .productId(item.getProduct() != null ? item.getProduct().getId() : null)
                .productName(item.getProductName())
                .price(item.getPrice())
                .quantity(item.getQuantity())
                .amount(item.getAmount())
                .build();
    }

    public BillItem toBillItem(BillItemDTO dto) {
        if (dto == null) return null;
        BigDecimal price = dto.getPrice() != null ? dto.getPrice() : BigDecimal.ZERO;
        int qty = dto.getQuantity() != null ? dto.getQuantity() : 0;
        return BillItem.builder()
                .id(dto.getId())
                .productName(dto.getProductName())
                .price(price)
                .quantity(qty)
                .amount(price.multiply(BigDecimal.valueOf(qty)))
                .build();
    }

    // --- Bill Mapping ---
    public BillDTO toBillDTO(Bill bill) {
        if (bill == null) return null;
        return BillDTO.builder()
                .id(bill.getId())
                .invoiceNumber(bill.getInvoiceNumber())
                .customerName(bill.getCustomerName())
                .customerMobile(bill.getCustomerMobile())
                .subtotal(bill.getSubtotal())
                .totalAmount(bill.getTotalAmount())
                .paymentMethod(bill.getPaymentMethod())
                .cashAmount(bill.getCashAmount())
                .upiAmount(bill.getUpiAmount())
                .cardAmount(bill.getCardAmount())
                .createdAt(bill.getCreatedAt())
                .items(bill.getItems() != null ? 
                       bill.getItems().stream().map(this::toBillItemDTO).collect(Collectors.toList()) : 
                       Collections.emptyList())
                .build();
    }

    public Bill toBill(BillDTO dto) {
        if (dto == null) return null;
        return Bill.builder()
                .id(dto.getId())
                .invoiceNumber(dto.getInvoiceNumber())
                .customerName(dto.getCustomerName())
                .customerMobile(dto.getCustomerMobile())
                .subtotal(dto.getSubtotal() != null ? dto.getSubtotal() : BigDecimal.ZERO)
                .totalAmount(dto.getTotalAmount() != null ? dto.getTotalAmount() : BigDecimal.ZERO)
                .paymentMethod(dto.getPaymentMethod())
                .cashAmount(dto.getCashAmount() != null ? dto.getCashAmount() : BigDecimal.ZERO)
                .upiAmount(dto.getUpiAmount() != null ? dto.getUpiAmount() : BigDecimal.ZERO)
                .cardAmount(dto.getCardAmount() != null ? dto.getCardAmount() : BigDecimal.ZERO)
                .createdAt(dto.getCreatedAt())
                .build();
    }
}
