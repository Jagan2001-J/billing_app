package com.bill.app.billin_app.service;

import com.bill.app.billin_app.dto.BillDTO;
import com.bill.app.billin_app.dto.DashboardResponse;

import java.util.List;

public interface BillService {
    BillDTO createBill(BillDTO dto);
    List<BillDTO> getBillsHistory();
    List<BillDTO> searchBills(String query);
    BillDTO getBillById(Long id);
    void deleteBill(Long id);
    DashboardResponse getDashboardData();
}
