package com.bill.app.billin_app.controller;

import com.bill.app.billin_app.dto.BillDTO;
import com.bill.app.billin_app.service.BillService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/bills")
@Tag(name = "Billing Operations Controller", description = "Endpoints to create bills, view history, search previous invoices, and delete records.")
public class BillController {

    @Autowired
    private BillService billService;

    @PostMapping
    @Operation(summary = "Create Bill (Checkout)", description = "Saves active cart, snap-shots items, processes payments, and creates invoice.")
    public ResponseEntity<BillDTO> createBill(@Valid @RequestBody BillDTO dto) {
        return new ResponseEntity<>(billService.createBill(dto), HttpStatus.CREATED);
    }

    @GetMapping("/history")
    @Operation(summary = "Get Bill History", description = "Returns lists of all previous bills ordered from most recent.")
    public ResponseEntity<List<BillDTO>> getBillsHistory() {
        return ResponseEntity.ok(billService.getBillsHistory());
    }

    @GetMapping("/search")
    @Operation(summary = "Search Bills", description = "Performs searches on customer details and invoice codes.")
    public ResponseEntity<List<BillDTO>> searchBills(@RequestParam("query") String query) {
        return ResponseEntity.ok(billService.searchBills(query));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get Bill by ID", description = "Fetches complete details of a specific invoice including items.")
    public ResponseEntity<BillDTO> getBillById(@PathVariable Long id) {
        return ResponseEntity.ok(billService.getBillById(id));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Delete Bill", description = "Removes a specific bill and its associated line items.")
    public ResponseEntity<Map<String, String>> deleteBill(@PathVariable Long id) {
        billService.deleteBill(id);
        Map<String, String> response = new HashMap<>();
        response.put("message", "Bill deleted successfully");
        return ResponseEntity.ok(response);
    }
}
