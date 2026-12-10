local AddOnName, AddOnTable = ...

local SKIN_CHOICES = {
     { key = "Classic", label = "Classic Bag" },
     { key = "Modern", label = "Modern Bag" },
     { key = "Bank", label = "Bank" },
     { key = "Keyring", label = "Keyring" },
     { key = "Gold", label = "Gold" },
     { key = "Dark", label = "Dark Minimal" },
     { key = "Minimal", label = "Minimal" },
     { key = "ElvUI", label = "ElvUI Style" },
};

local function __getConfig()
     SatchelCDB = SatchelCDB or {};
     SatchelCDB.User = SatchelCDB.User or {};
     SatchelCDB.User.Config = SatchelCDB.User.Config or {};
     return SatchelCDB.User.Config;
end

local function __refreshSettings( shouldRebuild )
     Satchel_BagUtils( { "bag", "layout" } );
     local isContainerShown = false;
     if ( shouldRebuild and SatchelFrame and SatchelFrame.__satchelMode ~= "settings" ) then
          local frames = Satchel_GetAllBagFrames and Satchel_GetAllBagFrames() or { SatchelFrame };
          for _, frame in ipairs( frames ) do
               if ( frame and frame:IsShown() ) then
                    isContainerShown = true;
                    break;
               end
          end
     end
     if ( isContainerShown ) then
          Satchel_BagUtils( { "bag", "rebuild" } );
     elseif ( Satchel_LayoutUtils ) then
          Satchel_LayoutUtils( { "grid", "update" } );
     end
end

local function __commitSettings()
     __refreshSettings( true );
end

local function __getBagTexture( bagID )
     if ( bagID == 0 ) then
          return "Interface\\Buttons\\Button-Backpack-Up";
     end
     local invID = ( C_Container and C_Container.ContainerIDToInventoryID and C_Container.ContainerIDToInventoryID( bagID ) )
                or ( ContainerIDToInventoryID and ContainerIDToInventoryID( bagID ) );
     local tex = invID and GetInventoryItemTexture( "player", invID );
     return tex or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag";
end

local function __getBagSlots( bagID )
     if ( C_Container and C_Container.GetContainerNumSlots ) then
          return C_Container.GetContainerNumSlots( bagID ) or 0;
     elseif ( GetContainerNumSlots ) then
          return GetContainerNumSlots( bagID ) or 0;
     end
     return 0;
end

local function __getBagLabel( bagID )
     if ( bagID == 0 ) then return "Backpack"; end
     if ( C_Container and C_Container.GetBagName ) then
          return C_Container.GetBagName( bagID ) or ( "Bag %d" ):format( bagID );
     elseif ( GetBagName ) then
          return GetBagName( bagID ) or ( "Bag %d" ):format( bagID );
     end
     return ( "Bag %d" ):format( bagID );
end

local function __findViewIndexForBag( views, bagID )
     for idx, viewDef in ipairs( views or {} ) do
          for _, bID in ipairs( viewDef.bags or {} ) do
               if ( bID == bagID ) then
                    return idx;
               end
          end
     end
     return nil;
end

local function __getSortedSetKeys()
     local keys = {};
     if ( SatchelDB and type( SatchelDB.Sets ) == "table" ) then
          for k in pairs( SatchelDB.Sets ) do
               table.insert( keys, k );
          end
          table.sort( keys, function( a, b )
               local na = tonumber( tostring( a ):match( "^Set(%d+)$" ) );
               local nb = tonumber( tostring( b ):match( "^Set(%d+)$" ) );
               if ( na and nb ) then return na < nb; end
               return tostring( a ) < tostring( b );
               end
          );
     end
     return keys;
end

local function __getNextSetKey()
     local maxNum = 0;
     if ( SatchelDB and type( SatchelDB.Sets ) == "table" ) then
          for k in pairs( SatchelDB.Sets ) do
               local n = tonumber( tostring( k ):match( "^Set(%d+)$" ) );
               if ( n and n > maxNum ) then
                    maxNum = n;
               end
          end
     end
     return ( "Set%s" ):format( maxNum + 1 );
end

local function __getEditingSet( panel )
     SatchelDB = SatchelDB or {};
     SatchelDB.Sets = SatchelDB.Sets or {};
     if ( not SatchelDB.Sets.Set1 ) then
          SatchelDB.Sets.Set1 = {
               name = "All-in-One",
               openWithAll = true,
               views = Satchel_BuildDefaultViews(),
          };
     end
     local setKey = panel.selectedSetKey or SatchelFrame.__satchelActiveSet or "Set1";
     if ( not SatchelDB.Sets[ setKey ] ) then
          setKey = "Set1";
     end
     panel.selectedSetKey = setKey;
     return SatchelDB.Sets[ setKey ], setKey;
end

local function __getEquippedInventoryBags()
     local equippedBags = {};
     local candidates = Satchel_GetInventoryBagIDs and Satchel_GetInventoryBagIDs() or { 0, 1, 2, 3, 4 };
     for _, bagID in ipairs( candidates ) do
          if ( __getBagSlots( bagID ) > 0 ) then
               table.insert( equippedBags, bagID );
          end
     end
     return equippedBags;
end

local function __getSkinLabel( skinKey )
     for _, item in ipairs( SKIN_CHOICES ) do
          if ( item.key == skinKey ) then
               return item.label;
          end
     end
     return skinKey or "Classic Bag";
end

local function __syncControlsToSelectedView( panel )
     panel.syncingControls = true;
     local set, setKey = __getEditingSet( panel );
     local views = set and set.views or {};
     local idx = math.max( 1, math.min( math.max( 1, #views ), panel.selectedViewIdx or 1 ) );
     panel.selectedViewIdx = idx;
     local viewDef = views[ idx ];
     local config = __getConfig();
     local activeSetKey = SatchelFrame.__satchelActiveSet or "Set1";

     if ( panel.setDropdown ) then
          local label = ( set and set.name and set.name ~= "" ) and ( "%s (%s)" ):format( set.name, setKey ) or setKey;
          UIDropDownMenu_SetText( panel.setDropdown, label );
     end
     if ( panel.setNameBox ) then
          panel.setNameBox:SetText( ( set and set.name ) or setKey );
     end
     if ( panel.activateSetBtn ) then
          local isCurrentActive = ( setKey == activeSetKey );
          panel.activateSetBtn:SetEnabled( not isCurrentActive );
          panel.activateSetBtn:SetText( isCurrentActive and "Active" or "Use Set" );
     end
     if ( panel.deleteSetBtn ) then
          panel.deleteSetBtn:SetEnabled( setKey ~= "Set1" );
     end
     if ( panel.mergeViewBtn ) then
          panel.mergeViewBtn:SetEnabled( idx > 1 );
     end

     local cols = tonumber( viewDef and viewDef.cols ) or tonumber( config.cols ) or 10;
     panel.colsSlider:SetValue( cols );
     panel.colsSlider.Text:SetText( ( "Columns - %d" ):format( cols ) );

     local scale = tonumber( viewDef and viewDef.scale ) or ( idx == 1 and tonumber( config.scale ) ) or 100;
     panel.scaleSlider:SetValue( scale );
     panel.scaleSlider.Text:SetText( ( "Scale - %d%%" ):format( scale ) );

     if ( panel.nameBox ) then
          local curName = ( viewDef and viewDef.name ) or ( idx == 1 and "Backpack" ) or ( "Container %d" ):format( idx );
          panel.nameBox:SetText( curName );
     end
     if ( panel.skinDropdown ) then
          local curSkin = panel.pendingSkin or ( Satchel_SkinUtils and Satchel_SkinUtils( { "skin", "get" } ) ) or "Classic";
          panel.pendingSkin = curSkin;
          UIDropDownMenu_SetText( panel.skinDropdown, __getSkinLabel( curSkin ) );
     end
     if ( panel.independentCheck ) then
          panel.independentCheck:SetChecked( viewDef and viewDef.independent == true );
          panel.independentCheck:SetEnabled( idx > 1 );
     end
     if ( panel.snapCheck ) then
          panel.snapCheck:SetChecked( config.snap ~= false );
     end
     if ( panel.newItemsCheck ) then
          panel.newItemsCheck:SetChecked( config.newItems ~= false );
     end
     if ( panel.qualityItemsCheck ) then
          panel.qualityItemsCheck:SetChecked( config.qsItems ~= false );
     end
     if ( panel.questItemsCheck ) then
          panel.questItemsCheck:SetChecked( config.qItem ~= false );
     end
     if ( panel.intensitySlider ) then
          local rawIntensity = tonumber( config.iIntensity ) or 0.5;
          local pct = math.max( 15, math.min( 100, math.floor( ( rawIntensity * 100 ) + 0.5 ) ) );
          panel.intensitySlider:SetValue( pct );
          panel.intensitySlider.Text:SetText( ( "New Item Glow Intensity - %d%%" ):format( pct ) );
     end

     local equippedBags = __getEquippedInventoryBags();
     for i, btn in ipairs( panel.bagButtons or {} ) do
          local bagID = equippedBags[ i ];
          if ( bagID ~= nil ) then
               btn.bagID = bagID;
               btn.icon:SetTexture( __getBagTexture( bagID ) );
               local vIdx = __findViewIndexForBag( views, bagID );
               btn.viewIdx = vIdx;
               local inCurrentView = ( vIdx == idx );
               local isUnassigned = ( vIdx == nil );

               btn.selectedBorder:SetShown( inCurrentView );
               if ( inCurrentView ) then
                    btn.icon:SetDesaturated( false );
                    btn.icon:SetVertexColor( 1, 1, 1, 1 );
                    btn.statusTag:SetText( "" );
               elseif ( isUnassigned ) then
                    btn.icon:SetDesaturated( true );
                    btn.icon:SetVertexColor( 0.55, 0.55, 0.55, 0.85 );
                    btn.statusTag:SetText( "|cff888888Pool|r" );
               else
                    btn.icon:SetDesaturated( false );
                    btn.icon:SetVertexColor( 0.75, 0.85, 1, 0.9 );
                    btn.statusTag:SetText( ( "|cff66ccff#%d|r" ):format( vIdx ) );
               end
               btn:Show();
          else
               btn:Hide();
          end
     end
     panel.syncingControls = false;
end

local function __toggleBagMembership( panel, bagID )
     local set = __getEditingSet( panel );
     if ( not set or not set.views ) then return; end
     local idx = panel.selectedViewIdx or 1;
     local currentView = set.views[ idx ];
     if ( not currentView ) then return; end
     currentView.bags = currentView.bags or {};

     local existingIdx = __findViewIndexForBag( set.views, bagID );
     if ( existingIdx == idx ) then
          if ( #currentView.bags <= 1 ) then
               Satchel_PrintUtils( { "com", "info", "Settings", "A container must keep at least one bag." } );
               return;
          end
          local updated = {};
          for _, bID in ipairs( currentView.bags ) do
               if ( bID ~= bagID ) then
                    table.insert( updated, bID );
               end
          end
          currentView.bags = updated;
     elseif ( existingIdx == nil ) then
          table.insert( currentView.bags, bagID );
          table.sort( currentView.bags );
     else
          panel.selectedViewIdx = existingIdx;
     end

     __syncControlsToSelectedView( panel );
     __refreshSettings( true );
end

local function __createContainerFromPool( panel )
     local set = __getEditingSet( panel );
     if ( not set or not set.views ) then return; end

     local poolBags = {};
     for _, bagID in ipairs( __getEquippedInventoryBags() ) do
          if ( __findViewIndexForBag( set.views, bagID ) == nil ) then
               table.insert( poolBags, bagID );
          end
     end

     if ( #poolBags == 0 ) then
          Satchel_PrintUtils( { "com", "info", "Settings", "Click a highlighted bag first to unassign it to the pool." } );
          return;
     end

     local firstBag = poolBags[ 1 + 0 ];
     local reagentBagID = Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag;
     local isReagent = ( reagentBagID and firstBag == reagentBagID );
     local newView = {
          key = tostring( firstBag ),
          name = __getBagLabel( firstBag ),
          cols = isReagent and 5 or 6,
          scale = __getConfig().scale or 100,
          locked = true,
          independent = isReagent and true or false,
          bags = poolBags,
     };
     table.insert( set.views, newView );
     panel.selectedViewIdx = #set.views;
     __syncControlsToSelectedView( panel );
     __refreshSettings( true );
end

local function __mergeSelectedContainer( panel )
     local set = __getEditingSet( panel );
     if ( not set or not set.views ) then return; end
     local idx = panel.selectedViewIdx or 1;
     if ( idx <= 1 or not set.views[ idx ] ) then return; end

     local mainView = set.views[ 1 + 0 ];
     mainView.bags = mainView.bags or {};
     for _, bagID in ipairs( set.views[ idx ].bags or {} ) do
          if ( __findViewIndexForBag( { mainView }, bagID ) == nil ) then
               table.insert( mainView.bags, bagID );
          end
     end
     table.sort( mainView.bags );
     table.remove( set.views, idx );
     panel.selectedViewIdx = 1;
     __syncControlsToSelectedView( panel );
     __refreshSettings( true );
end

local function __getSettingsPanel()
     if ( SatchelSettingsFrame and SatchelSettingsFrame.__satchelSettings ) then
          return SatchelSettingsFrame.__satchelSettings;
     end

     local settingsFrame = SatchelSettingsFrame or CreateFrame( "Frame", "SatchelSettingsFrame", UIParent, "PortraitFrameTemplate" );
     settingsFrame:SetSize( 480, 445 );
     settingsFrame:SetPoint( "CENTER" );
     settingsFrame:SetToplevel( true );
     settingsFrame:SetMovable( true );
     settingsFrame:EnableMouse( true );
     settingsFrame:SetClampedToScreen( true );
     settingsFrame:SetFrameStrata( "HIGH" );
     settingsFrame:RegisterForDrag( "LeftButton" );
     settingsFrame:SetScript( "OnDragStart", settingsFrame.StartMoving );
     settingsFrame:SetScript( "OnDragStop", settingsFrame.StopMovingOrSizing );
     settingsFrame:Hide();

     settingsFrame.Content = CreateFrame( "Frame", "SatchelSettingsFrameContent", settingsFrame );
     settingsFrame.Content:SetPoint( "TOPLEFT", settingsFrame, "TOPLEFT", 10, -60 );
     settingsFrame.Content:SetPoint( "BOTTOMRIGHT", settingsFrame, "BOTTOMRIGHT", -10, 36 );

     local panel = CreateFrame( "Frame", nil, settingsFrame.Content );
     panel:SetAllPoints( settingsFrame.Content );
     panel.selectedViewIdx = 1;
     panel.selectedSetKey = ( SatchelFrame and SatchelFrame.__satchelActiveSet ) or "Set1";

     -- 1. Bag Set Selector + Rename Box + Use / New / Del Buttons
     panel.setLabel = panel:CreateFontString( nil, "OVERLAY", "GameFontNormal" );
     panel.setLabel:SetPoint( "TOPLEFT", panel, "TOPLEFT", 14, -8 );
     panel.setLabel:SetText( "Set" );

     panel.setDropdown = CreateFrame( "Frame", "SatchelSettingsSetDropdown", panel, "UIDropDownMenuTemplate" );
     panel.setDropdown:SetPoint( "LEFT", panel.setLabel, "RIGHT", -14, -2 );
     UIDropDownMenu_SetWidth( panel.setDropdown, 102 );
     UIDropDownMenu_Initialize( panel.setDropdown, function( self, level )
               for _, key in ipairs( __getSortedSetKeys() ) do
                    local sObj = SatchelDB.Sets[ key ];
                    local info = UIDropDownMenu_CreateInfo();
                    info.text = ( sObj and sObj.name and sObj.name ~= "" ) and ( "%s (%s)" ):format( sObj.name, key ) or key;
                    info.value = key;
                    info.checked = ( panel.selectedSetKey == key );
                    info.func = function()
                         panel.selectedSetKey = key;
                         panel.selectedViewIdx = 1;
                         __syncControlsToSelectedView( panel );
                    end;
                    UIDropDownMenu_AddButton( info, level );
               end
          end
     );

     panel.setNameBox = CreateFrame( "EditBox", "SatchelSettingsSetNameBox", panel, "InputBoxTemplate" );
     panel.setNameBox:SetSize( 96, 22 );
     panel.setNameBox:SetPoint( "LEFT", panel.setDropdown, "RIGHT", -10, 2 );
     panel.setNameBox:SetAutoFocus( false );
     panel.setNameBox:SetScript( "OnEnterPressed", function( self )
               local set, setKey = __getEditingSet( panel );
               local newSetName = strtrim( self:GetText() or "" );
               if ( set and newSetName ~= "" ) then
                    set.name = newSetName;
                    UIDropDownMenu_SetText( panel.setDropdown, ( "%s (%s)" ):format( set.name, setKey ) );
                    __refreshSettings( true );
               end
               self:ClearFocus();
          end
     );

     panel.activateSetBtn = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.activateSetBtn:SetSize( 58, 22 );
     panel.activateSetBtn:SetPoint( "LEFT", panel.setNameBox, "RIGHT", 6, 0 );
     panel.activateSetBtn:SetText( "Use Set" );
     panel.activateSetBtn:SetScript( "OnClick", function()
               local _, setKey = __getEditingSet( panel );
               local userKey = SatchelFrame.__satchelUserKey or select( 6, Satchel_ConfigUtils( { "getUserInfo" } ) );
               SatchelFrame.__satchelActiveSet = setKey;
               if ( userKey and SatchelDB and SatchelDB.Users and SatchelDB.Users[ userKey ] ) then
                    Satchel_ConfigUtils( { "setActive", userKey, setKey } );
               end
               __refreshSettings( true );
               __syncControlsToSelectedView( panel );
          end
     );

     panel.newSetBtn = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.newSetBtn:SetSize( 42, 22 );
     panel.newSetBtn:SetPoint( "LEFT", panel.activateSetBtn, "RIGHT", 4, 0 );
     panel.newSetBtn:SetText( "New" );
     panel.newSetBtn:SetScript( "OnClick", function()
               local newKey = __getNextSetKey();
               local num = newKey:match( "%d+" ) or "";
               SatchelDB.Sets[ newKey ] = {
                    name = "Set " .. num,
                    openWithAll = false,
                    views = Satchel_BuildDefaultViews(),
               };
               panel.selectedSetKey = newKey;
               panel.selectedViewIdx = 1;
               __syncControlsToSelectedView( panel );
               __commitSettings();
          end
     );

     panel.deleteSetBtn = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.deleteSetBtn:SetSize( 40, 22 );
     panel.deleteSetBtn:SetPoint( "LEFT", panel.newSetBtn, "RIGHT", 4, 0 );
     panel.deleteSetBtn:SetText( "Del" );
     panel.deleteSetBtn:SetScript( "OnClick", function()
               local curKey = panel.selectedSetKey;
               if ( curKey and curKey ~= "Set1" and SatchelDB.Sets[ curKey ] ) then
                    SatchelDB.Sets[ curKey ] = nil;
                    if ( SatchelFrame.__satchelActiveSet == curKey ) then
                         local userKey = SatchelFrame.__satchelUserKey or select( 6, Satchel_ConfigUtils( { "getUserInfo" } ) );
                         SatchelFrame.__satchelActiveSet = "Set1";
                         if ( userKey and SatchelDB.Users and SatchelDB.Users[ userKey ] ) then
                              Satchel_ConfigUtils( { "setActive", userKey, "Set1" } );
                         end
                         __refreshSettings( true );
                    end
                    panel.selectedSetKey = "Set1";
                    panel.selectedViewIdx = 1;
                    __syncControlsToSelectedView( panel );
               end
          end
     );

     -- 2. Toggle-Highlight Bag Strip + "+ Split Pool" / "- Merge" Buttons
     panel.stripLabel = panel:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     panel.stripLabel:SetPoint( "TOPLEFT", panel, "TOPLEFT", 14, -38 );
     panel.stripLabel:SetText( "Bags in Set (click highlighted to unassign):" );

     panel.newViewBtn = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.newViewBtn:SetSize( 74, 20 );
     panel.newViewBtn:SetPoint( "TOPRIGHT", panel, "TOPRIGHT", -14, -35 );
     panel.newViewBtn:SetText( "+ Split Pool" );
     panel.newViewBtn:SetScript( "OnClick", function()
               __createContainerFromPool( panel );
          end
     );

     panel.mergeViewBtn = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.mergeViewBtn:SetSize( 64, 20 );
     panel.mergeViewBtn:SetPoint( "RIGHT", panel.newViewBtn, "LEFT", -4, 0 );
     panel.mergeViewBtn:SetText( "- Merge" );
     panel.mergeViewBtn:SetScript( "OnClick", function()
               __mergeSelectedContainer( panel );
          end
     );

     panel.bagButtons = {};
     local maxBags = 6;
     local btnSize = 38;
     local btnStep = 72;

     for i = 1, maxBags do
          local btn = CreateFrame( "Button", nil, panel );
          btn:SetSize( btnSize, btnSize );
          btn:SetPoint( "TOPLEFT", panel, "TOPLEFT", 24 + ( ( i - 1 ) * btnStep ), -58 );

          btn.icon = btn:CreateTexture( nil, "ARTWORK" );
          btn.icon:SetAllPoints( btn );

          btn.selectedBorder = btn:CreateTexture( nil, "OVERLAY" );
          btn.selectedBorder:SetSize( 64, 64 );
          btn.selectedBorder:SetPoint( "CENTER", btn, "CENTER", 0, 0 );
          btn.selectedBorder:SetTexture( "Interface\\Buttons\\UI-ActionButton-Border" );
          btn.selectedBorder:SetBlendMode( "ADD" );
          btn.selectedBorder:SetVertexColor( 1, 0.82, 0, 1 );
          btn.selectedBorder:Hide();

          btn.statusTag = btn:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
          btn.statusTag:SetPoint( "BOTTOM", btn, "BOTTOM", 0, 1 );

          btn:SetScript( "OnClick", function( self )
                    if ( self.bagID ~= nil ) then
                         __toggleBagMembership( panel, self.bagID );
                    end
               end
          );
          btn:SetScript( "OnEnter", function( self )
                    GameTooltip:SetOwner( self, "ANCHOR_TOP" );
                    GameTooltip:SetText( __getBagLabel( self.bagID or 0 ), 1, 1, 1 );
                    if ( self.viewIdx == panel.selectedViewIdx ) then
                         GameTooltip:AddLine( "Included in active container (click to unassign)", 0.2, 1, 0.2 );
                    elseif ( self.viewIdx == nil ) then
                         GameTooltip:AddLine( "Unassigned Pool (click to add to active container)", 0.8, 0.8, 0.8 );
                    else
                         GameTooltip:AddLine( ( "Assigned to Container #%d (click to switch)" ):format( self.viewIdx ), 0.4, 0.8, 1 );
                    end
                    GameTooltip:Show();
               end
          );
          btn:SetScript( "OnLeave", function()
                    GameTooltip:Hide();
               end
          );
          panel.bagButtons[ i ] = btn;
     end

     -- 3. Container Title & Skin Row
     panel.nameLabel = panel:CreateFontString( nil, "OVERLAY", "GameFontNormal" );
     panel.nameLabel:SetPoint( "TOPLEFT", panel, "TOPLEFT", 14, -112 );
     panel.nameLabel:SetText( "Title" );

     panel.nameBox = CreateFrame( "EditBox", "SatchelSettingsNameBox", panel, "InputBoxTemplate" );
     panel.nameBox:SetSize( 150, 22 );
     panel.nameBox:SetPoint( "LEFT", panel.nameLabel, "RIGHT", 10, 0 );
     panel.nameBox:SetAutoFocus( false );
     panel.nameBox:SetScript( "OnEnterPressed", function( self )
               local set = __getEditingSet( panel );
               local idx = panel.selectedViewIdx or 1;
               local viewDef = set and set.views and set.views[ idx ];
               local name = strtrim( self:GetText() or "" );
               if ( viewDef and name ~= "" ) then
                    viewDef.name = name;
                    __refreshSettings( true );
               end
               self:ClearFocus();
          end
     );
     panel.nameBox:SetScript( "OnEscapePressed", function( self )
               self:ClearFocus();
          end
     );

     panel.skinLabel = panel:CreateFontString( nil, "OVERLAY", "GameFontNormal" );
     panel.skinLabel:SetPoint( "LEFT", panel.nameBox, "RIGHT", 22, 0 );
     panel.skinLabel:SetText( "Skin" );

     panel.skinDropdown = CreateFrame( "Frame", "SatchelSettingsSkinDropdown", panel, "UIDropDownMenuTemplate" );
     panel.skinDropdown:SetPoint( "LEFT", panel.skinLabel, "RIGHT", -10, -2 );
     UIDropDownMenu_SetWidth( panel.skinDropdown, 130 );
     UIDropDownMenu_Initialize( panel.skinDropdown, function( self, level )
               for _, item in ipairs( SKIN_CHOICES ) do
                    local info = UIDropDownMenu_CreateInfo();
                    info.text = item.label;
                    info.value = item.key;
                    info.checked = ( panel.pendingSkin == item.key );
                    info.func = function()
                         panel.pendingSkin = item.key;
                         UIDropDownMenu_SetText( panel.skinDropdown, item.label );
                         Satchel_SkinUtils( { "skin", "set", item.key } );
                         __refreshSettings( true );
                    end;
                    UIDropDownMenu_AddButton( info, level );
               end
          end
     );

     -- 4. Independent Opening Toggle & 5. Snap Frames
     panel.independentCheck = CreateFrame( "CheckButton", "SatchelSettingsIndependentCheck", panel, "UICheckButtonTemplate" );
     panel.independentCheck:SetSize( 22, 22 );
     panel.independentCheck:SetPoint( "TOPLEFT", panel, "TOPLEFT", 12, -142 );
     panel.independentCheck.text = panel.independentCheck:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     panel.independentCheck.text:SetPoint( "LEFT", panel.independentCheck, "RIGHT", 4, 0 );
     panel.independentCheck.text:SetText( "Open independently (exclude from All Bags)" );
     panel.independentCheck:SetScript( "OnClick", function( self )
               local set = __getEditingSet( panel );
               local idx = panel.selectedViewIdx or 1;
               local viewDef = set and set.views and set.views[ idx ];
               if ( viewDef ) then
                    viewDef.independent = self:GetChecked() and true or false;
                    __refreshSettings( true );
               end
          end
     );

     panel.snapCheck = CreateFrame( "CheckButton", "SatchelSettingsSnapCheck", panel, "UICheckButtonTemplate" );
     panel.snapCheck:SetSize( 22, 22 );
     panel.snapCheck:SetPoint( "TOPLEFT", panel, "TOPLEFT", 320, -142 );
     panel.snapCheck.text = panel.snapCheck:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     panel.snapCheck.text:SetPoint( "LEFT", panel.snapCheck, "RIGHT", 4, 0 );
     panel.snapCheck.text:SetText( "Snap Frames" );
     panel.snapCheck:SetScript( "OnClick", function( self )
               __getConfig().snap = self:GetChecked() and true or false;
          end
     );

     -- 6. Columns & Scale Sliders
     panel.colsSlider = CreateFrame( "Slider", "SatchelSettingsColsSlider", panel, "OptionsSliderTemplate" );
     panel.colsSlider:SetWidth( 420 );
     panel.colsSlider:SetPoint( "TOP", panel, "TOP", 0, -182 );
     panel.colsSlider:SetMinMaxValues( 4, 20 );
     panel.colsSlider:SetValueStep( 1 );
     panel.colsSlider:SetObeyStepOnDrag( true );
     panel.colsSlider.Low:SetText( "4" );
     panel.colsSlider.High:SetText( "20" );
     panel.colsSlider:SetScript( "OnValueChanged", function( self, value )
               if ( panel.syncingControls ) then return; end
               local cols = math.floor( value + 0.5 );
               self.Text:SetText( ( "Columns - %d" ):format( cols ) );
               local set, setKey = __getEditingSet( panel );
               local idx = panel.selectedViewIdx or 1;
               local viewDef = set and set.views and set.views[ idx ];
               if ( viewDef ) then viewDef.cols = cols; end
               if ( setKey == "Set1" and idx == 1 ) then
                    __getConfig().cols = cols;
               end
               __refreshSettings( true );
          end
     );

     panel.scaleSlider = CreateFrame( "Slider", "SatchelSettingsScaleSlider", panel, "OptionsSliderTemplate" );
     panel.scaleSlider:SetWidth( 420 );
     panel.scaleSlider:SetPoint( "TOP", panel, "TOP", 0, -232 );
     panel.scaleSlider:SetMinMaxValues( 75, 200 );
     panel.scaleSlider:SetValueStep( 1 );
     panel.scaleSlider:SetObeyStepOnDrag( true );
     panel.scaleSlider.Low:SetText( "75%" );
     panel.scaleSlider.High:SetText( "200%" );
     panel.scaleSlider:SetScript( "OnValueChanged", function( self, value )
               if ( panel.syncingControls ) then return; end
               local scale = math.floor( value + 0.5 );
               self.Text:SetText( ( "Scale - %d%%" ):format( scale ) );
               local set, setKey = __getEditingSet( panel );
               local idx = panel.selectedViewIdx or 1;
               local viewDef = set and set.views and set.views[ idx ];
               if ( viewDef ) then viewDef.scale = scale; end
               if ( setKey == "Set1" and idx == 1 ) then
                    __getConfig().scale = scale;
               end
               __refreshSettings( true );
          end
     );

     -- 6b. Highlight Toggles & Glow Intensity Slider
     panel.newItemsCheck = CreateFrame( "CheckButton", "SatchelSettingsNewItemsCheck", panel, "UICheckButtonTemplate" );
     panel.newItemsCheck:SetSize( 22, 22 );
     panel.newItemsCheck:SetPoint( "TOPLEFT", panel, "TOPLEFT", 12, -268 );
     panel.newItemsCheck.text = panel.newItemsCheck:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     panel.newItemsCheck.text:SetPoint( "LEFT", panel.newItemsCheck, "RIGHT", 2, 0 );
     panel.newItemsCheck.text:SetText( "New Items" );
     panel.newItemsCheck:SetScript( "OnClick", function( self )
               __getConfig().newItems = self:GetChecked() and true or false;
               __refreshSettings( false );
          end
     );

     panel.qualityItemsCheck = CreateFrame( "CheckButton", "SatchelSettingsQualityCheck", panel, "UICheckButtonTemplate" );
     panel.qualityItemsCheck:SetSize( 22, 22 );
     panel.qualityItemsCheck:SetPoint( "LEFT", panel.newItemsCheck.text, "RIGHT", 20, 0 );
     panel.qualityItemsCheck.text = panel.qualityItemsCheck:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     panel.qualityItemsCheck.text:SetPoint( "LEFT", panel.qualityItemsCheck, "RIGHT", 2, 0 );
     panel.qualityItemsCheck.text:SetText( "Quality Borders" );
     panel.qualityItemsCheck:SetScript( "OnClick", function( self )
               __getConfig().qsItems = self:GetChecked() and true or false;
               __refreshSettings( false );
          end
     );

     panel.questItemsCheck = CreateFrame( "CheckButton", "SatchelSettingsQuestCheck", panel, "UICheckButtonTemplate" );
     panel.questItemsCheck:SetSize( 22, 22 );
     panel.questItemsCheck:SetPoint( "LEFT", panel.qualityItemsCheck.text, "RIGHT", 20, 0 );
     panel.questItemsCheck.text = panel.questItemsCheck:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
     panel.questItemsCheck.text:SetPoint( "LEFT", panel.questItemsCheck, "RIGHT", 2, 0 );
     panel.questItemsCheck.text:SetText( "Quest Items" );
     panel.questItemsCheck:SetScript( "OnClick", function( self )
               __getConfig().qItem = self:GetChecked() and true or false;
               __refreshSettings( false );
          end
     );

     panel.intensitySlider = CreateFrame( "Slider", "SatchelSettingsIntensitySlider", panel, "OptionsSliderTemplate" );
     panel.intensitySlider:SetWidth( 420 );
     panel.intensitySlider:SetPoint( "TOP", panel, "TOP", 0, -310 );
     panel.intensitySlider:SetMinMaxValues( 15, 100 );
     panel.intensitySlider:SetValueStep( 5 );
     panel.intensitySlider:SetObeyStepOnDrag( true );
     panel.intensitySlider.Low:SetText( "15%" );
     panel.intensitySlider.High:SetText( "100%" );
     panel.intensitySlider:SetScript( "OnValueChanged", function( self, value )
               if ( panel.syncingControls ) then return; end
               local pct = math.floor( value + 0.5 );
               self.Text:SetText( ( "New Item Glow Intensity - %d%%" ):format( pct ) );
               __getConfig().iIntensity = math.max( 0.15, math.min( 1.0, pct / 100 ) );
               __refreshSettings( false );
          end
     );
     
     -- 7. Bottom Action Bar
     local settingsFrame = panel:GetParent();

     panel.done = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.done:SetSize( 68, 24 );
     panel.done:SetPoint( "BOTTOMLEFT", settingsFrame, "BOTTOMLEFT", 12, 8 );
     panel.done:SetText( "Done" );
     panel.done:SetScript( "OnClick", function()
               Satchel_SettingsUtils( { "hide" } );
          end
     );

     panel.console = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.console:SetSize( 68, 24 );
     panel.console:SetPoint( "BOTTOMRIGHT", settingsFrame, "BOTTOMRIGHT", -12, 8 );
     panel.console:SetText( "Console" );
     panel.console:SetScript( "OnClick", function()
               Satchel_Debug( { "debug", "console" } );
          end
     );

     panel.reload = CreateFrame( "Button", nil, panel, "UIPanelButtonTemplate" );
     panel.reload:SetSize( 64, 24 );
     panel.reload:SetPoint( "RIGHT", panel.console, "LEFT", -6, 0 );
     panel.reload:SetText( "Reload" );
     panel.reload:SetScript( "OnClick", function()
               ReloadUI();
          end
     );

     panel.debugCheck = CreateFrame( "CheckButton", "SatchelSettingsDebugCheck", panel, "UICheckButtonTemplate" );
     panel.debugCheck:SetSize( 24, 24 );
     panel.debugCheck.text = panel.debugCheck:CreateFontString( nil, "OVERLAY", "GameFontNormal" );
     panel.debugCheck.text:SetPoint( "LEFT", panel.debugCheck, "RIGHT", 2, 0 );
     panel.debugCheck.text:SetText( "Debug" );
     panel.debugCheck:SetPoint( "RIGHT", panel.reload, "LEFT", -( panel.debugCheck.text:GetStringWidth() + 10 ), 0 );
     panel.debugCheck:SetScript( "OnClick", function( self )
               SatchelDB = SatchelDB or {};
               SatchelDB.Bug = SatchelDB.Bug or {};
               local isDebug = self:GetChecked() and true or false;
               SatchelDB.Bug.State = isDebug;
               if ( panel.reload ) then
                    panel.reload:SetShown( isDebug );
               end
               if ( panel.console ) then
                    panel.console:SetShown( isDebug );
               end
          end
     );

     settingsFrame.__satchelSettings = panel;
     return panel;
end

local function __showSettings( s )
     local _, targetViewIdx = unpack( s );
     if ( InCombatLockdown() ) then
          Satchel_PrintUtils( { "com", "info", "Settings", "Cannot open settings during combat." } );
          return;
     end
     local panel = __getSettingsPanel();
     local settingsFrame = SatchelSettingsFrame;
     panel.selectedSetKey = ( SatchelFrame and SatchelFrame.__satchelActiveSet ) or panel.selectedSetKey or "Set1";
     if ( targetViewIdx ) then
          panel.selectedViewIdx = targetViewIdx;
     end
     __syncControlsToSelectedView( panel );
     local currentSkin = Satchel_SkinUtils( { "skin", "get" } ) or "Classic";
     panel.pendingSkin = currentSkin;
     UIDropDownMenu_SetText( panel.skinDropdown, __getSkinLabel( currentSkin ) );
     Satchel_SkinUtils( { "skin", "apply", nil, settingsFrame } );
     if ( settingsFrame.TitleContainer and settingsFrame.TitleContainer.TitleText ) then
          settingsFrame.TitleContainer.TitleText:SetText( "Satchel Settings" );
     end
     if ( settingsFrame.PortraitContainer and settingsFrame.PortraitContainer.portrait ) then
          local portrait = settingsFrame.PortraitContainer.portrait;
          if ( SetPortraitToTexture ) then
               SetPortraitToTexture( portrait, "Interface\\Icons\\INV_Misc_Gear_01" );
          else
               portrait:SetTexture( "Interface\\Icons\\INV_Misc_Gear_01" );
          end
          portrait:SetTexCoord( 0.08, 0.92, 0.08, 0.92 );
     end
     local isDebug = ( SatchelDB and SatchelDB.Bug and SatchelDB.Bug.State == true );
     if ( panel.debugCheck ) then
          panel.debugCheck:SetChecked( isDebug );
     end
     if ( panel.reload ) then
          panel.reload:SetShown( isDebug );
     end
     if ( panel.console ) then
          panel.console:SetShown( isDebug );
     end
     panel:Show();
     settingsFrame:Show();
end

local function __hideSettings()
     if ( SatchelSettingsFrame ) then
          SatchelSettingsFrame:Hide();
     end
end

local function __toggleSettings( s )
     if ( SatchelSettingsFrame and SatchelSettingsFrame:IsShown() ) then
          __hideSettings();
     else
          __showSettings( s );
     end
end

local SETTINGS_ROUTES = {
     show = __showSettings,
     hide = __hideSettings,
     toggle = __toggleSettings,
};

function Satchel_SettingsUtils( s )
     assert( type( s ) == "table", "Satchel_SettingsUtils: table required!" );
     local intent = unpack( s );
     local handler = SETTINGS_ROUTES[ intent ];
     assert( type( handler ) == "function", ( "Satchel_SettingsUtils: unknown route '%s'" ):format( tostring( intent ) ) );
     return handler( s );
end