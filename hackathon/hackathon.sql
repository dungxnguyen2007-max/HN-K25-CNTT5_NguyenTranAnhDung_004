CREATE DATABASE hackathon;
USE hackathon;
-- 1. Tạo bảng Passengers
CREATE TABLE Passengers (
    passenger_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    card_type VARCHAR(50) NOT NULL, -- Student, Elder, Normal, Premium
    balance DECIMAL(10,2) NOT NULL,
    join_date DATE NOT NULL
);

-- 2. Tạo bảng Routes
CREATE TABLE Routes (
    route_id VARCHAR(5) PRIMARY KEY,
    route_name VARCHAR(100) NOT NULL,
    start_point VARCHAR(100) NOT NULL,
    end_point VARCHAR(100) NOT NULL,
    distance DECIMAL(5,2) NOT NULL,
    base_fare DECIMAL(10,2) NOT NULL
);

-- 3. Tạo bảng Buses
CREATE TABLE Buses (
    bus_id VARCHAR(5) PRIMARY KEY,
    plate_number VARCHAR(15) UNIQUE NOT NULL,
    route_id VARCHAR(5) NOT NULL,
    battery_level INT NOT NULL,
    FOREIGN KEY (route_id) REFERENCES Routes(route_id)
);

-- 4. Tạo bảng Tickets
CREATE TABLE Tickets (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    passenger_id VARCHAR(5) NOT NULL,
    bus_id VARCHAR(5) NOT NULL,
    tap_time DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL, -- Success, Failed, Pending
    FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    FOREIGN KEY (bus_id) REFERENCES Buses(bus_id)
);

-- 2. Thêm ràng buộc UNIQUE cho cặp (passenger_id, bus_id) như yêu cầu
ALTER TABLE Tickets ADD CONSTRAINT unique_pass_bus UNIQUE (passenger_id, bus_id);
-- Chèn dữ liệu Passengers
INSERT INTO Passengers VALUES 
('P01', 'Nguyễn Văn Hùng', '0911222333', 'Student', 50000, '2025-01-01'),
('P02', 'Lê Thị Mai', '0988777666', 'Elder', 100000, '2025-02-10'),
('P03', 'Trần Hoàng Long', '0905444333', 'Normal', 20000, '2025-03-05'),
('P04', 'Phạm Thu Thảo', '0977111222', 'Student', 15000, '2025-04-15');

-- Chèn dữ liệu Routes
INSERT INTO Routes VALUES 
('R01', 'Tuyến E01', 'Bến xe Mỹ Đình', 'Công viên Thống Nhất', 15.5, 7000),
('R02', 'Tuyến E02', 'Hào Nam', 'Khu đô thị Ocean Park', 22.0, 9000),
('R03', 'Tuyến E03', 'Sân bay Nội Bài', 'Cầu Giấy', 30.0, 15000);

-- Chèn dữ liệu Buses
INSERT INTO Buses VALUES 
('B01', '29E-001.01', 'R01', 85),
('B02', '29E-002.15', 'R02', 40),
('B03', '29E-003.09', 'R03', 15);

-- Chèn dữ liệu Tickets
INSERT INTO Tickets (passenger_id, bus_id, tap_time, status) VALUES 
('P01', 'B01', '2025-11-10 07:15:00', 'Success'),
('P02', 'B01', '2025-11-10 08:30:00', 'Success'),
('P03', 'B02', '2025-11-11 17:45:00', 'Failed'),
('P04', 'B03', '2025-11-12 06:00:00', 'Success');
-- 4. Tuyến R02 điều chỉnh giá vé cơ bản tăng thêm 10%
UPDATE Routes SET base_fare = base_fare * 1.1 WHERE route_id = 'R02';

-- 5. Cập nhật card_type từ 'Normal' lên 'Premium' (giả sử balance > 50000 thì lên đời)
-- Dựa theo yêu cầu video: Chuyển P03 từ Normal sang Premium
UPDATE Passengers SET card_type = 'Premium' WHERE passenger_id = 'P03';

-- 6. Xóa tất cả các giao dịch vé có trạng thái 'Failed'
DELETE FROM Tickets WHERE status = 'Failed';
-- 18. Hiển thị ticket_id, full_name, plate_number, route_name của giao dịch thành công
SELECT t.ticket_id, p.full_name, b.plate_number, r.route_name
FROM Tickets t
JOIN Passengers p ON t.passenger_id = p.passenger_id
JOIN Buses b ON t.bus_id = b.bus_id
JOIN Routes r ON b.route_id = r.route_id
WHERE t.status = 'Success';

-- 19. Liệt kê tất cả các tuyến đường và số lượng xe buýt đang chạy trên tuyến đó
SELECT r.route_name, COUNT(b.bus_id) AS total_buses
FROM Routes r
LEFT JOIN Buses b ON r.route_id = b.route_id
GROUP BY r.route_id, r.route_name;

-- 20. Tính tổng số tiền dự kiến thu được dựa trên base_fare của các vé thành công
SELECT SUM(r.base_fare) AS total_revenue
FROM Tickets t
JOIN Buses b ON t.bus_id = b.bus_id
JOIN Routes r ON b.route_id = r.route_id
WHERE t.status = 'Success';

-- 21. Thống kê số lượt đi của mỗi hành khách (chỉ hiện người đi từ 2 lượt trở lên)
-- Lưu ý: Dữ liệu mẫu hiện tại mỗi người chỉ có 1 lượt, bạn có thể chèn thêm để test
SELECT p.full_name, COUNT(t.ticket_id) AS trip_count
FROM Passengers p
JOIN Tickets t ON p.passenger_id = t.passenger_id
GROUP BY p.passenger_id, p.full_name
HAVING trip_count >= 2;

-- 22. Lấy thông tin các tuyến xe có giá vé cơ bản cao hơn mức trung bình
SELECT * FROM Routes 
WHERE base_fare > (SELECT AVG(base_fare) FROM Routes);

-- 23. Hiển thị danh sách hành khách đã từng đi trên xe có biển số '29E-001.01'
SELECT DISTINCT p.full_name
FROM Passengers p
JOIN Tickets t ON p.passenger_id = t.passenger_id
JOIN Buses b ON t.bus_id = b.bus_id
WHERE b.plate_number = '29E-001.01';

-- 24. Liệt kê các xe buýt có mức pin dưới 20% và tên tuyến tương ứng
SELECT b.plate_number, b.battery_level, r.route_name
FROM Buses b
JOIN Routes r ON b.route_id = r.route_id
WHERE b.battery_level < 20;

-- 25. Tìm hành khách có lượt quẹt thẻ nhiều nhất
SELECT p.full_name, COUNT(t.ticket_id) AS total_taps
FROM Passengers p
JOIN Tickets t ON p.passenger_id = t.passenger_id
GROUP BY p.passenger_id, p.full_name
ORDER BY total_taps DESC
LIMIT 1;

