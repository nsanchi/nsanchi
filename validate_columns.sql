-- Validation script: run this in your staging DB to list column definitions
-- for target tables used by Copy_System_Configuration. Use SSMS or sqlcmd.

SET NOCOUNT ON;

-- List of tables to inspect
DECLARE @tables TABLE (schema_name SYSNAME, table_name SYSNAME);
INSERT INTO @tables (schema_name, table_name) VALUES
('dbo','MC_Module_Interface'),
('dbo','MC_Scenes_InRooms'),
('dbo','MC_Scenes_LightingLoads'),
('dbo','MC_ClimateScene_Settings'),
('dbo','MC_Module_ScheduleEvents'),
('dbo','MC_DevicePortsConfig'),
('dbo','MC_ProgramTargets'),
('dbo','MC_ModuleSharedLoad'),
('dbo','MC_DINDLI_LoadAssignment'),
('dbo','MC_Module_Feeds'),
('dbo','MC_FixtureSerialNumber'),
('dbo','MC_Room_RoomGroup'),
('dbo','MC_Shade_Properties'),
('dbo','MC_DeviceProperties'),
('dbo','MC_Conditions'),
('dbo','MC_Variable_State'),
('dbo','MC_ConditionTargets'),
('dbo','MC_Expressions'),
('dbo','MC_System'),
('dbo','MC_ROOM'),
('dbo','MC_Enclosure'),
('dbo','MC_Processor'),
('dbo','MC_Gateways'),
('dbo','MC_Module'),
('dbo','MC_ControlStation'),
('dbo','MC_Interface'),
('dbo','MC_Fixture'),
('dbo','MC_LoadSchedule'),
('dbo','MC_Scenes'),
('dbo','MC_Programmable_Actions');

DECLARE @s SYSNAME, @t SYSNAME;
DECLARE c CURSOR FOR SELECT schema_name, table_name FROM @tables;
OPEN c;
FETCH NEXT FROM c INTO @s, @t;
WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT '----- ' + @s + '.' + @t + ' -----';
    SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE, ORDINAL_POSITION
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = @s AND TABLE_NAME = @t
    ORDER BY ORDINAL_POSITION;

    FETCH NEXT FROM c INTO @s, @t;
END
CLOSE c; DEALLOCATE c;

PRINT 'Validation complete.';
