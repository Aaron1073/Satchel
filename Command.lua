local AddOnName, AddOnTable = ...

local function __manageSize( m )
     local _, rawW, rawH = unpack( m );
     if ( rawW and rawH ) then
          local w, h = tonumber( rawW ), tonumber( rawH );
          if ( w and h ) then
               SatchelFrame:SetSize( w, h );
               Satchel_PrintUtils( { "com", "info", "Command", ( "Frame size set to %dx%d" ):format( w, h ) } );
          end
     end
end

local MANAGE_ROUTES = {
     toggle = function()
          Satchel_BagUtils( { "bag", "toggle" } );
     end,
     show = function()
          Satchel_BagUtils( { "bag", "show" } );
     end,
     open = function()
          Satchel_BagUtils( { "bag", "show" } );
     end,
     hide = function()
          Satchel_BagUtils( { "bag", "hide" } );
     end,
     close = function()
          Satchel_BagUtils( { "bag", "hide" } );
     end,
     enable = function()
          SatchelDB.State = true;
          Satchel_PrintUtils( { "com", "info", "Command", "Satchel enabled" } );
     end,
     disable = function()
          SatchelDB.State = false;
          Satchel_BagUtils( { "bag", "hide" } );
          Satchel_PrintUtils( { "com", "info", "Command", "Satchel disabled" } );
     end,
     size = __manageSize,
};

local function __manage( m )
     local sub = unpack( m ) or "toggle";
     local handler = MANAGE_ROUTES[ sub ];
     if ( type( handler ) == "function" ) then
          handler( m );
     end
end

local RESET_ROUTES = {
     all = function()
          SatchelDB = nil;
          SatchelCDB = nil;
          ReloadUI();
     end,
     bag = function()
          SatchelCDB = nil;
          Satchel_Defaults( { "SatchelCDB" } );
          Satchel_PrintUtils( { "com", "info", "CommandHandler", ( "Resetting |cffB6415E%s|r to default settings" ):format( "bag" ) } );
     end,
     config = function()
          SatchelCDB.User.Config = nil;
          SatchelCDB.ActiveSkin = nil;
          if ( SatchelDB.Sets and SatchelDB.Sets.Set1 ) then
               SatchelDB.Sets.Set1.views = Satchel_BuildDefaultViews();
          end
          Satchel_Defaults( { "SatchelCDB" } );
          Satchel_BagUtils( { "bag", "layout" } );
          Satchel_BagUtils( { "bag", "rebuild" } );
          Satchel_SkinUtils( { "skin", "apply" } );
          Satchel_PrintUtils( { "com", "info", "CommandHandler", "Resetting config to defaults" } );
     end,
};

local DEBUG_ROUTES = {
     on = function()
          SatchelDB.Bug.State = true;
          Satchel_PrintUtils( { "com", "info", "CommandHandler", "Debugging is now : |cffB6415EON|r" } );
     end,
     off = function()
          SatchelDB.Bug.State = false;
          Satchel_PrintUtils( { "com", "info", "CommandHandler", "Debugging is now : |cffB6415EOFF|r" } );
     end,
     children = function( c ) Satchel_Debug( c ); end,
     magic = function( c ) Satchel_Debug( c ); end,
     nineSlice = function( c ) Satchel_Debug( c ); end,
     slot = function( c ) Satchel_Debug( c ); end,
     console = function()
          if ( SatchelDebug ) then
               if ( SatchelDebug:IsShown() ) then
                    SatchelDebug:Hide();
               else
                    SatchelDebug:Show();
               end
          else
               Satchel_PrintUtils( { "com", "info", "CommandHandler", "Debug console not loaded" } );
          end
     end,
};

local COMMAND_ROUTES = {
     reset = function( c )
          local _, target = unpack( c );
          local handler = RESET_ROUTES[ target ];
          if ( type( handler ) == "function" ) then
               handler( c );
          else
               Satchel_PrintUtils( { "com", "info", "CommandHandler", "/Satchel |cffB6415Ereset|r |cFF808080all|r : Resets addon to defaults" } );
               Satchel_PrintUtils( { "com", "info", "CommandHandler", "/Satchel |cffB6415Ereset|r |cFF808080config|r : Resets this addons config" } );
               Satchel_PrintUtils( { "com", "info", "CommandHandler", "/Satchel |cffB6415Ereset|r |cFF808080bag|r : Resets this players cache" } );
          end
     end,
     state = function( c )
          local state = SatchelDB.State and "On" or "Off";
          Satchel_PrintUtils( { "com", "info", "CommandHandler", ( "|cffB6415ESatchel|r current state : %s" ):format( tostring( state ) ) } );
          __manage( c );
     end,
     client = function( c )
          local client = Satchel_Utils( c );
          Satchel_PrintUtils( { "com", "info", "CommandHandler", ( "You are using the %s client." ):format( tostring( client ) ) } );
     end,
     config = function()
          Satchel_SettingsUtils( { "show" } );
     end,
     settings = function()
          Satchel_SettingsUtils( { "show" } );
     end,
     debug = function( c )
          local _, sub = unpack( c );
          local handler = DEBUG_ROUTES[ sub ];
          if ( type( handler ) == "function" ) then
               handler( c );
          end
     end,
     info = function()
          local player, faction, realm = Satchel_ConfigUtils( { "getUserInfo" } );
          Satchel_PrintUtils( { "com", "info", "CommandHandler", ( "[ PLAYER ] = %s [ FACTION ] = %s [ REALM ] = %s" ):format( player, faction, realm ) } );
          if ( type( SatchelDB.Bug ) == "table" ) then
               local debugState = SatchelDB.Bug.State and "|cFF00FF00ON|r" or "|cFF808080OFF|r";
               Satchel_PrintUtils( { "com", "info", "CommandHandler", ( "Debugging is : %s" ):format( debugState ) } );
          end
     end,
     help = function( c )
          Satchel_PrintUtils( { "com", "print", "Help", "Satchel Debug Commands:" } );
          Satchel_PrintUtils( { "com", "print", "Help", "  /satchel config       - open bag settings" } );
          Satchel_PrintUtils( { "com", "print", "Help", "  /satchel debug on       - enable debug messages" } );
          Satchel_PrintUtils( { "com", "print", "Help", "  /satchel debug off      - disable debug messages" } );
          Satchel_PrintUtils( { "com", "print", "Help", "  /satchel debug console  - toggle debug window" } );
          __manage( c );
     end,
     bag = function( c )
          Satchel_BagUtils( c );
     end,
     snap = function( c )
          local _, sub = unpack( c );
          Satchel_SnapUtils( { "snap", sub or "toggle" } );
     end,     
     skin = function( c )
          Satchel_SkinUtils( c );
     end,
     diagnose = function()
          if ( SatchelFrameContent and SatchelFrameContent.__satchelViews ) then
               Satchel_PrintUtils( { "com", "info", "Diagnose", ( "Found %d views" ):format( #SatchelFrameContent.__satchelViews ) } );
               for i, view in ipairs( SatchelFrameContent.__satchelViews ) do
                    local btnCount = view.ItemButtons and #view.ItemButtons or 0;
                    Satchel_PrintUtils( { "com", "info", "Diagnose", ( "View %d: %dx%d, %d buttons, shown = %s" ):format( i, view:GetWidth() or 0, view:GetHeight() or 0, btnCount, tostring( view:IsShown() ) ) } );
               end
          else
               Satchel_PrintUtils( { "com", "info", "Diagnose", "No views found" } );
          end
     end,
};

function Satchel_CommandUtils( c )
     assert( type( c ) == "table", "CommandHandler: Satchel: Error table required!" );
     local argLabel = ( #c == 1 ) and "There is %s arg." or "There are %s args.";
     Satchel_PrintUtils( { "com", "bug", "Command.CommandHandler", argLabel:format( #c ) } );
     Satchel_PrintUtils( { "com", "bug", "Command.CommandHandler", ( "[ CommandHandler ] => %s" ):format( table.concat( c, " " ) ) } );
     if ( #c == 0 ) then
          __manage( { "toggle" } );
          return;
     end
     local cmd = unpack( c );
     local handler = COMMAND_ROUTES[ cmd ];
     if ( type( handler ) == "function" ) then
          handler( c );
     else
          __manage( { "toggle" } );
     end
end
