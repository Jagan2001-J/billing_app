package com.bill.app.billin_app.service;

import com.bill.app.billin_app.entity.Product;
import com.bill.app.billin_app.dto.ProductDTO;
import com.bill.app.billin_app.exception.ResourceNotFoundException;
import com.bill.app.billin_app.mapper.AppMapper;
import com.bill.app.billin_app.repository.ProductRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class ProductServiceImpl implements ProductService {

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private AppMapper mapper;

    @Override
    public List<ProductDTO> getAllProducts() {
        return productRepository.findByIsDeletedFalse().stream()
                .map(mapper::toProductDTO)
                .collect(Collectors.toList());
    }

    @Override
    public List<ProductDTO> searchProducts(String query) {
        if (query == null || query.trim().isEmpty()) {
            return getAllProducts();
        }
        return productRepository.findByNameContainingIgnoreCaseAndIsDeletedFalse(query).stream()
                .map(mapper::toProductDTO)
                .collect(Collectors.toList());
    }

    @Override
    public ProductDTO getProductById(Long id) {
        Product product = productRepository.findById(id)
                .filter(p -> !p.getIsDeleted())
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));
        return mapper.toProductDTO(product);
    }

    @Override
    public ProductDTO createProduct(ProductDTO dto) {
        Product product = mapper.toProduct(dto);
        Product savedProduct = productRepository.save(product);
        return mapper.toProductDTO(savedProduct);
    }

    @Override
    public ProductDTO updateProduct(Long id, ProductDTO dto) {
        Product product = productRepository.findById(id)
                .filter(p -> !p.getIsDeleted())
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));

        product.setName(dto.getName());
        product.setSellingPrice(dto.getSellingPrice());
        product.setDescription(dto.getDescription());
        if (dto.getImageBase64() != null) {
            product.setImageBase64(dto.getImageBase64());
        }

        Product updatedProduct = productRepository.save(product);
        return mapper.toProductDTO(updatedProduct);
    }

    @Override
    public void deleteProduct(Long id) {
        Product product = productRepository.findById(id)
                .filter(p -> !p.getIsDeleted())
                .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));

        product.setIsDeleted(true); // Soft delete to keep bill items history
        productRepository.save(product);
    }
}
