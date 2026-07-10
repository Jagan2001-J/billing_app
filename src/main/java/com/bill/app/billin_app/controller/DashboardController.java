package com.bill.app.billin_app.controller;

import com.bill.app.billin_app.dto.DashboardResponse;
import com.bill.app.billin_app.service.BillService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/dashboard")
@Tag(name = "Dashboard Controller", description = "Endpoints for retrieving business performance analytics.")
public class DashboardController {

    @Autowired
    private BillService billService;

    @GetMapping("/stats")
    @Operation(summary = "Get Dashboard Analytics", description = "Calculates today's total sales, invoice counts, and returns a preview list of recent sales.")
    public ResponseEntity<DashboardResponse> getStats() {
        return ResponseEntity.ok(billService.getDashboardData());
    }
}
