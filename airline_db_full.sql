-- Проект (PostgreSQL) — полный SQL код из отчёта «Проектирование базы данных»

CREATE TABLE IF NOT EXISTS Locations (
    location_id       CHAR(10)     PRIMARY KEY,
    name              VARCHAR(200) NOT NULL,
    location_type              CHAR(10)     NOT NULL
        CHECK (location_type IN ('city','country')),
    parent_location   CHAR(10)     REFERENCES Locations(location_id),
    name_start_dt     DATE         NOT NULL,
    doc_name_start    VARCHAR(1000)NOT NULL,
    name_stop_dt      DATE,
    doc_name_stop     VARCHAR(1000)
);

CREATE TABLE IF NOT EXISTS TechStatus (
    tech_status_id  CHAR(2)      PRIMARY KEY,
    tech_status_name VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS CommStatus (
    comm_status_id  CHAR(2)      PRIMARY KEY,
    comm_status_name VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS OwnerStatus (
    owner_status_id  CHAR(2)      PRIMARY KEY,
    owner_status_name VARCHAR(50) NOT NULL
        CHECK (owner_status_name IN
);

CREATE TABLE IF NOT EXISTS EmployeeStatus (
    status_id    CHAR(2)      PRIMARY KEY,
    status_name  VARCHAR(20)  NOT NULL
);

CREATE TABLE IF NOT EXISTS EmployeePosition (
    position_id   CHAR(2)     PRIMARY KEY,
    position_name VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS FlightStatus (
    status_id    CHAR(2)     PRIMARY KEY,
    status_name  VARCHAR(10) NOT NULL
);

CREATE TABLE IF NOT EXISTS CrewRoles (
    role_id    CHAR(2)     PRIMARY KEY,
    role_name  VARCHAR(30) NOT NULL
);

CREATE TABLE IF NOT EXISTS AircraftManufacturers (
    manufacturer_id   CHAR(2)     PRIMARY KEY,
    manufacturer_name VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS Airports (
    code        CHAR(5)      PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    location_id CHAR(10)  NOT NULL REFERENCES Locations(location_id),
    class_code  CHAR(5)      NOT NULL
);

CREATE TABLE IF NOT EXISTS Routes (
    route_id       VARCHAR(8)  PRIMARY KEY,
    origin_code    CHAR(5)     NOT NULL REFERENCES Airports(code),
    dest_code      CHAR(5)     NOT NULL REFERENCES Airports(code),
    route_distance NUMERIC(6,1)NOT NULL CHECK (route_distance > 100),
    route_duration NUMERIC(6)  NOT NULL CHECK (route_duration > 30),
    departure_t_s  TIME        NOT NULL,
    CHECK (origin_code <> dest_code)
);

CREATE TABLE IF NOT EXISTS AircraftModels (
    model               VARCHAR(30) PRIMARY KEY,
    manufacturer_id     CHAR(2)     NOT NULL REFERENCES AircraftManufacturers(manufacturer_id),
    max_takeoff_weight  NUMERIC(6)  NOT NULL CHECK (max_takeoff_weight > 0),
    max_landing_weight  NUMERIC(6)  NOT NULL CHECK (max_landing_weight > 0),
    max_load_range      NUMERIC(6,1)NOT NULL CHECK (max_load_range > 100)
);

CREATE TABLE IF NOT EXISTS Aircrafts (
    reg_num          VARCHAR(10) PRIMARY KEY,
    model            VARCHAR(30) NOT NULL REFERENCES AircraftModels(model),
    pas_capacity     NUMERIC(4)  NOT NULL CHECK (pas_capacity > 0),
    manufacture_date DATE        NOT NULL CHECK (manufacture_date > '1903-03-31'),
    tech_status_id   CHAR(2)     NOT NULL REFERENCES TechStatus(tech_status_id),
    comm_status_id   CHAR(2)     NOT NULL REFERENCES CommStatus(comm_status_id),
    owner_status_id  CHAR(2)     NOT NULL REFERENCES OwnerStatus(owner_status_id)
);

CREATE TABLE IF NOT EXISTS Flights (
    flight_number   VARCHAR(8)  NOT NULL REFERENCES Routes(route_id),
    departure_d_s   DATE        NOT NULL,
    departure_dt_f  TIMESTAMP   NOT NULL,
    arrival_dt_s    TIMESTAMP   NOT NULL CHECK (arrival_dt_s > departure_d_s),
    arrival_dt_f    TIMESTAMP   NOT NULL CHECK (arrival_dt_f > departure_dt_f),
    status_id       CHAR(2)     NOT NULL REFERENCES FlightStatus(status_id),
    aircraft_id     VARCHAR(10) NOT NULL REFERENCES Aircrafts(reg_num),
    PRIMARY KEY (flight_number, departure_d_s)
);

CREATE TABLE IF NOT EXISTS Employees (
    crew_id           NUMERIC(6)  PRIMARY KEY,
    fname             VARCHAR(25) NOT NULL,
    iname             VARCHAR(30) NOT NULL,
    birth_date        DATE        NOT NULL,
    p_num             CHAR(10)    UNIQUE, CHECK
(p_num ~ '^[0-9]{10}$' AND CAST(p_num AS NUMERIC) > 100000000),

    p_date            DATE        NOT NULL,
    p_given           VARCHAR(50) NOT NULL,
    position_id       CHAR(2)     NOT NULL REFERENCES EmployeePosition(position_id),
    license_num       VARCHAR(20) UNIQUE,
    validity_to       DATE        NOT NULL,
    work_exp_before   NUMERIC(3)  NOT NULL CHECK (work_exp_before >= 0),
    work_st_date      DATE        NOT NULL,
    phone_num         VARCHAR(30) NOT NULL
CHECK (phone_num ~ '^\+\d{10,15}$'),
    email             VARCHAR(50) UNIQUE,
    status_id         CHAR(2)     NOT NULL REFERENCES EmployeeStatus(status_id)
);

CREATE TABLE IF NOT EXISTS FlightCrew (
    flight_number VARCHAR(8)  NOT NULL,
    departure_d_s DATE        NOT NULL,
    crew_id       NUMERIC(6)  NOT NULL REFERENCES Employees(crew_id),
    role_id       CHAR(2)     NOT NULL REFERENCES CrewRoles(role_id),
    PRIMARY KEY (flight_number, departure_d_s, crew_id),
    FOREIGN KEY (flight_number, departure_d_s)
        REFERENCES Flights(flight_number, departure_d_s)
);



INSERT INTO TechStatus (tech_status_id, tech_status_name) VALUES
 ('01','Исправен'), ('02','Неисправен'), ('03','Техническое обслуживание'),
 ('04','Хранение'), ('05','Консервация');

INSERT INTO CommStatus (comm_status_id, comm_status_name) VALUES
 ('01','В эксплуатации'), ('02','Резерв'), ('03','Чартер');

INSERT INTO OwnerStatus (owner_status_id, owner_status_name) VALUES
 ('01','Собственный'), ('02','Финансовый лизинг'), ('03','Операционный лизинг'),
 ('04','Субаренда'),   ('05','Совместное владение'), ('06','Управляемый'),
 ('07','Обратный лизинг');

INSERT INTO EmployeeStatus (status_id, status_name) VALUES
 ('01','Работает'), ('02','В отпуске'), ('03','Больничный'), ('04','Уволен');

INSERT INTO EmployeePosition (position_id, position_name) VALUES
 ('01','Пилот'), ('02','Бортпроводник');

INSERT INTO FlightStatus (status_id, status_name) VALUES
 ('01','На земле'), ('02','Задержан'), ('03','В полёте'), ('04','Отменён');

INSERT INTO CrewRoles (role_id, role_name) VALUES
 ('01','Капитан'), ('02','Второй пилот'),
 ('03','Старший бортпроводник'), ('04','Бортпроводник');

INSERT INTO Locations (location_id,name,location_type,parent_location,
                       name_start_dt,doc_name_start)
VALUES
('C000000001','Россия', 'country', NULL,'1991-12-26','Конституция РФ'),
 ('C000000002','Германия','country', NULL,'1990-10-03','Договор об объединении'),
 ('C000000003','Франция', 'country', NULL,'1792-09-22','Конвент'),
 ('C000000004','Китай', 'country', NULL,'1949-10-01','Заявление Мао Цзэдуна'),
 ('C000000005','США', 'country', NULL,'1776-07-04','Декларация независимости'),
('CT00000001','Москва','city','C000000001','1147-04-04','Ипатьевская летопись'),
 ('CT00000002','Санкт-Петербург','city','C000000001','1703-05-27','Указ Петра I'),
 ('CT00000003','Казань','city','C000000001','1005-01-01','Летописи'),
 ('CT00000004','Сочи','city','C000000001','1838-05-21','Указ Николая I'),
 ('CT00000005','Берлин','city','C000000002','1237-10-28','Берлинская хроника'),
 ('CT00000006','Франкфурт','city','C000000002','0794-02-22','Капитулярий Карла'),
 ('CT00000007','Мюнхен','city','C000000002','1158-06-14','Аугсбургский реестр'),
 ('CT00000008','Париж','city','C000000003','0508-01-01','Хроники Франков'),
 ('CT00000009','Лион','city','C000000003','0043-10-01','Сенатский указ'),
 ('CT00000010','Марсель','city','C000000003','0600-01-01','Анналы Прованса'),
 ('CT00000011','Пекин','city','C000000004','1403-02-02','Указ Юнлэ'),
 ('CT00000012','Шанхай','city','C000000004','1291-03-19','Юаньские хроники'),
 ('CT00000013','Ухань','city','C000000004','1927-07-15','Постановление ГМД'),
 ('CT00000014','Чэнду','city','C000000004','0311-09-09','Записи Чжоу'),
 ('CT00000015','Хайкоу','city','C000000004','1926-12-01','Провинциальный акт'),
 ('CT00000016','Ляоян','city','C000000004','0402-05-05','Анналы Вэй'),
 ('CT00000017','Нью-Йорк','city','C000000005','1624-05-04','Хартия Нового Амстердама'),
 ('CT00000018','Лос-Анджелес','city','C000000005','1781-09-04','Испанская грамота'),
 ('CT00000019','Чикаго','city','C000000005','1833-03-04','Городской акт'),
 ('CT00000020','Вашингтон','city','C000000005','1791-07-16','Резолюция конгресса'),
 ('CT00000021','Даллас','city','C000000005','1841-02-02','Хартия округа'),
 ('CT00000022','Сиэтл','city','C000000005','1869-12-02','Мэрский указ'),
 ('CT00000023','Майами','city','C000000005','1896-07-28','Городской устав'),
 ('CT00000024','Бостон','city','C000000005','1630-09-17','Хартия Массачусетса'),
 ('CT00000025','Сан-Франциско','city','C000000005','1847-01-30','Устав Ерба-Буэна');

INSERT INTO AircraftManufacturers (manufacturer_id,manufacturer_name) VALUES
 ('AB','Airbus'), ('BO','Boeing'), ('SJ','Sukhoi'), ('EM','Embraer'),
 ('AT','ATR'), ('DH','De Havilland'), ('IL','Ilyushin'),
 ('TU','Tupolev'), ('AN','Antonov'), ('CM','COMAC');

INSERT INTO AircraftModels (model,manufacturer_id,
                            max_takeoff_weight,max_landing_weight,max_load_range) VALUES
('A220-100','AB', 63000, 54000,  3500.0),
 ('A320-200','AB', 78000, 66000,  6150.0),
 ('A321-200','AB', 93000, 77000,  5950.0),
 ('A330-300','AB',242000,187000, 11750.0),
 ('B737-800','BO', 79000, 66300,  5765.0),
 ('B737-MAX','BO', 82000, 70200,  6570.0),
 ('B777-300','BO',299000,237000, 13650.0),
 ('B787-9', 'BO',254000,192000, 14140.0),
 ('SSJ100-95','SJ', 45880, 40500,  3000.0),
 ('SSJ100-LR','SJ', 49065, 42500,  4578.0),
 ('E190-E2','EM', 52490, 44000,  5150.0),
 ('E195-E2','EM', 60700, 51400,  4800.0),
 ('ATR-72-600','AT',22800,22000,  1520.0),
 ('ATR-42-600','AT',18600,17000,  1320.0),
 ('DHC-8-400','DH',29260,26000,  2045.0),
 ('Il-114-300','IL',23800,21000,  1900.0),
 ('Tu-214','TU',110000,87500, 6500.0),
 ('An-148-100','AN',43170,40500,  3500.0),
 ('ARJ21-700','CM',40500,35500,  3700.0),
 ('C919','CM',    79000,70000,  5555.0),
('A350-900','AB', 280000,207000,15000.0),
 ('A330-900','AB', 251000,191000,13450.0),
 ('B747-8','BO',   447700,346000,14815.0),
 ('B767-300','BO', 186900,159000,11300.0),
 ('B757-200','BO', 123600, 97500,  7200.0),
 ('E175','EM',      40000, 36000,  3700.0),
 ('Dash-8-300','DH',19500,17400,  1500.0),
 ('Il-96-300','IL',250000,200000,13000.0),
 ('Tu-204','TU',   110000, 88000,  6400.0),
 ('ARJ21-900','CM',45000,40000,  3800.0);



CREATE VIEW AllAirports AS
SELECT 
    a.code,
    a.name AS airport_name,
    l.name AS city_name,
    l2.name AS country_name,
    a.class_code
FROM Airports a
JOIN Locations l ON a.location_id = l.location_id
LEFT JOIN Locations l2 ON l.parent_location = l2.location_id
WHERE l.location_type = 'city'
    AND (l.name_stop_dt IS NULL OR l.name_stop_dt > CURRENT_DATE)
ORDER BY a.code;

CREATE VIEW AllFlights AS
SELECT 
    f.flight_number,
    r.origin_code AS departure_airport,
    r.dest_code AS arrival_airport,
    (f.departure_d_s + r.departure_t_s) AS planned_departure_dt,
    f.arrival_dt_s AS planned_arrival_dt,
    f.departure_dt_f AS fact_departure_dt,
    f.arrival_dt_f AS fact_arrival_dt,
    fs.status_name,
    a.model AS aircraft_model,
    r.route_distance
FROM Flights f
JOIN Routes r ON f.flight_number = r.route_id
JOIN FlightStatus fs ON f.status_id = fs.status_id
JOIN Aircrafts a ON f.aircraft_id = a.reg_num
ORDER BY planned_departure_dt, f.flight_number;

CREATE VIEW DelayedFlights AS
SELECT 
    f.flight_number,
    r.origin_code AS departure_airport,
    r.dest_code AS arrival_airport,
    (f.departure_d_s + r.departure_t_s) AS planned_departure_dt,
    f.arrival_dt_s AS planned_arrival_dt,
    f.departure_dt_f AS fact_departure_dt,
    f.arrival_dt_f AS fact_arrival_dt,
    fs.status_name,
    a.model AS aircraft_model,
    r.route_distance
FROM Flights f
JOIN Routes r ON f.flight_number = r.route_id
JOIN FlightStatus fs ON f.status_id = fs.status_id
JOIN Aircrafts a ON f.aircraft_id = a.reg_num
WHERE fs.status_name = 'Задержан'
ORDER BY planned_departure_dt, f.flight_number;

CREATE VIEW FlightsToday AS
SELECT 
    f.flight_number,
    r.origin_code AS departure_airport,
    r.dest_code AS arrival_airport,
    (f.departure_d_s + r.departure_t_s) AS planned_departure_dt,
    f.arrival_dt_s AS planned_arrival_dt,
    f.departure_dt_f AS fact_departure_dt,
    f.arrival_dt_f AS fact_arrival_dt,
    fs.status_name,
    a.model AS aircraft_model,
    r.route_distance
FROM Flights f
JOIN Routes r ON f.flight_number = r.route_id
JOIN FlightStatus fs ON f.status_id = fs.status_id
JOIN Aircrafts a ON f.aircraft_id = a.reg_num
WHERE f.departure_d_s = CURRENT_DATE
   OR DATE(f.arrival_dt_s) = CURRENT_DATE
ORDER BY planned_departure_dt, f.flight_number;

CREATE VIEW AircraftsUnderMaintenance AS
SELECT
    a.reg_num,
    a.model,
    m.manufacturer_name AS manufacturer,
    a.manufacture_date,
    ts.tech_status_name,
    cs.comm_status_name,
    os.owner_status_name
FROM Aircrafts a
JOIN AircraftModels am ON a.model = am.model
JOIN AircraftManufacturers m ON am.manufacturer_id = m.manufacturer_id
JOIN TechStatus ts ON a.tech_status_id = ts.tech_status_id
JOIN CommStatus cs ON a.comm_status_id = cs.comm_status_id
JOIN OwnerStatus os ON a.owner_status_id = os.owner_status_id
WHERE ts.tech_status_name = 'Техническое обслуживание'
ORDER BY a.reg_num;

CREATE VIEW CrewWorking AS
SELECT 
    e.crew_id,
    e.fname || ' ' || e.iname AS full_name,
    ep.position_name,
    e.phone_num,
    e.license_num,
    e.validity_to AS license_validity,
    e.work_st_date
FROM Employees e
JOIN EmployeePosition ep ON e.position_id = ep.position_id
JOIN EmployeeStatus es ON e.status_id = es.status_id
WHERE es.status_name = 'Работает'
ORDER BY ep.position_name, full_name;

CREATE VIEW FlightsCountPerAircraft AS
SELECT
    a.reg_num,
    a.model,
    COUNT(*) AS flights_assigned
FROM Flights f
JOIN Aircrafts a ON f.aircraft_id = a.reg_num
WHERE f.arrival_dt_f >= CURRENT_DATE
GROUP BY a.reg_num, a.model
ORDER BY flights_assigned DESC;

CREATE VIEW FlightCrewList AS
SELECT
  fc.flight_number,
  fc.departure_d_s,
  e.fname || ' ' || e.iname AS crew_member,
  cr.role_name
FROM FlightCrew fc
JOIN Employees e  ON fc.crew_id = e.crew_id
JOIN CrewRoles cr ON fc.role_id = cr.role_id
ORDER BY fc.flight_number, cr.role_name;

CREATE VIEW MyFlights AS
SELECT
    f.flight_number,
    r.origin_code AS departure_airport,
    r.dest_code AS arrival_airport,
    (f.departure_d_s + r.departure_t_s) AS planned_departure_dt,
    f.arrival_dt_s AS planned_arrival_dt,
    f.departure_dt_f AS fact_departure_dt,
    f.arrival_dt_f AS fact_arrival_dt,
    fs.status_name,
    a.model AS aircraft_model,
    r.route_distance,
    cr.role_name AS my_role
FROM Flights f
JOIN Routes r ON f.flight_number = r.route_id
JOIN FlightStatus fs ON f.status_id = fs.status_id
JOIN Aircrafts a ON f.aircraft_id = a.reg_num
JOIN FlightCrew fc ON f.flight_number = fc.flight_number AND f.departure_d_s = fc.departure_d_s
JOIN Employees e ON fc.crew_id = e.crew_id
JOIN CrewRoles cr ON fc.role_id = cr.role_id
WHERE split_part(e.email, '@', 1) = CURRENT_USER
AND f.departure_d_s >= CURRENT_DATE
ORDER BY planned_departure_dt, f.flight_number;

CREATE VIEW MyFlightCrew AS
SELECT
    f.flight_number,
    f.departure_d_s,
    e2.fname || ' ' || e2.iname AS crew_member,
    cr2.role_name
FROM FlightCrew fc
JOIN Flights f ON fc.flight_number = f.flight_number AND fc.departure_d_s = f.departure_d_s
JOIN Employees e ON fc.crew_id = e.crew_id
JOIN FlightCrew fc2 ON f.flight_number = fc2.flight_number AND f.departure_d_s = fc2.departure_d_s
JOIN Employees e2 ON fc2.crew_id = e2.crew_id
JOIN CrewRoles cr2 ON fc2.role_id = cr2.role_id
WHERE split_part(e.email, '@', 1) = CURRENT_USER
AND f.departure_d_s >= CURRENT_DATE
ORDER BY f.flight_number, cr2.role_name;
-- CURRENT_USER – часть email сотрудника до @, которая является уникальным логином в системе.



CREATE ROLE FlightManager;
CREATE ROLE hrManager;
CREATE ROLE DataManager;
CREATE ROLE dispatcher;
CREATE ROLE technician;
CREATE ROLE crew;

GRANT SELECT
ON     Locations, Airports, Routes, Aircrafts, AircraftModels,
AircraftManufacurers, TechStatus, CommStatus, OwnerStatus,
FlightStatus, Emplloyee, EmployeeStatus, EmployeePosition,
CrewRoles, AllAirports, AllFlights, DelayedFlights,
FlightsToday, AircraftsUnderMaintenance, CrewWorking,
FlightsCrewList
TO     FlightManager;
GRANT ALL ON Flights, FlightCrew TO FlightManager;
GRANT UPDATE ON Aircrafts, FlightStatus TO FlightManager;
GRANT EXECUTE ON PROCEDURE update_insert_flight,
replace_flight_crew TO FlightManager;

GRANT SELECT ON FlightCrew, CrewRoles, CrewWorking,
FlightCrewList
TO hrManager;
GRANT ALL ON Employee, EmployeeStatus, EmployeePosition
TO hrManager;

GRANT ALL ON Location, Airports, Routes, Aircrafts,
AircraftModels, AircraftManufacturers, TechStatus,
CommStatus, OwnerStatus, FlightStatus, CrewRoles
TO DataManager;
GRANT SELECT ON Flights, AllAirports, AllFlights,
AircraftUnderMaintenance, FlightsCountPerAircraft
TO DataManager;

GRANT SELECT ON Locations, Airports, Routes, Flights,
FlightStatus, Aircrafts, AircraftModels,
AircraftManufacturers, AllAirports, AllFlights,
DelayedFlights, FlightsCountPerAircraft
TO dispatcher;

GRANT SELECT ON Aircrafts, AircraftModels,
AircraftManufacturers, TechStatus, CommStatus, 
OwnerStatus, Flights
TO technician;
GRANT UPDATE (tech_status_id) ON Aircrafts TO technician;
GRANT SELECT ON AircraftsUnderMaintenance,
FlightsCountPerAircraft
TO technician;

GRANT SELECT ON Airports, Routes, Aircrafts, Flights,
FlightStatus, Employee, EmployeeStatus, EmployeePosition,
FlightCrew, CrewRoles
TO crew;
GRANT SELECT ON MyFlights, MyFlightCrew, MyFlightCreList
TO crew;



CREATE OR REPLACE PROCEDURE update_insert_flight (
    p_flight_number    VARCHAR(8),
    p_departure_d_s    DATE,
    p_status_id        CHAR(2),
    p_aircraft_id      VARCHAR(10),

    p_departure_dt_f   TIMESTAMP DEFAULT NULL,
    p_arrival_dt_s     TIMESTAMP DEFAULT NULL,
    p_arrival_dt_f     TIMESTAMP DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_departure_t_s   TIME;
    v_route_duration  NUMERIC;
BEGIN
    SELECT r.departure_t_s, r.route_duration
    INTO   v_departure_t_s, v_route_duration
    FROM   Routes r
    WHERE  r.route_id = p_flight_number;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Route % is absent in Routes', p_flight_number;
    END IF;

    IF p_departure_dt_f IS NULL THEN
        p_departure_dt_f := p_departure_d_s
                          + v_departure_t_s::interval;
    END IF;

    IF p_arrival_dt_s IS NULL THEN
        p_arrival_dt_s := p_departure_d_s
                        + v_departure_t_s::interval
                        + (v_route_duration || ' minutes')::interval;
    END IF;

    IF p_arrival_dt_f IS NULL THEN
        p_arrival_dt_f := p_arrival_dt_s;
    END IF;

    LOCK TABLE Flights IN SHARE ROW EXCLUSIVE MODE;

    PERFORM 1
    FROM   Aircrafts a
    JOIN   AircraftModels m ON a.model = m.model
    JOIN   Routes          r ON r.route_id = p_flight_number
    WHERE  a.reg_num       = p_aircraft_id
      AND  a.tech_status_id = '01'                       -- «Исправен»
      AND  m.max_load_range >= r.route_distance;
    IF NOT FOUND THEN
        RAISE EXCEPTION
          'Aircraft % either not «Исправен» or its range is insufficient',
          p_aircraft_id;
    END IF;

    PERFORM 1
    FROM   Flights f
    WHERE  f.aircraft_id = p_aircraft_id
      AND  tstzrange(f.departure_dt_f, f.arrival_dt_s, '[]')
           && tstzrange(p_departure_dt_f, p_arrival_dt_s, '[]')
      AND (f.flight_number, f.departure_d_s)
          <> (p_flight_number, p_departure_d_s);        -- себя исключаем
    IF FOUND THEN
        RAISE EXCEPTION
          'Aircraft % already has flight overlapping % – %',
          p_aircraft_id, p_departure_dt_f, p_arrival_dt_s;
    END IF;

    INSERT INTO Flights  AS f (
        flight_number, departure_d_s, departure_dt_f,
        arrival_dt_s, arrival_dt_f, status_id, aircraft_id
    ) VALUES (
        p_flight_number, p_departure_d_s, p_departure_dt_f,
        p_arrival_dt_s, p_arrival_dt_f, p_status_id, p_aircraft_id
    )
    ON CONFLICT (flight_number, departure_d_s)  DO UPDATE
    SET   departure_dt_f = EXCLUDED.departure_dt_f,
          arrival_dt_s   = EXCLUDED.arrival_dt_s,
          arrival_dt_f   = EXCLUDED.arrival_dt_f,
          status_id      = EXCLUDED.status_id,
          aircraft_id    = EXCLUDED.aircraft_id;
END;
$$;


CREATE TYPE crew_member_t AS (
    crew_id NUMERIC(6),
    role_id CHAR(2)
);

CREATE OR REPLACE PROCEDURE replace_flight_crew (
    p_flight_number   VARCHAR(8),
    p_departure_d_s   DATE,
    p_crew            crew_member_t[]
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_dep_dt  TIMESTAMP;
    v_arr_dt  TIMESTAMP;
    m         crew_member_t;
BEGIN
    SELECT f.departure_dt_f, f.arrival_dt_s
    INTO   v_dep_dt, v_arr_dt
    FROM   Flights f
    WHERE  (f.flight_number, f.departure_d_s)
        = (p_flight_number, p_departure_d_s);

    IF NOT FOUND THEN
        RAISE EXCEPTION
          'Flight % on % is absent in Flights',
          p_flight_number, p_departure_d_s;
    END IF;

    LOCK TABLE FlightCrew IN SHARE ROW EXCLUSIVE MODE;

    FOREACH m IN ARRAY p_crew LOOP
        -- 3.1 статус «Работает» и действ. лицензия
        PERFORM 1
        FROM   Employees e
        WHERE  e.crew_id     = m.crew_id
          AND  e.status_id   = '01'               -- «Работает»
          AND  e.validity_to >= p_departure_d_s;
        IF NOT FOUND THEN
            RAISE EXCEPTION
              'Employee % is not «Работает» or licence expired', m.crew_id;
        END IF;

        PERFORM 1
        FROM   FlightCrew fc
        JOIN   Flights    f USING (flight_number, departure_d_s)
        WHERE  fc.crew_id = m.crew_id
          AND  tstzrange(f.departure_dt_f, f.arrival_dt_s, '[]')
               && tstzrange(v_dep_dt, v_arr_dt, '[]')
          AND  (f.flight_number, f.departure_d_s)
               <> (p_flight_number, p_departure_d_s);
        IF FOUND THEN
            RAISE EXCEPTION
              'Employee % already assigned to another flight overlapping % – %',
              m.crew_id, v_dep_dt, v_arr_dt;
        END IF;
    END LOOP;

    DELETE FROM FlightCrew
    WHERE   (flight_number, departure_d_s)
         = (p_flight_number, p_departure_d_s);

    FOREACH m IN ARRAY p_crew LOOP
        INSERT INTO FlightCrew (
            flight_number, departure_d_s, crew_id, role_id
        ) VALUES (
            p_flight_number, p_departure_d_s, m.crew_id, m.role_id
        );
    END LOOP;
END;
$$;

CREATE OR REPLACE FUNCTION check_aircraft_range()
RETURNS TRIGGER AS $$
DECLARE
    v_max_load_range NUMERIC;
    v_route_distance NUMERIC;
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Aircrafts a
        WHERE a.reg_num = NEW.aircraft_id
    ) THEN
        RAISE EXCEPTION ‘Aircraft % does not exist in Aircrafts table.’, NEW.aircraft_id;
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM Routes r
        WHERE r.route_id = NEW.flight_number
    ) THEN
        RAISE EXCEPTION ‘Route % does not exist in Routes table.’, NEW.flight_number;
    END IF;

    SELECT am.max_load_range
    INTO v_max_load_range
    FROM Aircrafts a
    JOIN AircraftModels am ON a.model = am.model
    WHERE a.reg_num = NEW.aircraft_id;

    IF v_max_load_range IS NULL THEN
        RAISE EXCEPTION ‘Model for aircraft % not found in AircraftModels table.’, NEW.aircraft_id;
    END IF;

    SELECT r.route_distance
    INTO v_route_distance
    FROM Routes r
    WHERE r.route_id = NEW.flight_number;

    IF v_max_load_range < v_route_distance THEN
        RAISE EXCEPTION ‘Aircraft % max range (%) is less than route distance (%).’,
            NEW.aircraft_id, v_max_load_range, v_route_distance;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER flights_aircraft_range
BEFORE INSERT OR UPDATE
ON Flights
FOR EACH ROW
EXECUTE FUNCTION check_aircraft_range();

CREATE OR REPLACE FUNCTION check_aircraft_location_sequence()
RETURNS TRIGGER AS $$
DECLARE
    v_prev_dest_code CHAR(5);
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Aircrafts a
        WHERE a.reg_num = NEW.aircraft_id
    ) THEN
        RAISE EXCEPTION 'Aircraft % does not exist in Aircrafts table.', NEW.aircraft_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM Routes r
        WHERE r.route_id = NEW.flight_number
    ) THEN
        RAISE EXCEPTION 'Route % does not exist in Routes table.', NEW.flight_number;
    END IF;

    SELECT r.dest_code
    INTO v_prev_dest_code
    FROM Flights f
    JOIN Routes r ON f.flight_number = r.route_id
    WHERE f.aircraft_id = NEW.aircraft_id
      AND f.arrival_dt_s < NEW.departure_dt_f
    ORDER BY f.arrival_dt_s DESC
    LIMIT 1;

    IF v_prev_dest_code IS NOT NULL THEN
        IF v_prev_dest_code != (
            SELECT r.origin_code
            FROM Routes r
            WHERE r.route_id = NEW.flight_number
        ) THEN
            RAISE WARNING 'Aircraft % must depart from % (previous arrival), not from %.',
                NEW.aircraft_id, v_prev_dest_code,
                (SELECT r.origin_code FROM Routes r WHERE r.route_id = NEW.flight_number);
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE OR REPLACE TRIGGER flights_location_sequence
BEFORE INSERT OR UPDATE
ON Flights
FOR EACH ROW
EXECUTE FUNCTION check_aircraft_location_sequence();

CREATE OR REPLACE FUNCTION check_aircraft_tech_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Aircrafts a
        WHERE a.reg_num = NEW.aircraft_id
    ) THEN
        RAISE EXCEPTION 'Aircraft % does not exist in Aircrafts table.', NEW.aircraft_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM Aircrafts a
        WHERE a.reg_num = NEW.aircraft_id
          AND a.tech_status_id = '01'
    ) THEN
        RAISE EXCEPTION 'Aircraft % is not in "Исправен" status and cannot be assigned to flight %.',
            NEW.aircraft_id, NEW.flight_number;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER flights_aircraft_tech_status
BEFORE INSERT OR UPDATE
ON Flights
FOR EACH ROW
EXECUTE FUNCTION check_aircraft_tech_status();

CREATE OR REPLACE FUNCTION check_crew_status_license()
RETURNS TRIGGER AS $$
DECLARE
    v_departure_d_s DATE;
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Employees e
        WHERE e.crew_id = NEW.crew_id
    ) THEN
        RAISE EXCEPTION 'Crew member % does not exist in Employees table.', NEW.crew_id;
    END IF;

    SELECT f.departure_d_s
    INTO v_departure_d_s
    FROM Flights f
    WHERE f.flight_number = NEW.flight_number
      AND f.departure_d_s = NEW.departure_d_s;

    IF v_departure_d_s IS NULL THEN
        RAISE EXCEPTION 'Flight % on % does not exist in Flights table for crew assignment.', 
            NEW.flight_number, NEW.departure_d_s;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM Employees e
        WHERE e.crew_id = NEW.crew_id
          AND e.status_id = '01'
          AND e.validity_to >= v_departure_d_s
    ) THEN
        RAISE EXCEPTION 'Crew member % is not in "Работает" status or has an expired license for flight % on %.',
            NEW.crew_id, NEW.flight_number, v_departure_d_s;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER flightcrew_crew_status_license
BEFORE INSERT OR UPDATE
ON FlightCrew
FOR EACH ROW
EXECUTE FUNCTION check_crew_status_license();

CREATE OR REPLACE FUNCTION set_flight_times()
RETURNS TRIGGER AS $$
DECLARE
    v_departure_t_s TIME;
    v_route_duration NUMERIC;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM Routes r WHERE r.route_id = NEW.flight_number
    ) THEN
        RAISE EXCEPTION 'Route % does not exist in Routes table.', NEW.flight_number;
    END IF;

    SELECT r.departure_t_s, r.route_duration
    INTO v_departure_t_s, v_route_duration
    FROM Routes r
    WHERE r.route_id = NEW.flight_number;

    -- departure_dt_f
    IF NEW.departure_dt_f IS NULL THEN
        NEW.departure_dt_f := (NEW.departure_d_s + v_departure_t_s::interval);
    END IF;

    -- arrival_dt_s
    IF NEW.arrival_dt_s IS NULL THEN
        NEW.arrival_dt_s := (NEW.departure_d_s + v_departure_t_s::interval + (v_route_duration || ' minutes')::interval);
    END IF;

    -- arrival_dt_f
    IF NEW.arrival_dt_f IS NULL THEN
        NEW.arrival_dt_f := NEW.arrival_dt_s;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER set_flight_times
BEFORE INSERT OR UPDATE
ON Flights
FOR EACH ROW
EXECUTE FUNCTION set_flight_times();




CREATE INDEX idx_aircrafts_model ON Aircrafts (model);
CREATE INDEX idx_airports_location_id ON Airports (location_id);
CREATE INDEX idx_locations_type_stop_dt ON Locations (location_type, name_stop_dt);
CREATE INDEX idx_flights_aircraft_time_range ON Flights (aircraft_id, departure_dt_f, arrival_dt_s);
CREATE INDEX idx_flights_aircraft_arrival ON Flights (aircraft_id, arrival_dt_s);
CREATE INDEX idx_flights_flight_departure ON Flights (flight_number, departure_d_s);
CREATE INDEX idx_flights_departure_d_s ON Flights (departure_d_s);
CREATE INDEX idx_flights_arrival_dt_s ON Flights (arrival_dt_s);
CREATE INDEX idx_flights_aircraft_id ON Flights (aircraft_id);
CREATE INDEX idx_flights_arrival_dt_f ON Flights (arrival_dt_f);
CREATE INDEX idx_employees_status_validity ON Employees (status_id, validity_to);
CREATE INDEX idx_employees_position_id ON Employees (position_id);
CREATE INDEX idx_employees_email ON Employees (email);
CREATE INDEX idx_flightcrew_crew_flight ON FlightCrew (crew_id, flight_number, departure_d_s);
CREATE INDEX idx_flightcrew_flight_role ON FlightCrew (flight_number, departure_d_s, role_id);
