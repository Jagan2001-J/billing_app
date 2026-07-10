package com.bill.app.billin_app.service;

import com.bill.app.billin_app.dto.AuthResponse;
import com.bill.app.billin_app.dto.ChangePasswordRequest;
import com.bill.app.billin_app.dto.LoginRequest;

public interface AuthService {
    AuthResponse login(LoginRequest request);
    void changePassword(String username, ChangePasswordRequest request);
}
