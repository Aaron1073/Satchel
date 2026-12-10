local AddOnName, AddOnTable = ...

local ExtraBagFrames = {};

function Satchel_GetAllBagFrames()
     local list = {};
     if ( SatchelFrame ) then
          table.insert( list, SatchelFrame );
     end
     for _, frame in pairs( ExtraBagFrames ) do
          table.insert( list, frame );
     end
     return list;
end

local function __getContainerSlots( bagID )
     if ( C_Container and C_Container.GetContainerNumSlots ) then
          return C_Container.GetContainerNumSlots( bagID ) or 0;
     elseif ( GetContainerNumSlots ) then
          return GetContainerNumSlots( bagID ) or 0;
     end
     return 0;
end

local function __getInventoryID( bagID )
     if ( C_Container and C_Container.ContainerIDToInventoryID ) then
          return C_Container.ContainerIDToInventoryID( bagID );
     elseif ( ContainerIDToInventoryID ) then
          return ContainerIDToInventoryID( bagID );
     end
     return nil;
end

local function __updateContainerStatusBar( frame, bags )
     local statusBar = frame and frame.StatusBar;
     if ( not statusBar ) then return; end

     local freeSlotText = statusBar.FreeSlots;
     if ( not freeSlotText ) then return; end

     local freeSlots, totalSlots = 0, 0;
     for _, bagID in ipairs( bags or {} ) do
          local slots = __getContainerSlots( bagID );
          if ( slots > 0 ) then
               totalSlots = totalSlots + slots;
               local free = 0;
               if ( C_Container and C_Container.GetContainerNumFreeSlots ) then
                    free = C_Container.GetContainerNumFreeSlots( bagID ) or 0;
               elseif ( GetContainerNumFreeSlots ) then
                    free = GetContainerNumFreeSlots( bagID ) or 0;
               end
               freeSlots = freeSlots + free;
          end
     end

     freeSlotText:SetText( ( "%d/%d Free" ):format( freeSlots, totalSlots ) );
end

local function __updateAllStatusBars()
     local set = SatchelCDB and SatchelCDB.Set;
     local defs = set and set.views or {};
     for idx, viewDef in ipairs( defs ) do
          local frame = ( idx == 1 ) and SatchelFrame or ExtraBagFrames[ idx - 1 ];
          if ( frame ) then
               __updateContainerStatusBar( frame, viewDef.bags );
          end
     end
end

local function __updateContainerPortrait( frame, viewDef )
     if ( not frame or not frame.PortraitContainer or not frame.PortraitContainer.portrait ) then
          return;
     end
     local portrait = frame.PortraitContainer.portrait;
     if ( not portrait.__satchelMasked ) then
          local mask = frame.PortraitContainer.CircleMask;
          if ( not mask and frame.PortraitContainer.CreateMaskTexture ) then
               mask = frame.PortraitContainer:CreateMaskTexture();
               mask:SetAllPoints( portrait );
               mask:SetTexture( "Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE" );
               frame.PortraitContainer.CircleMask = mask;
          end
          if ( mask and portrait.AddMaskTexture ) then
               portrait:AddMaskTexture( mask );
          end
          portrait.__satchelMasked = true;
     end
     local bags = viewDef and viewDef.bags or {};
     local hasBackpack = false;
     for _, bagID in ipairs( bags ) do
          if ( bagID == 0 ) then
               hasBackpack = true;
               break;
          end
     end
     local tex = "Interface\\Buttons\\Button-Backpack-Up";
     if ( not hasBackpack and #bags > 0 ) then
          local firstBag = bags[ 1 ];
          local inventoryID = __getInventoryID( firstBag );
          local bagTexture = inventoryID and GetInventoryItemTexture( "player", inventoryID );
          tex = bagTexture or "Interface\\Icons\\INV_Misc_Bag_08";
     end
     if ( SetPortraitToTexture ) then
          SetPortraitToTexture( portrait, tex );
     else
          portrait:SetTexture( tex );
     end
     portrait:SetTexCoord( 0.08, 0.92, 0.08, 0.92 );
end

local function __saveFramePosition( frame )
     local userKey = SatchelFrame.__satchelUserKey;
     local setKey = SatchelFrame.__satchelActiveSet or "Set1";

     local viewKey = tostring( frame.__satchelViewKey or "0" );
     if ( not userKey or not SatchelDB or not SatchelDB.Users or not SatchelDB.Users[ userKey ] ) then
          return;
     end
     local u = SatchelDB.Users[ userKey ];
     u.Pos = u.Pos or {};
     if ( type( u.Pos[ setKey ] ) ~= "table" ) then
          u.Pos[ setKey ] = {};
     elseif ( u.Pos[ setKey ].point ) then
          u.Pos[ setKey ] = { [ "0" ] = u.Pos[ setKey ] };
     end
     local scale = frame:GetScale() or 1;
     local left = frame:GetLeft();
     local top = frame:GetTop();
     local uiTop = UIParent and UIParent:GetTop() or 0;
     if ( left and top ) then
          u.Pos[ setKey ][ viewKey ] = {
               point = "TOPLEFT",
               relPoint = "TOPLEFT",
               x = math.floor( ( left * scale ) + 0.5 ),
               y = math.floor( ( ( top * scale ) - uiTop ) + 0.5 ),
          };
     end
end

local function __applyFramePosition( frame, idx )
     local userKey = SatchelFrame.__satchelUserKey;
     local setKey = SatchelFrame.__satchelActiveSet or "Set1";
     local viewKey = tostring( frame.__satchelViewKey or ( idx - 1 ) );
     local u = userKey and SatchelDB and SatchelDB.Users and SatchelDB.Users[ userKey ];
     local setPos = u and u.Pos and u.Pos[ setKey ];
     local p = setPos and ( setPos[ viewKey ] or ( idx == 1 and setPos.point and setPos ) );
     local scale = frame:GetScale() or 1;

     frame:ClearAllPoints();
     if ( p and p.point ) then
          local x = ( tonumber( p.x ) or 0 ) / scale;
          local y = ( tonumber( p.y ) or 0 ) / scale;
          frame:SetPoint( p.point, UIParent, p.relPoint or p.point, x, y );
     elseif ( idx == 1 ) then
          frame:SetPoint( "BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -40 / scale, 120 / scale );
     else
          local prevFrame = ( idx == 2 ) and SatchelFrame or ExtraBagFrames[ idx - 2 ];
          if ( prevFrame and prevFrame:IsShown() ) then
               frame:SetPoint( "BOTTOMRIGHT", prevFrame, "BOTTOMLEFT", -12, 0 );
          else
               frame:SetPoint( "BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -( 40 + ( ( idx - 1 ) * 260 ) ) / scale, 120 / scale );
          end
     end
end

local function __setupContainerDrag( frame )
     if ( frame.__satchelDragReady ) then return; end
     frame:SetMovable( true );
     frame:SetClampedToScreen( true );
     local dragRegions = {
          frame.TitleContainer,
          frame.PortraitContainer,
          frame.PortraitButton,
          frame.Bg,
     };
     for _, region in ipairs( dragRegions ) do
          if ( region ) then
               region:EnableMouse( true );
               region:SetScript( "OnMouseDown", function( _, button )
                         if ( button == "LeftButton" ) then
                              frame:StartMoving();
                         end
                    end
               );
               region:SetScript( "OnMouseUp", function( _, button )
                         if ( button == "LeftButton" ) then
                              frame:StopMovingOrSizing();
                              if ( Satchel_SnapUtils ) then
                                   Satchel_SnapUtils( { "snap", "frame", frame } );
                              end
                              __saveFramePosition( frame );
                         end
                    end
               );
          end
     end
     frame.__satchelDragReady = true;
end
local function __getExtraBagFrame( extraIndex )
     if ( ExtraBagFrames[ extraIndex ] ) then
          return ExtraBagFrames[ extraIndex ];
     end

     local frameName = "SatchelContainerFrame" .. ( extraIndex + 1 );
     local frame = CreateFrame( "Frame", frameName, UIParent, "PortraitFrameTemplate" );
     frame:SetToplevel( true );
     frame:SetMovable( true );
     frame:EnableMouse( true );
     frame:SetClampedToScreen( true );
     frame:SetFrameStrata( "HIGH" );
     frame:Hide();

     frame.Content = CreateFrame( "Frame", frameName .. "Content", frame );
     frame.Content:SetPoint( "TOPLEFT", frame, "TOPLEFT", 10, -60 );
     frame.Content:SetPoint( "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 30 );

     frame.StatusBar = CreateFrame( "Frame", nil, frame );
     frame.StatusBar:SetHeight( 22 );
     frame.StatusBar:SetPoint( "BOTTOMLEFT", frame, "BOTTOMLEFT", 10, 6 );
     frame.StatusBar:SetPoint( "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 6 );

     frame.StatusBar.FreeSlots = frame.StatusBar:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     frame.StatusBar.FreeSlots:SetPoint( "LEFT", 4, 0 );
     frame.StatusBar.FreeSlots:SetJustifyH( "LEFT" );
     frame.StatusBar.FreeSlots:SetText( "0/0 Free" );

     frame.PortraitButton = CreateFrame( "Button", nil, frame );
     frame.PortraitButton:SetSize( 60, 60 );
     frame.PortraitButton:SetPoint( "TOPLEFT", -5, 7 );
     frame.PortraitButton:SetScript( "OnEnter", function( self )
          GameTooltip:SetOwner( self, "ANCHOR_RIGHT" );
          GameTooltip:SetText( "Satchel", 1, 1, 1 );
          GameTooltip:AddLine( "Click to configure this container", 0.8, 0.8, 0.8 );
          GameTooltip:Show();
          end
     );
     frame.PortraitButton:SetScript( "OnLeave", function()
          GameTooltip:Hide();
          end
     );
     frame.PortraitButton:SetScript( "OnClick", function()
          if ( PlaySound and SOUNDKIT ) then
               PlaySound( SOUNDKIT.IG_CHARACTER_INFO_TAB or 841 );
          end
          Satchel_SettingsUtils( { "toggle", frame.__satchelViewIdx or 1 } );
          end
     );
     if ( frame.CloseButton ) then
          frame.CloseButton:HookScript( "OnClick", function()
               if ( PlaySound and SOUNDKIT ) then
                    PlaySound( SOUNDKIT.IG_BACKPACK_CLOSE or 863 );
               end
               end
          );
     end

     __setupContainerDrag( frame );
     ExtraBagFrames[ extraIndex ] = frame;
     return frame;
end

local function __drawAllContainers( userKey, onlyIdx, includeIndependent )
     userKey = userKey or SatchelFrame.__satchelUserKey or select( 6, Satchel_ConfigUtils( { "getUserInfo" } ) );
     SatchelFrame.__satchelUserKey = userKey;
     local u = userKey and SatchelDB and SatchelDB.Users and SatchelDB.Users[ userKey ];
     local setKey = SatchelFrame.__satchelActiveSet or ( u and u.Active ) or "Set1";
     SatchelFrame.__satchelActiveSet = setKey;

     local set = SatchelCDB and SatchelCDB.Set;
     if ( not set or type( set.views ) ~= "table" or #set.views == 0 ) then
          Satchel_BagUtils( { "bag", "layout" } );
          set = SatchelCDB and SatchelCDB.Set;
     end
     local defs = ( set and type( set.views ) == "table" ) and set.views or {};
     local inset = SatchelCDB.Content;

     if ( not onlyIdx ) then
          for _, extra in pairs( ExtraBagFrames or {} ) do
               extra:Hide();
          end
     end

     if ( #defs == 0 ) then
          if ( not InCombatLockdown() ) then
               SatchelFrame:SetSize( 380, 260 );
               __applyFramePosition( SatchelFrame, 1 );
          end
          SatchelFrame:Show();
          return;
     end

     for idx, viewDef in ipairs( defs ) do
          local skipIndependent = ( not onlyIdx and not includeIndependent and viewDef.independent == true );
          if ( not skipIndependent and ( not onlyIdx or idx == onlyIdx ) ) then
               local frame = ( idx == 1 ) and SatchelFrame or ( InCombatLockdown() and ExtraBagFrames[ idx - 1 ] or __getExtraBagFrame( idx - 1 ) );
               if ( frame ) then
                    local content = frame.Content;
                    frame.__satchelViewKey = tostring( viewDef.key or ( idx - 1 ) );
                    frame.__satchelViewIdx = idx;

                    if ( not InCombatLockdown() ) then
                         if ( idx == 1 ) then
                              __setupContainerDrag( frame );
                              if ( frame.CloseButton and not frame.__satchelCloseSoundHooked ) then
                                   frame.CloseButton:HookScript( "OnClick", function()
                                             if ( PlaySound and SOUNDKIT ) then
                                                  PlaySound( SOUNDKIT.IG_BACKPACK_CLOSE or 863 );
                                             end
                                        end
                                   );
                                   frame.__satchelCloseSoundHooked = true;
                              end
                              if ( frame.PortraitButton ) then
                                   local baseLvl = ( frame.PortraitContainer and frame.PortraitContainer:GetFrameLevel() ) or frame:GetFrameLevel();
                                   frame.PortraitButton:SetFrameLevel( baseLvl + 5 );
                                   frame.PortraitButton:SetScript( "OnClick", function()
                                             if ( PlaySound and SOUNDKIT ) then
                                                  PlaySound( SOUNDKIT.IG_CHARACTER_INFO_TAB or 841 );
                                             end
                                             Satchel_SettingsUtils( { "toggle", 1 } );
                                        end
                                   );
                              end
                         end

                         for _, oldView in ipairs( content.__satchelViews or {} ) do
                              oldView:Hide();
                         end
                         content.__satchelViews = {};
                         local viewName = ( "SatchelView_%s_%s_%s" ):format( tostring( userKey ), tostring( setKey ), tostring( viewDef.key or idx ) );
                         local view = _G[ viewName ] or CreateFrame( "Frame", viewName, content );
                         view:SetParent( content );
                         view:ClearAllPoints();
                         view:SetPoint( "TOPLEFT", content, "TOPLEFT", 0, 0 );
                         view:SetSize( 1, 1 );
                         view:Show();
                         table.insert( content.__satchelViews, view );
                         Satchel_LayoutUtils( { "grid", "geom", setKey, view, viewDef, idx } );
                         local w = view:GetWidth() or 0;
                         local h = view:GetHeight() or 0;
                         local frameW = math.max( 168, w + inset.inSetL + inset.inSetR );
                         local frameH = h + inset.inSetT + inset.inSetB;
                         frame:SetSize( frameW, frameH );
                         local cfgScale = SatchelCDB and SatchelCDB.User and SatchelCDB.User.Config and SatchelCDB.User.Config.scale;
                         local viewScale = tonumber( viewDef.scale ) or tonumber( cfgScale ) or 100;
                         frame:SetScale( viewScale / 100 );
                         __applyFramePosition( frame, idx );
                    else
                         Satchel_LayoutUtils( { "grid", "update" } );
                    end

                    frame:Show();

                    if ( not InCombatLockdown() ) then
                         Satchel_SkinUtils( { "skin", "apply", nil, frame } );
                    end
                    if ( frame.TitleContainer and frame.TitleContainer.TitleText ) then
                         if ( viewDef.name and viewDef.name ~= "" ) then
                              frame.TitleContainer.TitleText:SetText( viewDef.name );
                         elseif ( idx > 1 ) then
                              frame.TitleContainer.TitleText:SetText( ( "Bag %d" ):format( viewDef.bags and viewDef.bags[ 1 ] or idx ) );
                         end
                    end
                    if ( frame.PortraitContainer and frame.PortraitContainer:IsShown() ) then
                         __updateContainerPortrait( frame, viewDef );
                    end
                    __updateContainerStatusBar( frame, viewDef.bags );
               end
          end
     end
end
local function __getActiveUserKey()
     return SatchelFrame.__satchelUserKey or select( 6, Satchel_ConfigUtils( { "getUserInfo" } ) );
end

local function __toggleAllBags()
     local anyContainerShown = false;
     for _, frame in ipairs( Satchel_GetAllBagFrames() ) do
          if ( frame:IsShown() ) then
               anyContainerShown = true;
               break;
          end
     end
     Satchel_BagUtils( { "bag", anyContainerShown and "hide" or "show" } );
end

local function __showAllBags()
     local wasHidden = not SatchelFrame:IsShown();
     __drawAllContainers( __getActiveUserKey() );
     if ( wasHidden and PlaySound and SOUNDKIT ) then
          PlaySound( SOUNDKIT.IG_BACKPACK_OPEN or 862 );
     end
end

local function __hideAllBags()
     local anyWasShown = false;
     for _, frame in ipairs( Satchel_GetAllBagFrames() ) do
          if ( frame:IsShown() ) then
               anyWasShown = true;
          end
          frame:Hide();
     end
     if ( anyWasShown and PlaySound and SOUNDKIT ) then
          PlaySound( SOUNDKIT.IG_BACKPACK_CLOSE or 863 );
     end
end

local function __handleSingleBag( b )
     local _, subCmd, arg1 = unpack( b );
     local targetBagID = tonumber( arg1 );
     if ( targetBagID == nil ) then return; end

     local key = __getActiveUserKey();
     local foundSetKey, foundViewIdx, foundViewDef;
     local activeKey = SatchelFrame.__satchelActiveSet or "Set1";
     local searchOrder = { activeKey };
     if ( SatchelDB and type( SatchelDB.Sets ) == "table" ) then
          for sKey in pairs( SatchelDB.Sets ) do
               if ( sKey ~= activeKey ) then
                    table.insert( searchOrder, sKey );
               end
          end
     end

     for _, sKey in ipairs( searchOrder ) do
          local sObj = SatchelDB and SatchelDB.Sets and SatchelDB.Sets[ sKey ];
          for idx, viewDef in ipairs( sObj and sObj.views or {} ) do
               for _, bagID in ipairs( viewDef.bags or {} ) do
                    if ( tonumber( bagID ) == targetBagID ) then
                         foundSetKey = sKey;
                         foundViewIdx = idx;
                         foundViewDef = viewDef;
                         break;
                    end
               end
               if ( foundViewDef ) then break; end
          end
          if ( foundViewDef ) then break; end
     end

     if ( not foundViewDef ) then return; end

     if ( foundSetKey == activeKey ) then
          local frame = ( foundViewIdx == 1 ) and SatchelFrame or ( InCombatLockdown() and ExtraBagFrames[ foundViewIdx - 1 ] or __getExtraBagFrame( foundViewIdx - 1 ) );
          if ( not frame ) then return; end
          if ( subCmd == "hideBag" or ( subCmd == "toggleBag" and frame:IsShown() ) ) then
               frame:Hide();
               if ( PlaySound and SOUNDKIT ) then
                    PlaySound( SOUNDKIT.IG_BACKPACK_CLOSE or 863 );
               end
          elseif ( subCmd == "showBag" or not frame:IsShown() ) then
               __drawAllContainers( key, foundViewIdx, true );
               if ( PlaySound and SOUNDKIT ) then
                    PlaySound( SOUNDKIT.IG_BACKPACK_OPEN or 862 );
               end
          end
     end
end

local function __buildActiveLayout()
     local userKey = __getActiveUserKey();
     local u = userKey and SatchelDB and SatchelDB.Users and SatchelDB.Users[ userKey ];
     local setKey = SatchelFrame.__satchelActiveSet or ( u and u.Active ) or "Set1";
     SatchelFrame.__satchelActiveSet = setKey;
     local globalSet = SatchelDB.Sets and SatchelDB.Sets[ setKey ];
     if ( type( globalSet ) ~= "table" ) then return; end
     local set = {};
     set.name = globalSet.name;
     set.views = {};
     for idx, viewDef in ipairs( globalSet.views or {} ) do
          set.views[ idx ] = {
               key = viewDef.key,
               name = viewDef.name,
               cols = viewDef.cols,
               scale = viewDef.scale,
               independent = viewDef.independent,
               bags = viewDef.bags and { unpack( viewDef.bags ) } or {},
          };
     end
     set.__bags = {};
     local totalSlots = 0;
     local bagCount = 0;
     local invBagIDs = Satchel_GetInventoryBagIDs and Satchel_GetInventoryBagIDs() or { 0, 1, 2, 3, 4 };
     for _, bag in ipairs( invBagIDs ) do
          local slots = __getContainerSlots( bag );
          if ( slots > 0 ) then
               local invID = __getInventoryID( bag );
               local icon = invID and GetInventoryItemTexture( "player", invID );
               set.__bags[ tostring( bag ) ] = {
                    bag = tostring( bag ),
                    slots = slots,
                    icon = icon,
               };
               totalSlots = totalSlots + slots;
               bagCount = bagCount + 1;
          end
     end
     set.__bags.totalSlots = totalSlots;
     set.__bags.bagCount = bagCount;
     local pruned = {};
     for _, viewDef in ipairs( set.views ) do
          local validBags = {};
          local viewSlots = 0;
          for _, bagID in ipairs( viewDef.bags or {} ) do
               local rec = set.__bags[ tostring( bagID ) ];
               if ( rec and tonumber( rec.slots ) and rec.slots > 0 ) then
                    table.insert( validBags, bagID );
                    viewSlots = viewSlots + rec.slots;
               end
          end
          if ( viewSlots > 0 ) then
               viewDef.bags = validBags;
               table.insert( pruned, viewDef );
          end
     end
     if ( #pruned == 0 and Satchel_BuildDefaultViews ) then
          pruned = Satchel_BuildDefaultViews();
     end
     set.views = pruned;
     SatchelCDB = SatchelCDB or {};
     SatchelCDB.Set = set;
     Satchel_PrintUtils( { "com", "bug", "BagUtils.Layout", ( "Copied %s, mapped %d bags (%d slots), %d views active" ):format( setKey, bagCount, totalSlots, #set.views ) } );
end

local BAG_ROUTES = {
     bag = {
          toggle = __toggleAllBags,
          show = __showAllBags,
          hide = __hideAllBags,
          showBag = __handleSingleBag,
          toggleBag = __handleSingleBag,
          hideBag = __handleSingleBag,
          status = __updateAllStatusBars,
          rebuild = function() __drawAllContainers( __getActiveUserKey() ); end,
          ApplyXY = function()
               for idx, frame in ipairs( Satchel_GetAllBagFrames() ) do
                    __applyFramePosition( frame, idx );
               end
          end,
          SaveXY = function( b )
               local _, _, arg1 = unpack( b );
               local frame = ( type( arg1 ) == "table" ) and arg1 or SatchelFrame;
               __saveFramePosition( frame );
          end,
          portrait = function()
               local set = SatchelCDB and SatchelCDB.Set;
               local defs = set and set.views or {};
               for idx, viewDef in ipairs( defs ) do
                    local frame = ( idx == 1 ) and SatchelFrame or ExtraBagFrames[ idx - 1 ];
                    if ( frame and frame.PortraitContainer and frame.PortraitContainer:IsShown() ) then
                         __updateContainerPortrait( frame, viewDef );
                    end
               end
          end,
          layout = __buildActiveLayout,
          prebuild = function()
               if ( InCombatLockdown() ) then return; end
               __drawAllContainers( __getActiveUserKey() );
               __hideAllBags();
          end,
     },
};

function Satchel_BagUtils( b )
     assert( type( b ) == "table", "Satchel_BagUtils: table required!" );
     if ( not SatchelFrame ) then
          Satchel_PrintUtils( { "com", "info", "Satchel_BagUtils", "SatchelFrame not yet loaded" } );
          return;
     end
     local groupKey, subCmd = unpack( b );
     local group = BAG_ROUTES[ groupKey ];
     local handler = group and group[ subCmd ];
     assert( type( handler ) == "function", ( "Satchel_BagUtils: unknown route '%s.%s'" ):format( tostring( groupKey ), tostring( subCmd ) ) );
     return handler( b );
end
