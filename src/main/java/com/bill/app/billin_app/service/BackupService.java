package com.bill.app.billin_app.service;

import com.bill.app.billin_app.dto.BackupDataDTO;

public interface BackupService {
    BackupDataDTO exportBackup();
    void restoreBackup(BackupDataDTO backupData);
}
