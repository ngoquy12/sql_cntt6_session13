drop database cntt6_session13;

create database cntt6_session13;


use cntt6_session13;

-- 1. Bảng lưu điểm sinh viên
CREATE TABLE students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    score INT NOT NULL
);

-- 2. Bảng Ghi log hệ thống
CREATE TABLE system_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    action_type VARCHAR(20) NOT NULL,  -- Phân loại: 'INSERT', 'UPDATE', 'DELETE', 'WARNING'
    description VARCHAR(255) NOT NULL, -- Chi tiết nội dung log
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

drop trigger before_students_insert;

-- Viết trigger để kiểm tra dữ liệu đầu vào cho sinh viên
DELIMITER //

-- Câu lệnh tạo trigger
create trigger before_students_insert

-- Thời điểm và hành động
before insert

-- Xác định tên bảng cần theo dõi
on students

-- Xác định phạm vi mà cần theo dõi
for each row

-- Khối lệnh logic thực thi
begin
	-- Trước khi thêm mới dữ liệu, hãy xóa đi khoảng trắng ở đầu và cuối của tên sinh viên (TRIM(name))
	set new.name = trim(new.name);
    
	-- Nếu người dùng cố tình nhập vào điểm là 1 số âm thì mặc định sẽ gán score = 0
    -- Nếu người dùng cố tình nhập vào điểm là 1 số lớn hơn 10 thì mặc định sẽ gán score = 10
    if new.score < 0 then
		set new.score = 0;
	elseif new.score > 10 then
		set new.score = 10;
	end if;

end //

DELIMITER ;

-- Xem toàn bộ trigger đang có trong database
show triggers;

insert into students(id, name, score)
values 	(8, '      Nguyễn Văn J        ', -10),
		(9, '    Nguyễn Văn K', 100);

select * from students;

-- Viết trigger thông báo lỗi khi điểm của sinh viên < 0 hoặc lớn hơn 10
DELIMITER //

create trigger before_students_insert_check_score

before insert

on students

for each row

begin
	if new.score < 0 then
		signal sqlstate '45000'
			set message_text = 'Điểm của sinh viên không được nhỏ hơn 0';
	elseif new.score > 10 then
		signal sqlstate '45000'
			set message_text = 'Điểm của sinh viên không được lớn hơn 10';
	end if;

end //

DELIMITER ;

insert into students(id, name, score)
values 	(10, 'Nguyễn Văn J', 100);

select * from students;

-- Khi thêm sinh viên, sẽ tiến hành thêm dữ liệu cho bảng system_logs với action là "INSERT"
-- Action: INSERT
-- Description: Đã thêm sinh viên "Lê Nam Anh"

DELIMITER //

create trigger after_students_insert

after insert on students

for each row

begin 
	-- Thêm dữ liệu vào trong bảng system_logs
    insert into system_logs(action_type, description)
    values ('INSERT', concat('Đã thêm sinh viên', ' ',  new.name));

end //

   id INT AUTO_INCREMENT PRIMARY KEY,
    action_type VARCHAR(20) NOT NULL,  -- Phân loại: 'INSERT', 'UPDATE', 'DELETE', 'WARNING'
    description VARCHAR(255) NOT NULL, -- Chi tiết nội dung log
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP

DELIMITER ;

insert into students(id, name, score)
values 	(11, 'Nguyễn Văn K', 8);

select * from students;

select * from system_logs;


-- Ghi log lại lịch sử cập nhật dữ liệu của sinh viên
-- Kết quả mong đợi: 
	-- action: UPDATE
	-- description: "Đã đổi tên của sinh viên từ Nguyễn Văn A thành Nguyễn Văn B"
    
drop trigger after_students_update;
    
DELIMITER //

create trigger after_students_update

after update on students

for each row

begin
	if trim(old.name) <> trim(new.name) then
		insert into system_logs(action_type, description)
		values ('UPDATE', concat('Đã đổi tên của sinh viên từ', ' ', old.name, ' ' , 'thành', ' ',  new.name));
	end if;

end //

DELIMITER ;

-- Cập nhật tên sinh viên
update students
set name = 'Nguyễn Thiện Nhân'
where id = 1;

select * from students;

select * from system_logs;

--  Để tránh giáo vụ lỡ tay bấm nhầm nút xóa làm mất dữ liệu của các sinh viên đã thi đỗ (Điểm >= 5).
DELIMITER //

create trigger before_students_delete

before delete on students

for each row

begin
	if old.score >= 5 then
		signal sqlstate '45000'
			set message_text = "Không thể xóa sinh viên đã đậu";
	end if;

end //

DELIMITER ;

delete from students
where id = 2;

-- Với những sinh viên yếu kém (Điểm < 5) bị buộc thôi học và bị xóa khỏi bảng students. 
-- Sau khi xóa xong, làm sao để biết trước đây trường từng có sinh viên đó?

drop trigger delete_students_after;

DELIMITER //

create trigger delete_students_after

after delete on students

for each row

begin

	if old.score < 5 then
		insert into system_logs(action_type, description)
		values ('DELETE', concat('Sinh viên ', old.name, ' đã bị xóa khỏi cơ sở dữ liệu'));
	end if;

end //

DELIMITER ;

delete from students
where id = 1;

select * from system_logs;
