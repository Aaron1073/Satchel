local AddOnName, AddOnTable = ...

local function __debugConsole()
     if ( SatchelDebug ) then
          if ( SatchelDebug:IsShown() ) then
               SatchelDebug:Hide();
          else
               SatchelDebug:Show();
          end
     else
          Satchel_PrintUtils( { "com", "info", "Debug.Console", "Debug console not loaded" } );
     end
end

local function __debugVis()
     if ( not SatchelFrame ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.Vis", "SatchelFrame = nil" } );
          return;
     end
     local function FrameLine( label, f )
          if ( not f ) then
               Satchel_PrintUtils( { "com", "bug", "Debug.Vis", ( "%s = nil" ):format( label ) } );
               return;
          end
          local name = ( f.GetName and f:GetName() ) or "(no name)";
          local parent = ( f.GetParent and f:GetParent() and f:GetParent().GetName and f:GetParent():GetName() ) or "(no parent)";
          local w = ( f.GetWidth and f:GetWidth() ) or 0;
          local h = ( f.GetHeight and f:GetHeight() ) or 0;
          local shown = ( f.IsShown and f:IsShown() ) and "true" or "false";
          local alpha = ( f.GetAlpha and f:GetAlpha() ) or 0;
          local lvl = ( f.GetFrameLevel and f:GetFrameLevel() ) or 0;
          local strata = ( f.GetFrameStrata and f:GetFrameStrata() ) or "?";
          local pts = ( f.GetNumPoints and f:GetNumPoints() ) or 0;
          Satchel_PrintUtils( { "com", "bug", "Debug.Vis", ( "%s: %s parent = %s shown = %s size = %.0fx%.0f alpha = %.2f lvl = %d strata = %s points = %d" ):format( label, name, parent, shown, w, h, alpha, lvl, strata, pts ) } );
     end
     FrameLine( "SatchelFrame", SatchelFrame );
     FrameLine( "SatchelFrame.Bg", SatchelFrame.Bg );
     FrameLine( "SatchelFrameContent", SatchelFrameContent );
     FrameLine( "SatchelFrame.Content", SatchelFrame.Content );

     local views = SatchelFrameContent and SatchelFrameContent.__satchelViews;
     if ( type( views ) == "table" ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.Vis", ( "Views = %d" ):format( #views ) } );
          for idx, view in ipairs( views ) do
               FrameLine( ( "View[%d]" ):format( idx ), view );
               if ( view and view.ItemButtons and type( view.ItemButtons ) == "table" ) then
                    local count = 0;
                    for _ in pairs( view.ItemButtons ) do count = count + 1; end
                    Satchel_PrintUtils( { "com", "bug", "Debug.Vis", ( "View[%d] ItemButtons = %d" ):format( idx, count ) } );
                    local first = view.ItemButtons[ 1 + 0 ] or view.ItemButtons[ next( view.ItemButtons ) ];
                    if ( first and first.GetName ) then
                         Satchel_PrintUtils( { "com", "bug", "Debug.Vis", ( "View[%d] FirstButton = %s" ):format( idx, first:GetName() ) } );
                    end
               end
          end
     else
          Satchel_PrintUtils( { "com", "bug", "Debug.Vis", "Views = nil" } );
     end
end

local function __debugRegions()
     local r = { SatchelFrame:GetRegions() };
     Satchel_PrintUtils( { "com", "bug", "Debug.Regions", ( "Regions = %s" ):format( #r ) } );
     for i = 1, 10 do
          local x = r[ i ];
          if ( x ) then
               Satchel_PrintUtils( { "com", "bug", "Debug.Regions", ( "%s, %s, %s" ):format( i, x:GetObjectType(), x:GetName() or "(no name)" ) } );
          end
     end
end

local function __debugChildren()
     if ( not SatchelFrame ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.Children", "children: SatchelFrame is nil" } );
          return;
     end
     for k, v in pairs( SatchelFrame ) do
          if ( type( v ) == "table" and v.GetObjectType ) then
               Satchel_PrintUtils( { "com", "bug", "Debug.Children", ( " %s : %s" ):format( k, v:GetObjectType() ) } );
          end
     end
end

local function __debugMagic( d )
     assert( type( d[ #d ] ) == "string", "Debug.Magic: table arguments must be strings" );
     local _, _, rawVarName = unpack( d );
     if ( rawVarName ) then
          assert( type( rawVarName ) == "string", "Debug.Magic: table name must be a string" );
          Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( "Table Name: %s" ):format( rawVarName ) } );
     end
     local maxDepth = tonumber( d[ #d ]:match( "depth=(%d+)" ) ) or 6;
     local varName = rawVarName or "SatchelDB";
     local cur = _G[ varName ];
     local label = varName;
     local pathKeys = {};
     if ( cur == nil ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( "magic: variable '%s' not found" ):format( varName ) } );
          return;
     end
     for i = 4, #d do
          local segment = d[ i ];
          assert( type( segment ) == "string", ( "Debug.Magic: path segment at index %d must be a string" ):format( i ) );
          if ( not segment:match( "^depth=" ) ) then
               local key = tonumber( segment ) or segment;
               if ( type( cur ) == "table" and cur[ key ] ~= nil ) then
                    cur = cur[ key ];
                    label = segment;
                    table.insert( pathKeys, segment );
               else
                    Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( "magic: path not found at %s.%s" ):format( label, segment ) } );
                    return;
               end
          end
     end
     Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( "Array Dump: %s" ):format( label ) } );
     Satchel_PrintUtils( { "com", "bug", "Debug.Magic", "---------------------------------------" } );
     local function printTable( t, depth, key )
          if ( depth > maxDepth ) then return; end
          local indent = string.rep( "  ", depth );
          if ( key ) then
               Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( '%s["%s"] = {' ):format( indent, tostring( key ) ) } );
          end
          for k, v in pairs( t ) do
               if ( type( v ) == "table" ) then
                    printTable( v, depth + 1, k );
               else
                    Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( '%s  ["%s"] = %s,' ):format( indent, tostring( k ), tostring( v ) ) } );
               end
          end
          if ( key ) then
               Satchel_PrintUtils( { "com", "bug", "Debug.Magic", ( "%s}," ):format( indent ) } );
          end
     end
     printTable( cur, 0, pathKeys[ #pathKeys ] );
     Satchel_PrintUtils( { "com", "bug", "Debug.Magic", "---------------------------------------" } );
end

local function __debugDump()
     DevTools_Dump( SatchelFrame:GetSize() );
     DevTools_Dump( SatchelFrame:GetEffectiveScale() );
     DevTools_Dump( SatchelFrame:GetFrameStrata() );
     DevTools_Dump( SatchelFrame:GetFrameLevel() );
end

local function __debugNineSlice( d )
     local _, _, _, targetName = unpack( d );
     local p = _G and _G[ targetName ];
     if ( not p ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.NineSlice", "optslice: SettingsPanel not found (open Options first)" } );
          return;
     end
     local ns = p.NineSlice;
     if ( not ns ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.NineSlice", "optslice: SettingsPanel.NineSlice not found" } );
          return;
     end
     Satchel_PrintUtils( { "com", "bug", "Debug.NineSlice", "optslice: SettingsPanel.NineSlice" } );
     for _, field in ipairs( { "layoutType", "layoutName", "layout" } ) do
          if ( ns[ field ] ) then
               Satchel_PrintUtils( { "com", "bug", "Debug.NineSlice", ( "%s = %s" ):format( field, tostring( ns[ field ] ) ) } );
          end
     end
     for k, v in pairs( ns ) do
          if ( type( v ) == "table" and v.GetObjectType and v:GetObjectType() == "Texture" ) then
               local atlas = ( v.GetAtlas and v:GetAtlas() );
               local tex = ( v.GetTexture and v:GetTexture() );
               Satchel_PrintUtils( { "com", "bug", "Debug.NineSlice", ( "%s: atlas=%s tex=%s" ):format( tostring( k ), tostring( atlas ), tostring( tex ) ) } );
          end
     end
end

local function __debugSlot()
     local views = SatchelFrameContent and SatchelFrameContent.__satchelViews;
     local button;
     if ( type( views ) == "table" ) then
          for _, view in ipairs( views ) do
               if ( view and type( view.ItemButtons ) == "table" ) then
                    button = view.ItemButtons[ 1 + 0 ] or view.ItemButtons[ next( view.ItemButtons ) ];
                    if ( button ) then break; end
               end
          end
     end
     if ( not button ) then
          Satchel_PrintUtils( { "com", "bug", "Debug.Slot", "No slot button found" } );
          return;
     end
     local function InspectRegion( label, region )
          local objectType = region:GetObjectType();
          local shown = region.IsShown and region:IsShown();
          local atlas = region.GetAtlas and region:GetAtlas();
          local texture = region.GetTexture and region:GetTexture();
          local name = region.GetName and region:GetName();
          Satchel_PrintUtils( { "com", "bug", "Debug.Slot", ( "%s %s name=%s shown=%s atlas=%s texture=%s" ):format( label, objectType, tostring( name ), tostring( shown ), tostring( atlas ), tostring( texture ) ) } );
     end
     Satchel_PrintUtils( { "com", "bug", "Debug.Slot", ( "Button=%s shown=%s" ):format( tostring( button:GetName() ), tostring( button:IsShown() ) ) } );
     for regionIndex, region in ipairs( { button:GetRegions() } ) do
          InspectRegion( ( "Region[%d]" ):format( regionIndex ), region );
     end
     for childIndex, child in ipairs( { button:GetChildren() } ) do
          InspectRegion( ( "Child[%d]" ):format( childIndex ), child );
          for nestedIndex, region in ipairs( { child:GetRegions() } ) do
               InspectRegion( ( "Child[%d].Region[%d]" ):format( childIndex, nestedIndex ), region );
          end
     end
end

local function __debugState()
     Satchel_PrintUtils( { "com", "bug", "Debug.State", ( "State : %s Shown %s" ):format( tostring( SatchelDB and SatchelDB.State ), tostring( SatchelFrame and SatchelFrame:IsShown() ) ) } );
end

local DEBUG_ROUTES = {
     console = __debugConsole,
     vis = __debugVis,
     regions = __debugRegions,
     children = __debugChildren,
     magic = __debugMagic,
     dump = __debugDump,
     nineSlice = __debugNineSlice,
     slot = __debugSlot,
     state = __debugState,
};

function Satchel_Debug( d )
     assert( type( d ) == "table", "Debug.Main: Satchel: Error table required!" );
     local _, subCmd = unpack( d );
     Satchel_PrintUtils( { "com", "bug", "Debug.Satchel_Debug", ( "Running subset %s" ):format( tostring( subCmd ) ) } );
     local handler = DEBUG_ROUTES[ subCmd ];
     assert( type( handler ) == "function", ( "Satchel_Debug: unknown route '%s'" ):format( tostring( subCmd ) ) );
     return handler( d );
end