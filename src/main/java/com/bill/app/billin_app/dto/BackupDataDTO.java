package com.bill.app.billin_app.dto;

import lombok.*;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BackupDataDTO {
    private ShopDTO shop;
    private List<ProductDTO> products;
    private List<BillDTO> bills;
}
