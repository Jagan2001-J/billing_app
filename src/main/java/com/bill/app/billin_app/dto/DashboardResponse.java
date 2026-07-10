package com.bill.app.billin_app.dto;

import lombok.*;

import java.math.BigDecimal;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DashboardResponse {
    private BigDecimal todaySales;
    private Long totalBillsToday;
    private List<BillDTO> recentBills;
}
