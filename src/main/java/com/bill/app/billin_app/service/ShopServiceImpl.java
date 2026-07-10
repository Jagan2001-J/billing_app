package com.bill.app.billin_app.service;

import com.bill.app.billin_app.entity.PrintSetting;
import com.bill.app.billin_app.entity.Shop;
import com.bill.app.billin_app.dto.ShopDTO;
import com.bill.app.billin_app.exception.ResourceNotFoundException;
import com.bill.app.billin_app.mapper.AppMapper;
import com.bill.app.billin_app.repository.ShopRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class ShopServiceImpl implements ShopService {

    @Autowired
    private ShopRepository shopRepository;

    @Autowired
    private AppMapper mapper;

    @Override
    public ShopDTO getProfile() {
        Shop shop = shopRepository.findById(1L)
                .orElseThrow(() -> new ResourceNotFoundException("Shop profile not initialized"));
        return mapper.toShopDTO(shop);
    }

    @Override
    public ShopDTO updateProfile(ShopDTO dto) {
        Shop shop = shopRepository.findById(1L)
                .orElseThrow(() -> new ResourceNotFoundException("Shop profile not initialized"));

        shop.setShopName(dto.getShopName());
        shop.setMobileNumber(dto.getMobileNumber());
        shop.setAddress(dto.getAddress());
        shop.setFooterMessage(dto.getFooterMessage());
        shop.setCurrencySymbol(dto.getCurrencySymbol() != null ? dto.getCurrencySymbol() : "$");

        if (dto.getShopLogo() != null) {
            shop.setShopLogo(dto.getShopLogo());
        }

        if (dto.getPrintSetting() != null) {
            PrintSetting printSetting = shop.getPrintSetting();
            if (printSetting == null) {
                printSetting = new PrintSetting();
            }
            printSetting.setPrinterType(dto.getPrintSetting().getPrinterType());
            printSetting.setPrinterConnection(dto.getPrintSetting().getPrinterConnection());
            printSetting.setPrinterAddress(dto.getPrintSetting().getPrinterAddress());
            printSetting.setPrintLogo(dto.getPrintSetting().getPrintLogo() != null ? dto.getPrintSetting().getPrintLogo() : true);
            printSetting.setPrintFooter(dto.getPrintSetting().getPrintFooter() != null ? dto.getPrintSetting().getPrintFooter() : true);
            shop.setPrintSetting(printSetting);
        }

        Shop savedShop = shopRepository.save(shop);
        return mapper.toShopDTO(savedShop);
    }
}
