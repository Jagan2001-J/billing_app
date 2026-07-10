package com.bill.app.billin_app.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.*;

@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PrintSetting {

    @Column(name = "printer_type", length = 30)
    private String printerType; // THERMAL_58, THERMAL_80, A4

    @Column(name = "printer_connection", length = 30)
    private String printerConnection; // BLUETOOTH, USB, WIFI

    @Column(name = "printer_address", length = 100)
    private String printerAddress; // IP, MAC address, or USB port ID

    @Column(name = "print_logo")
    private Boolean printLogo = true;

    @Column(name = "print_footer")
    private Boolean printFooter = true;
}
