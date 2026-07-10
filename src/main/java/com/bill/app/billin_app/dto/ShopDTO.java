package com.bill.app.billin_app.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ShopDTO {
    
    private Long id;

    @NotBlank(message = "Shop name cannot be empty")
    private String shopName;

    private String shopLogo; // Base64 representation

    private String mobileNumber;

    private String address;

    private String footerMessage;

    private String currencySymbol;

    private PrintSettingDTO printSetting;
}
