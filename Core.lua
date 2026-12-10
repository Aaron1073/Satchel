local AddOnName, AddOnTable = ...

local function __isActive()
     return ( SatchelDB and SatchelDB.State == true );
end

local function __checkDB()
     Satchel_Defaults( { "SatchelDB" } );
     if ( type( SatchelCDB ) ~= "table" ) then
          Satchel_Defaults( { "SatchelCDB" } );
     end
     Satchel_Defaults( { "init" } );
end

local function __initialize()
     local user, faction, realm, level, class, key = Satchel_ConfigUtils( { "getUserInfo" } );
     SatchelFrame.__satchelUserKey = key;
     local _, activeSet = Satchel_ConfigUtils( { "getActive", key } );
     SatchelFrame.__satchelActiveSet = activeSet;
     Satchel_PrintUtils( {
          "com", "bug", "Core.Initialize",
          ( "Initialized user: %s, active set: %s" ):format( key, activeSet )
     } );
     Satchel_HookBlizzardBags();
     if ( __isActive() ) then
          Satchel_CloseBlizzardBags();
          Satchel_BagUtils( { "bag", "layout" } );
          Satchel_SkinUtils( { "skin", "apply" } );
          Satchel_AnchorFrames();
          local cfgScale = SatchelCDB and SatchelCDB.User and SatchelCDB.User.Config and SatchelCDB.User.Config.scale;
          if ( cfgScale ) then
               SatchelFrame:SetScale( cfgScale / 100 );
          end
          Satchel_SetupDrag();
          Satchel_BagUtils( { "bag", "prebuild" } );
     end
end

local function __onQuestEvent()
     if ( Satchel_ScanQuestObjectives ) then
          Satchel_ScanQuestObjectives();
     end
     Satchel_LayoutUtils( { "grid", "update" } );
end

local EVENT_ROUTES = {
     ADDON_LOADED = function( self, loadedName )
          if ( loadedName == AddOnName ) then
               Satchel_PrintUtils( { "com", "bug", "Core.OnEvent", "ADDON_LOADED" } );
          end
     end,
     PLAYER_LOGIN = function()
          __checkDB();
          if ( Satchel_ScanQuestObjectives ) then
               Satchel_ScanQuestObjectives();
          end
          if ( Satchel_UpdateNewItemSnapshot ) then
               Satchel_UpdateNewItemSnapshot();
          end
          if ( SatchelDB.Banner ) then
               local msg = ( "Version |cffB6415E%s|r, by |cffB6415ENagdand|r loaded successfully." ):format( SatchelDB.Version );
               Satchel_PrintUtils( { "com", "print", "Core", msg } );
          end
     end,
     BAG_UPDATE_DELAYED = function()
          Satchel_PrintUtils( { "com", "bug", "Core.Event", "BAG_UPDATE_DELAYED" } );
          if ( Satchel_ScanQuestObjectives ) then
               Satchel_ScanQuestObjectives();
          end
          if ( Satchel_UpdateNewItemSnapshot ) then
               Satchel_UpdateNewItemSnapshot();
          end
          Satchel_LayoutUtils( { "grid", "update" } );
          Satchel_BagUtils( { "bag", "status" } );
     end,
     QUEST_LOG_UPDATE = __onQuestEvent,
     QUEST_ACCEPTED = __onQuestEvent,
     QUEST_REMOVED = __onQuestEvent,
     PLAYER_EQUIPMENT_CHANGED = function()
          if ( InCombatLockdown() ) then return; end
          Satchel_PrintUtils( { "com", "bug", "Core.Event", "PLAYER_EQUIPMENT_CHANGED" } );
          Satchel_BagUtils( { "bag", "layout" } );
          if ( SatchelFrame:IsShown() ) then
               Satchel_BagUtils( { "bag", "show" } );
          else
               Satchel_BagUtils( { "bag", "prebuild" } );
          end
          Satchel_BagUtils( { "bag", "portrait" } );
     end,
     UPDATE_BINDINGS = function()
          Satchel_BlizzUtils( { "syncBindings" } );
     end,
     PLAYER_REGEN_DISABLED = function()
          Satchel_LayoutUtils( { "grid", "update" } );
     end,     
     PLAYER_REGEN_ENABLED = function()
          Satchel_BlizzUtils( { "syncBindings" } );
          if ( SatchelFrame:IsShown() ) then
               Satchel_BagUtils( { "bag", "show" } );
          else
               Satchel_BagUtils( { "bag", "prebuild" } );
          end
     end,
     MAIL_SHOW = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     MAIL_CLOSED = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     MERCHANT_SHOW = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     MERCHANT_CLOSED = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     TRADE_SHOW = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     TRADE_CLOSED = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     BANKFRAME_OPENED = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     BANKFRAME_CLOSED = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     AUCTION_HOUSE_SHOW = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
     AUCTION_HOUSE_CLOSED = function() Satchel_LayoutUtils( { "grid", "update" } ); end,
};

local function __onEvent( c )
     local _, self, event = unpack( c );
     local handler = EVENT_ROUTES[ event ];
     if ( type( handler ) == "function" ) then
          return handler( self, unpack( c, 4 ) );
     end
end

local CORE_ROUTES = {
     isActive = __isActive,
     checkDB = __checkDB,
     initialize = __initialize,
     OnEvent = __onEvent,
};

function Satchel_CoreUtils( c )
     assert( type( c ) == "table", "Satchel_CoreUtils: table required!" );
     local intent = unpack( c );
     local handler = CORE_ROUTES[ intent ];
     assert( type( handler ) == "function", ( "Satchel_CoreUtils: unknown route '%s'" ):format( tostring( intent ) ) );
     return handler( c );
end

function SatchelFrame_OnLoad( self )
     SLASH_SATCHEL1 = "/satchel";
     SLASH_SATCHEL2 = "/Satchel";
     SlashCmdList[ "SATCHEL" ] = function( msg )
          local c = {};
          for arg in msg:gmatch( "%S+" ) do
               c[ #c + 1 ] = arg;
          end
          local arg1, arg2 = unpack( c );
          if ( arg1 ) then c[ 1 + 0 ] = string.lower( arg1 ); end
          if ( arg2 ) then c[ 1 + 1 ] = string.lower( arg2 ); end
          if ( type( Satchel_CommandUtils ) == "function" ) then
               Satchel_CommandUtils( c );
          end
     end;
     for eventName in pairs( EVENT_ROUTES ) do
          self:RegisterEvent( eventName );
     end
end

function SatchelFrame_OnEvent( self, event, ... )
     Satchel_CoreUtils( { "OnEvent", self, event, ... } );
end
