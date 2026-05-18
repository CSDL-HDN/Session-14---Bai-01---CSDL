USE rikkeiclinicdb;

DELIMITER //
CREATE PROCEDURE PayHospitalFee (IN p_patient_id INT, IN p_amount DECIMAL (10,2))
BEGIN
	UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lối: Hệ thống gặp sự cố mạng đột ngột';
    
    UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;
END//
DELIMITER ;

CALL PayHospitalFEE (1, 100000);

DROP PROCEDURE PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION -- Khi hai câu lệnh update chạy không lỗi thì khối lệnh này sẽ không chạy, còn nếu transaction ở dưới chạy không đúng thì nó sẽ gọi lại khối lệnh này và rollback lại dữ liệu
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Giao dịch thất bại! Hệ thống đã tự động hoàn tác (Rollback) toàn bộ dữ liệu.';
    END;

    START TRANSACTION;

    UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;
    
    UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;

    -- Nếu cả 2 lệnh trên đều chạy thành công không lỗi, xác nhận thay đổi vào DB
    COMMIT;
END //

DELIMITER ;

