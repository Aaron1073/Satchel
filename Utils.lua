local AddOnName, AddOnTable = ...

-- ANCHOR: Debug buffer (RAM only)
local debugMessages = {};
local MAX_DEBUG_MESSAGES = 1000;

local PROJECT_NAMES = {
     [ 1 ] = "Retail",
     [ 2 ] = "Classic Era",
     [ 3 ] = "Plunderstorm",
     [ 5 ] = "Burning Crusades Classic",
     [ 11 ] = "Wrath Classic",
     [ 14 ] = "Cataclysm Classic",
     [ 19 ] = "Mists of Pandaria Classic",
     [ 16001 ] = "Forever",
};

local PRINT_COLORS = {
     DEBUG = "[|cffB6415E%s|r] %s",
     CONFIG = "[|cffF92A78Satchel|r] %s",
     INFO = "[|cff6CEF24Satchel|r] %s",
     PRINT = "[|cffB6415ESatchel|r] %s",
     FAIL = "[|cffFF0000Satchel|r] %s",
};

local function __recordBreadcrumb( u )
     assert( type( u[ 2 ] ) == "string", "Utils.bread: breadcrumb string required" );
     local category, func = u[ 2 ]:match( "^([^%.]+)%.(.+)$" );
     assert( category and func, ( "Utils.bread: invalid breadcrumb format '%s'" ):format( u[ 2 ] ) );
     if ( not SatchelDB.Bug.Crumb[ category ] ) then
          SatchelDB.Bug.Crumb[ category ] = { state = true };
     end
     if ( not SatchelDB.Bug.Crumb[ category ][ func ] ) then
          SatchelDB.Bug.Crumb[ category ][ func ] = { state = true };
     end
     return category, func;
end

local function __checkVisibility()
     if ( SatchelFrame:IsVisible() ) then
          Satchel_PrintUtils( { "com", "bug", "Utils.isVis", "Satchel is VISIBLE!!!!" } );
     end
     if ( SatchelFrame:IsShown() ) then
          Satchel_PrintUtils( { "com", "bug", "Utils.isVis", "Satchel is SHOWN!!!!" } );
     end
end

local function __getClientName()
     return PROJECT_NAMES[ WOW_PROJECT_ID ] or "Unknown";
end

local UTILS_ROUTES = {
     bread = __recordBreadcrumb,
     isVis = __checkVisibility,
     client = __getClientName,
};

function Satchel_Utils( u )
     assert( type( u ) == "table", "Satchel_Utils: table required!" );
     local handler = UTILS_ROUTES[ u[ 1 ] ];
     assert( type( handler ) == "function", ( "Satchel_Utils: unknown route '%s'" ):format( tostring( u[ 1 ] ) ) );
     return handler( u );
end

local function __clearDebugBuffer()
     debugMessages = {};
end

local function __printBug( p )
     if ( not ( SatchelDB and SatchelDB.Bug and SatchelDB.Bug.State ) ) then
          return;
     end
     local breadcrumb = tostring( p[ 3 ] or "" );
     local bread, crumb = Satchel_Utils( { "bread", breadcrumb } );
     local msg = PRINT_COLORS.DEBUG:format( crumb, tostring( p[ 4 ] ) );
     if ( SatchelDebug and SatchelDebug.EditBox and SatchelDebug.Scroll ) then
          local timestamp = date( "%H:%M:%S" );
          local formattedMsg = string.format( "[|cff888888%s|r] %s", timestamp, tostring( msg ) );
          table.insert( debugMessages, formattedMsg );
          if ( #debugMessages > MAX_DEBUG_MESSAGES ) then
               table.remove( debugMessages, 1 );
          end
          SatchelDebug.EditBox:SetText( table.concat( debugMessages, "\n" ) );
          SatchelDebug.Scroll:SetVerticalScroll( SatchelDebug.Scroll:GetVerticalScrollRange() );
     else
          DEFAULT_CHAT_FRAME:AddMessage( msg );
     end
end

local function __printChannel( channelKey )
     return function( p )
          DEFAULT_CHAT_FRAME:AddMessage( PRINT_COLORS[ channelKey ]:format( tostring( p[ 4 ] ) ) );
     end;
end

local COM_ROUTES = {
     bug = __printBug,
     info = __printChannel( "INFO" ),
     config = __printChannel( "CONFIG" ),
     print = __printChannel( "PRINT" ),
     fail = __printChannel( "FAIL" ),
};

local PRINT_ROUTES = {
     clear = __clearDebugBuffer,
     com = function( p )
          local handler = COM_ROUTES[ p[ 2 ] ];
          assert( type( handler ) == "function", ( "Satchel_PrintUtils: unknown channel '%s'" ):format( tostring( p[ 2 ] ) ) );
          return handler( p );
     end,
};

function Satchel_PrintUtils( p )
     assert( type( p ) == "table", "Satchel_PrintUtils: table required!" );
     local handler = PRINT_ROUTES[ p[ 1 ] ];
     assert( type( handler ) == "function", ( "Satchel_PrintUtils: unknown route '%s'" ):format( tostring( p[ 1 ] ) ) );
     return handler( p );
end
