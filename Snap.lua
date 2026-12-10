local AddOnName, AddOnTable = ...

local SNAP_THRESHOLD = 18;
local SNAP_GAP_X = 8;
local SNAP_GAP_Y = 16;

local function __isSnapEnabled()
     local cfg = SatchelCDB and SatchelCDB.User and SatchelCDB.User.Config;
     return ( not cfg or cfg.snap ~= false );
end

local function __setSnapEnabled( state )
     SatchelCDB = SatchelCDB or {};
     SatchelCDB.User = SatchelCDB.User or {};
     SatchelCDB.User.Config = SatchelCDB.User.Config or {};
     SatchelCDB.User.Config.snap = state and true or false;
     local label = SatchelCDB.User.Config.snap and "|cFF00FF00ON|r" or "|cFF808080OFF|r";
     Satchel_PrintUtils( { "com", "info", "Snap", ( "Container snapping is now : %s" ):format( label ) } );
end

local function __getScreenRect( frame )
     local scale = frame:GetScale() or 1;
     local left = frame:GetLeft();
     local right = frame:GetRight();
     local top = frame:GetTop();
     local bottom = frame:GetBottom();
     if ( not ( left and right and top and bottom ) ) then
          return nil;
     end
     return {
          left = left * scale,
          right = right * scale,
          top = top * scale,
          bottom = bottom * scale,
          width = ( right - left ) * scale,
          height = ( top - bottom ) * scale,
          scale = scale,
     };
end

local function __snapFrameToNeighbors( s )
     local _, _, frame = unpack( s );
     if ( not frame or not __isSnapEnabled() ) then return false; end
     if ( IsShiftKeyDown and IsShiftKeyDown() ) then return false; end

     local rect = __getScreenRect( frame );
     if ( not rect ) then return false; end

     local bestX, bestDistX = nil, SNAP_THRESHOLD + 1;
     local bestY, bestDistY = nil, SNAP_THRESHOLD + 1;

     local candidates = Satchel_GetAllBagFrames and Satchel_GetAllBagFrames() or {};
     for _, other in ipairs( candidates ) do
          if ( other and other ~= frame and other:IsShown() ) then
               local oRect = __getScreenRect( other );
               if ( oRect ) then
                    local gapX = SNAP_GAP_X;
                    local gapY = ( frame.PortraitContainer and frame.PortraitContainer:IsShown() ) and SNAP_GAP_Y or SNAP_GAP_X;
                    local xCandidates = {
                         { target = oRect.right + gapX, dist = math.abs( rect.left - ( oRect.right + gapX ) ) },
                         { target = oRect.left - gapX - rect.width, dist = math.abs( rect.right - ( oRect.left - gapX ) ) },
                         { target = oRect.left, dist = math.abs( rect.left - oRect.left ) },
                         { target = oRect.right - rect.width, dist = math.abs( rect.right - oRect.right ) },
                    };
                    for _, cand in ipairs( xCandidates ) do
                         if ( cand.dist < bestDistX ) then
                              bestDistX = cand.dist;
                              bestX = cand.target;
                         end
                    end

                    local yCandidates = {
                         { target = oRect.bottom - gapY, dist = math.abs( rect.top - ( oRect.bottom - gapY ) ) },
                         { target = oRect.top + gapY + rect.height, dist = math.abs( rect.bottom - ( oRect.top + gapY ) ) },
                         { target = oRect.top, dist = math.abs( rect.top - oRect.top ) },
                         { target = oRect.bottom + rect.height, dist = math.abs( rect.bottom - oRect.bottom ) },
                    };
                    for _, cand in ipairs( yCandidates ) do
                         if ( cand.dist < bestDistY ) then
                              bestDistY = cand.dist;
                              bestY = cand.target;
                         end
                    end
               end
          end
     end

     if ( bestX == nil and bestY == nil ) then
          return false;
     end

     local uiTop = UIParent and UIParent:GetTop() or 0;
     local finalLeft = bestX or rect.left;
     local finalTop = bestY or rect.top;

     frame:ClearAllPoints();
     frame:SetPoint( "TOPLEFT", UIParent, "TOPLEFT", finalLeft / rect.scale, ( finalTop - uiTop ) / rect.scale );
     Satchel_PrintUtils( { "com", "bug", "Snap.Frame", ( "Snapped %s to (%.0f, %.0f)" ):format( tostring( frame:GetName() or "frame" ), finalLeft, finalTop ) } );
     return true;
end

local SNAP_ROUTES = {
     snap = {
          frame = __snapFrameToNeighbors,
          toggle = function() __setSnapEnabled( not __isSnapEnabled() ); end,
          enable = function() __setSnapEnabled( true ); end,
          disable = function() __setSnapEnabled( false ); end,
          isEnabled = __isSnapEnabled,
     },
};

function Satchel_SnapUtils( s )
     assert( type( s ) == "table", "Satchel_SnapUtils: table required!" );
     local groupKey, subCmd = unpack( s );
     local group = SNAP_ROUTES[ groupKey ];
     local handler = group and group[ subCmd ];
     assert( type( handler ) == "function", ( "Satchel_SnapUtils: unknown route '%s.%s'" ):format( tostring( groupKey ), tostring( subCmd ) ) );
     return handler( s );
end
