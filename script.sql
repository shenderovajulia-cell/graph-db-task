-- ============================================================
-- Графовая БД "Стоматология"
-- Скрипт можно выполнять многократно: все объекты пересоздаются
-- ============================================================
USE master;
GO

-- Создаём базу данных, если её нет (для повторяемости)
IF DB_ID('StomatologyGraph') IS NULL
    CREATE DATABASE StomatologyGraph;
GO

USE StomatologyGraph;
GO

-- Удаляем все таблицы (рёбра, затем узлы), если они существуют
DROP TABLE IF EXISTS Requirement;
DROP TABLE IF EXISTS Material_Usage;
DROP TABLE IF EXISTS [Procedure];
DROP TABLE IF EXISTS Visit;
DROP TABLE IF EXISTS Materials;
DROP TABLE IF EXISTS Services;
DROP TABLE IF EXISTS Doctors;
DROP TABLE IF EXISTS Clients;
GO

-- 1. Создание таблиц узлов
CREATE TABLE Clients (
    ClientID INT PRIMARY KEY,
    Name NVARCHAR(100),
    Phone NVARCHAR(20),
    BirthDate DATE
) AS NODE;

CREATE TABLE Doctors (
    DoctorID INT PRIMARY KEY,
    Name NVARCHAR(100),
    Specialization NVARCHAR(100),
    HireDate DATE
) AS NODE;

CREATE TABLE Services (
    ServiceID INT PRIMARY KEY,
    ServiceName NVARCHAR(200),
    BasePrice DECIMAL(10,2)
) AS NODE;

CREATE TABLE Materials (
    MaterialID INT PRIMARY KEY,
    MaterialName NVARCHAR(200),
    Unit NVARCHAR(20),
    UnitCost DECIMAL(10,2)
) AS NODE;
GO

-- 2. Создание таблиц рёбер с CONNECTION CONSTRAINT и атрибутами
CREATE TABLE Visit (
    VisitDate DATE NOT NULL,
    Diagnosis NVARCHAR(500),
    Notes NVARCHAR(500)
) AS EDGE;

ALTER TABLE Visit ADD CONSTRAINT EC_Visit CONNECTION (Clients TO Doctors);

CREATE TABLE [Procedure] (
    ProcDate DATE NOT NULL,
    Quantity INT DEFAULT 1,
    FinalPrice DECIMAL(10,2)
) AS EDGE;

ALTER TABLE [Procedure] ADD CONSTRAINT EC_Procedure CONNECTION (Doctors TO Services);

CREATE TABLE Material_Usage (
    UsageDate DATE NOT NULL,
    Quantity DECIMAL(10,2),
    Comment NVARCHAR(200)
) AS EDGE;

ALTER TABLE Material_Usage ADD CONSTRAINT EC_Material_Usage CONNECTION (Doctors TO Materials);

CREATE TABLE Requirement (
    QuantityRequired DECIMAL(10,2) NOT NULL,
    Unit NVARCHAR(20)
) AS EDGE;

ALTER TABLE Requirement ADD CONSTRAINT EC_Requirement CONNECTION (Services TO Materials);
GO

-- 3. Заполнение узлов (по 10+ записей)
INSERT INTO Clients (ClientID, Name, Phone, BirthDate) VALUES
(1,'Иван Петров','+79161234567','1985-03-12'),
(2,'Мария Соколова','+79162345678','1990-07-21'),
(3,'Анна Кузнецова','+79163456789','1978-11-05'),
(4,'Дмитрий Волков','+79164567890','1988-01-15'),
(5,'Елена Морозова','+79165678901','1995-09-30'),
(6,'Сергей Новиков','+79166789012','1982-06-25'),
(7,'Ольга Попова','+79167890123','1992-12-18'),
(8,'Александр Федоров','+79168901234','1975-04-09'),
(9,'Наталья Белова','+79169012345','1989-10-03'),
(10,'Павел Зайцев','+79160123456','1998-02-28'),
(11,'Юлия Смирнова','+79161239876','1986-08-14'),
(12,'Артем Лебедев','+79162347654','1993-05-19');

INSERT INTO Doctors (DoctorID, Name, Specialization, HireDate) VALUES
(1,'Игорь Семенов','Терапевт','2015-06-01'),
(2,'Людмила Григорьева','Ортодонт','2017-09-15'),
(3,'Виктор Козлов','Хирург','2012-03-10'),
(4,'Екатерина Орлова','Пародонтолог','2019-11-01'),
(5,'Михаил Власов','Терапевт-стоматолог','2020-01-20'),
(6,'Татьяна Алексеева','Детский стоматолог','2018-04-05'),
(7,'Роман Егоров','Ортопед','2014-07-12'),
(8,'Оксана Никитина','Гигиенист','2021-06-30'),
(9,'Андрей Журавлев','Терапевт','2016-10-22'),
(10,'Дарья Фомина','Хирург','2013-12-01');

INSERT INTO Services (ServiceID, ServiceName, BasePrice) VALUES
(1,'Удаление зуба',3500.00),
(2,'Лечение кариеса',2800.00),
(3,'Отбеливание зубов',12000.00),
(4,'Установка брекетов',45000.00),
(5,'Профессиональная чистка',4000.00),
(6,'Имплантация',55000.00),
(7,'Пломбирование',2200.00),
(8,'Коронка металлокерамическая',18000.00),
(9,'Коронка циркониевая',25000.00),
(10,'Реминерализация',1500.00),
(11,'Фторирование',800.00);

INSERT INTO Materials (MaterialID, MaterialName, Unit, UnitCost) VALUES
(1,'Композитный пломбировочный материал','г',25.00),
(2,'Брекеты металлические','шт',850.00),
(3,'Отбеливающий гель','мл',150.00),
(4,'Коронка циркониевая (заготовка)','шт',7000.00),
(5,'Анестетик (лидокаин)','ампула',30.00),
(6,'Имплант титановый','шт',12000.00),
(7,'Цемент стеклоиономерный','г',12.00),
(8,'Паста полировочная','мл',50.00),
(9,'Ретракционная нить','м',15.00),
(10,'Фторидный лак','мл',40.00);
GO

-- 4. Заполнение рёбер
INSERT INTO Visit ($from_id, $to_id, VisitDate, Diagnosis)
SELECT c.$node_id, d.$node_id, dt, diag
FROM (VALUES
    (1,1,'2026-05-01','Кариес 36 зуба'),
    (1,2,'2026-05-10','Консультация по брекетам'),
    (2,3,'2026-04-25','Удаление 48 зуба'),
    (3,4,'2026-05-05','Кровоточивость десен'),
    (4,5,'2026-04-30','Гигиеническая чистка'),
    (5,1,'2026-05-12','Пульпит'),
    (6,6,'2026-03-15','Осмотр ребенка'),
    (7,7,'2026-05-20','Протезирование'),
    (8,8,'2026-04-18','Удаление зубного камня'),
    (9,2,'2026-05-22','Исправление прикуса'),
    (10,9,'2026-05-08','Кариес 21 зуба'),
    (11,10,'2026-05-15','Удаление 38 зуба'),
    (12,1,'2026-05-11','Лечение кариеса')
) AS v(ClientID, DoctorID, dt, diag)
JOIN Clients c ON c.ClientID = v.ClientID
JOIN Doctors d ON d.DoctorID = v.DoctorID;

INSERT INTO [Procedure] ($from_id, $to_id, ProcDate, Quantity, FinalPrice)
SELECT d.$node_id, s.$node_id, prdt, qty, price
FROM (VALUES
    (1,2,'2026-05-01',1,2800.00),
    (2,4,'2026-05-10',1,45000.00),
    (3,1,'2026-04-25',1,3500.00),
    (4,5,'2026-05-05',2,8000.00),
    (5,5,'2026-04-30',1,4000.00),
    (1,7,'2026-05-12',2,4400.00),
    (6,11,'2026-03-15',1,800.00),
    (7,8,'2026-05-20',1,18000.00),
    (8,5,'2026-04-18',1,4000.00),
    (2,3,'2026-05-22',1,12000.00),
    (9,2,'2026-05-08',1,2800.00),
    (10,1,'2026-05-15',1,3500.00)
) AS v(DoctorID, ServiceID, prdt, qty, price)
JOIN Doctors d ON d.DoctorID = v.DoctorID
JOIN Services s ON s.ServiceID = v.ServiceID;

INSERT INTO Material_Usage ($from_id, $to_id, UsageDate, Quantity, Comment)
SELECT d.$node_id, m.$node_id, udt, qty, cmt
FROM (VALUES
    (1,1,'2026-05-01',3.5,'Пломба 36'),
    (2,2,'2026-05-10',20,'Установка брекетов'),
    (3,5,'2026-04-25',2,'Анестезия при удалении'),
    (4,8,'2026-05-05',10,'Полировка после чистки'),
    (5,7,'2026-04-30',5,'Фиксация накладки'),
    (1,5,'2026-05-12',1,'Анестезия'),
    (6,10,'2026-03-15',2,'Фторирование'),
    (7,4,'2026-05-20',1,'Коронка'),
    (8,8,'2026-04-18',15,'Полировка'),
    (2,3,'2026-05-22',5,'Отбеливание'),
    (9,1,'2026-05-08',4,'Пломбирование')
) AS v(DoctorID, MaterialID, udt, qty, cmt)
JOIN Doctors d ON d.DoctorID = v.DoctorID
JOIN Materials m ON m.MaterialID = v.MaterialID;

INSERT INTO Requirement ($from_id, $to_id, QuantityRequired, Unit)
SELECT s.$node_id, m.$node_id, qty, un
FROM (VALUES
    (2,1,2.0,'г'),          -- Лечение кариеса - композит
    (3,3,10.0,'мл'),        -- Отбеливание - гель
    (4,2,20.0,'шт'),        -- Брекеты - брекеты
    (5,8,5.0,'мл'),         -- Чистка - паста полировочная
    (6,6,1.0,'шт'),         -- Имплантация - имплант
    (7,1,2.5,'г'),          -- Пломбирование - композит
    (8,4,1.0,'шт'),         -- Коронка металлокер. - заготовка циркониевая (условно)
    (1,5,1.5,'ампула'),     -- Удаление - анестетик
    (9,4,1.0,'шт')          -- Циркониевая коронка - заготовка
) AS v(ServiceID, MaterialID, qty, un)
JOIN Services s ON s.ServiceID = v.ServiceID
JOIN Materials m ON m.MaterialID = v.MaterialID;
GO

-- 5. MATCH-запросы (цепочки из 3+ узлов)

-- 5.1 Клиенты, лечившиеся у врача, который выполнял услугу "Отбеливание зубов"
SELECT c.Name AS Client, d.Name AS Doctor, s.ServiceName
FROM Clients c, Visit v, Doctors d, [Procedure] p, Services s
WHERE MATCH(c-(v)->d-(p)->s)
  AND s.ServiceName = N'Отбеливание зубов';

-- 5.2 Материалы, использованные при оказании услуги "Лечение кариеса"
SELECT DISTINCT m.MaterialName, m.Unit
FROM Clients c, Visit v, Doctors d, [Procedure] p, Services s, Requirement r, Materials m
WHERE MATCH(c-(v)->d-(p)->s AND m<-(r)-s)
  AND s.ServiceName = N'Лечение кариеса';

-- 5.3 Клиенты, которым оказывали услуги врачи, использовавшие композитный материал
SELECT c.Name AS Client, d.Name AS Doctor, m.MaterialName
FROM Clients c, Visit v, Doctors d, Material_Usage u, Materials m
WHERE MATCH(c-(v)->d-(u)->m)
  AND m.MaterialName = N'Композитный пломбировочный материал';

-- 5.4 Услуги, оказанные врачом, который лечил клиента "Иван Петров"
SELECT s.ServiceName, s.BasePrice
FROM Clients c, Visit v, Doctors d, [Procedure] p, Services s
WHERE MATCH(c-(v)->d-(p)->s)
  AND c.Name = N'Иван Петров';

-- 5.5 Врачи, у которых были пациенты, посещавшие также врача "Игорь Семенов"
SELECT DISTINCT d2.Name AS Doctor, d2.Specialization
FROM Clients c, Visit v1, Doctors d1, Visit v2, Doctors d2
WHERE MATCH(c-(v1)->d1 AND c-(v2)->d2)
  AND d1.Name = N'Игорь Семенов'
  AND d1.$node_id <> d2.$node_id;
GO

-- 6. SHORTEST_PATH-запросы 

-- 6.1 Кратчайший путь от врача "Игорь Семенов" до врача "Татьяна Алексеева"
SELECT StartDoctor, EndDoctor, IntermediateClients, LastClientInPath, ClientHops
FROM (
    SELECT
        StartDoc.Name AS StartDoctor,
        LAST_VALUE(DocRecur.Name) WITHIN GROUP (GRAPH PATH) AS EndDoctor,
        STRING_AGG(c.Name, ' -> ') WITHIN GROUP (GRAPH PATH) AS IntermediateClients,
        LAST_VALUE(c.Name) WITHIN GROUP (GRAPH PATH) AS LastClientInPath,
        COUNT(c.$node_id) WITHIN GROUP (GRAPH PATH) AS ClientHops
    FROM
        Doctors AS StartDoc,
        Visit FOR PATH AS v1,
        Clients FOR PATH AS c,
        Visit FOR PATH AS v2,
        Doctors FOR PATH AS DocRecur
    WHERE
        MATCH(SHORTEST_PATH(StartDoc(<-(v1)-c-(v2)->DocRecur)+))
        AND StartDoc.Name = N'Игорь Семенов'
) AS Paths
WHERE EndDoctor = N'Татьяна Алексеева';

-- 6.2 Кратчайший путь от врача "Людмила Григорьева" до врача "Виктор Козлов"
SELECT StartDoctor, EndDoctor, IntermediateClients, LastClientInPath, Hops
FROM (
    SELECT
        StartDoc.Name AS StartDoctor,
        LAST_VALUE(DocRecur.Name) WITHIN GROUP (GRAPH PATH) AS EndDoctor,
        STRING_AGG(c.Name, ' -> ') WITHIN GROUP (GRAPH PATH) AS IntermediateClients,
        LAST_VALUE(c.Name) WITHIN GROUP (GRAPH PATH) AS LastClientInPath,
        COUNT(c.$node_id) WITHIN GROUP (GRAPH PATH) AS Hops
    FROM
        Doctors AS StartDoc,
        Visit FOR PATH AS v1,
        Clients FOR PATH AS c,
        Visit FOR PATH AS v2,
        Doctors FOR PATH AS DocRecur
    WHERE
        MATCH(SHORTEST_PATH(StartDoc(<-(v1)-c-(v2)->DocRecur){1,5}))
        AND StartDoc.Name = N'Людмила Григорьева'
) AS Paths
WHERE EndDoctor = N'Виктор Козлов';