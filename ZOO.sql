create table Zone(
	zone_id int constraint PK_Zone primary key identity(1,1),
	name varchar(50) not null,
	description varchar(150) not null
);

create table Enclosure(
	enclosure_id int constraint PK_Enclosure primary key identity(1,1),
	zone_id int not null constraint FK_Enclosure_Zone foreign key references Zone(zone_id),
	name varchar(50) not null,
	type varchar(50) not null,
	capacity int not null constraint CK_Enclosure_capacity check (capacity > 0)
);

create table Species(
	species_id int constraint PK_Species primary key identity(1,1),
	common_name varchar(50) not null,
	scientific_name varchar(100) not null,
	diet_type varchar(50) not null constraint CK_Species_diet_type check (diet_type in ('herbivore', 'carnivore', 'omnivore', 'insectivore', 'piscivore')),
	conservation_status varchar(50) not null constraint CK_Species_conservation_status check (conservation_status in ('least concern', 'near threatened', 'vulnerable', 'endangered', 'critically endangered', 'extinct in the wild'))
);

create table Animal(
	animal_id int constraint PK_Animal primary key identity(1,1),
	species_id int not null constraint FK_Animal_Species foreign key references Species(species_id),
	enclosure_id int not null constraint FK_Animal_Enclosure foreign key references Enclosure(enclosure_id),
	name varchar(50) not null,
	birth_date date,
	sex char(1) constraint CK_Animal_sex check (sex in ('F', 'M')) not null,
	arrival_date date not null
);

create table Role(
	role_id int constraint PK_Role primary key identity(1,1),
	title varchar(50) not null,
	base_salary int not null constraint CK_Role_base_salary check (base_salary > 0)
);

create table Zookeeper(
	zookeeper_id int constraint PK_Zookeeper primary key identity(1,1),
	role_id int not null constraint FK_Zookeeper_Role foreign key references Role(role_id),
	name varchar(50) not null,
	birth_date date not null,
	phone varchar(15) not null,
	hire_date date not null,
	salary int not null constraint CK_Zookeeper_salary check (salary > 0)
);

create table Food(
	food_id int constraint PK_Food primary key identity(1,1),
	name varchar(50) not null,
	unit varchar(20) not null constraint CK_Food_unit check (unit in ('kg', 'liter', 'piece', 'bale')),
	cost_per_unit decimal(10,2) not null constraint CK_Food_cost_per_unit check (cost_per_unit > 0)
);

create table Veterinarian(
	vet_id int constraint PK_Veterinarian primary key identity(1,1),
	name varchar(50) not null,
	specialization varchar(100) not null,
	phone varchar(15) not null
);

create table Enclosure_Assignment(
	assignment_id int constraint PK_Enclosure_Assignment primary key identity(1,1),
	zookeeper_id int not null constraint FK_Enclosure_Assignment_Zookeeper foreign key references Zookeeper(zookeeper_id),
	enclosure_id int not null constraint FK_Enclosure_Assignment_Enclosure foreign key references Enclosure(enclosure_id),
	shift_time varchar(50) not null constraint CK_Enclosure_Assignment_shift_time check (shift_time in ('morning', 'evening', 'night')),
	start_date date not null,
	constraint UQ_Enclosure_Assignment unique (zookeeper_id, enclosure_id, shift_time)
);

create table Feeding_Schedule(
	feeding_id int constraint PK_Feeding_Schedule primary key identity(1,1),
	animal_id int not null constraint FK_Feeding_Schedule_Animal foreign key references Animal(animal_id),
	food_id int not null constraint FK_Feeding_Schedule_Food foreign key references Food(food_id),
	feeding_quantity decimal(10,2) not null constraint CK_Feeding_Schedule_feeding_quantity check (feeding_quantity > 0),
	feeding_time time not null,
	constraint UQ_Feeding_Schedule unique (animal_id, food_id, feeding_time)
);

create table Medical_Checkup(
	checkup_id int constraint PK_Medical_Checkup primary key identity(1,1),
	animal_id int not null constraint FK_Medical_Checkup_Animal foreign key references Animal(animal_id),
	vet_id int not null constraint FK_Medical_Checkup_Veterinarian foreign key references Veterinarian(vet_id),
	checkup_date date not null,
	diagnosis varchar(200),
	treatment varchar(150),
	constraint UQ_Medical_Checkup unique (animal_id, vet_id, checkup_date)
);


---- A3 ----

create table Animal_Weight(
	animal_id int not null,
	weigh_date date not null,
	weigh_kg decimal(6,2) not null
);
DROP TABLE Animal_Weight;



