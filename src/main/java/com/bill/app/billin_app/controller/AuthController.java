package com.bill.app.billin_app.controller;

import com.bill.app.billin_app.dto.AuthResponse;
import com.bill.app.billin_app.dto.ChangePasswordRequest;
import com.bill.app.billin_app.dto.LoginRequest;
import com.bill.app.billin_app.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@Tag(name = "Authentication Controller", description = "Endpoints for login, password change, and token verification.")
public class AuthController {

    @Autowired
    private AuthService authService;

    @PostMapping("/login")
    @Operation(summary = "Shop Owner Login", description = "Authenticates owner and returns JWT token.")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        return ResponseEntity.ok(authService.login(request));
    }

    @PostMapping("/change-password")
    @Operation(summary = "Change Password", description = "Updates password for currently authenticated owner.")
    public ResponseEntity<Map<String, String>> changePassword(Principal principal, 
                                                              @Valid @RequestBody ChangePasswordRequest request) {
        authService.changePassword(principal.getName(), request);
        Map<String, String> response = new HashMap<>();
        response.put("message", "Password changed successfully");
        return ResponseEntity.ok(response);
    }

    @GetMapping("/me")
    @Operation(summary = "Get Current User Details", description = "Verifies active session and returns authenticated username.")
    public ResponseEntity<Map<String, Object>> getCurrentUser(Principal principal) {
        Map<String, Object> response = new HashMap<>();
        response.put("username", principal.getName());
        response.put("role", SecurityContextHolder.getContext().getAuthentication().getAuthorities());
        return ResponseEntity.ok(response);
    }
}
