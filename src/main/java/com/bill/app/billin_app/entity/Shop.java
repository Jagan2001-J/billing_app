package com.bill.app.billin_app.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "shop_profile")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Shop {

    @Id
    private Long id = 1L; // Always 1 for single-shop profile setup

    @Column(name = "shop_name", nullable = false, length = 100)
    private String shopName;

    @Lob
    @Column(name = "shop_logo")
    private String shopLogo; // Base64 representation of the shop logo

    @Column(name = "mobile_number", length = 20)
    private String mobileNumber;

    @Column(length = 250)
    private String address;

    @Column(name = "footer_message", length = 250)
    private String footerMessage;

    @Column(name = "currency_symbol", length = 10)
    private String currencySymbol = "\u20B9";

    @Embedded
    private PrintSetting printSetting;
}
