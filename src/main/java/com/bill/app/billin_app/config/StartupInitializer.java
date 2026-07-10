package com.bill.app.billin_app.config;

import com.bill.app.billin_app.entity.PrintSetting;
import com.bill.app.billin_app.entity.Shop;
import com.bill.app.billin_app.entity.User;
import com.bill.app.billin_app.repository.ShopRepository;
import com.bill.app.billin_app.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class StartupInitializer implements CommandLineRunner {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ShopRepository shopRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        // Initialize default user if none exists
        if (userRepository.count() == 0) {
            User defaultUser = User.builder()
                    .username("owner")
                    .password(passwordEncoder.encode("password123"))
                    .build();
            userRepository.save(defaultUser);
            System.out.println(">>> Default User initialized. Username: owner, Password: password123");
        }

        // Initialize default shop profile if none exists
        if (shopRepository.count() == 0) {
            PrintSetting printSetting = PrintSetting.builder()
                    .printerType("THERMAL_80")
                    .printerConnection("WIFI")
                    .printerAddress("192.168.1.100")
                    .printLogo(true)
                    .printFooter(true)
                    .build();

            Shop defaultShop = Shop.builder()
                    .id(1L)
                    .shopName("My POS Billing Store")
                    .shopLogo(null) // Empty logo initially
                    .mobileNumber("1234567890")
                    .address("123, Main Street, Business Plaza")
                    .footerMessage("Thank you for shopping with us!")
                    .currencySymbol("\u20B9")
                    .printSetting(printSetting)
                    .build();
            shopRepository.save(defaultShop);
            System.out.println(">>> Default Shop Profile and Print Settings initialized.");
        }
    }
}
