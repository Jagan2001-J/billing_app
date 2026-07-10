package com.bill.app.billin_app.service;

import com.bill.app.billin_app.entity.*;
import com.bill.app.billin_app.dto.*;
import com.bill.app.billin_app.mapper.AppMapper;
import com.bill.app.billin_app.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Transactional
public class BackupServiceImpl implements BackupService {

    @Autowired
    private ShopRepository shopRepository;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private BillRepository billRepository;

    @Autowired
    private AppMapper mapper;

    @Override
    @Transactional(readOnly = true)
    public BackupDataDTO exportBackup() {
        Shop shop = shopRepository.findById(1L).orElse(null);
        ShopDTO shopDto = mapper.toShopDTO(shop);

        List<ProductDTO> products = productRepository.findAll().stream()
                .map(mapper::toProductDTO)
                .collect(Collectors.toList());

        List<BillDTO> bills = billRepository.findAll().stream()
                .map(mapper::toBillDTO)
                .collect(Collectors.toList());

        return BackupDataDTO.builder()
                .shop(shopDto)
                .products(products)
                .bills(bills)
                .build();
    }

    @Override
    public void restoreBackup(BackupDataDTO backupData) {
        // 1. Clear database (cascading deletes items when bills are deleted)
        billRepository.deleteAll();
        productRepository.deleteAll();
        shopRepository.deleteAll();

        // 2. Restore Shop Profile
        if (backupData.getShop() != null) {
            Shop shop = mapper.toShop(backupData.getShop());
            shop.setId(1L); // Force ID 1
            shopRepository.save(shop);
        }

        // 3. Restore Products and track old ID -> new Product mappings
        Map<Long, Product> productMap = new HashMap<>();
        if (backupData.getProducts() != null) {
            for (ProductDTO prodDto : backupData.getProducts()) {
                Long oldId = prodDto.getId();
                Product product = mapper.toProduct(prodDto);
                product.setId(null); // Let DB generate new ID
                Product savedProduct = productRepository.save(product);
                productMap.put(oldId, savedProduct);
            }
        }

        // 4. Restore Bills and their items
        if (backupData.getBills() != null) {
            for (BillDTO billDto : backupData.getBills()) {
                Bill bill = mapper.toBill(billDto);
                bill.setId(null); // Let DB generate new ID
                
                // Reconstruct items list
                List<BillItem> items = new ArrayList<>();
                if (billDto.getItems() != null) {
                    for (BillItemDTO itemDto : billDto.getItems()) {
                        BillItem item = mapper.toBillItem(itemDto);
                        item.setBill(bill);
                        
                        // Link new product instance if we successfully mapped it
                        if (itemDto.getProductId() != null && productMap.containsKey(itemDto.getProductId())) {
                            item.setProduct(productMap.get(itemDto.getProductId()));
                        } else {
                            item.setProduct(null);
                        }
                        items.add(item);
                    }
                }
                bill.setItems(items);
                billRepository.save(bill);
            }
        }
    }
}
