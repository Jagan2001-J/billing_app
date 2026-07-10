package com.bill.app.billin_app.service;

import com.bill.app.billin_app.entity.Bill;
import com.bill.app.billin_app.entity.BillItem;
import com.bill.app.billin_app.entity.Product;
import com.bill.app.billin_app.dto.BillDTO;
import com.bill.app.billin_app.dto.BillItemDTO;
import com.bill.app.billin_app.dto.DashboardResponse;
import com.bill.app.billin_app.exception.BadRequestException;
import com.bill.app.billin_app.exception.ResourceNotFoundException;
import com.bill.app.billin_app.mapper.AppMapper;
import com.bill.app.billin_app.repository.BillRepository;
import com.bill.app.billin_app.repository.ProductRepository;
import com.bill.app.billin_app.util.InvoiceNumberGenerator;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Transactional
public class BillServiceImpl implements BillService {

    @Autowired
    private BillRepository billRepository;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private InvoiceNumberGenerator invoiceNumberGenerator;

    @Autowired
    private AppMapper mapper;

    @Override
    public BillDTO createBill(BillDTO dto) {
        if (dto.getItems() == null || dto.getItems().isEmpty()) {
            throw new BadRequestException("A bill must contain at least one item");
        }

        // Generate unique invoice number
        String invoiceNum = invoiceNumberGenerator.generateInvoiceNumber();

        Bill bill = mapper.toBill(dto);
        bill.setInvoiceNumber(invoiceNum);

        BigDecimal subtotal = BigDecimal.ZERO;
        List<BillItem> billItems = new ArrayList<>();

        for (BillItemDTO itemDto : dto.getItems()) {
            BillItem item = mapper.toBillItem(itemDto);
            
            // Validate product association if provided
            if (itemDto.getProductId() != null) {
                Product product = productRepository.findById(itemDto.getProductId())
                        .orElse(null);
                item.setProduct(product);
            }

            // Calculate item amount
            BigDecimal itemAmount = item.getPrice().multiply(BigDecimal.valueOf(item.getQuantity()));
            item.setAmount(itemAmount);
            item.setBill(bill);

            subtotal = subtotal.add(itemAmount);
            billItems.add(item);
        }

        bill.setItems(billItems);
        bill.setSubtotal(subtotal);
        
        // In simple POS setups without tax, subtotal equals total.
        // We will default totalAmount to subtotal if not provided or mismatch.
        bill.setTotalAmount(subtotal);

        // Handle MULTIPLE payment distribution details
        if ("MULTIPLE".equalsIgnoreCase(bill.getPaymentMethod())) {
            BigDecimal cash = bill.getCashAmount() != null ? bill.getCashAmount() : BigDecimal.ZERO;
            BigDecimal upi = bill.getUpiAmount() != null ? bill.getUpiAmount() : BigDecimal.ZERO;
            BigDecimal card = bill.getCardAmount() != null ? bill.getCardAmount() : BigDecimal.ZERO;
            BigDecimal totalPaid = cash.add(upi).add(card);
            
            if (totalPaid.compareTo(bill.getTotalAmount()) < 0) {
                throw new BadRequestException("Sum of multiple payment amounts must equal or exceed total amount");
            }
        } else {
            // Reset other modes if single mode selected
            bill.setCashAmount(BigDecimal.ZERO);
            bill.setUpiAmount(BigDecimal.ZERO);
            bill.setCardAmount(BigDecimal.ZERO);
            
            if ("CASH".equalsIgnoreCase(bill.getPaymentMethod())) {
                bill.setCashAmount(bill.getTotalAmount());
            } else if ("UPI".equalsIgnoreCase(bill.getPaymentMethod())) {
                bill.setUpiAmount(bill.getTotalAmount());
            } else if ("CARD".equalsIgnoreCase(bill.getPaymentMethod())) {
                bill.setCardAmount(bill.getTotalAmount());
            }
        }

        Bill savedBill = billRepository.save(bill);
        return mapper.toBillDTO(savedBill);
    }

    @Override
    @Transactional(readOnly = true)
    public List<BillDTO> getBillsHistory() {
        return billRepository.findAllByOrderByCreatedAtDesc().stream()
                .map(mapper::toBillDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<BillDTO> searchBills(String query) {
        if (query == null || query.trim().isEmpty()) {
            return getBillsHistory();
        }
        return billRepository.searchBills(query).stream()
                .map(mapper::toBillDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public BillDTO getBillById(Long id) {
        Bill bill = billRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Invoice not found with id: " + id));
        return mapper.toBillDTO(bill);
    }

    @Override
    public void deleteBill(Long id) {
        Bill bill = billRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Invoice not found with id: " + id));
        billRepository.delete(bill);
    }

    @Override
    @Transactional(readOnly = true)
    public DashboardResponse getDashboardData() {
        LocalDateTime startOfDay = LocalDate.now().atStartOfDay();
        LocalDateTime endOfDay = LocalDate.now().atTime(LocalTime.MAX);

        BigDecimal salesToday = billRepository.calculateSalesForDay(startOfDay, endOfDay);
        if (salesToday == null) {
            salesToday = BigDecimal.ZERO;
        }

        Long totalBills = billRepository.countBillsForDay(startOfDay, endOfDay);
        if (totalBills == null) {
            totalBills = 0L;
        }

        // Fetch recent 10 bills
        List<BillDTO> recentBills = billRepository.findAllByOrderByCreatedAtDesc().stream()
                .limit(10)
                .map(mapper::toBillDTO)
                .collect(Collectors.toList());

        return DashboardResponse.builder()
                .todaySales(salesToday)
                .totalBillsToday(totalBills)
                .recentBills(recentBills)
                .build();
    }
}
