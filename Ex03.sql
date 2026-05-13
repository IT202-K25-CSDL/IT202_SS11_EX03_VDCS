USE RikkeiClinicDB; 

DROP PROCEDURE IF EXISTS CalculateDischargeCost;

DELIMITER //

CREATE PROCEDURE CalculateDischargeCost(
    IN p_total_cost DECIMAL(18,2),
    IN p_patient_type VARCHAR(20),
    OUT p_final_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
) 
BEGIN 
	IF p_total_cost < 0 THEN 
		SET p_final_amount = 0 ; 
		SET p_message = 'Lỗi: Chi phí không hợp lệ';  
	ELSE 
		CASE p_patient_type 
			WHEN 'BHYT' THEN 
				SET p_final_amount = p_total_cost * 0.2 ; 
			WHEN 'VIP' THEN 
				SET p_final_amount = p_total_cost * 0.9 ; 
			WHEN 'THUONG' THEN 
				SET p_final_amount = p_total_cost ; 
			ELSE 
				SET p_final_amount = p_total_cost ; 
		END CASE ; 
        SET p_message = 'Đã tính toán xong';
	END IF ; 
END // 
DELIMITER ;  

-- 1. Kiểm thử diện BHYT (Chi phí 1.000.000 -> Phải thu 200.000)
CALL CalculateDischargeCost(1000000, 'BHYT', @final_1, @msg_1);
SELECT @final_1 AS SoTien, @msg_1 AS ThongBao;

-- 2. Kiểm thử diện VIP (Chi phí 1.000.000 -> Phải thu 900.000)
CALL CalculateDischargeCost(1000000, 'VIP', @final_2, @msg_2);
SELECT @final_2 AS SoTien, @msg_2 AS ThongBao;

-- 3. Kiểm thử diện THUONG (Chi phí 1.000.000 -> Phải thu 1.000.000)
CALL CalculateDischargeCost(1000000, 'THUONG', @final_3, @msg_3);
SELECT @final_3 AS SoTien, @msg_3 AS ThongBao;

-- 4. Kiểm thử chặn lỗi chi phí âm (Chi phí -500.000 -> Phải thu 0 + Thông báo lỗi)
CALL CalculateDischargeCost(-500000, 'BHYT', @final_4, @msg_4);
SELECT @final_4 AS SoTien, @msg_4 AS ThongBao;

