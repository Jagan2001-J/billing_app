package com.bill.app.billin_app.repository;

import com.bill.app.billin_app.entity.Bill;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface BillRepository extends JpaRepository<Bill, Long> {
    
    List<Bill> findByCreatedAtBetween(LocalDateTime start, LocalDateTime end);
    
    @Query("SELECT b FROM Bill b WHERE " +
           "LOWER(b.invoiceNumber) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
           "LOWER(b.customerName) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
           "LOWER(b.customerMobile) LIKE LOWER(CONCAT('%', :query, '%'))")
    List<Bill> searchBills(@Param("query") String query);
    
    @Query("SELECT SUM(b.totalAmount) FROM Bill b WHERE b.createdAt >= :startOfDay AND b.createdAt <= :endOfDay")
    BigDecimal calculateSalesForDay(@Param("startOfDay") LocalDateTime start, @Param("endOfDay") LocalDateTime end);
    
    @Query("SELECT COUNT(b) FROM Bill b WHERE b.createdAt >= :startOfDay AND b.createdAt <= :endOfDay")
    Long countBillsForDay(@Param("startOfDay") LocalDateTime start, @Param("endOfDay") LocalDateTime end);
    
    List<Bill> findAllByOrderByCreatedAtDesc();
}
