package com.bill.app.billin_app.util;

import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Random;

@Component
public class InvoiceNumberGenerator {

    private final Random random = new Random();

    public String generateInvoiceNumber() {
        LocalDateTime now = LocalDateTime.now();
        String datePart = now.format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        // Use a random 4-digit code to ensure uniqueness
        int code = 1000 + random.nextInt(9000);
        return "INV-" + datePart + "-" + code;
    }
}
