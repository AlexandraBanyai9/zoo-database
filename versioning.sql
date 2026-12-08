USE ZOO;
GO


---- A3 ----

IF OBJECT_ID('Version_Table', 'U') IS NULL
BEGIN
	create table Version_Table(
		current_version int not null
	);
END;

IF NOT EXISTS (SELECT * FROM Version_Table)
BEGIN
	insert into Version_Table(current_version) values
		(0);
END;


---- g. CREATE / DROP A TABLE ----
GO
CREATE OR ALTER PROCEDURE do_CreateAnimalWeight
AS
BEGIN
IF OBJECT_ID('Animal_Weight', 'U') IS NULL	  -- 'U' = user table 
	BEGIN
		create table Animal_Weight(
			animal_id int not null,
			weight_date date not null,
			weight_kg decimal(6,2) not null
		);
	END
ELSE
	BEGIN
		print 'Table Animal_Weight already exists'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_CreateAnimalWeight
AS
BEGIN
IF OBJECT_ID('Animal_Weight', 'U') IS NOT NULL
	BEGIN
		drop table Animal_Weight
	END
ELSE
	BEGIN
		print 'Table Animal_Weight does not exist'
	END
END
GO


---- d. ADD / REMOVE A PRIMARY KEY ----
CREATE OR ALTER PROCEDURE do_AddPrimaryKeyAnimalWeight
AS
BEGIN
IF OBJECT_ID('PK_Animal_Weight', 'PK') IS NULL
	BEGIN	
		alter table Animal_Weight 
		add constraint PK_Animal_Weight PRIMARY KEY (animal_id, weight_date)
	END
ELSE
	BEGIN
		print 'PK_Animal_Weight already exists'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_AddPrimaryKeyAnimalWeight
AS
BEGIN
IF OBJECT_ID('PK_Animal_Weight', 'PK') IS NOT NULL
	BEGIN	
		alter table Animal_Weight
		drop constraint PK_Animal_Weight
	END
ELSE
	BEGIN
		print 'PK_Animal_Weight does not exist'
	END
END
GO


---- f. ADD / REMOVE A FOREIGN KEY ----
CREATE OR ALTER PROCEDURE do_AddForeignKeyAnimalWeight
AS
BEGIN
IF OBJECT_ID('FK_Animal_Weight_Animal', 'F') IS NULL
	BEGIN	
		alter table Animal_Weight
		add constraint FK_Animal_Weight_Animal FOREIGN KEY (animal_id) references Animal(animal_id)
	END
ELSE
	BEGIN
		print 'FK_Animal_Weight_Animal already exists'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_AddForeignKeyAnimalWeight
AS
BEGIN
IF OBJECT_ID('FK_Animal_Weight_Animal', 'F') IS NOT NULL
	BEGIN	
		alter table Animal_Weight
		drop constraint FK_Animal_Weight_Animal
	END
ELSE
	BEGIN
		print 'FK_Animal_Weight_Animal does not exist'
	END
END
GO


---- a. MODIFY THE TYPE OF A COLUMN ----
CREATE OR ALTER PROCEDURE do_ModifyColumnTypeZoneDescription
AS
BEGIN
IF COL_LENGTH('Zone', 'description') = 150
	BEGIN	
		alter table Zone
		alter column description varchar(300) not null
	END
ELSE
	BEGIN
		print 'Zone.description is not varchar(150), nothing changed'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_ModifyColumnTypeZoneDescription
AS
BEGIN
IF COL_LENGTH('Zone', 'description') = 300
	BEGIN	
		alter table Zone
		alter column description varchar(150) not null
	END
ELSE
	BEGIN
		print 'Zone.description is not varchar(300), nothing changed'
	END
END
GO


---- b. ADD / REMOVE A COLUMN ----
CREATE OR ALTER PROCEDURE do_AddColumnEmailVeterinarian
AS
BEGIN
IF COL_LENGTH('Veterinarian', 'email') IS NULL
	BEGIN	
		alter table Veterinarian
		add email varchar(50) 
	END
ELSE
	BEGIN
		print 'Veterinarian.email already exists'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_AddColumnEmailVeterinarian
AS
BEGIN
IF COL_LENGTH('Veterinarian', 'email') IS NOT NULL
	BEGIN	
		alter table Veterinarian
		drop column email
	END
ELSE
	BEGIN
		print 'Veterinarian.email does not exist'
	END
END
GO


---- c. ADD / REMOVE A DEFAULT CONSTRAINT ----
CREATE OR ALTER PROCEDURE do_AddDefaultEnclosureType
AS
BEGIN
IF OBJECT_ID('DF_Enclosure_type', 'D') IS NULL
	BEGIN	
		alter table Enclosure
		add constraint DF_Enclosure_type DEFAULT 'outdoor' for type
	END
ELSE
	BEGIN
		print 'DF_Enclosure_type already exists'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_AddDefaultEnclosureType
AS
BEGIN
IF OBJECT_ID('DF_Enclosure_type', 'D') IS NOT NULL
	BEGIN	
		alter table Enclosure
		drop constraint DF_Enclosure_type 
	END
ELSE
	BEGIN
		print 'DF_Enclosure_type does not exist'
	END
END
GO


---- e. ADD / REMOVE A CANDIDATE KEY ----
CREATE OR ALTER PROCEDURE do_AddCandidateKeySpeciesScientificName
AS
BEGIN
IF OBJECT_ID('UQ_Species_scientific_name', 'UQ') IS NULL
	BEGIN	
		alter table Species
		add constraint UQ_Species_scientific_name UNIQUE (scientific_name)
	END
ELSE
	BEGIN
		print 'UQ_Species_scientific_name already exists'
	END
END
GO


CREATE OR ALTER PROCEDURE undo_AddCandidateKeySpeciesScientificName
AS
BEGIN
IF OBJECT_ID('UQ_Species_scientific_name', 'UQ') IS NOT NULL
	BEGIN	
		alter table Species
		drop constraint UQ_Species_scientific_name 
	END
ELSE
	BEGIN
		print 'UQ_Species_scientific_name does not exist'
	END
END
GO



---- CORRESPONDENCE TABLE : version + procedures ----
IF OBJECT_ID('Version_Procedures', 'U') IS NULL
BEGIN
	create table Version_Procedures(
		version int constraint PK_Version_Procedures primary key,
		do_proc varchar(100) not null,
		undo_proc varchar(100) not null
	);
END;

select * from Version_Procedures;

IF NOT EXISTS (select * from Version_Procedures)
BEGIN
	insert into Version_Procedures (version, do_proc, undo_proc) values
		(1, 'do_CreateAnimalWeight',                  'undo_CreateAnimalWeight'),
		(2, 'do_AddPrimaryKeyAnimalWeight',           'undo_AddPrimaryKeyAnimalWeight'),
		(3, 'do_AddForeignKeyAnimalWeight',           'undo_AddForeignKeyAnimalWeight'),
		(4, 'do_ModifyColumnTypeZoneDescription',     'undo_ModifyColumnTypeZoneDescription'),
		(5, 'do_AddColumnEmailVeterinarian',          'undo_AddColumnEmailVeterinarian'),
		(6, 'do_AddDefaultEnclosureType',             'undo_AddDefaultEnclosureType'),
		(7, 'do_AddCandidateKeySpeciesScientificName','undo_AddCandidateKeySpeciesScientificName');
END



GO
CREATE OR ALTER PROCEDURE usp_GoToVersion (@version int)
AS
BEGIN
	DECLARE @current int, @max int, @proc varchar(100)
	select @current = current_version from Version_Table
	select @max = MAX(version) from Version_Procedures

	IF @version < 0 OR @version > @max
	BEGIN
		RAISERROR('Version out of bounds', 16, 1)
		RETURN
	END

	WHILE @current < @version
	BEGIN
		set @current = @current + 1
		select @proc = do_proc from Version_Procedures where version = @current
		
		BEGIN TRY
			EXEC @proc

			update Version_Table
			set current_version = @current
		END TRY
		BEGIN CATCH
			PRINT 'Failed at version ' + CAST(@current as varchar(10));
			THROW;
		END CATCH

		print 'Database updated to version ' + CAST(@current as varchar(10))
	END

	WHILE @current > @version
	BEGIN
		select @proc = undo_proc from Version_Procedures where version = @current

		BEGIN TRY
			EXEC @proc
			set @current = @current - 1
			update Version_Table
			set current_version = @current
		END TRY
		BEGIN CATCH
			PRINT 'Failed at version ' + CAST(@current as varchar(10));
			THROW;
		END CATCH

		print 'Database reverted to version ' + CAST(@current as varchar(10))
	END
END
GO



---- TESTS ----

CREATE OR ALTER PROCEDURE usp_ShowState
AS
BEGIN
	SELECT
		(SELECT current_version FROM Version_Table)                                AS version,
		IIF(OBJECT_ID('Animal_Weight', 'U') IS NOT NULL, 'yes', 'no')              AS animal_weight,
		IIF(OBJECT_ID('PK_Animal_Weight', 'PK') IS NOT NULL, 'yes', 'no')          AS pk,
		IIF(OBJECT_ID('FK_Animal_Weight_Animal', 'F') IS NOT NULL, 'yes', 'no')     AS fk,
		COL_LENGTH('Zone', 'description')                                          AS zone_desc_len,
		IIF(COL_LENGTH('Veterinarian', 'email') IS NOT NULL, 'yes', 'no')          AS vet_email,
		IIF(OBJECT_ID('DF_Enclosure_type', 'D') IS NOT NULL, 'yes', 'no')          AS df,
		IIF(OBJECT_ID('UQ_Species_scientific_name', 'UQ') IS NOT NULL, 'yes', 'no') AS uq
END
GO

---- V0 ----
EXEC usp_ShowState;
GO



---- step by step ----
EXEC usp_GoToVersion 1;  EXEC usp_ShowState;
EXEC usp_GoToVersion 2;  EXEC usp_ShowState;
EXEC usp_GoToVersion 3;  EXEC usp_ShowState;
EXEC usp_GoToVersion 4;  EXEC usp_ShowState;
EXEC usp_GoToVersion 5;  EXEC usp_ShowState;
EXEC usp_GoToVersion 6;  EXEC usp_ShowState;
EXEC usp_GoToVersion 7;  EXEC usp_ShowState;
EXEC usp_GoToVersion 6;  EXEC usp_ShowState;
EXEC usp_GoToVersion 5;  EXEC usp_ShowState;
EXEC usp_GoToVersion 4;  EXEC usp_ShowState;
EXEC usp_GoToVersion 3;  EXEC usp_ShowState;
EXEC usp_GoToVersion 2;  EXEC usp_ShowState;
EXEC usp_GoToVersion 1;  EXEC usp_ShowState;
EXEC usp_GoToVersion 0;  EXEC usp_ShowState;
GO


---- big steps ----
EXEC usp_GoToVersion 7;  EXEC usp_ShowState;   -- 0 -> 7
EXEC usp_GoToVersion 0;  EXEC usp_ShowState;   -- 7 -> 0
EXEC usp_GoToVersion 3;  EXEC usp_ShowState;   -- 0 -> 3
EXEC usp_GoToVersion 3;  EXEC usp_ShowState;   -- 3 -> 3: nu se întâmplă nimic, niciun mesaj
EXEC usp_GoToVersion 7;  EXEC usp_ShowState;   -- 3 -> 7 (aplică doar v4..v7)
EXEC usp_GoToVersion 3;  EXEC usp_ShowState;   -- 7 -> 3 (anulează doar v7..v4)
EXEC usp_GoToVersion 0;  EXEC usp_ShowState;
GO


---- invalid values ----
EXEC usp_GoToVersion 8;
EXEC usp_GoToVersion 9;
EXEC usp_GoToVersion -1;
EXEC usp_ShowState;
GO


---- PK, FK, DF, UQ ----
EXEC usp_GoToVersion 7;
GO

DECLARE @a int = (SELECT TOP 1 animal_id FROM Animal);
DECLARE @z int = (SELECT TOP 1 zone_id FROM Zone);
DECLARE @sci varchar(100) = (SELECT TOP 1 scientific_name FROM Species);
 

BEGIN TRAN;

EXEC do_AddPrimaryKeyAnimalWeight;  
		INSERT INTO Animal_Weight (animal_id, weight_date, weight_kg) VALUES (@a, '2026-02-02', 10.50)
		BEGIN TRY
			INSERT INTO Animal_Weight (animal_id, weight_date, weight_kg) VALUES (@a, '2026-02-02', 11.00)
		END TRY
		BEGIN CATCH
			PRINT '(PK): ' + ERROR_MESSAGE();
		END CATCH;


EXEC do_AddForeignKeyAnimalWeight; 
	BEGIN TRY
		INSERT INTO Animal_Weight (animal_id, weight_date, weight_kg) VALUES (-999, '2026-01-02', 5.00);
	END TRY
	BEGIN CATCH
		PRINT '(FK): ' + ERROR_MESSAGE();
	END CATCH;
     

EXEC do_AddDefaultEnclosureType;  
	INSERT INTO Enclosure (zone_id, name, capacity) VALUES (@z, 'TEST_ENCLOSURE', 5);
	SELECT type AS default_outdoor FROM Enclosure WHERE name = 'TEST_ENCLOSURE';


EXEC do_AddCandidateKeySpeciesScientificName;
	BEGIN TRY
	INSERT INTO Species (common_name, scientific_name, diet_type, conservation_status)
	VALUES ('Test species', @sci, 'herbivore', 'vulnerable');
END TRY
BEGIN CATCH
	PRINT '(UNIQUE): ' + ERROR_MESSAGE();
END CATCH;

ROLLBACK;
GO


