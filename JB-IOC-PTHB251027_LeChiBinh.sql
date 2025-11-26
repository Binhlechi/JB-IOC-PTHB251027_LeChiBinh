create database bai1;
--1.Tạo 4 bảng Customer, Room, Booking, Payment với cấu trúc và kiểu dữ liệu hợp lý. Đảm bảo có các khóa chính (PK) và khóa ngoại (FK) để liên kết các bảng.
create table customer(
    customer_id varchar(5) not null primary key ,
    customer_full_name varchar(100) not null ,
    customer_email varchar(100) not null unique ,
    customer_phone varchar(15) not null ,
    customer_address varchar(255) not null
);
create table room(
    room_id varchar(5) not null primary key ,
    room_type varchar(10) not null ,
    room_price decimal(10,2) not null ,
    room_status varchar(20) not null ,
    room_area int not null
);
create table booking(
    booking_id serial not null primary key ,
    customer_id varchar(5) not null ,
    room_id varchar(5) not null ,
    check_in_date date not null ,
    check_out_date date not null ,
    total_amount decimal(10,2),
    foreign key (customer_id) references customer(customer_id),
    foreign key (room_id) references room(room_id)
);
create table payment(
    payment_id serial primary key not null ,
    booking_id int not null ,
    payment_method varchar(50) not null ,
    payment_date date not null ,
    payment_amount decimal(10,2),
    foreign key (booking_id) references booking(booking_id)
);
--2.Thêm dữ liệu vào 4 bảng đã tạo
insert into customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
values ('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
       ('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
       ('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang,VietNam'),
       ('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
       ('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');
insert into room(room_id, room_type, room_price, room_status, room_area)
values ('R001','Single',100.0,'Available',25),
       ('R002','Double',150.0,'Booked',40),
       ('R003','Suite',250.0,'Available',60),
       ('R004','Single',120.0,'Booked',30),
       ('R005','Double',160.0,'Available',35);
insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount)
values ('C001','R001','2025-03-01','2025-03-05',400.0),
       ('C002','R002','2025-03-02','2025-03-06',600.0),
       ('C003','R003','2025-03-03','2025-03-07',1000.0),
       ('C004','R004','2025-03-04','2025-03-08',480.0),
       ('C005','R005','2025-03-05','2025-03-09',800.0);
insert into payment(booking_id, payment_method, payment_date, payment_amount)
values (1,'Cash','2025-03-05',400.0),
       (2,'Credit Card','2025-03-06',600.0),
       (3,'Bank Transfer','2025-03-07',1000.0),
       (4,'Cash','2025-03-08',480.0),
       (5,'Credit Card','2025-03-09',800.0);
select * from payment;
--3.Cập nhật dữ liệu:Viết câu lệnh UPDATE để cập nhật lại total_amount trong bảng Booking theo công thức: total_amount = room_price * (số ngày lưu trú).
UPDATE booking b
SET total_amount =
   (SELECT r.room_price
    from room r
    where b.room_id = r.room_id) * (check_out_date - check_in_date)
where
    b.room_id in (SELECT room_id from room
                        where room_status = 'Booked')
and check_in_date < current_date;
SELECT total_amount from booking;
--4.Xóa dữ liệu (6 điểm) Viết câu lệnh DELETE để xóa các thanh toán trong bảng Payment
DELETE from payment
where payment_method = 'Cash'
and payment_amount < 500;
--5.Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địa chỉ được sắp xếp theo họ tên khách hàng tăng dần.
SELECT customer_id, customer_full_name, customer_email, customer_phone, customer_address
from customer
order by customer_full_name asc;
--6.Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diện tích phòng, sắp xếp theo giá phòng giảm dần.
SELECT room_id, room_type, room_price, room_area
from room
order by room_price asc;
--7.Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
SELECT c.customer_id, c.customer_full_name, r.room_id,b.check_in_date,b.check_out_date
from customer c join booking b on c.customer_id = b.customer_id
join room r on b.room_id = r.room_id;
--8.Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán giảm dần.
SELECT c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount
from customer c join booking b on c.customer_id =  b.customer_id
join payment p on b.booking_id = p.booking_id
order by payment_amount desc ;
--9.Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếp theo tên khách hàng.
SELECT * from customer
order by customer.customer_full_name offset 1 limit 3;
--10. Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toán trên 1000, gồm mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.
SELECT c.customer_id, c.customer_full_name, count(b.customer_id)
from customer c join booking b on c.customer_id = b.customer_id
group by c.customer_id,c.customer_full_name
having count(b.customer_id) > 2 and sum(b.total_amount) > 1000;
--11.Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 và có ít nhất 3 khách hàng đặt, gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán.
SELECT  r.room_id,r.room_type,r.room_price, sum(b.total_amount)
from room as r  join booking b on b.room_id = r.room_id
where  (select count(*) from booking as bk where bk.room_id = r.room_id ) >= 3
group by r.room_id,r.room_type,r.room_price
having sum(b.total_amount) < 1000  ;
--12.Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000, gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền thanh toán.
SELECT c.customer_id, c.customer_full_name, r.room_id, sum(b.total_amount)
from customer c join booking b on c.customer_id = b.customer_id
join room r on b.room_id = r.room_id
group by c.customer_id, c.customer_full_name, r.room_id
having sum(b.total_amount) > 1000;
--13.Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" hoặc địa chỉ (address) ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.
SELECT customer_id, customer_full_name, customer_email, customer_phone
from customer
where customer_full_name like '%Minh%' or customer_address like '%Hanoi%';
--14.Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giá phòng giảm dần. Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).
SELECT room_id, room_type, room_price
from room
order by room_price desc
limit 5
offset 5;
--15.Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-10. Cần hiển thị các thông tin sau: Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng
create view check_info_room_customer as
    select r.room_id, r.room_type, c.customer_id, c.customer_full_name
    from room r join booking b on r.room_id = b.room_id
    join customer c on b.customer_id = c.customer_id
    where b.check_in_date < '2025-03-10';
select * from check_info_room_customer;
--16.Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với điều kiện diện tích phòng lớn hơn 30 m². Cần hiển thị các thông tin sau: Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng
create view check_customer_room as
select  c.customer_id, c.customer_full_name, r.room_id, r.room_area
from room r join booking b on r.room_id = b.room_id
            join customer c on b.customer_id = c.customer_id
where room_area > 30;
select * from check_customer_room;
--17. Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking. Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với nội dung “Ngày đặt phòng không thể sau ngày trả phòng được !” và hủy thao tác chèn dữ liệu vào bảng.
create or replace function check_insert_booking_func()
returns trigger
as
    $$
    BEGIN
        if new.check_in_date > new.check_out_date
            then
            raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được';
        end if;
        return new;
    end;
    $$ language plpgsql;
create trigger check_insert_booking
    before insert on booking
    for each row
    execute function check_insert_booking_func();
--18.Hãy tạo một trigger có tên là update_room_status_on_booking để tự động cập nhật trạng thái phòng thành "Booked" khi một phòng được đặt (khi có bản ghi được INSERT vào bảng Booking).
create or replace function update_room_status_on_booking_func()
returns trigger
as
     $$
    begin
        update room
        set room_status = 'Booked'
        where room_id = new.room_id;
        return new;
    end;
    $$ language plpgsql;
create trigger update_room_status_on_booking
AFTER insert on booking
for each row
execute function update_room_status_on_booking_func();
--19. Viết store procedure có tên add_customer để thêm mới một khách hàng với đầy đủ các thông tin cần thiết.
create or replace procedure add_customer(
    in p_customer_id varchar,
    in p_customer_full_name varchar,
    in p_customer_phone varchar,
    in p_customer_email varchar,
    in p_customer_address varchar
)
language plpgsql
as
    $$
    BEGIN
        INSERT INTO customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
        VALUES (p_customer_id,p_customer_full_name,p_customer_email,p_customer_phone,p_customer_address);
    end;
    $$;
--20.Hãy tạo một Stored Procedure  có tên là add_payment để thực hiện việc thêm một thanh toán mới cho một lần đặt phòng.
create or replace procedure add_payment(
    in p_booking_id int,
    in p_payment_amount numeric(10,2),
    in p_payment_method varchar,
    in p_payment_date date
)
language plpgsql
as
    $$
    BEGIN
        if not exists(SELECT 1
                      from booking where booking_id = p_booking_id) then
            raise exception 'Booking không tồn tại';
        end if;
        INSERT INTO payment(booking_id, payment_amount, payment_method, payment_date)
        VALUES (p_booking_id, p_payment_amount, p_payment_method, p_payment_date);
    end;
    $$;