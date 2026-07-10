package com.bill.app.billin_app.controller;

import com.bill.app.billin_app.dto.BackupDataDTO;
import com.bill.app.billin_app.service.BackupService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/backup")
@Tag(name = "Backup and Restore Controller", description = "Endpoints to dump and restore the system state using JSON files.")
public class BackupController {

    @Autowired
    private BackupService backupService;

    @GetMapping("/export")
    @Operation(summary = "Export Database Backup", description = "Dumps shop profiles, product catalogs, and invoice histories into a single JSON.")
    public ResponseEntity<BackupDataDTO> exportBackup() {
        return ResponseEntity.ok(backupService.exportBackup());
    }

    @PostMapping("/restore")
    @Operation(summary = "Restore Database Backup", description = "Cleans current database and imports shop settings, products, and invoices from backed up JSON.")
    public ResponseEntity<Map<String, String>> restoreBackup(@Valid @RequestBody BackupDataDTO backupData) {
        backupService.restoreBackup(backupData);
        Map<String, String> response = new HashMap<>();
        response.put("message", "Database restored successfully");
        return ResponseEntity.ok(response);
    }
}
