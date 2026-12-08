-- INSERT --

insert into Zone(name,description) values 
('Antarctic', 'Cold and cool'),
('Australia', 'Special and interesting'),
('Asia', 'Iconic and amazing');

insert into Enclosure(zone_id, name, type, capacity) values 
(1, 'Penguin Cove', 'aquatic', 14),
(2, 'Koala Grove', 'outdoor', 10),
(3, 'Panda Garden', 'outdoor', 6),
(3, 'Red Panda Forest', 'outdoor', 8);

--violates referential integrity: zone 100 does not exist
begin try
insert into Enclosure(zone_id, name, type, capacity) values (100, 'Penguin Cove', 'aquatic', 14);
end try
begin catch
	select ERROR_NUMBER() as Error_Number,
		   ERROR_MESSAGE() as Error_Message;
end catch;


insert into Species(common_name, scientific_name, diet_type, conservation_status) values 
('Emperor Penguin', 'Aptenodytes forsteri', 'piscivore', 'near threatened'),
('Koala', 'Phascolarctos cinereus', 'herbivore', 'vulnerable'),
('Giant Panda', 'Ailuropoda melanoleuca', 'herbivore', 'vulnerable'),
('Red Panda', 'Ailurus fulgens', 'herbivore', 'endangered');
--Specie without Animal
insert into Species(common_name, scientific_name, diet_type, conservation_status) values ('Plains Zebra', 'Equus quagga', 'herbivore', 'near threatened');

insert into Animal(species_id, enclosure_id, name, birth_date, sex, arrival_date) values 
(1, 1, 'Garry', '2023-10-08', 'M', '2023-10-08'),
(1, 1, 'Zoey', '2024-04-12', 'F', '2024-06-10'),
(2, 2, 'Zuzu', '2022-09-20', 'F', '2023-05-21'),
(3, 3, 'Bob', null, 'M', '2025-06-15'),
(4, 4, 'Cici', '2026-02-19', 'M', '2026-02-19');

insert into Veterinarian(name, specialization, phone) values
('Tamara', 'veterinary nutrition', '0775663251'),
('John', 'veterinary surgery', '0789554318'),
--vet without assigned checkups
('Mia', 'exotic animal medicine', '0795621178');

insert into Medical_Checkup(animal_id, vet_id, checkup_date, diagnosis, treatment) values
(1, 1, '2026-12-10', null, null),
(1, 2, '2026-12-10', null, null),
(4, 1, '2026-09-23', 'Slight weight gain', 'Decreased bamboo portions, weekly weigh-in'),
(3, 2, '2026-02-25', 'Minor paw injury', 'Antiseptic and rest for 5 days'),
(5, 1, '2025-12-18', null, null),
(3, 1, '2026-09-10', null, null);

insert into Food(name, unit, cost_per_unit) values
('Herring', 'kg', 18.00),
('Eucalyptus leaves', 'kg', 9.00),
('Bamboo', 'kg', 7.50),
('Apple', 'piece', 1.50),
--foods not assigned 
('Carrot', 'kg', 3.50),
('Milk', 'liter', 4.00);

insert into Feeding_Schedule(animal_id, food_id, feeding_quantity, feeding_time) values
(1, 1, 1.50, '12:00'),
(1, 1, 1.50, '18:00'),
(2, 1, 1.50, '12:00'),
(3, 2, 0.80, '14:00'),
(4, 3, 12.00, '08:00'),
(4, 3, 12.00, '19:00'),
(5, 3, 3, '10:00'),
(5, 4, 3, '20:00');

insert into Role(title, base_salary) values
('Chief keeper', 7000),
('Senior keeper', 4500),
('Junior keeper', 3000),
--roles not assigned
('Zoo educator', 3500),
('Animal trainer', 4000);

insert into Zookeeper(role_id, name, birth_date, phone, hire_date, salary) values
(1, 'Mark', '1985-05-04', '0745667235', '2022-03-01', 7500),
(2, 'Elena', '1995-08-17', '0752341890', '2019-06-15', 4800),
(2, 'Andrei', '1998-11-02', '0768223471', '2021-09-01', 4500),
(3, 'Sofia', '2001-02-26', '0723998012', '2024-03-10', 3200);


insert into Enclosure_Assignment(zookeeper_id, enclosure_id, shift_time, start_date) values
(1, 1, 'morning', '2022-04-01'),
(2, 1, 'evening', '2023-01-10'),
(2, 2, 'evening', '2022-05-01'),
(3, 3, 'morning', '2021-09-15'),
(3, 3, 'night',   '2023-06-01'),
(4, 4, 'evening', '2024-04-01');



-- UPDATE --

-- Role salary: +10% for Senior / Junior Keeper
UPDATE Role
SET base_salary = base_salary * 1.10
where title IN('Senior keeper', 'Junior keeper');

--Zookeper: +200 for zookeepers hired before 2022 and salary < 5000
UPDATE Zookeeper
SET salary = salary + 200
where hire_date <= '2021-12-31' AND salary < 5000;

--Zookeeper's salary: if base role > his salary then update
UPDATE Z
SET Z.salary = R.base_salary
from Zookeeper Z
INNER JOIN Role R ON Z.role_id = R.role_id
where Z.salary < R.base_salary;

--Enclosure: +2 capacity for outdoor enclosures which are not in Asia
UPDATE Enclosure
SET capacity = capacity + 2
where type = 'outdoor' AND zone_id NOT IN(
	select zone_id
	from Zone  
	where name = 'Asia'
);

--Food: +5% for names with 'leaves' or cost between 5 and 10
UPDATE Food
SET cost_per_unit = cost_per_unit * 1.05
where name LIKE '%leaves%' OR cost_per_unit BETWEEN 5 AND 10; 

--Medical Checkup: checkups without diagnosis, from today and later
--as 'Pending evaluation'
UPDATE Medical_Checkup
SET diagnosis = 'Pending evaluation'
where diagnosis IS NULL AND checkup_date >= CAST(GETDATE() AS DATE);

--Feeding Schedule: +10% quantity for feedings that are not at 12:00
UPDATE Feeding_Schedule
SET feeding_quantity = feeding_quantity * 1.10
where feeding_time <> '12:00';



-- DELETE --

--Medical Checkup: checkups without diagnosis before 2026
DELETE FROM Medical_Checkup
where diagnosis IS NULL AND checkup_date < '2026-01-01';

--Feeding Schedule: Animals with more than 1 feeding
--delete the ones that come after the first feeding,
--only for animals whose first feeding is at 12:00 or later
DELETE FROM Feeding_Schedule
WHERE feeding_time > (
        SELECT MIN(F2.feeding_time)
        FROM Feeding_Schedule F2
        WHERE F2.animal_id = Feeding_Schedule.animal_id
    )
  AND animal_id IN (
        SELECT animal_id
        FROM Feeding_Schedule
        GROUP BY animal_id
        HAVING COUNT(*) > 1 AND MIN(feeding_time) >= '12:00'
    );

--Role: unused roles with base salary < 4000
DELETE FROM Role
where role_id NOT IN(select role_id from Zookeeper)
	AND base_salary < 4000;









----- RESET -----


DELETE FROM Feeding_Schedule;
DELETE FROM Medical_Checkup;
DELETE FROM Enclosure_Assignment;
DELETE FROM Animal;
DELETE FROM Zookeeper;
DELETE FROM Veterinarian;
DELETE FROM Food;
DELETE FROM Role;
DELETE FROM Species;
DELETE FROM Enclosure;
DELETE FROM Zone;

DBCC CHECKIDENT ('Feeding_Schedule',     RESEED, 0);
DBCC CHECKIDENT ('Medical_Checkup',      RESEED, 0);
DBCC CHECKIDENT ('Enclosure_Assignment', RESEED, 0);
DBCC CHECKIDENT ('Animal',               RESEED, 0);
DBCC CHECKIDENT ('Zookeeper',            RESEED, 0);
DBCC CHECKIDENT ('Veterinarian',         RESEED, 0);
DBCC CHECKIDENT ('Food',                 RESEED, 0);
DBCC CHECKIDENT ('Role',                 RESEED, 0);
DBCC CHECKIDENT ('Species',              RESEED, 0);
DBCC CHECKIDENT ('Enclosure',            RESEED, 0);
DBCC CHECKIDENT ('Zone',                 RESEED, 0);