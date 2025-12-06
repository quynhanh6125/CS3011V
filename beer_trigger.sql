DROP TRIGGER IF EXISTS trg_update_inventory_after_exim;
DROP TRIGGER IF EXISTS trg_update_order_total;
DROP TRIGGER IF EXISTS trg_update_customer_loyalty;
DROP TRIGGER IF EXISTS trg_update_inventory_audit;

DELIMITER $$
CREATE TRIGGER trg_update_inventory_after_exim -- Tự động cập nhật tồn kho khi có xuất/nhập
AFTER INSERT ON Ex_Im
FOR EACH ROW
BEGIN
    IF NEW.type = 'Import' THEN
        UPDATE Inventory
        SET current_quantity = current_quantity + NEW.ex_im_quantity
        WHERE inv_id = NEW.inv_id;
    ELSEIF NEW.type = 'Export' THEN
        UPDATE Inventory
        SET current_quantity = current_quantity - NEW.ex_im_quantity
        WHERE inv_id = NEW.inv_id;
    END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_update_order_total -- Tự động cập nhật tổng tiền đơn hàng khi thêm OrderDetail
AFTER INSERT ON OrderDetail
FOR EACH ROW
BEGIN
    UPDATE Orders
    SET total_amount = fn_get_order_total(NEW.order_id)
    WHERE order_id = NEW.order_id;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_update_customer_loyalty -- Cộng điểm thưởng cho khách hàng khi thanh toán xong
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.payment_status = 'Paid' AND OLD.payment_status <> 'Paid' THEN
        UPDATE Customers
        SET loyalty_points = loyalty_points + FLOOR(NEW.total_amount / 10)
        WHERE customer_id = NEW.customer_id;
    END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_update_inventory_audit -- Cập nhật ngày kiểm kê kho
BEFORE UPDATE ON Inventory
FOR EACH ROW
BEGIN
    SET NEW.last_audit_date = CURRENT_DATE();
END$$
DELIMITER ;
