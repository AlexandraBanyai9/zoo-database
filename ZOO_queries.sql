--- INTEROGATIONS ---
-- a.UNION --

--All employees (zookeepers & veterinarians) with: 
--name, phone, column keeper/vet
select name, phone, 'Keeper' as Keeper_Vet
from Zookeeper
UNION ALL
select name, phone, 'Vet' as Keeper_Vet
from Veterinarian
order by Keeper_Vet;

--All species endangered OR vulnerable
--UNION
select * from Species
where conservation_status = 'endangered'
UNION
select * from Species
where conservation_status = 'vulnerable';

--OR
select * from Species
where conservation_status = 'endangered' or conservation_status = 'vulnerable';

--Animals in Penguin Cove OR arrived after "2025-01-01'
--UNION
select A.name
from Animal A
INNER JOIN Enclosure E ON E.enclosure_id = A.enclosure_id
where E.name = 'Penguin Cove'
UNION 
select A.name
from Animal A
where A.arrival_date > '2025-01-01';

--OR
select DISTINCT A.name
from Animal A
INNER JOIN Enclosure E ON E.enclosure_id = A.enclosure_id
where (E.name = 'Penguin Cove' OR A.arrival_date > '2025-01-01');


-- b.INTERSECT --

--All animals fed before 12:00 AND after 17:00
select A.name
from Animal A
INNER JOIN (
	select animal_id from Feeding_Schedule
	where feeding_time < '12:00'
	INTERSECT
	select animal_id from Feeding_Schedule
	where feeding_time > '17:00'
)R
ON A.animal_id = R.animal_id;

--
select A.name
from Animal A
where A.animal_id IN (
	select animal_id 
	from Feeding_Schedule
	where feeding_time < '12:00'
)
AND A.animal_id IN (
	select animal_id 
	from Feeding_Schedule
	where feeding_time > '17:00'
);

--Animals who have at least a feeding AND at least one medical checkup
select A.name
from Animal A
where A.animal_id IN(
	select FS.animal_id
	from Feeding_Schedule FS 
	INNER JOIN Medical_Checkup MC ON MC.animal_id = FS.animal_id
);

--IN+AND
select A.name
from Animal A
where A.animal_id IN (select animal_id from Feeding_Schedule)
  AND A.animal_id IN (select animal_id from Medical_Checkup);


-- c.DIFFERENCE --

--All species without an animal
select species_id, common_name
from Species
EXCEPT
select S.species_id, S.common_name
from Species S
INNER JOIN Animal A ON A.species_id = S.species_id;

--
select common_name
from Species
where species_id NOT IN (
	select species_id
	from Animal
);

--Enclosures without zookeepers in morning shift
select E.name
from Enclosure E
where E.enclosure_id NOT IN(
	select enclosure_id
	from Enclosure_Assignment 
	where shift_time = 'morning'
);


-- d.JOIN --

--First 3 oldest animals with: specie, enclosure, zone, age
select TOP 3 
A.name, S.common_name, E.name as Enclosure, Z.name as Zone, 
	   DATEDIFF(year, A.birth_date, GETDATE()) AS Age_years
from Animal A INNER JOIN Species S ON A.species_id = S.species_id
			  INNER JOIN Enclosure E ON A.enclosure_id = E.enclosure_id
			  INNER JOIN Zone Z ON E.zone_id = Z.zone_id
order by Age_years DESC;

--All species with their animals, including the ones without any animal
select S.common_name, A.name
from Species S LEFT JOIN Animal A ON S.species_id = A.species_id;

--All foods and their feedings
select F.name, FS.feeding_time
from Feeding_Schedule FS RIGHT JOIN Food F ON FS.food_id = F.food_id;

--All veterinarians and their medical checkups
select V.name, M.checkup_date
from Veterinarian V FULL JOIN Medical_Checkup M ON V.vet_id = M.vet_id;

--For each animal: what he eats 
--				 + what keepers work in his enclosure and schedule
select DISTINCT A.name as Animal,  F.name as Food, Z.name as Zookeeper, EA.shift_time as Shift_time,
				FS.feeding_quantity * F.cost_per_unit AS Meal_Cost
from Animal A INNER JOIN Feeding_Schedule FS ON A.animal_id = FS.animal_id
			  INNER JOIN Food F ON FS.food_id = F.food_id
			  INNER JOIN Enclosure_Assignment EA ON A.enclosure_id = EA.enclosure_id
			  INNER JOIN Zookeeper Z ON Z.zookeeper_id = EA.zookeeper_id
order by A.name;


-- e.IN with subquery --

--All animals from enclosures from Asia zone
select DISTINCT A.name as Animal
from Animal A
where A.enclosure_id IN (
	select E.enclosure_id 
	from Enclosure E
	where E.zone_id IN(
		select Z.zone_id 
		from Zone z
		where Z.name = 'Asia'
		)
);

--
select A.name as Animal
from Animal A
where A.enclosure_id IN (
	select E.enclosure_id 
	from Enclosure E INNER JOIN Zone Z ON E.zone_id = Z.zone_id 
	where Z.name = 'Asia'
);

--Keepers assigned to enclosures 
--which contain 'endangered' or 'vulnerable' species
select Z.name as Zookeeper
from Zookeeper Z
where Z.zookeeper_id IN(
	select EA.zookeeper_id
	from Enclosure_Assignment EA
	where EA.enclosure_id IN(
		select A.enclosure_id
		from Animal A
		where A.species_id IN(
			select S.species_id
			from Species S
			where S.conservation_status IN ('endangered', 'vulnerable')
		)
	)
);


-- f.EXISTS --

--ALL veterinarians with at least one checkup in the last 6 months
select V.name as vet
from Veterinarian V
where EXISTS(
	select *
	from Medical_Checkup MC
	where MC.vet_id = V.vet_id
		AND (MC.checkup_date BETWEEN DATEADD(month, -6, GETDATE()) AND GETDATE())
);

--All enclosures with at least one zookeeper with an evening shift
select E.name as Enclosure
from Enclosure E
where EXISTS(
	select *
    from Enclosure_Assignment EA
    where EA.enclosure_id = E.enclosure_id
        AND EA.shift_time = 'evening'
);


-- g.subquery in FROM --

--Average salary per role
--Just roles with average > 4000
select R.title, t.Average_salary, 
	   t.Average_salary - R.base_salary AS Bonus_Over_Base
from(
	select Z.role_id, AVG(Z.salary) as Average_salary
	from Zookeeper Z
	group by Z.role_id
) t
INNER JOIN Role R ON R.role_id = t.role_id
where NOT(t.Average_salary <= 4000);

--Number of animals per enclosure -> in a subquery in form
--Linked to enclosure name and zone name
select E.name as Enclosure, Z.name as Zone, t.number as Nr_Animals
from(
	select A.enclosure_id, COUNT(*) as number
	from Animal A
	group by A.enclosure_id
)t
INNER JOIN Enclosure E ON E.enclosure_id = t.enclosure_id
INNER JOIN Zone Z ON Z.zone_id = E.zone_id;


-- h.GROUP BY --

--First 3 species by animals number, then by name
select TOP 3
S.common_name, count(A.animal_id) as Number
from Species S
LEFT JOIN Animal A ON A.species_id = S.species_id
GROUP BY S.common_name
ORDER BY Number DESC, S.common_name;

--Zones with total capacity of enclosures > 12
--MIN & MAX capacity
select Z.name as Zone, SUM(E.capacity) as total, 
					   MIN(E.capacity) as minimum, MAX(E.capacity) as maximum,
					   Max(E.capacity) - MIN(E.capacity) AS capacity_range
from Zone Z
INNER JOIN Enclosure E ON Z.zone_id = E.zone_id
GROUP BY Z.name
HAVING SUM(E.capacity) > 12;

--Roles with AVG salary > zookeeper's AVG
--AVG salary per role
--AVG salary of all zookeepers
select R.title as Role, AVG(Z.salary) as avg_keepers
from Role R
INNER JOIN Zookeeper Z ON Z.role_id = R.role_id
GROUP BY R.title
HAVING AVG(Z.salary) > (select AVG(salary) from Zookeeper);

--Veterinarians with nr. of checkups > AVG vet checkups
select V.name, COUNT(MC.checkup_id) as nr_checkups
from Veterinarian V
INNER JOIN Medical_Checkup MC ON MC.vet_id = V.vet_id
GROUP BY V.name
HAVING COUNT(MC.checkup_id) > (
	select AVG(1.0 * t.nr)
	from(
		select COUNT(*) as nr
		from Medical_Checkup
		GROUP BY vet_id
	)t
);


-- i.ANY/ALL --

--Zookeepers who have salary > base_salary of 
--any role without zookeepers
select Z.name
from Zookeeper Z
where Z.salary > ANY (
	select base_salary
	from Role
	where role_id NOT IN(
			select role_id
			from Zookeeper 
	)
);

--MIN
select Z.name
from Zookeeper Z
where Z.salary > (
	select MIN(base_salary) 
	from Role
	where role_id NOT IN(
		select role_id
		from Zookeeper
	)
);

--Foods more expensive than foods given to Cici
select F.name
from Food F
where F.cost_per_unit > ALL(
	select F2.cost_per_unit
	from Food F2
	INNER JOIN Feeding_Schedule FS ON F2.food_id = FS.food_id
	where FS.animal_id = (
		select animal_id
		from Animal
		where name = 'Cici'
	)
);

--MAX
select F.name
from Food F
where F.cost_per_unit > (
	select MAX(F.cost_per_unit)
	from Food F2
	INNER JOIN Feeding_Schedule FS ON FS.food_id = F2.food_id
	where FS.animal_id = (
		select animal_id
		from Animal
		where name = 'Cici'
		)
);

--Animals fed at 18:00 or later
select A.name, FS.feeding_time
from Animal A
INNER JOIN  Feeding_Schedule FS ON FS.animal_id = A.animal_id
where FS.feeding_time = ANY(
	select feeding_time
	from Feeding_Schedule
	where feeding_time >= '18:00'
);

--
select name
from Animal
where animal_id = ANY(
	select animal_id
	from Feeding_Schedule
	where feeding_time >= '18:00'
);

--IN
select A.name, FS.feeding_time
from Animal A
INNER JOIN  Feeding_Schedule FS ON FS.animal_id = A.animal_id
where FS.feeding_time IN(
	select feeding_time
	from Feeding_Schedule
	where feeding_time >= '18:00'
);

--
select name
from Animal
where animal_id IN(
	select animal_id
	from Feeding_Schedule
	where feeding_time >= '18:00'
);

--Foods that don't appear in any feeding schedule
select name
from Food 
where food_id <> ALL(
	select food_id
	from Feeding_Schedule
);

--NOT IN
select name
from Food 
where food_id NOT IN(
	select food_id
	from Feeding_Schedule
);



-- DISTINCT --
select DISTINCT A.name
from Animal A
INNER JOIN Feeding_Schedule FS ON FS.animal_id = A.animal_id
where FS.feeding_quantity > 2;




-- ===================== REQUIREMENTS CHECKLIST =====================

-- a. UNION (2): UNION ALL -> a.1 | UNION -> a.2, a.4 | OR -> a.3, a.5
-- b. INTERSECT (2): INTERSECT -> b.1 | IN -> b.2 (same as b.1), b.4
-- c. DIFFERENCE (2): EXCEPT -> c.1 | NOT IN -> c.2 (same as c.1), c.3
-- d. JOIN (4): INNER, 3+ tables -> d.1 (4 tables) | LEFT -> d.2
--              RIGHT -> d.3 | FULL -> d.4
--              both m:n relationships -> d.5 (Food + Feeding_Schedule, Zookeeper + Enclosure_Assignment)
-- e. IN + subquery (2): e.2 | subquery inside subquery: e.1, e.3
-- f. EXISTS (2): f.1, f.2
-- g. subquery in FROM (2): g.1, g.2
-- h. GROUP BY (4): h.1 (COUNT, no HAVING)
--                  with HAVING: h.2 (SUM, MIN, MAX), h.3 (AVG), h.4 (COUNT)
--                  subquery in HAVING: h.3, h.4
-- i. ANY / ALL (4): > ANY i.1 (rewritten with MIN: i.2) | > ALL i.3 (rewritten with MAX: i.4)
--                   = ANY i.6 (rewritten with IN: i.8) | <> ALL i.9 (rewritten with NOT IN: i.10)

-- arithmetic expressions in the SELECT clause in at least 3 queries:
	--d.5 (feeding_quantity * cost_per_unit)
	--g.1 (Average_salary - base_salary)
	--d.1 (DATEDIFF - age; function only)
	--h.2 (MAX - MIN)

-- conditions with AND, OR, NOT, and parentheses in the WHERE clause in at least 3 queries:
	--a.5 (OR + parentheses)
	--f.1 (AND + parentheses)
	--g.1 (NOT + parentheses)
	--also: a.3 (OR), b.2 and b.4 (AND between two IN conditions), c.2, c.3, i.1 (NOT IN)
	
	--UPDATE statements:
	--	Role (IN)
	--	Zookeeper #1 (AND, <=, <)
	--	Zookeeper #2, UPDATE with JOIN (<)
	--	Enclosure (AND, =, NOT IN + subquery)
	--	Food (OR, LIKE, BETWEEN)
	--	Medical_Checkup (AND, IS NULL, >=)
	--	Feeding_Schedule (<>)

	--DELETE statements:
	--	Medical_Checkup (AND, IS NULL, <)
	--	Feeding_Schedule (AND, >, IN + subquery with HAVING, correlated subquery with MIN)
	--	Role (AND, NOT IN + subquery, <)

-- DISTINCT in at least 3 queries, ORDER BY in at least 2 queries, and TOP in at least 2 queries:
	--DISTINCT: a.5, d.5, e.1
	--ORDER BY: a.1, d.1, d.5, h.1
	--TOP: d.1 (3 oldest animals), h.1 (top 3 species by number of animals)

-- views (max 3 queries): not used






 

