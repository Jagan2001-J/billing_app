package com.bill.app.billin_app.controller;

import com.bill.app.billin_app.dto.ShopDTO;
import com.bill.app.billin_app.service.ShopService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/shop")
@Tag(name = "Shop Profile Controller", description = "Endpoints to view and update shop details and printing setup.")
public class ShopProfileController {

    @Autowired
    private ShopService shopService;

    @GetMapping("/profile")
    @Operation(summary = "Get Shop Profile", description = "Returns shop logo, mobile, address, currency symbol, and printer configs.")
    public ResponseEntity<ShopDTO> getProfile() {
        return ResponseEntity.ok(shopService.getProfile());
    }

    @PutMapping("/profile")
    @Operation(summary = "Update Shop Profile", description = "Updates store details and printer connection configurations.")
    public ResponseEntity<ShopDTO> updateProfile(@Valid @RequestBody ShopDTO dto) {
        return ResponseEntity.ok(shopService.updateProfile(dto));
    }
}
