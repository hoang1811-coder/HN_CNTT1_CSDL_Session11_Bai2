-- =========================================
DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;


CREATE TABLE Inventory (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0
);


INSERT INTO Inventory VALUES
(10, 'Khau trang y te N95', 1000),
(11, 'Gang tay vo trung', 500),
(12, 'Dung dich sat khuan', 200);

-- test thử produce cũ

DROP PROCEDURE IF EXISTS AddInventory;

DELIMITER $$

CREATE PROCEDURE AddInventory (
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    UPDATE Inventory
    SET stock_quantity = stock_quantity + p_quantity
    WHERE item_id = p_item_id;
END $$

DELIMITER ;

-- ==================== thử lỗi=============

-- nhập thử số âm
CALL AddInventory(10, -500);

SELECT * FROM Inventory WHERE item_id = 10;

-- fix produce

DROP PROCEDURE IF EXISTS AddInventory;

DELIMITER //

CREATE PROCEDURE AddInventory (
    IN p_item_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists
    FROM Inventory
    WHERE item_id = p_item_id;

    IF v_exists = 0 THEN
        SET p_message = 'Item does not exist';

    -- ❗ CHẶN SỐ ÂM hoặc = 0
    ELSEIF p_quantity <= 0 THEN
        SET p_message = 'Quantity must be greater than 0';

    ELSE
        UPDATE Inventory
        SET stock_quantity = stock_quantity + p_quantity
        WHERE item_id = p_item_id;

        SET p_message = 'Inventory updated successfully';
    END IF;

END 

// DELIMITER ;

-- testt

--  Test số âm : không đưỡc bị chặn
CALL AddInventory(10, -300, @msg);
SELECT @msg;

-- hợp lệ
CALL AddInventory(10, 200, @msg);
SELECT @msg;

-- Kiểm tra lại tồn kho
SELECT * FROM Inventory WHERE item_id = 10;