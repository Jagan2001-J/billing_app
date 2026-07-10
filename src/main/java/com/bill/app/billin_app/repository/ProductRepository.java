package com.bill.app.billin_app.repository;

import com.bill.app.billin_app.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByIsDeletedFalse();
    List<Product> findByNameContainingIgnoreCaseAndIsDeletedFalse(String name);
}
