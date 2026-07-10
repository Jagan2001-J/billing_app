package com.bill.app.billin_app.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BillDTO {
    
    private Long id;

    private String invoiceNumber;

    private String customerName;

    private String customerMobile;

    private BigDecimal subtotal;

    private BigDecimal totalAmount;

    @NotBlank(message = "Payment method is required")
    private String paymentMethod; // CASH, UPI, CARD, MULTIPLE

    private BigDecimal cashAmount;

    private BigDecimal upiAmount;

    private BigDecimal cardAmount;

    private LocalDateTime createdAt;

    @NotEmpty(message = "A bill must have at least one item")
    private List<BillItemDTO> items;
}
