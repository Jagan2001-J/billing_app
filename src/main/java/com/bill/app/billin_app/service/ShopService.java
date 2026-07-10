package com.bill.app.billin_app.service;

import com.bill.app.billin_app.dto.ShopDTO;

public interface ShopService {
    ShopDTO getProfile();
    ShopDTO updateProfile(ShopDTO dto);
}
