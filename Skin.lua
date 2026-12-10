local AddOnName, AddOnTable = ...

local NINESLICE_PIECES = {
     "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
     "TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center",
};

local EDGE_DEFS = {
     { key = "__ElvUIBorderTop", point = "TOPLEFT", opposite = "TOPRIGHT", width = nil, height = 1 },
     { key = "__ElvUIBorderBottom", point = "BOTTOMLEFT", opposite = "BOTTOMRIGHT", width = nil, height = 1 },
     { key = "__ElvUIBorderLeft", point = "TOPLEFT", opposite = "BOTTOMLEFT", width = 1, height = nil },
     { key = "__ElvUIBorderRight", point = "TOPRIGHT", opposite = "BOTTOMRIGHT", width = 1, height = nil },
};

local SLOT_OVERLAY_KEYS = {
     "SlotBackground", "IconOverlay", "IconOverlay2", "ItemContextOverlay",
     "NewItemTexture", "IconBorder", "ExtendedSlot", "ExtendedOverlay",
     "ExtendedOverlay2", "BagIndicator",
};

local FLAT_EDGE_DEFS = {
     { "TOPLEFT", "TOPRIGHT", 1, "horizontal" },
     { "BOTTOMLEFT", "BOTTOMRIGHT", 1, "horizontal" },
     { "TOPLEFT", "BOTTOMLEFT", 1, "vertical" },
     { "TOPRIGHT", "BOTTOMRIGHT", 1, "vertical" },
};

local Skins = {
     [ "Classic" ] = {
          name = "Classic Bag",
          background = { type = "default" },
          border = { layout = "default" },
          portrait = { type = "player" },
          title = { text = "Backpack", font = "GameFontNormal", color = { 1, 1, 1, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/UI-Quickslot2",
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "Modern" ] = {
          name = "Modern Bag",
          background = { type = "color", rgba = { 0.08, 0.08, 0.09, 0.92 } },
          border = { layout = "InsetFrameTemplate3", color = { 0.55, 0.55, 0.60, 1 } },
          portrait = { type = "player" },
          title = { text = "Bags", font = "GameFontNormalLarge", color = { 0.92, 0.92, 0.95, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/UI-Quickslot2",
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "Bank" ] = {
          name = "Bank",
          background = { type = "color", rgba = { 0.12, 0.085, 0.045, 0.96 } },
          border = { layout = "InsetFrameTemplate3" },
          portrait = { type = "player" },
          title = { text = "Bank", font = "GameFontNormalLarge", color = { 1, 0.82, 0, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/UI-Quickslot2",
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "Keyring" ] = {
          name = "Keyring",
          background = { type = "color", rgba = { 0.07, 0.08, 0.1, 0.96 } },
          headerColor = { 0.035, 0.04, 0.055, 0.92 },
          border = { layout = "InsetFrameTemplate3" },
          portrait = { type = "none" },
          title = { text = "Keyring", font = "GameFontNormal", color = { 1, 0.9, 0.4, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/UI-Quickslot2",
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "Gold" ] = {
          name = "Gold",
          background = { type = "color", rgba = { 0.12, 0.09, 0.04, 0.92 } },
          border = { layout = "InsetFrameTemplate3", color = { 0.85, 0.68, 0.2, 1 } },
          portrait = { type = "player" },
          title = { text = "Bags", font = "GameFontNormalLarge", color = { 1, 0.82, 0, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/UI-Quickslot2",
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "Dark" ] = {
          name = "Dark Minimal",
          background = { type = "color", rgba = { 0.05, 0.05, 0.05, 0.95 } },
          headerColor = { 0.025, 0.025, 0.03, 0.96 },
          border = { layout = "InsetFrameTemplate3", color = { 0.3, 0.3, 0.3, 1 } },
          portrait = { type = "none" },
          title = { text = "Bags", font = "GameFontNormalLarge", color = { 0.8, 0.8, 0.8, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/WHITE8X8",
               flat = true,
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "Minimal" ] = {
          name = "Minimal",
          background = { type = "color", rgba = { 0, 0, 0, 0.55 } },
          headerColor = { 0, 0, 0, 0.72 },
          border = { layout = nil },
          portrait = { type = "none" },
          title = { text = "", font = "GameFontNormalSmall", color = { 1, 1, 1, 0.8 } },
          slots = {
               normalTexture = "Interface/Buttons/WHITE8X8",
               flat = true,
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
     [ "ElvUI" ] = {
          name = "ElvUI Style",
          background = { type = "color", rgba = { 0, 0, 0, 0.55 } },
          headerColor = { 0, 0, 0, 0.78 },
          border = { layout = nil, pixel = true, color = { 0.02, 0.02, 0.02, 1 } },
          portrait = { type = "none" },
          title = { text = "Bags", font = "GameFontNormal", color = { 1, 1, 1, 1 } },
          slots = {
               normalTexture = "Interface/Buttons/WHITE8X8",
               flat = true,
               pushedTexture = "Interface/Buttons/UI-Quickslot-Depress",
               questBorderTexture = "Interface/ContainerFrame/UI-Icon-QuestBorder",
               borderTexture = "Interface/Buttons/UI-ActionButton-Border",
          },
     },
};

local function __resolveSkinKey( name )
     if ( not name ) then return nil; end
     if ( Skins[ name ] ) then return name; end
     local lname = tostring( name ):lower();
     for key in pairs( Skins ) do
          if ( key:lower() == lname ) then
               return key;
          end
     end
     return nil;
end

local function __getSkinDB()
     if ( SatchelCDB ) then
          if ( SatchelDB and SatchelDB.ActiveSkin and not SatchelCDB.ActiveSkin ) then
               SatchelCDB.ActiveSkin = SatchelDB.ActiveSkin;
               SatchelDB.ActiveSkin = nil;
          end
          return SatchelCDB;
     end
     if ( not SatchelDB ) then SatchelDB = {}; end
     return SatchelDB;
end

local function __getCurrentSkin()
     local db = __getSkinDB();
     return ( db and db.ActiveSkin ) or "Classic";
end

local function __ensureFrameArtwork( target )
     if ( not target or target.__artworkReady ) then return; end
     if ( not target.Bg ) then
          target.Bg = CreateFrame( "Frame", nil, target, "BackdropTemplate" );
          target.Bg:SetAllPoints( target );
          target.Bg:SetFrameLevel( target:GetFrameLevel() );
     end
     if ( target.Bg and target.Bg.CreateTexture and not target.Bg.Background1Slot ) then
          local tex = target.Bg:CreateTexture( nil, "BACKGROUND" );
          tex:SetAllPoints( target.Bg );
          target.Bg.Background1Slot = tex;
     end
     if ( target.CreateTexture ) then
          local borderColor = { 0.02, 0.02, 0.02, 1 };
          for _, edgeDef in ipairs( EDGE_DEFS ) do
               if ( not target[ edgeDef.key ] ) then
                    local edge = target:CreateTexture( nil, "OVERLAY" );
                    edge:SetPoint( edgeDef.point, target, edgeDef.point );
                    edge:SetPoint( edgeDef.opposite, target, edgeDef.opposite );
                    if ( edgeDef.width ) then edge:SetWidth( edgeDef.width ); end
                    if ( edgeDef.height ) then edge:SetHeight( edgeDef.height ); end
                    edge:SetColorTexture( unpack( borderColor ) );
                    edge:Hide();
                    target[ edgeDef.key ] = edge;
               end
          end
     end

     if ( not target.__satchelHeaderBar ) then
          local headerParent = target.Bg and target.Bg.CreateTexture and target.Bg or target;
          local header = headerParent:CreateTexture( nil, "BACKGROUND", nil, 1 );
          header:SetPoint( "TOPLEFT", target, "TOPLEFT", 2, -1 );
          header:SetPoint( "TOPRIGHT", target, "TOPRIGHT", -2, -1 );
          header:SetHeight( 28 );
          header:Hide();
          target.__satchelHeaderBar = header;
     end
     if ( target.Bg and target.Bg.SetTexture and not target.Bg.Background1Slot and not target.__defaultBackground ) then
          local left, right, top, bottom = target.Bg:GetTexCoord();
          local r, g, b, a = target.Bg:GetVertexColor();
          target.__defaultBackground = {
               texture = target.Bg:GetTexture(),
               texCoord = { left, right, top, bottom },
               color = { r, g, b, a },
               alpha = target.Bg:GetAlpha(),
          };
     end
     target.__artworkReady = true;
end

local function __setNativeChromeVisible( target, visible )
     if ( target.TopTileStreaks and target.TopTileStreaks.SetShown ) then
          target.TopTileStreaks:SetShown( visible );
     end
     local bg = target.Bg;
     if ( bg ) then
          for _, regionName in ipairs( { "Bg", "BottomLeft", "BottomRight", "TopLeft", "TopRight", "TopTileStreaks" } ) do
               local region = bg[ regionName ];
               if ( region and region ~= bg.Background1Slot and region.SetShown ) then
                    region:SetShown( visible );
               end
          end
     end
     if ( bg and bg.GetRegions ) then
          for _, region in ipairs( { bg:GetRegions() } ) do
               if ( region ~= bg.Background1Slot and region.SetShown ) then
                    region:SetShown( visible );
               end
          end
     end
end

local function __setBorderColor( target, r, g, b, a )
     local nineSlice = target.NineSlice;
     if ( not nineSlice ) then return; end
     for _, pieceName in ipairs( NINESLICE_PIECES ) do
          local piece = nineSlice[ pieceName ];
          if ( piece and piece.SetVertexColor ) then
               piece:SetVertexColor( r, g, b, a );
          end
     end
     for _, region in ipairs( { nineSlice:GetRegions() } ) do
          if ( region.SetVertexColor ) then
               region:SetVertexColor( r, g, b, a );
          end
     end
end

local function __applyBackground( target, bgDef )
     if ( not target.Bg ) then return; end
     local texture = target.Bg.Background1Slot or target.Bg;
     if ( bgDef.type == "default" ) then
          __setNativeChromeVisible( target, true );
          local original = target.__defaultBackground;
          if ( target.Bg.Background1Slot ) then
               texture:Hide();
          elseif ( original ) then
               texture:SetTexture( original.texture );
               texture:SetTexCoord( unpack( original.texCoord ) );
               texture:SetVertexColor( unpack( original.color ) );
               texture:SetAlpha( original.alpha );
               if ( texture.SetHorizTile ) then texture:SetHorizTile( true ); end
               if ( texture.SetVertTile ) then texture:SetVertTile( true ); end
               texture:Show();
          end
          return;
     end
     __setNativeChromeVisible( target, false );
     if ( bgDef.type == "texture" and bgDef.path ) then
          texture:SetTexture( bgDef.path );
          texture:SetTexCoord( unpack( bgDef.texCoord or { 0, 1, 0, 1 } ) );
          texture:SetVertexColor( 1, 1, 1, 1 );
          texture:Show();
     elseif ( bgDef.type == "color" and bgDef.rgba ) then
          local r, g, b, a = unpack( bgDef.rgba );
          texture:SetColorTexture( r, g, b, a );
          texture:Show();
     end
end

local function __applyBorder( target, borderDef )
     if ( not target.NineSlice ) then return; end
     for _, edgeDef in ipairs( EDGE_DEFS ) do
          local edge = target[ edgeDef.key ];
          if ( edge ) then edge:Hide(); end
     end
     if ( not borderDef.layout ) then
          target.NineSlice:Hide();
          if ( borderDef.pixel ) then
               local r, g, b, a = unpack( borderDef.color or { 0, 0, 0, 1 } );
               for _, edgeDef in ipairs( EDGE_DEFS ) do
                    local edge = target[ edgeDef.key ];
                    if ( edge ) then
                         edge:SetColorTexture( r, g, b, a );
                         edge:Show();
                    end
               end
          end
          return;
     end
     local layout = ( borderDef.layout == "default" ) and "PortraitFrameTemplate" or borderDef.layout;
     if ( type( layout ) == "string" ) then
          local layoutTable = NineSliceLayouts and NineSliceLayouts[ layout ];
          if ( not layoutTable and NineSliceUtil and NineSliceUtil.GetLayout ) then
               layoutTable = NineSliceUtil.GetLayout( layout );
          end
          if ( layoutTable and NineSliceUtil and NineSliceUtil.ApplyLayout ) then
               NineSliceUtil.ApplyLayout( target.NineSlice, layoutTable );
               target.NineSlice:Show();
          elseif ( NineSliceUtil and NineSliceUtil.ApplyLayoutByName ) then
               local applied = pcall( NineSliceUtil.ApplyLayoutByName, target.NineSlice, layout );
               target.NineSlice:SetShown( applied );
          else
               target.NineSlice:Hide();
               return;
          end
     elseif ( type( layout ) == "table" and NineSliceUtil and NineSliceUtil.ApplyLayout ) then
          NineSliceUtil.ApplyLayout( target.NineSlice, layout );
          target.NineSlice:Show();
     else
          target.NineSlice:Hide();
          return;
     end
     local r, g, b, a = 1, 1, 1, 1;
     if ( borderDef.color ) then
          r, g, b, a = unpack( borderDef.color );
     end
     __setBorderColor( target, r, g, b, a );
end

local function __applyPortraitMask( container, portrait )
     if ( not container or not portrait or portrait.__satchelMasked ) then return; end
     local mask = container.CircleMask;
     if ( not mask and container.CreateMaskTexture ) then
          mask = container:CreateMaskTexture();
          mask:SetAllPoints( portrait );
          mask:SetTexture( "Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE" );
          container.CircleMask = mask;
     end
     if ( mask and portrait.AddMaskTexture ) then
          portrait:AddMaskTexture( mask );
     end
     portrait.__satchelMasked = true;
end

local function __applyPortrait( target, portraitDef )
     if ( not target.PortraitContainer or not target.PortraitContainer.portrait ) then return; end
     local portrait = target.PortraitContainer.portrait;
     if ( portraitDef.type == "none" ) then
          target.PortraitContainer:Hide();
          if ( target.PortraitButton ) then target.PortraitButton:Hide(); end
          return;
     end
     __applyPortraitMask( target.PortraitContainer, portrait );
     local tex = ( ( portraitDef.type == "bag" or portraitDef.type == "texture" ) and portraitDef.path ) or "Interface\\Buttons\\Button-Backpack-Up";
     if ( SetPortraitToTexture ) then
          SetPortraitToTexture( portrait, tex );
     else
          portrait:SetTexture( tex );
     end
     portrait:SetTexCoord( 0.08, 0.92, 0.08, 0.92 );
     target.PortraitContainer:Show();
     if ( target.PortraitButton ) then target.PortraitButton:Show(); end
     portrait:Show();
end

local function __applyTitle( target, titleDef )
     if ( not target.TitleContainer or not target.TitleContainer.TitleText ) then return; end
     local titleText = target.TitleContainer.TitleText;
     if ( titleDef.text ) then
          titleText:SetText( titleDef.text );
     end
     if ( titleDef.font ) then
          titleText:SetFontObject( titleDef.font );
     end
     if ( titleDef.color ) then
          local r, g, b, a = unpack( titleDef.color );
          titleText:SetTextColor( r, g, b, a );
     end
     if ( titleDef.text and titleDef.text ~= "" ) then
          target.TitleContainer:Show();
          titleText:Show();
     else
          target.TitleContainer:Hide();
     end
end

local function __applySlotStyle( button, slotStyle )
     if ( not button or not slotStyle ) then return; end
     if ( button.UnlockHighlight ) then
          button:UnlockHighlight();
     end
     if ( button.SetHighlightTexture ) then
          button:SetHighlightTexture( "Interface\\Buttons\\ButtonHilight-Square", "ADD" );
     end
     if ( button.flashAnim and button.flashAnim:IsPlaying() ) then
          button.flashAnim:Stop();
     end
     if ( button.newitemglowAnim and button.newitemglowAnim:IsPlaying() ) then
          button.newitemglowAnim:Stop();
     end
     if ( button.SetChecked ) then
          button:SetChecked( false );
     end
     for _, key in ipairs( SLOT_OVERLAY_KEYS ) do
          if ( button[ key ] and key ~= "IconBorder" and key ~= "IconOverlay" and key ~= "IconOverlay2" ) then
               button[ key ]:Hide();
          end
     end
     for _, region in ipairs( { button:GetRegions() } ) do
          if ( region.GetTexture and region:GetTexture() == 902180 ) then
               region:SetTexture( nil );
               region:Hide();
          end
     end
     if ( not button.__satchelSlotBg and button.CreateTexture ) then
          local bg = button:CreateTexture( nil, "BACKGROUND", nil, -2 );
          bg:SetPoint( "CENTER", button, "CENTER", 0, 0 );
          bg:SetSize( 37, 37 );
          button.__satchelSlotBg = bg;
     end

     local normal = ( button.GetNormalTexture and button:GetNormalTexture() ) or button.NormalTexture;
     if ( normal ) then
          if ( normal.SetAtlas ) then normal:SetAtlas( nil ); end
          normal:Hide();
     end

     if ( button.__satchelSlotBg ) then
          if ( slotStyle.flat ) then
               button.__satchelSlotBg:Hide();
          else
               button.__satchelSlotBg:ClearAllPoints();
               button.__satchelSlotBg:SetPoint( "CENTER", button, "CENTER", 0, 0 );
               if ( button.__satchelSlotBg.SetAtlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo( "bags-item-slot64" ) ) then
                    button.__satchelSlotBg:SetSize( 37, 37 );
                    button.__satchelSlotBg:SetAtlas( "bags-item-slot64", false );
               else
                    button.__satchelSlotBg:SetSize( 64, 64 );
                    button.__satchelSlotBg:SetTexture( slotStyle.normalTexture or "Interface/Buttons/UI-Quickslot2" );
               end
               button.__satchelSlotBg:SetVertexColor( 1, 1, 1, 1 );
               button.__satchelSlotBg:Show();
          end
     end

     local icon = button.icon or button.Icon;
     if ( icon and icon.SetTexCoord ) then
          if ( slotStyle.flat ) then
               icon:SetTexCoord( 0.08, 0.92, 0.08, 0.92 );
          else
               icon:SetTexCoord( 0, 1, 0, 1 );
          end
     end
     if ( slotStyle.flat and button.CreateTexture ) then
          if ( not button.__satchelFlatFill ) then
               button.__satchelFlatFill = button:CreateTexture( nil, "BACKGROUND", nil, -1 );
               button.__satchelFlatFill:SetAllPoints( button );
          end
          button.__satchelFlatFill:SetTexture( slotStyle.normalTexture or "Interface/Buttons/WHITE8X8" );
          button.__satchelFlatFill:SetVertexColor( 0.25, 0.25, 0.25, 1 );
          button.__satchelFlatFill:Show();
          if ( not button.__satchelFlatBorderEdges ) then
               local edges = {};
               for _, edgeDef in ipairs( FLAT_EDGE_DEFS ) do
                    local edge = button:CreateTexture( nil, "OVERLAY" );
                    local p1, p2, size, dir = unpack( edgeDef );
                    edge:SetPoint( p1, button, p1 );
                    edge:SetPoint( p2, button, p2 );
                    if ( dir == "horizontal" ) then
                         edge:SetHeight( size );
                    else
                         edge:SetWidth( size );
                    end
                    edges[ #edges + 1 ] = edge;
               end
               button.__satchelFlatBorderEdges = edges;
          end
          for _, edge in ipairs( button.__satchelFlatBorderEdges ) do
               edge:SetColorTexture( 0.2, 0.2, 0.2, 1 );
               edge:Show();
          end
     elseif ( button.__satchelFlatBorderEdges ) then
          if ( button.__satchelFlatFill ) then button.__satchelFlatFill:Hide(); end
          for _, edge in ipairs( button.__satchelFlatBorderEdges ) do
               edge:Hide();
          end
     end
end

local function __applySlotAndChromeStyle( target, skin )
     local hasPortrait = ( skin.portrait and skin.portrait.type ~= "none" ) and true or false;
     local header = target.__satchelHeaderBar;
     if ( header ) then
          if ( hasPortrait ) then
               header:Hide();
          else
               header:SetColorTexture( unpack( skin.headerColor or { 0.04, 0.04, 0.04, 0.9 } ) );
               header:Show();
          end
     end
     local ring = target.PortraitFrame or ( target.NineSlice and target.NineSlice.PortraitFrame );
     if ( ring and ring.SetShown ) then
          ring:SetShown( hasPortrait );
     end
     local content = SatchelCDB and SatchelCDB.Content;
     if ( not content ) then return; end
     local insetTop = hasPortrait and 60 or 30;
     target.__satchelInsetT = insetTop;
     if ( target == SatchelFrame ) then
          content.inSetT = insetTop;
     end
     if ( not target.Content ) then return; end
     if ( not InCombatLockdown() ) then
          target.Content:ClearAllPoints();
          target.Content:SetPoint( "TOPLEFT", target, "TOPLEFT", content.inSetL or 10, -insetTop );
          target.Content:SetPoint( "BOTTOMRIGHT", target, "BOTTOMRIGHT", -( content.inSetR or 10 ), content.inSetB or 30 );
     end
end

local function __applySkinToFrame( target, skinName )
     if ( not target ) then return; end
     local resolved = __resolveSkinKey( skinName ) or "Classic";
     local skin = Skins[ resolved ] or Skins[ "Classic" ];
     __ensureFrameArtwork( target );
     __applyBackground( target, skin.background );
     __applyBorder( target, skin.border );
     __applyPortrait( target, skin.portrait );
     __applyTitle( target, skin.title );
     if ( skin.slots ) then
          target.__skinSlotStyle = skin.slots;
          if ( target == SatchelFrame ) then
               SatchelFrame.__skinSlotStyle = skin.slots;
          end
     end
     __applySlotAndChromeStyle( target, skin );
end

local function __applySkin( skinName, explicitTarget )
     local resolved = __resolveSkinKey( skinName ) or "Classic";
     local db = __getSkinDB();
     db.ActiveSkin = resolved;
     if ( explicitTarget ) then
          __applySkinToFrame( explicitTarget, resolved );
          return;
     end
     local targets = Satchel_GetAllBagFrames and Satchel_GetAllBagFrames() or { SatchelFrame };
     for _, frame in ipairs( targets ) do
          __applySkinToFrame( frame, resolved );
     end
     if ( Satchel_LayoutUtils ) then
          Satchel_LayoutUtils( { "grid", "update" } );
     end
     if ( SatchelSettingsFrame and SatchelSettingsFrame:IsShown() ) then
          __applySkinToFrame( SatchelSettingsFrame, resolved );
          if ( SatchelSettingsFrame.PortraitContainer and SatchelSettingsFrame.PortraitContainer.portrait ) then
               local portrait = SatchelSettingsFrame.PortraitContainer.portrait;
               if ( SetPortraitToTexture ) then
                    SetPortraitToTexture( portrait, "Interface\\Icons\\INV_Misc_Gear_01" );
               else
                    portrait:SetTexture( "Interface\\Icons\\INV_Misc_Gear_01" );
               end
               portrait:SetTexCoord( 0.08, 0.92, 0.08, 0.92 );
          end
     end
     if ( SatchelDebug and SatchelDebug:IsShown() ) then
          __applySkinToFrame( SatchelDebug, resolved );
          if ( SatchelDebug.TitleContainer and SatchelDebug.TitleContainer.TitleText ) then
               SatchelDebug.TitleContainer.TitleText:SetText( "Satchel Debug Console" );
          end
     end
     if ( SatchelDebugFilters and SatchelDebugFilters:IsShown() ) then
          __applySkinToFrame( SatchelDebugFilters, resolved );
          if ( SatchelDebugFilters.TitleContainer and SatchelDebugFilters.TitleContainer.TitleText ) then
               SatchelDebugFilters.TitleContainer.TitleText:SetText( "Breadcrumb Filters" );
          end
     end
end

local SKIN_ROUTES = {
     skin = {
          apply = function( s )
               local _, _, rawName, explicitTarget = unpack( s );
               local skinName = rawName or __getCurrentSkin();
               __applySkin( skinName, explicitTarget );
               SatchelFrame.__appliedSkin = __getCurrentSkin();
          end,
          slot = function( s )
               local _, _, button = unpack( s );
               local resolved = __getCurrentSkin();
               local skin = Skins[ resolved ] or Skins[ "Classic" ];
               if ( button and skin and skin.slots ) then
                    __applySlotStyle( button, skin.slots );
               end
          end,
          list = function()
               Satchel_PrintUtils( { "com", "print", "Bag.Skin", "Available skins:" } );
               local db = __getSkinDB();
               for skinKey, skin in pairs( Skins ) do
                    local current = ( db and db.ActiveSkin == skinKey ) and " |cff00ff00(active)|r" or "";
                    Satchel_PrintUtils( { "com", "print", "Bag.Skin", ( "  %s - %s%s" ):format( skinKey, skin.name, current ) } );
               end
               Satchel_PrintUtils( { "com", "print", "Bag.Skin", "Use: /satchel skin set <skinName> | /satchel skin default" } );
          end,
          get = function()
               return __getCurrentSkin();
          end,
          set = function( s )
               local _, _, rawName = unpack( s );
               local name = rawName;
               if ( not name or tostring( name ):lower() == "default" ) then
                    name = "Classic";
               end
               local resolved = __resolveSkinKey( name );
               if ( not resolved ) then
                    local msg = ( "Unknown skin '%s', using Classic" ):format( tostring( name ) );
                    Satchel_PrintUtils( { "com", "info", "Bag.Skin", msg } );
                    resolved = "Classic";
               end
               local db = __getSkinDB();
               db.ActiveSkin = resolved;
               Satchel_PrintUtils( { "com", "print", "Bag.Skin", ( "Skin set to: %s" ):format( resolved ) } );
               if ( SatchelFrame and SatchelFrame:IsShown() ) then
                    __applySkin( db.ActiveSkin );
                    SatchelFrame.__appliedSkin = db.ActiveSkin;
               end
          end,
          default = function()
               local db = __getSkinDB();
               db.ActiveSkin = "Classic";
               Satchel_PrintUtils( { "com", "print", "Bag.Skin", "Skin reset to default: Classic" } );
               if ( SatchelFrame and SatchelFrame:IsShown() ) then
                    __applySkin( db.ActiveSkin );
                    SatchelFrame.__appliedSkin = db.ActiveSkin;
               end
          end,
     },
};

function Satchel_SkinUtils( s )
     assert( type( s ) == "table", "Satchel_SkinUtils: table required!" );
     local groupKey, subCmd = unpack( s );
     local group = SKIN_ROUTES[ groupKey ];
     local handler = group and group[ subCmd ];
     assert( type( handler ) == "function", ( "Satchel_SkinUtils: unknown route '%s.%s'" ):format( tostring( groupKey ), tostring( subCmd ) ) );
     return handler( s );
end