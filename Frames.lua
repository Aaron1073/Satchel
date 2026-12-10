local AddOnName, AddOnTable = ...

local MAGIC_PATHS = {
     { text = "SatchelDB", args = { "debug", "magic", "SatchelDB" } },
     { text = "SatchelDB.Users", args = { "debug", "magic", "SatchelDB", "Users" } },
     { text = "SatchelDB.Sets", args = { "debug", "magic", "SatchelDB", "Sets" } },
     { text = "SatchelDB.Config", args = { "debug", "magic", "SatchelDB", "Config" } },
     { text = "SatchelDB.Bug", args = { "debug", "magic", "SatchelDB", "Bug" } },
     { text = "SatchelDB.Bug.Crumb", args = { "debug", "magic", "SatchelDB", "Bug", "Crumb" } },
     { text = "SatchelCDB", args = { "debug", "magic", "SatchelCDB" } },
     { text = "SatchelCDB.Content", args = { "debug", "magic", "SatchelCDB", "Content" } },
     { text = "SatchelCDB.Set", args = { "debug", "magic", "SatchelCDB", "Set" } },
};

local function __setPortraitIcon( frame )
     if ( frame and frame.PortraitContainer and frame.PortraitContainer.portrait ) then
          local portrait = frame.PortraitContainer.portrait;
          local tex = "Interface\\Icons\\INV_Misc_Gear_01";
          if ( SetPortraitToTexture ) then
               SetPortraitToTexture( portrait, tex );
          else
               portrait:SetTexture( tex );
          end
          portrait:SetTexCoord( 0.08, 0.92, 0.08, 0.92 );
     end
end

local function __applyWindowTitleAndSkin( frame, titleText )
     if ( Satchel_SkinUtils ) then
          Satchel_SkinUtils( { "skin", "apply", nil, frame } );
     end
     if ( frame.TitleContainer and frame.TitleContainer.TitleText ) then
          frame.TitleContainer.TitleText:SetText( titleText );
     end
     __setPortraitIcon( frame );
end

if ( type( SatchelDebug ) ~= "table" ) then
     -- =========================================================
     -- Debug Console Main Window (PortraitFrameTemplate)
     -- =========================================================
     SatchelDebug = CreateFrame( "Frame", "SatchelDebugFrame", UIParent, "PortraitFrameTemplate" );
     SatchelDebug:SetSize( 620, 420 );
     SatchelDebug:SetPoint( "CENTER" );
     SatchelDebug:SetMovable( true );
     SatchelDebug:EnableMouse( true );
     SatchelDebug:RegisterForDrag( "LeftButton" );
     SatchelDebug:SetScript( "OnDragStart", SatchelDebug.StartMoving );
     SatchelDebug:SetScript( "OnDragStop", SatchelDebug.StopMovingOrSizing );
     SatchelDebug:SetFrameStrata( "HIGH" );
     SatchelDebug:SetClampedToScreen( true );
     SatchelDebug:Hide();

     __applyWindowTitleAndSkin( SatchelDebug, "Satchel Debug Console" );

     SatchelDebug:SetScript( "OnShow", function( self )
          if ( SatchelDebug.BugStateCheck ) then
               SatchelDebug.BugStateCheck:SetChecked( not SatchelDB or not SatchelDB.Bug or SatchelDB.Bug.State ~= false );
          end
          __applyWindowTitleAndSkin( self, "Satchel Debug Console" );
          end
     );

     SatchelDebug.Scroll = CreateFrame( "ScrollFrame", "SatchelDebugScrollFrame", SatchelDebug, "UIPanelScrollFrameTemplate" );
     SatchelDebug.Scroll:SetPoint( "TOPLEFT", SatchelDebug, "TOPLEFT", 16, -64 );
     SatchelDebug.Scroll:SetPoint( "BOTTOMRIGHT", SatchelDebug, "BOTTOMRIGHT", -32, 46 );

     SatchelDebug.EditBox = CreateFrame( "EditBox", "SatchelDebugEditBox", SatchelDebug.Scroll );
     SatchelDebug.EditBox:SetMultiLine( true );
     SatchelDebug.EditBox:SetAutoFocus( false );
     SatchelDebug.EditBox:SetFontObject( "ChatFontNormal" );
     SatchelDebug.EditBox:SetWidth( 560 );
     SatchelDebug.EditBox:SetMaxLetters( 0 );
     SatchelDebug.EditBox:SetScript( "OnEscapePressed", function()
          SatchelDebug:Hide();
          end
     );
     SatchelDebug.Scroll:SetScrollChild( SatchelDebug.EditBox );

     SatchelDebug.MagicDropdown = CreateFrame( "Frame", "SatchelDebugMagicDropdown", SatchelDebug, "UIDropDownMenuTemplate" );
     SatchelDebug.MagicDropdown:SetPoint( "BOTTOMLEFT", SatchelDebug, "BOTTOMLEFT", -6, 6 );
     UIDropDownMenu_SetWidth( SatchelDebug.MagicDropdown, 150 );
     UIDropDownMenu_SetText( SatchelDebug.MagicDropdown, "Select Table..." );
     UIDropDownMenu_Initialize( SatchelDebug.MagicDropdown, function( self, level )
          for _, item in ipairs( MAGIC_PATHS ) do
               local info = UIDropDownMenu_CreateInfo();
               info.text = item.text;
               info.func = function()
                    SatchelDebug.MagicDropdown.selectedArgs = item.args;
                    UIDropDownMenu_SetText( SatchelDebug.MagicDropdown, item.text );
               end;
               UIDropDownMenu_AddButton( info );
          end
          end
     );

     local DEBUG_BUTTONS = {
          {
               key = "ExecuteButton",
               name = "SatchelDebugExecuteButton",
               text = "Execute",
               anchor = function() return SatchelDebug.MagicDropdown; end,
               offsetX = -5,
               offsetY = 2,
               onClick = function()
                    if ( SatchelDebug.MagicDropdown.selectedArgs ) then
                         Satchel_Debug( SatchelDebug.MagicDropdown.selectedArgs );
                    end
               end,
          },
          {
               key = "FiltersButton",
               name = "SatchelDebugFiltersButton",
               text = "Filters",
               anchor = function() return SatchelDebug.ExecuteButton; end,
               offsetX = 5,
               offsetY = 0,
               onClick = function()
                    if ( SatchelDebugFilters ) then
                         SatchelDebugFilters:SetShown( not SatchelDebugFilters:IsShown() );
                    end
               end,
          },
          {
               key = "ClearButton",
               name = "SatchelDebugClearButton",
               text = "Clear",
               anchor = function() return SatchelDebug.FiltersButton; end,
               offsetX = 5,
               offsetY = 0,
               onClick = function()
                    SatchelDebug.EditBox:SetText( "" );
                    Satchel_PrintUtils( { "clear" } );
               end,
          },
          {
               key = "ResetButton",
               name = "SatchelDebugResetButton",
               text = "Reset",
               anchor = function() return SatchelDebug.ClearButton; end,
               offsetX = 5,
               offsetY = 0,
               onClick = function()
                    SatchelDebug.EditBox:SetText( "" );
                    Satchel_CommandUtils( { "reset", "all" } );
               end,
          },
     };
     for _, btnDef in ipairs( DEBUG_BUTTONS ) do
          local btn = CreateFrame( "Button", btnDef.name, SatchelDebug, "UIPanelButtonTemplate" );
          btn:SetSize( 80, 22 );
          btn:SetPoint( "LEFT", btnDef.anchor(), "RIGHT", btnDef.offsetX, btnDef.offsetY );
          btn:SetText( btnDef.text );
          btn:SetScript( "OnClick", btnDef.onClick );
          SatchelDebug[ btnDef.key ] = btn;
     end

     SatchelDebug.BugStateCheck = CreateFrame( "CheckButton", "SatchelDebugBugStateCheck", SatchelDebug, "UICheckButtonTemplate" );
     SatchelDebug.BugStateCheck:SetPoint( "LEFT", SatchelDebug.ResetButton, "RIGHT", 10, 0 );
     SatchelDebug.BugStateCheck:SetSize( 24, 24 );
     SatchelDebug.BugStateCheck.text = SatchelDebug.BugStateCheck:CreateFontString( nil, "OVERLAY", "GameFontNormal" );
     SatchelDebug.BugStateCheck.text:SetPoint( "LEFT", SatchelDebug.BugStateCheck, "RIGHT", 4, 0 );
     SatchelDebug.BugStateCheck.text:SetText( "Bug" );
     SatchelDebug.BugStateCheck:SetScript( "OnClick", function( self )
          if ( not SatchelDB ) then SatchelDB = {}; end
          if ( not SatchelDB.Bug ) then SatchelDB.Bug = {}; end
          local checked = self:GetChecked();
          SatchelDB.Bug.State = checked and true or false;
          end
     );

     -- =========================================================
     -- Breadcrumb Filter Config GUI (PortraitFrameTemplate)
     -- =========================================================
     SatchelDebugFilters = CreateFrame( "Frame", "SatchelDebugFiltersFrame", UIParent, "PortraitFrameTemplate" );
     SatchelDebugFilters:SetSize( 380, 480 );
     SatchelDebugFilters:SetPoint( "LEFT", SatchelDebug, "RIGHT", 10, 0 );
     SatchelDebugFilters:SetMovable( true );
     SatchelDebugFilters:EnableMouse( true );
     SatchelDebugFilters:RegisterForDrag( "LeftButton" );
     SatchelDebugFilters:SetScript( "OnDragStart", SatchelDebugFilters.StartMoving );
     SatchelDebugFilters:SetScript( "OnDragStop", SatchelDebugFilters.StopMovingOrSizing );
     SatchelDebugFilters:SetFrameStrata( "HIGH" );
     SatchelDebugFilters:SetClampedToScreen( true );
     SatchelDebugFilters:Hide();

     __applyWindowTitleAndSkin( SatchelDebugFilters, "Breadcrumb Filters" );

     SatchelDebugFilters.Scroll = CreateFrame( "ScrollFrame", "SatchelDebugFiltersScrollFrame", SatchelDebugFilters, "UIPanelScrollFrameTemplate" );
     SatchelDebugFilters.Scroll:SetPoint( "TOPLEFT", SatchelDebugFilters, "TOPLEFT", 16, -64 );
     SatchelDebugFilters.Scroll:SetPoint( "BOTTOMRIGHT", SatchelDebugFilters, "BOTTOMRIGHT", -32, 46 );

     SatchelDebugFilters.Content = CreateFrame( "Frame", nil, SatchelDebugFilters.Scroll );
     SatchelDebugFilters.Content:SetSize( 330, 400 );
     SatchelDebugFilters.Scroll:SetScrollChild( SatchelDebugFilters.Content );

     SatchelDebugFilters.RefreshButton = CreateFrame( "Button", nil, SatchelDebugFilters, "UIPanelButtonTemplate" );
     SatchelDebugFilters.RefreshButton:SetSize( 100, 22 );
     SatchelDebugFilters.RefreshButton:SetPoint( "BOTTOM", SatchelDebugFilters, "BOTTOM", 0, 12 );
     SatchelDebugFilters.RefreshButton:SetText( "Refresh" );
     SatchelDebugFilters.RefreshButton:SetScript( "OnClick", function()
          SatchelDebugFilters:RefreshFilters();
          end
     );

     SatchelDebugFilters.checkboxes = {};
     function SatchelDebugFilters:RefreshFilters()
          if ( not SatchelDB ) then SatchelDB = {}; end
          if ( not SatchelDB.Bug ) then SatchelDB.Bug = {}; end
          if ( not SatchelDB.Bug.Crumb ) then SatchelDB.Bug.Crumb = {}; end
          for _, cb in ipairs( self.checkboxes ) do
               cb:Hide();
          end
          self.checkboxes = {};
          local categories = {};
          for category in pairs( SatchelDB.Bug.Crumb ) do
               table.insert( categories, category );
          end
          table.sort( categories );
          local yOffset = -5;
          local checkboxHeight = 20;
          for _, category in ipairs( categories ) do
               local catData = SatchelDB.Bug.Crumb[ category ];
               local catCheckbox = CreateFrame( "CheckButton", nil, self.Content, "UICheckButtonTemplate" );
               catCheckbox:SetPoint( "TOPLEFT", self.Content, "TOPLEFT", 5, yOffset );
               catCheckbox:SetSize( 20, 20 );
               catCheckbox:SetChecked( catData.state ~= false );
               catCheckbox.text = catCheckbox:CreateFontString( nil, "OVERLAY", "GameFontNormal" );
               catCheckbox.text:SetPoint( "LEFT", catCheckbox, "RIGHT", 5, 0 );
               catCheckbox.text:SetText( ( "|cffFFD700%s|r" ):format( category ) );
               catCheckbox:SetScript( "OnClick", function( self )
                    local checked = self:GetChecked();
                    SatchelDB.Bug.Crumb[ category ].state = checked and true or false;
                    for funcName, funcData in pairs( SatchelDB.Bug.Crumb[ category ] ) do
                         if ( type( funcData ) == "table" and funcName ~= "state" ) then
                              funcData.state = checked and true or false;
                         end
                    end
                    SatchelDebugFilters:RefreshFilters();
                    end
               );
               table.insert( self.checkboxes, catCheckbox );
               yOffset = yOffset - checkboxHeight;

               local functions = {};
               for funcName, funcData in pairs( catData ) do
                    if ( type( funcData ) == "table" and funcName ~= "state" ) then
                         table.insert( functions, funcName );
                    end
               end
               table.sort( functions );
               for _, funcName in ipairs( functions ) do
                    local funcData = catData[ funcName ];
                    local funcCheckbox = CreateFrame( "CheckButton", nil, self.Content, "UICheckButtonTemplate" );
                    funcCheckbox:SetPoint( "TOPLEFT", self.Content, "TOPLEFT", 25, yOffset );
                    funcCheckbox:SetSize( 18, 18 );
                    funcCheckbox:SetChecked( funcData.state ~= false );
                    funcCheckbox.text = funcCheckbox:CreateFontString( nil, "OVERLAY", "GameFontNormalSmall" );
                    funcCheckbox.text:SetPoint( "LEFT", funcCheckbox, "RIGHT", 5, 0 );
                    funcCheckbox.text:SetText( funcName );
                    funcCheckbox:SetScript( "OnClick", function( self )
                         local checked = self:GetChecked();
                         SatchelDB.Bug.Crumb[ category ][ funcName ].state = checked and true or false;
                         end
                    );
                    table.insert( self.checkboxes, funcCheckbox );
                    yOffset = yOffset - ( checkboxHeight - 2 );
               end
               yOffset = yOffset - 5;
          end
          self.Content:SetHeight( math.abs( yOffset ) + 20 );
     end

     SatchelDebugFilters:SetScript( "OnShow", function( self )
          self:RefreshFilters();
          __applyWindowTitleAndSkin( self, "Breadcrumb Filters" );
          end
     );
end
