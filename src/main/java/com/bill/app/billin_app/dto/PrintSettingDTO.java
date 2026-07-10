package com.bill.app.billin_app.dto;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PrintSettingDTO {
    private String printerType;
    private String printerConnection;
    private String printerAddress;
    private Boolean printLogo;
    private Boolean printFooter;
}
