create database kiemtra;
use kiemtra;
-- Phần 1
-- Thiết kế bảng và thêm dữ liệu vào bảng

create table shippers (
idShipper int primary key auto_increment,
nameShipper varchar(225) not null,
phone varchar(20) unique not null,
license varchar(20) not null,
rating decimal(3,1) check(rating > 0) default 5.0
);

insert into shippers(nameShipper, phone, license, rating) values 
('Nguyen Van An', '0901234567', 'C', '4.8'),
('Tran Thi Binh', '0912345678', 'A2', '5.0'),
('Le Hoang Nam', '0983456789', 'FC', '4.2'),
('Pham Minh Duc', '034567890', 'B2', '4.9'),
('Hoang Quoc Viet', '0775678901', 'C', '4.7');


create table vehicle_details(
idVehicle int primary key,
idShipper int,
licensePlate varchar(20) unique not null,
car enum('truck', 'motorbike', 'container'),
maximumPayload int check(maximumPayload > 0),

foreign key (idShipper) references shippers(idShipper) on delete cascade
);

insert into vehicle_details(idVehicle, idShipper, licensePlate, car, maximumPayload) values
('101', '1', '29C-123.45' , 'truck', '3500'),
('102', '2', '59A-888.88' , 'motorbike', '500'),
('103', '3', '15R-999.99' , 'container', '32000'),
('104', '4', '30F-111.22' , 'truck', '1500'),
('105', '5', '43C-444.55' , 'truck', '5000');

create table shipments (
idShipments varchar(20) primary key,
ProductName varchar(225) not null,
actualweight decimal(10,2) check(actualweight > 0),
ValueOfGoods int not null,
statusShipments enum('In Transit', 'Delivered', 'Returned')
);

insert into shipments(idShipments, ProductName, ActualWeight, ValueOfGoods, statusShipments) values
('5001', 'Smart TV Samsung 55 inch', '25.5', '15000000', 'In Transit'),
('5002', 'Laptop Dell XPS', '2.0', '35000000', 'Delivered'),
('5003', 'Máy nén khí công nghiệp', '450.0', '120000000', 'In Transit'),
('5004', 'Thùng trái cây nhập khẩu', '15.0', '2500000', 'Returned'),
('5005', 'Máy giặt LG Inverter', '70.0', '9500000', 'In Transit');

create table delivery_orders(
idOrders varchar(20) primary key,
idShipments varchar(20),
idShipper int,
CoordinationTime datetime default current_timestamp,
Shipping varchar(225) not null,
ticketStatus enum('Pending', 'Processing', 'Finished'),

foreign key(idShipments) references shipments(idShipments) on delete cascade,
foreign key (idShipper) references shippers(idShipper) on delete cascade
);

insert into delivery_orders(idOrders, idShipments, idShipper,CoordinationTime,Shipping, ticketStatus) values
('9001', '5001', '1','2024-05-20 08:00:00','2000000', 'Processing'),
('9002', '5002', '2','2024-05-20 09:30:00','3500000', 'Finished'),
('9003', '5003', '3','2024-05-20 10:15:00','2500000', 'Processing'),
('9004', '5004', '4','2024-05-21 07:00:00','1500000', 'Finished'),
('9005', '5005', '5','2024-05-21 08:45:00','2500000', 'Pending');

create table delivery_log(
idLog int primary key auto_increment,
idOrders varchar(20),
CurrentLocation varchar(225)  not null,
TimeOfRecording datetime,
Note enum('Rời kho', 'Đang giao', 'Đã đến điểm đích','Đã nhập kho trả hàng'),

foreign key (idOrders) references delivery_orders(idOrders) on delete cascade
);

insert into delivery_log(idOrders, CurrentLocation, TimeOfRecording, Note) values
('9001', 'Kho tổng Hà Nội' ,'2021-05-15 08:15:00' ,'rời kho'),
('9002', 'Trạm thu phí Phủ Lý' ,'2021-05-17 10:00:00' ,'Đang giao'),
('9003', 'Quận 1, TP.HCM' ,'2024-05-19 10:30:00' ,'Đã đến điểm đích'),
('9004', 'Cảng Hải Phòng' ,'2024-05-20 11:00:00' ,'rời kho'),
('9005', 'Kho hoàn hàng (Đà Nẵng)' ,'2024-05-21 14:00:00' ,'Đã nhập kho trả hàng');

select * FROM shippers;
select * FROM vehicle_details;
select * from shipments;
select * from delivery_orders;
select * from delivery_log;

-- phần 2 truy vấn dữ liệu cơ bản
-- câu 1 Liệt kê danh sách các phương tiện Biển số xe, Loại xe, Trọng tải tối đa có trọng tải trên 5.000kg hoặc thuộc loại xe 'Container' nhưng có trọng tải dưới 2.000kg

select licensePlate, car, maximumPayload from vehicle_details
where maximumPayload > 5000;

-- Câu 2 (5đ): Lấy Họ tên, Số điện thoại của tài xế có Điểm đánh giá từ 4.5 đến 5.0 và Số điện thoại bắt đầu bằng '090'.
select nameShipper, phone from shippers
where rating >= 4.5 and rating <= 5.0 and phone like '090%' ;

-- Câu 3 (5đ): Viết truy vấn để hiển thị danh sách các vận đơn ở trang thứ 2(giả sử mỗi trang có 2 đơn), với điều kiện danh sách gốc được sắp xếp giảm dần theo Giá trị hàng hóa
select * from shipments
order by ValueOfGoods desc
limit 2 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
--  Câu 1 (6đ): Viết lệnh hiển thị thông tin đơn hàng gồm: Họ tên tài xế, Mã vận đơn, Tên hàng hóa, Phí vận chuyển và Ngày điều phối.
select 
    s.nameShipper as a,
    sh.idShipments as b,
    sh.ProductName as c,
    d.Shipping as x,
    d.CoordinationTime as z
from delivery_orders d
join shippers s on d.idShipper = s.idShipper
join shipments sh on d.idShipments = sh.idShipments;


-- Câu 2 (7đ): Tính tổng Phí vận chuyển của mỗi tài xế. Chỉ lấy các tài xế có tổng Phí vận chuyển lớn hơn 3.000.000 VNĐ

select 
    s.nameShipper as a,
    sum(d.Shipping) as b
from delivery_orders d
join shippers s on d.idShipper = s.idShipper
group by s.idShipper, s.nameShipper
having sum(d.Shipping) > 3000000;

--  Câu 3 (7đ): Tìm thông tin những tài xế có trung bình Điểm đánh giá cao nhất.
select 
    s.idShipper,
    s.nameShipper,
    avg(cast(s.rating as decimal(3,2))) as avg_rating
from shippers s
group by s.idShipper, s.nameShipper
having avg(cast(s.rating as decimal(3,2))) = (
    select max(avg_rating)
    from (
        select avg(cast(rating as decimal(3,2))) as avg_rating
        from shippers
        group by idShipper
    ) t
);


-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)

--   Câu 1 (5đ): Tạo một Composite Index tên idx_shipment_status_value trên bảng Shipments gồm hai cột: Trạng thái và Giá trị hàng hóa.

create index idx_shipment_status_value
on shipments (statusShipments, ValueOfGoods);

-- Câu 2 (5đ): Tạo một View tên vw_driver_performance hiển thị: Họ tên tài xế, Tổng số chuyến hàng đã nhận và Tổng doanh thu phí vận chuyển (không tính các đơn bị 'Cancelled').

create view vw_driver_performance as
select 
    s.nameShipper as ho_ten_tai_xe,
    count(d.idOrders) as tong_so_chuyen,
    sum(d.Shipping) as tong_doanh_thu
from shippers s
join delivery_orders d on s.idShipper = d.idShipper
where d.ticketStatus != 'Cancelled'
group by s.idShipper, s.nameShipper;

-- PHẦN 5: TRIGGER
-- Câu 1 (5đ): Viết Trigger trg_after_delivery_finish. Khi Trạng thái phiếu được cập nhật  sang 'Finished', tự động ghi một dòng vào Delivery_Log với ghi chú: 'Delivery Completed Successfully', Vị trí hiện tại: ghi là 'Tại điểm đích' và Thời điểm ghi nhận: Thời gian hiện tại.

delimiter $$

create trigger trg_after_delivery_finish
after update on delivery_orders
for each row
begin
    if new.ticketStatus = 'Finished' then
        insert into delivery_log(idOrders, CurrentLocation, TimeOfRecording, Note)
        values (
            new.idOrders,
            'Tại điểm đích',
            now(),
            'Đã đến điểm đích'
        );
    end if;
end$$

delimiter ;

-- Câu 2 (5đ): Viết Trigger trg_update_driver_rating. Mỗi khi một phiếu điều phối mới được thêm vào với trạng thái 'Finished', tự động cộng 0.1 điểm vào rating của tài xế đó (tối đa không quá 5.0).

delimiter $$

create trigger trg_update_driver_rating
after insert on delivery_orders
for each row
begin
    if new.ticketStatus = 'Finished' then
        update shippers
        set rating = least(rating + 0.1, 5.0)
        where idShipper = new.idShipper;
    end if;
end$$

delimiter ;

-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
--   - Câu 1 (10đ): Viết Procedure sp_check_payload_status nhận vào Mã phương tiện. Trả về tham số OUT message:
--     - 'Quá tải' nếu trọng tải thực tế của vận đơn > trọng tải tối đa của xe.
--     - 'Đầy tải' nếu trọng tải thực tế = trọng tải tối đa.
--     - 'An toàn' nếu trọng tải thực tế < trọng tải tối đa.
-- delimiter $$

-- create procedure sp_check_payload_status(
--     in p_idVehicle int,
--     out message varchar(50)
-- );