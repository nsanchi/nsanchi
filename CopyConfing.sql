
/****** Object:  StoredProcedure [dbo].[Copy_System_Configuration]    Script Date: 12/17/2025 2:06:55 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[Copy_System_Configuration]
@System_Id UniqueIdentifier, @SystemFormat nvarchar(max), @EmployeeId UniqueIdentifier,@IsSerialNumberCopied bit
AS

BEGIN
      BEGIN TRANSACTION;
	   BEGIN try
			CREATE TABLE #OldDetails (Old_Id UniqueIdentifier, New_Id UniqueIdentifier, TableType varchar(50) );

						Declare @New_System_Id UniqueIdentifier
						DECLARE @LoadScheduleColumns NVARCHAR(MAX);
						DECLARE @tempQuery NVARCHAR(MAX);
						Insert into #OldDetails 
						select Id, NEWID(), 'Processor' from MC_Processor where [SystemId]=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'System' from MC_System where Id=@System_Id union
						select Id, NEWID(), 'Room' from MC_Room where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Enclosure' from MC_Enclosure where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Module' from MC_Module where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'LoadSchedule' from MC_LoadSchedule where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Gateway' from MC_Gateways where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'ControlStation' from [MC_ControlStation] Where SystemId=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Interface' from MC_Interface where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Scene' from MC_Scenes where System_Id=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Fixture' from MC_Fixture where SystemId=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Program' from MC_Program where SystemId=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'RoomGroup' from MC_RoomGroup where SystemId=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'ShadeGroup' from MC_ShadeGroup where [SystemId]=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'InportConfiguration' from MC_Import_Configuration where [SystemId]=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'ProgrammableActions' from MC_Programmable_Actions where [SystemId]=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Variables' from MC_Variables where [SystemId]=@System_Id and IsDeleted=0 union
						select Id, NEWID(), 'Conditions' from MC_Conditions where [SystemId]=@System_Id and IsDeleted=0  union
						select Id, NEWID(), 'ModuleFeeds' from [dbo].[MC_Module_Feeds] where Module_Id in (select Id from MC_Module where System_Id=@System_Id and IsDeleted = 0) and IsDeleted=0 

						---Module Interface Details---

						select * into #ConfigModuleInterfaceCopyDetails from MC_Module_Interface 
						where ModuleId in (select Old_Id from #OldDetails where TableType='Module')
						and InterfaceId in (select Old_Id from #OldDetails where TableType='Interface')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigModuleInterfaceCopyDetails a 
						INNER JOIN #ConfigModuleInterfaceCopyDetails b on a.Id = b.Id

						---Scene In Rooms Details---
						select *  into #ConfigSceneInRoomCopyDetails from MC_Scenes_InRooms 
						where Scene_Id in (select Old_Id from #OldDetails where TableType='Scene')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigSceneInRoomCopyDetails a 
						INNER JOIN #ConfigSceneInRoomCopyDetails b on a.Id = b.Id

						---Scene Lighting Load Details---
						select * into #ConfigSceneLightingLoadCopyDetails 
						from MC_Scenes_LightingLoads where Scene_Id in (select Old_Id from #OldDetails where TableType='Scene')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigSceneLightingLoadCopyDetails a 
						INNER JOIN #ConfigSceneLightingLoadCopyDetails b on a.Id = b.Id

						---Climate Scene Settings Details---
						select * into #ConfigClimateSceneSettingsCopyDetails 
						from MC_ClimateScene_Settings where ScenesId in (select Old_Id from #OldDetails where TableType='Scene')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigClimateSceneSettingsCopyDetails a 
						INNER JOIN #ConfigClimateSceneSettingsCopyDetails b on a.Id = b.Id

						---DevicePortsConfig
						select * into #ConfigDevicePortsConfig 
						from MC_DevicePortsConfig where ModuleId in (select Old_Id from #OldDetails where TableType='Module')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigDevicePortsConfig a 
						INNER JOIN #ConfigDevicePortsConfig b on a.Id = b.Id

						---MC_Module_Schedule_Events
						select * into #ConfigModuleScheduleEventsCopyDetails 
						from MC_Module_ScheduleEvents where ModuleId in (select Old_Id from #OldDetails where TableType='Module')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigModuleScheduleEventsCopyDetails a 
						INNER JOIN #ConfigModuleScheduleEventsCopyDetails b on a.Id = b.Id

						---Program Target Details---
						select * into #ConfigProgramTargetDetails from MC_ProgramTargets 
						where ProgramId in (select Old_Id from #OldDetails where TableType='Program')

						Update a  set a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigProgramTargetDetails a 
						INNER JOIN #ConfigProgramTargetDetails b on a.Id = b.Id

						-----DMX Loads Assignment ----
						Select * into #ConfigModuleSharedLoadCopyDetails From [dbo].[MC_ModuleSharedLoad] Where 
						ModuleId in (select Old_Id from #OldDetails where TableType='Module')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigModuleSharedLoadCopyDetails a 
						INNER JOIN #ConfigModuleSharedLoadCopyDetails b on a.Id = b.Id

						-----DLI Loads Assignment ----
						Select * into #ConfigDINDLILoadAssignmentCopyDetails From [dbo].MC_DINDLI_LoadAssignment Where 
						ModuleId in (select Old_Id from #OldDetails where TableType='Module')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigDINDLILoadAssignmentCopyDetails a 
						INNER JOIN #ConfigDINDLILoadAssignmentCopyDetails b on a.Id = b.Id

						-----DLI Feeds data ----
						Select * into #ConfigModuleFeedsCopyDetails From [dbo].[MC_Module_Feeds] Where 
						Id in (select Old_Id from #OldDetails where TableType='ModuleFeeds')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigModuleFeedsCopyDetails a 
						INNER JOIN #ConfigModuleFeedsCopyDetails b on a.Id = b.Id

						-----Fixture Serial Number ----
						Select * into #ConfigFixtureSerialNumberCopyDetails 
						FROM [dbo].[MC_FixtureSerialNumber] 
						Where LoadId in (select Old_Id from #OldDetails where 
						TableType='LoadSchedule')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigFixtureSerialNumberCopyDetails a 
						INNER JOIN #ConfigFixtureSerialNumberCopyDetails b on a.Id = b.Id

						-----Room Room Group----
						Select * into #ConfigRoomRoomGroupCopyDetails 
						FROM [dbo].[MC_Room_RoomGroup] Where RoomId in (select Old_Id from #OldDetails 
						where TableType='Room') and RoomGroupId in (select Old_Id from #OldDetails where TableType='RoomGroup')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigRoomRoomGroupCopyDetails a 
						INNER JOIN #ConfigRoomRoomGroupCopyDetails b on a.Id = b.Id

						-----Processor Details----
						Select * into #ConfigProcessorCopyDetails 
						FROM [dbo].[MC_Processor] Where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigProcessorCopyDetails a 
						INNER JOIN #ConfigProcessorCopyDetails b on a.Id = b.Id

						-----Shade Properties----
						Select * into #ConfigShadePropertiesCopyDetails From [dbo].[MC_Shade_Properties] 
						Where ShadeId in (select Old_Id from #OldDetails where TableType='Module')

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigShadePropertiesCopyDetails a 
						INNER JOIN #ConfigShadePropertiesCopyDetails b on a.Id = b.Id

						---Scene In Rooms Details---
						select *  into #ConfigActionInRoomCopyDetails from MC_Action_InRooms 
						where ActionId in (select Old_Id from #OldDetails where TableType='ProgrammableActions')

						---DeviceProperties details
						select * into #ConfigDevicePropertiesCopyDetails from MC_DeviceProperties
						where DeviceId in (select Old_Id from #OldDetails where TableType in ('Module','Gateway'))

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId
						FROM #ConfigDevicePropertiesCopyDetails a 
						INNER JOIN #ConfigDevicePropertiesCopyDetails b on a.Id = b.Id

						---Variable State Details---
						select *  into #ConfigVariableStateCopyDetails from MC_Variable_State 
						where VariableId in (select Old_Id from #OldDetails where TableType='Variables')

						---ConditionTargets Details---
						select *  into #ConfigConditionTargetsCopyDetails from MC_ConditionTargets 
						where ConditionsId in (select Old_Id from #OldDetails where TableType='Conditions')

						---Expressions Details---
						select *  into #ConfigExpressionsCopyDetails from MC_Expressions 
						where ConditionsId in (select Old_Id from #OldDetails where TableType='Conditions')

						----Snapshot Details----
						--MC_System
						select * into #ConfigSystemCopyDetails from MC_System where Id=@System_Id

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigSystemCopyDetails a 
						INNER JOIN #ConfigSystemCopyDetails b on a.Id = b.Id

						--MC_RoomGroup
						select * into #ConfigRoomGroupCopyDetails from MC_RoomGroup 
						where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigRoomGroupCopyDetails a 
						INNER JOIN #ConfigRoomGroupCopyDetails b on a.Id = b.Id

						--MC_Room
						select * into #ConfigRoomCopyDetails from MC_ROOM where System_Id=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigRoomCopyDetails a 
						INNER JOIN #ConfigRoomCopyDetails b on a.Id = b.Id

						--[dbo].[MC_Enclosure]
						select * into #ConfigEncCopyDetails from MC_Enclosure where System_Id=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigEncCopyDetails a 
						INNER JOIN #ConfigEncCopyDetails b on a.Id = b.Id

						--[dbo].[MC_Gateways]
						select *  into #ConfigGatewayCopyDetails from MC_Gateways where 
						System_Id=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigGatewayCopyDetails a 
						INNER JOIN #ConfigGatewayCopyDetails b on a.Id = b.Id

						--[dbo].[MC_ShadeGroup]
						select * into #ConfigShadeGroupCopyDetails 
						from [dbo].[MC_ShadeGroup] where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigShadeGroupCopyDetails a 
						INNER JOIN #ConfigShadeGroupCopyDetails b on a.Id = b.Id

						--[dbo].[MC_Module]
						select *  into #ConfigModuleCopyDetails 
						from MC_Module where System_Id=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigModuleCopyDetails a 
						INNER JOIN #ConfigModuleCopyDetails b on a.Id = b.Id

						--[dbo].[MC_ControlStation]
						select * into #ConfigControlStationDetails from MC_ControlStation where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigControlStationDetails a 
						INNER JOIN #ConfigControlStationDetails b on a.Id = b.Id

						--[dbo].[MC_Interface]
						select * into #ConfigInterfaceCopyDetails from MC_Interface where System_Id=@System_Id and IsDeleted=0 

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigInterfaceCopyDetails a 
						INNER JOIN #ConfigInterfaceCopyDetails b on a.Id = b.Id

						---[dbo].[MC_Fixture]
						select * into #ConfigFixtureCopyDetails 
						from MC_Fixture where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigFixtureCopyDetails a 
						INNER JOIN #ConfigFixtureCopyDetails b on a.Id = b.Id

						--[dbo].[MC_LoadSchedule]
						--add row order to preserve the sort order for loads
						SELECT @LoadScheduleColumns = STRING_AGG(QUOTENAME(column_name), ', ') FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MC_LoadSchedule' AND TABLE_SCHEMA = 'dbo'
						SELECT *, ROW_NUMBER() OVER (ORDER BY Created) AS row_order into #ConfigLoadCopyDetails from MC_LoadSchedule where System_Id=@System_Id and IsDeleted=0

						--adds a 10-millisecond increment per row.
						Update a  set Created=DATEADD(MILLISECOND, a.row_order * 10, GETDATE()), LastModified=DATEADD(MILLISECOND, a.row_order * 10, GETDATE()), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigLoadCopyDetails a 
						INNER JOIN #ConfigLoadCopyDetails b on a.Id = b.Id

						--[dbo].[MC_Scenes]
						select * into #ConfigSceneCopyDetails from MC_Scenes where System_Id=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigSceneCopyDetails a 
						INNER JOIN #ConfigSceneCopyDetails b on a.Id = b.Id

						---[dbo].[MC_Programmable_Actions]
						select * into #ConfigProgrammableActionsCopyDetails from MC_Programmable_Actions where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigProgrammableActionsCopyDetails a 
						INNER JOIN #ConfigProgrammableActionsCopyDetails b on a.Id = b.Id

						--[dbo].[MC_Program]
						select * into #ConfigProgramCopyDetails from MC_Program where SystemId=@System_Id and IsDeleted=0

						Update a  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId,a.PLUID= case when a.PLUID is null then b.Id else a.PLUID end
						FROM #ConfigProgramCopyDetails a 
						INNER JOIN #ConfigProgramCopyDetails b on a.Id = b.Id

						--[dbo].[MC_Import_Configuration]
						select * into #ConfigImportConfigurationCopyDetails from [dbo].[MC_Import_Configuration] where SystemId=@System_Id and IsDeleted=0

						Update #ConfigImportConfigurationCopyDetails  set Created=GetDate(), LastModified=GetDate(), LastModifiedBy=@EmployeeId

						--[dbo].[MC_Variables]
						select * into #ConfigVariablesCopyDetails from [dbo].[MC_Variables] where SystemId=@System_Id and IsDeleted=0

							  SET NOCOUNT ON;
							  DECLARE @Now DATETIME2(3) = SYSUTCDATETIME();

							  BEGIN TRANSACTION;
							  BEGIN TRY
									CREATE TABLE #OldDetails (
										Old_Id UNIQUEIDENTIFIER NOT NULL,
										New_Id UNIQUEIDENTIFIER NOT NULL,
										TableType VARCHAR(50) NOT NULL
									);
									CREATE CLUSTERED INDEX IX_OldDetails_OldId ON #OldDetails(Old_Id);

									DECLARE @New_System_Id UNIQUEIDENTIFIER;
									DECLARE @LoadScheduleColumns NVARCHAR(MAX);
									DECLARE @tempQuery NVARCHAR(MAX);
									DECLARE @cols NVARCHAR(MAX);

									INSERT INTO #OldDetails (Old_Id, New_Id, TableType)
									SELECT Id, NEWID(), 'Processor' FROM MC_Processor WHERE [SystemId]=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'System' FROM MC_System WHERE Id=@System_Id
									UNION ALL
									SELECT Id, NEWID(), 'Room' FROM MC_Room WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Enclosure' FROM MC_Enclosure WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Module' FROM MC_Module WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'LoadSchedule' FROM MC_LoadSchedule WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Gateway' FROM MC_Gateways WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'ControlStation' FROM [MC_ControlStation] WHERE SystemId=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Interface' FROM MC_Interface WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Scene' FROM MC_Scenes WHERE System_Id=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Fixture' FROM MC_Fixture WHERE SystemId=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Program' FROM MC_Program WHERE SystemId=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'RoomGroup' FROM MC_RoomGroup WHERE SystemId=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'ShadeGroup' FROM MC_ShadeGroup WHERE [SystemId]=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'InportConfiguration' FROM MC_Import_Configuration WHERE [SystemId]=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'ProgrammableActions' FROM MC_Programmable_Actions WHERE [SystemId]=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Variables' FROM MC_Variables WHERE [SystemId]=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'Conditions' FROM MC_Conditions WHERE [SystemId]=@System_Id AND IsDeleted=0
									UNION ALL
									SELECT Id, NEWID(), 'ModuleFeeds' FROM [dbo].[MC_Module_Feeds]
										WHERE Module_Id IN (SELECT Id FROM MC_Module WHERE System_Id=@System_Id AND IsDeleted = 0) AND IsDeleted=0;

									-- Example: Module Interface temp set (explicit columns preferred where possible)
									SELECT Id, ModuleId, InterfaceId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigModuleInterfaceCopyDetails
									FROM MC_Module_Interface
									WHERE ModuleId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Module')
									  AND InterfaceId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Interface');
									CREATE CLUSTERED INDEX IX_ConfigModuleInterface_Id ON #ConfigModuleInterfaceCopyDetails(Id);
									UPDATE #ConfigModuleInterfaceCopyDetails
									SET Created = @Now,
										LastModified = @Now,
										LastModifiedBy = @EmployeeId,
										PLUID = ISNULL(PLUID, Id);

									-- Scene in rooms
									SELECT Id, Scene_Id, Room_Id, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigSceneInRoomCopyDetails
									FROM MC_Scenes_InRooms
									WHERE Scene_Id IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Scene');
									CREATE CLUSTERED INDEX IX_ConfigSceneInRoom_Id ON #ConfigSceneInRoomCopyDetails(Id);
									UPDATE #ConfigSceneInRoomCopyDetails
									SET Created = @Now,
										LastModified = @Now,
										LastModifiedBy = @EmployeeId,
										PLUID = ISNULL(PLUID, Id);

									-- Scene lighting loads
									SELECT Id, Scene_Id, TargetId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigSceneLightingLoadCopyDetails
									FROM MC_Scenes_LightingLoads
									WHERE Scene_Id IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Scene');
									CREATE CLUSTERED INDEX IX_ConfigSceneLightingLoad_Id ON #ConfigSceneLightingLoadCopyDetails(Id);
									UPDATE #ConfigSceneLightingLoadCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Climate scene settings
									SELECT Id, ScenesId, ModuleId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigClimateSceneSettingsCopyDetails
									FROM MC_ClimateScene_Settings
									WHERE ScenesId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Scene');
									CREATE CLUSTERED INDEX IX_ConfigClimateSceneSettings_Id ON #ConfigClimateSceneSettingsCopyDetails(Id);
									UPDATE #ConfigClimateSceneSettingsCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Device ports
									SELECT Id, ModuleId, PortId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigDevicePortsConfig
									FROM MC_DevicePortsConfig
									WHERE ModuleId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Module');
									CREATE CLUSTERED INDEX IX_ConfigDevicePortsConfig_Id ON #ConfigDevicePortsConfig(Id);
									UPDATE #ConfigDevicePortsConfig
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Module schedule events
									SELECT Id, ModuleId, EventType, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigModuleScheduleEventsCopyDetails
									FROM MC_Module_ScheduleEvents
									WHERE ModuleId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Module');
									CREATE CLUSTERED INDEX IX_ConfigModuleScheduleEvents_Id ON #ConfigModuleScheduleEventsCopyDetails(Id);
									UPDATE #ConfigModuleScheduleEventsCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Program targets
									SELECT Id, ProgramId, TargetId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigProgramTargetDetails
									FROM MC_ProgramTargets
									WHERE ProgramId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Program');
									CREATE CLUSTERED INDEX IX_ConfigProgramTarget_Id ON #ConfigProgramTargetDetails(Id);
									UPDATE #ConfigProgramTargetDetails
									SET PLUID = ISNULL(PLUID, Id);

									-- Module shared loads
									SELECT Id, ModuleId, ParentModuleId, LoadId, AssignmentGroupId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigModuleSharedLoadCopyDetails
									FROM [dbo].[MC_ModuleSharedLoad]
									WHERE ModuleId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Module');
									CREATE CLUSTERED INDEX IX_ConfigModuleSharedLoad_Id ON #ConfigModuleSharedLoadCopyDetails(Id);
									UPDATE #ConfigModuleSharedLoadCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Module feeds
									SELECT Id, Module_Id, Room_Id, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigModuleFeedsCopyDetails
									FROM [dbo].[MC_Module_Feeds]
									WHERE Id IN (SELECT Old_Id FROM #OldDetails WHERE TableType='ModuleFeeds');
									CREATE CLUSTERED INDEX IX_ConfigModuleFeeds_Id ON #ConfigModuleFeedsCopyDetails(Id);
									UPDATE #ConfigModuleFeedsCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Fixture serial numbers
									SELECT Id, LoadId, SerialNumber, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigFixtureSerialNumberCopyDetails
									FROM [dbo].[MC_FixtureSerialNumber]
									WHERE LoadId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='LoadSchedule');
									CREATE CLUSTERED INDEX IX_ConfigFixtureSerialNumber_Id ON #ConfigFixtureSerialNumberCopyDetails(Id);
									UPDATE #ConfigFixtureSerialNumberCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Room-RoomGroup
									SELECT Id, RoomId, RoomGroupId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigRoomRoomGroupCopyDetails
									FROM [dbo].[MC_Room_RoomGroup]
									WHERE RoomId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Room')
									  AND RoomGroupId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='RoomGroup');
									CREATE CLUSTERED INDEX IX_ConfigRoomRoomGroup_Id ON #ConfigRoomRoomGroupCopyDetails(Id);
									UPDATE #ConfigRoomRoomGroupCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Processors
									SELECT Id, SystemId, RoomId, EnclosureId, SerialNumber, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigProcessorCopyDetails
									FROM [dbo].[MC_Processor]
									WHERE SystemId=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigProcessor_Id ON #ConfigProcessorCopyDetails(Id);
									UPDATE #ConfigProcessorCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Shade properties
									SELECT Id, ShadeId, PropertyName, PropertyValue, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigShadePropertiesCopyDetails
									FROM [dbo].[MC_Shade_Properties]
									WHERE ShadeId IN (SELECT Old_Id FROM #OldDetails WHERE TableType='Module');
									CREATE CLUSTERED INDEX IX_ConfigShadeProperties_Id ON #ConfigShadePropertiesCopyDetails(Id);
									UPDATE #ConfigShadePropertiesCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Device properties
									SELECT Id, DeviceId, Name, Value, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigDevicePropertiesCopyDetails
									FROM MC_DeviceProperties
									WHERE DeviceId IN (SELECT Old_Id FROM #OldDetails WHERE TableType IN ('Module','Gateway'));
									CREATE CLUSTERED INDEX IX_ConfigDeviceProperties_Id ON #ConfigDevicePropertiesCopyDetails(Id);
									UPDATE #ConfigDevicePropertiesCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId;

									-- System snapshot
									SELECT Id, SystemName, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigSystemCopyDetails
									FROM MC_System WHERE Id=@System_Id;
									CREATE CLUSTERED INDEX IX_ConfigSystem_Id ON #ConfigSystemCopyDetails(Id);
									UPDATE #ConfigSystemCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Room groups
									SELECT Id, SystemId, Name, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigRoomGroupCopyDetails
									FROM MC_RoomGroup WHERE SystemId=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigRoomGroup_Id ON #ConfigRoomGroupCopyDetails(Id);
									UPDATE #ConfigRoomGroupCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Rooms
									SELECT Id, System_Id, Name, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigRoomCopyDetails
									FROM MC_ROOM WHERE System_Id=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigRoom_Id ON #ConfigRoomCopyDetails(Id);
									UPDATE #ConfigRoomCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Enclosures
									SELECT Id, System_Id, Room_Id, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigEncCopyDetails
									FROM MC_Enclosure WHERE System_Id=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigEnc_Id ON #ConfigEncCopyDetails(Id);
									UPDATE #ConfigEncCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Gateways
									SELECT Id, System_Id, Room_Id, EnclosureId, ProcessorId, ParentGatewayId, DaisyChainId, SerialNumber, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigGatewayCopyDetails
									FROM MC_Gateways WHERE System_Id=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigGateway_Id ON #ConfigGatewayCopyDetails(Id);
									UPDATE #ConfigGatewayCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									IF (@IsSerialNumberCopied=0)
									BEGIN
										UPDATE #ConfigProcessorCopyDetails SET [SerialNumber] = NULL;
										UPDATE #ConfigGatewayCopyDetails SET [SerialNumber] = NULL;
									END

									-- Modules
									SELECT Id, System_Id, Enclosure_Id, Gateway_Id, Room_Id, ShadeGroupId, PowerSupply_Id, AssignmentId, ThermostatRoomId, SerialNumber, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigModuleCopyDetails
									FROM MC_Module WHERE System_Id=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigModule_Id ON #ConfigModuleCopyDetails(Id);
									UPDATE #ConfigModuleCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);
									IF (@IsSerialNumberCopied=0)
									BEGIN
										UPDATE #ConfigModuleCopyDetails SET [SerialNumber] = NULL;
									END

									-- Interfaces
									SELECT Id, System_Id, Room_Id, ControlStationId, DeviceLayout, SerialNumber, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigInterfaceCopyDetails
									FROM MC_Interface WHERE System_Id=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigInterface_Id ON #ConfigInterfaceCopyDetails(Id);
									UPDATE #ConfigInterfaceCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);
									IF (@IsSerialNumberCopied=0)
									BEGIN
										UPDATE #ConfigInterfaceCopyDetails SET [SerialNumber] = NULL;
									END

									-- Fixtures
									SELECT Id, SystemId, ImportConfigurationId, PLUID, Created, LastModified, LastModifiedBy
									INTO #ConfigFixtureCopyDetails
									FROM MC_Fixture WHERE SystemId=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigFixture_Id ON #ConfigFixtureCopyDetails(Id);
									UPDATE #ConfigFixtureCopyDetails
									SET Created = @Now, LastModified = @Now, LastModifiedBy = @EmployeeId, PLUID = ISNULL(PLUID, Id);

									-- Load schedule: build column list and preserve row order
									SELECT @LoadScheduleColumns = STRING_AGG(QUOTENAME(column_name), ', ')
									FROM INFORMATION_SCHEMA.COLUMNS
									WHERE TABLE_NAME = 'MC_LoadSchedule' AND TABLE_SCHEMA = 'dbo';

									SELECT *, ROW_NUMBER() OVER (ORDER BY Created) AS row_order
									INTO #ConfigLoadCopyDetails
									FROM MC_LoadSchedule
									WHERE System_Id=@System_Id AND IsDeleted=0;
									CREATE CLUSTERED INDEX IX_ConfigLoad_Id ON #ConfigLoadCopyDetails(Id);
									UPDATE #ConfigLoadCopyDetails
									SET Created = DATEADD(MILLISECOND, row_order * 10, @Now),
										LastModified = DATEADD(MILLISECOND, row_order * 10, @Now),
										LastModifiedBy = @EmployeeId,
										PLUID = ISNULL(PLUID, Id);

									-- Use explicit column lists for many inserts via INFORMATION_SCHEMA + STRING_AGG
									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_System';
									SET @tempQuery = N'INSERT INTO dbo.MC_System (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigSystemCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_ROOM';
									SET @tempQuery = N'INSERT INTO dbo.MC_ROOM (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigRoomCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Enclosure';
									SET @tempQuery = N'INSERT INTO dbo.MC_Enclosure (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigEncCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Processor';
									SET @tempQuery = N'INSERT INTO dbo.MC_Processor (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigProcessorCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Gateways';
									SET @tempQuery = N'INSERT INTO dbo.MC_Gateways (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigGatewayCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Module';
									SET @tempQuery = N'INSERT INTO dbo.MC_Module (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigModuleCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_ControlStation';
									SET @tempQuery = N'INSERT INTO dbo.MC_ControlStation (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigControlStationDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Interface';
									SET @tempQuery = N'INSERT INTO dbo.MC_Interface (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigInterfaceCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Fixture';
									SET @tempQuery = N'INSERT INTO dbo.MC_Fixture (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigFixtureCopyDetails;';
									EXEC sp_executesql @tempQuery;

									-- Load schedule uses dynamic column list to preserve row order
									SET @tempQuery = N'INSERT INTO dbo.MC_LoadSchedule (' + @LoadScheduleColumns + ')
														SELECT ' + @LoadScheduleColumns + '
														FROM #ConfigLoadCopyDetails
														ORDER BY row_order;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Scenes';
									SET @tempQuery = N'INSERT INTO dbo.MC_Scenes (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigSceneCopyDetails;';
									EXEC sp_executesql @tempQuery;

									SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
									FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Programmable_Actions';
									SET @tempQuery = N'INSERT INTO dbo.MC_Programmable_Actions (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigProgrammableActionsCopyDetails;';
									EXEC sp_executesql @tempQuery;

									-- Additional INSERT conversions should follow the same explicit-column pattern.

									SET @New_System_Id = (SELECT TOP 1 New_Id FROM #OldDetails WHERE TableType='System');

							  END TRY
							  BEGIN CATCH
									DECLARE @ErrNumber INT = ERROR_NUMBER(),
											@ErrSeverity INT = ERROR_SEVERITY(),
											@ErrState INT = ERROR_STATE(),
											@ErrProc SYSNAME = ERROR_PROCEDURE(),
											@ErrLine INT = ERROR_LINE(),
											@ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();

									IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
									RAISERROR('Copy_System_Configuration failed: %d %s', 16, 1, @ErrNumber, @ErrMsg);
									RETURN;
							  END CATCH;

							  IF @@TRANCOUNT > 0 COMMIT TRANSACTION;

							  -- Drop temp tables
							  IF OBJECT_ID('tempdb..#OldDetails') IS NOT NULL DROP TABLE #OldDetails;
							  IF OBJECT_ID('tempdb..#ConfigModuleInterfaceCopyDetails') IS NOT NULL DROP TABLE #ConfigModuleInterfaceCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigSceneInRoomCopyDetails') IS NOT NULL DROP TABLE #ConfigSceneInRoomCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigSceneLightingLoadCopyDetails') IS NOT NULL DROP TABLE #ConfigSceneLightingLoadCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigProgramTargetDetails') IS NOT NULL DROP TABLE #ConfigProgramTargetDetails;
							  IF OBJECT_ID('tempdb..#ConfigModuleSharedLoadCopyDetails') IS NOT NULL DROP TABLE #ConfigModuleSharedLoadCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigFixtureSerialNumberCopyDetails') IS NOT NULL DROP TABLE #ConfigFixtureSerialNumberCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigSystemCopyDetails') IS NOT NULL DROP TABLE #ConfigSystemCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigProcessorCopyDetails') IS NOT NULL DROP TABLE #ConfigProcessorCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigRoomCopyDetails') IS NOT NULL DROP TABLE #ConfigRoomCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigEncCopyDetails') IS NOT NULL DROP TABLE #ConfigEncCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigGatewayCopyDetails') IS NOT NULL DROP TABLE #ConfigGatewayCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigModuleCopyDetails') IS NOT NULL DROP TABLE #ConfigModuleCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigControlStationDetails') IS NOT NULL DROP TABLE #ConfigControlStationDetails;
							  IF OBJECT_ID('tempdb..#ConfigInterfaceCopyDetails') IS NOT NULL DROP TABLE #ConfigInterfaceCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigFixtureCopyDetails') IS NOT NULL DROP TABLE #ConfigFixtureCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigLoadCopyDetails') IS NOT NULL DROP TABLE #ConfigLoadCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigSceneCopyDetails') IS NOT NULL DROP TABLE #ConfigSceneCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigProgramCopyDetails') IS NOT NULL DROP TABLE #ConfigProgramCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigShadePropertiesCopyDetails') IS NOT NULL DROP TABLE #ConfigShadePropertiesCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigImportConfigurationCopyDetails') IS NOT NULL DROP TABLE #ConfigImportConfigurationCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigShadeGroupCopyDetails') IS NOT NULL DROP TABLE #ConfigShadeGroupCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigRoomGroupCopyDetails') IS NOT NULL DROP TABLE #ConfigRoomGroupCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigProgrammableActionsCopyDetails') IS NOT NULL DROP TABLE #ConfigProgrammableActionsCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigActionInRoomCopyDetails') IS NOT NULL DROP TABLE #ConfigActionInRoomCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigRoomRoomGroupCopyDetails') IS NOT NULL DROP TABLE #ConfigRoomRoomGroupCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigDevicePropertiesCopyDetails') IS NOT NULL DROP TABLE #ConfigDevicePropertiesCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigModuleScheduleEventsCopyDetails') IS NOT NULL DROP TABLE #ConfigModuleScheduleEventsCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigClimateSceneSettingsCopyDetails') IS NOT NULL DROP TABLE #ConfigClimateSceneSettingsCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigDevicePortsConfig') IS NOT NULL DROP TABLE #ConfigDevicePortsConfig;
							  IF OBJECT_ID('tempdb..#ConfigConditionsCopyDetails') IS NOT NULL DROP TABLE #ConfigConditionsCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigExpressionsCopyDetails') IS NOT NULL DROP TABLE #ConfigExpressionsCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigVariableStateCopyDetails') IS NOT NULL DROP TABLE #ConfigVariableStateCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigConditionTargetsCopyDetails') IS NOT NULL DROP TABLE #ConfigConditionTargetsCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigDINDLILoadAssignmentCopyDetails') IS NOT NULL DROP TABLE #ConfigDINDLILoadAssignmentCopyDetails;
							  IF OBJECT_ID('tempdb..#ConfigModuleFeedsCopyDetails') IS NOT NULL DROP TABLE #ConfigModuleFeedsCopyDetails;

						END
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleInterfaceCopyDetails.ModuleId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Module_Interface';
						SET @tempQuery = N'INSERT INTO dbo.MC_Module_Interface (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigModuleInterfaceCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Scene In Room Details--
						Update #ConfigSceneInRoomCopyDetails set #ConfigSceneInRoomCopyDetails.Room_Id=#OldDetails.New_Id from  #ConfigSceneInRoomCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigSceneInRoomCopyDetails.Room_Id

						Update #ConfigSceneInRoomCopyDetails set #ConfigSceneInRoomCopyDetails.Id = NewID(), 
						#ConfigSceneInRoomCopyDetails.Scene_Id=#OldDetails.New_Id from  #ConfigSceneInRoomCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigSceneInRoomCopyDetails.Scene_Id

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Scenes_InRooms';
						SET @tempQuery = N'INSERT INTO dbo.MC_Scenes_InRooms (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigSceneInRoomCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Scene Lighting Load Details---

						Update #ConfigSceneLightingLoadCopyDetails set #ConfigSceneLightingLoadCopyDetails.Id = NewID(), 
						#ConfigSceneLightingLoadCopyDetails.Scene_Id=#OldDetails.New_Id from  #ConfigSceneLightingLoadCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigSceneLightingLoadCopyDetails.Scene_Id

						Update #ConfigSceneLightingLoadCopyDetails set #ConfigSceneLightingLoadCopyDetails.TargetId=#OldDetails.New_Id from  #ConfigSceneLightingLoadCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigSceneLightingLoadCopyDetails.TargetId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Scenes_LightingLoads';
						SET @tempQuery = N'INSERT INTO dbo.MC_Scenes_LightingLoads (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigSceneLightingLoadCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Client Senes Details---

						Update #ConfigClimateSceneSettingsCopyDetails set #ConfigClimateSceneSettingsCopyDetails.Id = NewID(), 
						#ConfigClimateSceneSettingsCopyDetails.ScenesId=#OldDetails.New_Id from  #ConfigClimateSceneSettingsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigClimateSceneSettingsCopyDetails.ScenesId

						Update #ConfigClimateSceneSettingsCopyDetails set #ConfigClimateSceneSettingsCopyDetails.ModuleId=#OldDetails.New_Id from  #ConfigClimateSceneSettingsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigClimateSceneSettingsCopyDetails.ModuleId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_ClimateScene_Settings';
						SET @tempQuery = N'INSERT INTO dbo.MC_ClimateScene_Settings (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigClimateSceneSettingsCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Module Schedule Senes Details---

						Update #ConfigModuleScheduleEventsCopyDetails set #ConfigModuleScheduleEventsCopyDetails.Id = NewID(), 
						#ConfigModuleScheduleEventsCopyDetails.ModuleId =#OldDetails.New_Id from  #ConfigModuleScheduleEventsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleScheduleEventsCopyDetails.ModuleId

						Update #ConfigModuleScheduleEventsCopyDetails set #ConfigModuleScheduleEventsCopyDetails.SystemId=#OldDetails.New_Id from  #ConfigModuleScheduleEventsCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleScheduleEventsCopyDetails.SystemId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Module_ScheduleEvents';
						SET @tempQuery = N'INSERT INTO dbo.MC_Module_ScheduleEvents (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigModuleScheduleEventsCopyDetails;';
						EXEC sp_executesql @tempQuery;

						--- Device Ports config changes
						update #ConfigDevicePortsConfig set #ConfigDevicePortsConfig.Id = newid(),
						#ConfigDevicePortsConfig.ModuleId = #OldDetails.New_Id from #ConfigDevicePortsConfig
						join #OldDetails on #OldDetails.Old_Id = #ConfigDevicePortsConfig.ModuleId

						update #ConfigDevicePortsConfig set 
						#ConfigDevicePortsConfig.PortId = #OldDetails.New_Id from #ConfigDevicePortsConfig
						join #OldDetails on #OldDetails.Old_Id = #ConfigDevicePortsConfig.PortId

						Update #ConfigDevicePortsConfig set #ConfigDevicePortsConfig.SystemId=#OldDetails.New_Id from  #ConfigDevicePortsConfig
						join #OldDetails on #OldDetails.Old_Id = #ConfigDevicePortsConfig.SystemId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_DevicePortsConfig';
						SET @tempQuery = N'INSERT INTO dbo.MC_DevicePortsConfig (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigDevicePortsConfig;';
						EXEC sp_executesql @tempQuery;

						---Program Target Details---
						Update #ConfigProgramTargetDetails set #ConfigProgramTargetDetails.Id = NewID(), 

						#ConfigProgramTargetDetails.ProgramId=#OldDetails.New_Id from  #ConfigProgramTargetDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigProgramTargetDetails.ProgramId

						Update #ConfigProgramTargetDetails set #ConfigProgramTargetDetails.TargetId=#OldDetails.New_Id from  #ConfigProgramTargetDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigProgramTargetDetails.TargetId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_ProgramTargets';
						SET @tempQuery = N'INSERT INTO dbo.MC_ProgramTargets (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigProgramTargetDetails;';
						EXEC sp_executesql @tempQuery;

						---Shared loads---

						Update #ConfigModuleSharedLoadCopyDetails  set #ConfigModuleSharedLoadCopyDetails.Id = NewID(), 
						#ConfigModuleSharedLoadCopyDetails.ModuleId=#OldDetails.New_Id from  #ConfigModuleSharedLoadCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleSharedLoadCopyDetails.ModuleId

						Update #ConfigModuleSharedLoadCopyDetails  set #ConfigModuleSharedLoadCopyDetails.ParentModuleId=#OldDetails.New_Id from  #ConfigModuleSharedLoadCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleSharedLoadCopyDetails.ParentModuleId

						Update #ConfigModuleSharedLoadCopyDetails  set #ConfigModuleSharedLoadCopyDetails.LoadId=#OldDetails.New_Id from  #ConfigModuleSharedLoadCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleSharedLoadCopyDetails.LoadId

						Update #ConfigModuleSharedLoadCopyDetails  set #ConfigModuleSharedLoadCopyDetails.AssignmentGroupId=#OldDetails.New_Id from  #ConfigModuleSharedLoadCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleSharedLoadCopyDetails.AssignmentGroupId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_ModuleSharedLoad';
						SET @tempQuery = N'INSERT INTO dbo.MC_ModuleSharedLoad (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigModuleSharedLoadCopyDetails;';
						EXEC sp_executesql @tempQuery;

						-----#ConfigDINDLILoadAssignmentCopyDetails

						Update #ConfigDINDLILoadAssignmentCopyDetails  set #ConfigDINDLILoadAssignmentCopyDetails.Id = NewID(), 
						#ConfigDINDLILoadAssignmentCopyDetails.ModuleId=#OldDetails.New_Id from  #ConfigDINDLILoadAssignmentCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigDINDLILoadAssignmentCopyDetails.ModuleId

						Update #ConfigDINDLILoadAssignmentCopyDetails  set #ConfigDINDLILoadAssignmentCopyDetails.LoadId=#OldDetails.New_Id from  #ConfigDINDLILoadAssignmentCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigDINDLILoadAssignmentCopyDetails.LoadId

						Update #ConfigDINDLILoadAssignmentCopyDetails set #ConfigDINDLILoadAssignmentCopyDetails.SystemId=#OldDetails.New_Id from  #ConfigDINDLILoadAssignmentCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigDINDLILoadAssignmentCopyDetails.SystemId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_DINDLI_LoadAssignment';
						SET @tempQuery = N'INSERT INTO dbo.MC_DINDLI_LoadAssignment (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigDINDLILoadAssignmentCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---#ConfigModuleFeedsCopyDetails
						Update #ConfigModuleFeedsCopyDetails set #ConfigModuleFeedsCopyDetails.Id=#OldDetails.New_Id from  #ConfigModuleFeedsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleFeedsCopyDetails.Id

						Update #ConfigModuleFeedsCopyDetails  set #ConfigModuleFeedsCopyDetails.Module_Id=#OldDetails.New_Id from  #ConfigModuleFeedsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleFeedsCopyDetails.Module_Id

						Update #ConfigModuleFeedsCopyDetails  set #ConfigModuleFeedsCopyDetails.[Room_Id]=#OldDetails.New_Id from  #ConfigModuleFeedsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigModuleFeedsCopyDetails.[Room_Id]

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Module_Feeds';
						SET @tempQuery = N'INSERT INTO dbo.MC_Module_Feeds (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigModuleFeedsCopyDetails;';
						EXEC sp_executesql @tempQuery;

						-------MC_FixtureSerialNumber---

						Update #ConfigFixtureSerialNumberCopyDetails  set #ConfigFixtureSerialNumberCopyDetails.Id = NewID(), 
						#ConfigFixtureSerialNumberCopyDetails.LoadId=#OldDetails.New_Id from  #ConfigFixtureSerialNumberCopyDetails  
						join #OldDetails on #OldDetails.Old_Id = #ConfigFixtureSerialNumberCopyDetails.LoadId

						Update #ConfigFixtureSerialNumberCopyDetails set #ConfigFixtureSerialNumberCopyDetails.SystemId=#OldDetails.New_Id from  #ConfigFixtureSerialNumberCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigFixtureSerialNumberCopyDetails.SystemId

						Update #ConfigFixtureSerialNumberCopyDetails set #ConfigFixtureSerialNumberCopyDetails.ImportConfigurationId=#OldDetails.New_Id from  #ConfigFixtureSerialNumberCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigFixtureSerialNumberCopyDetails.ImportConfigurationId

						IF (@IsSerialNumberCopied=0)
						BEGIN
						Update #ConfigFixtureSerialNumberCopyDetails set [SerialNumber] = NULL
						END

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_FixtureSerialNumber';
						SET @tempQuery = N'INSERT INTO dbo.MC_FixtureSerialNumber (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigFixtureSerialNumberCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Room Room Group Details---
						Update #ConfigRoomRoomGroupCopyDetails set #ConfigRoomRoomGroupCopyDetails.Id = NewID(), 
						#ConfigRoomRoomGroupCopyDetails.RoomId=#OldDetails.New_Id from  #ConfigRoomRoomGroupCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigRoomRoomGroupCopyDetails.RoomId

						Update #ConfigRoomRoomGroupCopyDetails set #ConfigRoomRoomGroupCopyDetails.RoomGroupId=#OldDetails.New_Id from  #ConfigRoomRoomGroupCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigRoomRoomGroupCopyDetails.RoomGroupId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Room_RoomGroup';
						SET @tempQuery = N'INSERT INTO dbo.MC_Room_RoomGroup (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigRoomRoomGroupCopyDetails;';
						EXEC sp_executesql @tempQuery;

						----Shade Properties ------
						Update #ConfigShadePropertiesCopyDetails set #ConfigShadePropertiesCopyDetails.Id = NewID(), 
						#ConfigShadePropertiesCopyDetails.ShadeId=#OldDetails.New_Id from  #ConfigShadePropertiesCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigShadePropertiesCopyDetails.ShadeId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Shade_Properties';
						SET @tempQuery = N'INSERT INTO dbo.MC_Shade_Properties (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigShadePropertiesCopyDetails;';
						EXEC sp_executesql @tempQuery;

						--- Device Properties
						Update #ConfigDevicePropertiesCopyDetails set #ConfigDevicePropertiesCopyDetails.Id = NewID(), 
						#ConfigDevicePropertiesCopyDetails.DeviceId=#OldDetails.New_Id from  #ConfigDevicePropertiesCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigDevicePropertiesCopyDetails.DeviceId

						Update #ConfigDevicePropertiesCopyDetails set #ConfigDevicePropertiesCopyDetails.SystemId=#OldDetails.New_Id from  #ConfigDevicePropertiesCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigDevicePropertiesCopyDetails.SystemId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_DeviceProperties';
						SET @tempQuery = N'INSERT INTO dbo.MC_DeviceProperties (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigDevicePropertiesCopyDetails;';
						EXEC sp_executesql @tempQuery;

						------Conditions Details ----------------
						Update #ConfigConditionsCopyDetails set #ConfigConditionsCopyDetails.Id=#OldDetails.New_Id from  #ConfigConditionsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionsCopyDetails.Id

						Update #ConfigConditionsCopyDetails set #ConfigConditionsCopyDetails.SystemId=#OldDetails.New_Id from  #ConfigConditionsCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionsCopyDetails.SystemId

						Update #ConfigConditionsCopyDetails set #ConfigConditionsCopyDetails.ProgramId=#OldDetails.New_Id from  #ConfigConditionsCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionsCopyDetails.ProgramId

						Update #ConfigConditionsCopyDetails set #ConfigConditionsCopyDetails.ParentId=#OldDetails.New_Id from  #ConfigConditionsCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionsCopyDetails.ParentId

						Update #ConfigConditionsCopyDetails set #ConfigConditionsCopyDetails.ConditionGroup=#OldDetails.New_Id from  #ConfigConditionsCopyDetails
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionsCopyDetails.ConditionGroup

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Conditions';
						SET @tempQuery = N'INSERT INTO dbo.MC_Conditions (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigConditionsCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Variable State Details---
						Update #ConfigVariableStateCopyDetails set #ConfigVariableStateCopyDetails.Id = NewID(), 
						#ConfigVariableStateCopyDetails.VariableId=#OldDetails.New_Id from  #ConfigVariableStateCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigVariableStateCopyDetails.VariableId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Variable_State';
						SET @tempQuery = N'INSERT INTO dbo.MC_Variable_State (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigVariableStateCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Condition targets Details---
						Update #ConfigConditionTargetsCopyDetails set #ConfigConditionTargetsCopyDetails.Id = NewID(), 
						#ConfigConditionTargetsCopyDetails.ConditionsId=#OldDetails.New_Id from  #ConfigConditionTargetsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionTargetsCopyDetails.ConditionsId

						Update #ConfigConditionTargetsCopyDetails set #ConfigConditionTargetsCopyDetails.TargetId=#OldDetails.New_Id from  #ConfigConditionTargetsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigConditionTargetsCopyDetails.TargetId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_ConditionTargets';
						SET @tempQuery = N'INSERT INTO dbo.MC_ConditionTargets (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigConditionTargetsCopyDetails;';
						EXEC sp_executesql @tempQuery;

						---Expresion Details---
						Update #ConfigExpressionsCopyDetails set #ConfigExpressionsCopyDetails.Id = NewID(), 
						#ConfigExpressionsCopyDetails.ConditionsId=#OldDetails.New_Id from  #ConfigExpressionsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigExpressionsCopyDetails.ConditionsId

						Update #ConfigExpressionsCopyDetails set #ConfigExpressionsCopyDetails.ObjectId=#OldDetails.New_Id from  #ConfigExpressionsCopyDetails 
						join #OldDetails on #OldDetails.Old_Id = #ConfigExpressionsCopyDetails.ObjectId

						SELECT @cols = STRING_AGG(QUOTENAME(COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
						FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='dbo' AND TABLE_NAME='MC_Expressions';
						SET @tempQuery = N'INSERT INTO dbo.MC_Expressions (' + @cols + ') SELECT ' + @cols + ' FROM #ConfigExpressionsCopyDetails;';
						EXEC sp_executesql @tempQuery;

						set @New_System_Id = (select top 1 New_Id from #OldDetails where TableType='System')
						select '00000000-0000-0000-0000-000000000000' as OldInterfaceId, '00000000-0000-0000-0000-000000000000' as NewInterfaceId, @New_System_Id as System_Id
						Union All
						select olddetails.Old_Id as OldInterfaceId, olddetails.New_Id as NewInterfaceId, @New_System_Id as System_Id from #OldDetails olddetails
						join MC_Interface mcinter on olddetails.Old_Id = mcinter.Id
						where TableType='Interface' and mcinter.Engraving_DeviceId!='' and mcinter.Engraving_ModelId!='' and mcinter.DeviceLayout IS Not Null and mcinter.ButtonLayoutId Is Null


	   END try
       BEGIN catch
          SELECT Error_number()    AS ErrorNumber,
                 Error_severity()  AS ErrorSeverity,
                 Error_state()     AS ErrorState,
                 Error_procedure() AS ErrorProcedure,
                 Error_line()      AS ErrorLine,
                 Error_message()   AS ErrorMessage;         
          IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
       END catch;
		IF @@TRANCOUNT > 0
        COMMIT TRANSACTION;

		IF( Object_id('tempdb..#OldDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #OldDetails
		  END
		  IF( Object_id('tempdb..#ConfigModuleInterfaceCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigModuleInterfaceCopyDetails
		  END
		   IF( Object_id('tempdb..#ConfigSceneInRoomCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigSceneInRoomCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigSceneLightingLoadCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigSceneLightingLoadCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigProgramTargetDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigProgramTargetDetails
		  END
		  IF( Object_id('tempdb..#ConfigModuleSharedLoadCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigModuleSharedLoadCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigFixtureSerialNumberCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigFixtureSerialNumberCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigSystemCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigSystemCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigProcessorCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigProcessorCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigRoomCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigRoomCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigEncCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigEncCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigGatewayCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigGatewayCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigModuleCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigModuleCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigControlStationDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigControlStationDetails
		  END
		  IF( Object_id('tempdb..#ConfigInterfaceCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigInterfaceCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigFixtureCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigFixtureCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigLoadCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigLoadCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigSceneCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigSceneCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigProgramCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigProgramCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigShadePropertiesCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigShadePropertiesCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigImportConfigurationCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigImportConfigurationCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigShadeGroupCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigShadeGroupCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigRoomGroupCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigRoomGroupCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigProgrammableActionsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigProgrammableActionsCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigActionInRoomCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigActionInRoomCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigRoomRoomGroupCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigRoomRoomGroupCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigDevicePropertiesCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigDevicePropertiesCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigModuleScheduleEventsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigModuleScheduleEventsCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigClimateSceneSettingsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigClimateSceneSettingsCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigDevicePortsConfig') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigDevicePortsConfig
		  END
		  IF( Object_id('tempdb..#ConfigConditionsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigConditionsCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigExpressionsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigExpressionsCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigVariableStateCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigVariableStateCopyDetails
		  END
		   IF( Object_id('tempdb..#ConfigConditionTargetsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigConditionTargetsCopyDetails
		  END
		  IF( Object_id('tempdb..#ConfigDINDLILoadAssignmentCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigDINDLILoadAssignmentCopyDetails
		  END
		   IF( Object_id('tempdb..#ConfigModuleFeedsCopyDetails') IS NOT NULL )
		  BEGIN
			  DROP TABLE #ConfigModuleFeedsCopyDetails
		  END
  END 