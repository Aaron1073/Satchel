local AddOnName, AddOnTable = ...

-- =========================================================
-- Layout.lua
-- Owns all layout + geometry computation for Satchel
-- =========================================================

local function __getContainerSlots( bagID )
     if ( C_Container and C_Container.GetContainerNumSlots ) then
          return C_Container.GetContainerNumSlots( bagID ) or 0;
     elseif ( GetContainerNumSlots ) then
          return GetContainerNumSlots( bagID ) or 0;
     end
     return 0;
end

local function __getItemInfo( bagID, slotID )
     if ( C_Container and C_Container.GetContainerItemInfo ) then
          return C_Container.GetContainerItemInfo( bagID, slotID );
     end
     if ( GetContainerItemInfo ) then
          local texture, count, locked, quality, readable, lootable, link, filtered, noValue, itemID = GetContainerItemInfo( bagID, slotID );
          if ( texture ) then
               return {
                    iconFileID = texture,
                    stackCount = count,
                    isLocked = locked,
                    quality = quality,
                    isReadable = readable,
                    hasLoot = lootable,
                    hyperlink = link,
                    isFiltered = filtered,
                    hasNoValue = noValue,
                    itemID = itemID,
               };
          end
     end
     return nil;
end

local function __getQuestInfo( bagID, slotID )
     if ( C_Container and C_Container.GetContainerItemQuestInfo ) then
          return C_Container.GetContainerItemQuestInfo( bagID, slotID );
     elseif ( GetContainerItemQuestInfo ) then
          local isQuestItem, questID, isActive = GetContainerItemQuestInfo( bagID, slotID );
          return { isQuestItem = isQuestItem, questID = questID, isActive = isActive };
     end
     return nil;
end

local function __updateItemButton( button, bagID, slotID )
     local info = __getItemInfo( bagID, slotID );
     SetItemButtonTexture( button, info and info.iconFileID );
     SetItemButtonCount( button, info and info.stackCount or 0 );
     if ( SetItemButtonDesaturated ) then
          SetItemButtonDesaturated( button, info and info.isLocked );
     end
     if ( Satchel_SkinUtils ) then
          Satchel_SkinUtils( { "skin", "slot", button } );
     end

     local cfg = SatchelCDB and SatchelCDB.User and SatchelCDB.User.Config;
     local showNew = ( not cfg or cfg.newItems ~= false );
     local showQuality = ( not cfg or cfg.qsItems ~= false );
     local showQuest = ( not cfg or cfg.qItem ~= false );
     local intensity = math.max( 0.15, math.min( 1, tonumber( cfg and cfg.iIntensity ) or 0.5 ) );

     if ( button.NewItemTexture ) then
          button.NewItemTexture:Hide();
     end
     if ( button.flash ) then
          button.flash:Hide();
     end
     if ( button.newitemglowAnim and button.newitemglowAnim:IsPlaying() ) then
          button.newitemglowAnim:Stop();
     end
     if ( button.flashAnim and button.flashAnim:IsPlaying() ) then
          button.flashAnim:Stop();
     end

     if ( not button.__satchelNewGlow and button.CreateTexture ) then
          local glow = button:CreateTexture( nil, "OVERLAY", nil, 2 );
          glow:SetWidth( 67 );
          glow:SetHeight( 67 );
          glow:SetPoint( "CENTER", button );
          glow:SetTexture( "Interface\\Buttons\\UI-ActionButton-Border" );
          glow:SetBlendMode( "ADD" );
          glow:Hide();
          button.__satchelNewGlow = glow;
     end
     local isNew = ( info and showNew and Satchel_IsNewItemSlot and Satchel_IsNewItemSlot( bagID, slotID ) ) and true or false;
     if ( button.__satchelNewGlow ) then
          if ( isNew ) then
               button.__satchelNewGlow:SetVertexColor( 0.35, 1.0, 0.45, math.min( 1, 0.45 + ( intensity * 0.55 ) ) );
               button.__satchelNewGlow:Show();
          else
               button.__satchelNewGlow:Hide();
          end
     end

     if ( not button.__satchelQualityBorder and button.CreateTexture ) then
          local qBorder = button:CreateTexture( nil, "OVERLAY", nil, 1 );
          qBorder:SetWidth( 67 );
          qBorder:SetHeight( 67 );
          qBorder:SetPoint( "CENTER", button );
          qBorder:SetTexture( "Interface\\Buttons\\UI-ActionButton-Border" );
          qBorder:SetBlendMode( "ADD" );
          qBorder:Hide();
          button.__satchelQualityBorder = qBorder;
     end

     for _, key in ipairs( { "ExtendedSlot", "ExtendedOverlay", "ExtendedOverlay2" } ) do
          if ( button[ key ] ) then
               button[ key ]:Hide();
          end
     end
     button.hasItem = info and 1 or nil;
     button.readable = info and info.isReadable;
     if ( button.searchOverlay ) then
          button.searchOverlay:SetShown( ( info and info.isFiltered ) and true or false );
     end
     if ( not button.__satchelQuestBang and button.CreateTexture ) then
          local bang = button:CreateTexture( nil, "OVERLAY", nil, 3 );
          bang:SetSize( 14, 14 );
          bang:SetPoint( "TOPLEFT", button, "TOPLEFT", 1, -1 );
          bang:SetTexture( "Interface\\GossipFrame\\AvailableQuestIcon" );
          bang:Hide();
          button.__satchelQuestBang = bang;
     end

     local isQuest = ( info and showQuest and Satchel_IsQuestObjectiveItem and Satchel_IsQuestObjectiveItem( bagID, slotID, info ) ) and true or false;
     if ( not isQuest and info and showQuest ) then
          local questInfo = __getQuestInfo( bagID, slotID );
          isQuest = ( questInfo and ( questInfo.isQuestItem or questInfo.questID ) ) and true or false;
     end

     if ( button.IconQuestTexture ) then
          button.IconQuestTexture:Hide();
     end
     if ( button.__satchelQuestBang ) then
          button.__satchelQuestBang:SetShown( isQuest );
     end

     local quality = info and tonumber( info.quality );
     local itemRef = info and ( info.hyperlink or info.itemID );
     if ( ( not quality or quality < 0 ) and itemRef ) then
          if ( C_Item and C_Item.GetItemInfo ) then
               quality = select( 3, C_Item.GetItemInfo( itemRef ) );
          elseif ( GetItemInfo ) then
               quality = select( 3, GetItemInfo( itemRef ) );
          end
     end

     if ( ClearItemButtonOverlay ) then
          ClearItemButtonOverlay( button );
     end
     if ( button.IconBorder ) then
          button.IconBorder:Hide();
     end
     if ( button.__satchelQualityBorder ) then
          if ( isQuest ) then
               button.__satchelQualityBorder:SetVertexColor( 1.0, 0.82, 0.0, 1 );
               button.__satchelQualityBorder:Show();
          elseif ( info and showQuality and quality and quality >= 2 ) then
               local color = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[ quality ];
               local r = ( color and color.r ) or 1;
               local g = ( color and color.g ) or 1;
               local b = ( color and color.b ) or 1;
               button.__satchelQualityBorder:SetVertexColor( r, g, b, 1 );
               button.__satchelQualityBorder:Show();
          else
               button.__satchelQualityBorder:Hide();
          end
     end

     if ( not InCombatLockdown() and button.SetAttribute ) then
          local isInteracting = ( MailFrame and MailFrame:IsShown() )
               or ( MerchantFrame and MerchantFrame:IsShown() )
               or ( TradeFrame and TradeFrame:IsShown() )
               or ( BankFrame and BankFrame:IsShown() )
               or ( GuildBankFrame and GuildBankFrame:IsShown() )
               or ( AuctionFrame and AuctionFrame:IsShown() )
               or ( AuctionHouseFrame and AuctionHouseFrame:IsShown() );
          button:SetAttribute( "type2", isInteracting and nil or "item" );
          button:SetAttribute( "item", bagID .. " " .. slotID );
     end
end

local function __createItemGrid( l )
     local _, _, setKey, view, viewDef, idx = unpack( l );
     local bagslots = 0;
     for _, bagID in ipairs( viewDef.bags or {} ) do
          bagslots = bagslots + __getContainerSlots( bagID );
     end

     local configCols = SatchelCDB and SatchelCDB.User and SatchelCDB.User.Config and SatchelCDB.User.Config.cols;
     local cols = math.max( 1, math.floor( tonumber( viewDef.cols ) or tonumber( configCols ) or 8 ) );
     local rows = math.max( 1, math.ceil( bagslots / cols ) );
     local icon = 37;
     local pad = 2;
     local w = ( cols * icon ) + ( ( cols - 1 ) * pad );
     local h = ( rows * icon ) + ( ( rows - 1 ) * pad );

     view:SetSize( w, h );
     view.__satchelBagFrames = view.__satchelBagFrames or {};
     view.ItemButtons = {};
     for _, bagFrame in pairs( view.__satchelBagFrames ) do
          bagFrame:Hide();
          for _, button in pairs( bagFrame.ItemButtons or {} ) do
               button:Hide();
          end
     end

     local itemIndex = 0;
     for _, bagID in ipairs( viewDef.bags or {} ) do
          local bagFrame = view.__satchelBagFrames[ bagID ];
          if ( not bagFrame ) then
               bagFrame = CreateFrame( "Frame", nil, view );
               bagFrame.FilterIcon = CreateFrame( "Button", nil, bagFrame );
               bagFrame.FilterIcon:Hide();
               bagFrame.GetBagID = bagFrame.GetID;
               view.__satchelBagFrames[ bagID ] = bagFrame;
               bagFrame.ItemButtons = {};
          end
          bagFrame:SetID( bagID );
          bagFrame:SetAllPoints( view );
          bagFrame:Show();

          local slots = __getContainerSlots( bagID );
          for slotID = 1, slots do
               itemIndex = itemIndex + 1;
               local button = bagFrame.ItemButtons[ slotID ];
               if ( not button ) then
                    local buttonName = ( "SatchelItemButton_%s_%s_%d" ):format( tostring( viewDef.key or idx ), tostring( bagID ), slotID );
                    button = _G[ buttonName ];
                    if ( button ) then
                         button:SetParent( bagFrame );
                    else
                         button = CreateFrame( "ItemButton", buttonName, bagFrame, "SatchelModernItemButtonTemplate" );
                    end
                    bagFrame.ItemButtons[ slotID ] = button;
               end
               button:SetID( slotID );
               if ( not InCombatLockdown() and button.SetAttribute ) then
                    local isInteracting = ( MailFrame and MailFrame:IsShown() )
                         or ( MerchantFrame and MerchantFrame:IsShown() )
                         or ( TradeFrame and TradeFrame:IsShown() )
                         or ( BankFrame and BankFrame:IsShown() )
                         or ( GuildBankFrame and GuildBankFrame:IsShown() )
                         or ( AuctionFrame and AuctionFrame:IsShown() )
                         or ( AuctionHouseFrame and AuctionHouseFrame:IsShown() );
                    button:SetAttribute( "type2", isInteracting and nil or "item" );
                    button:SetAttribute( "item", bagID .. " " .. slotID );
               end
               button:SetSize( icon, icon );
               button:ClearAllPoints();
               button:SetPoint( "TOPLEFT", view, "TOPLEFT", ( ( itemIndex - 1 ) % cols ) * ( icon + pad ), -math.floor( ( itemIndex - 1 ) / cols ) * ( icon + pad ) );
               button:Show();
               table.insert( view.ItemButtons, button );
               __updateItemButton( button, bagID, slotID );
          end
     end

     local set = SatchelDB.Sets[ setKey ];
     if ( set ) then
          set.__geom = set.__geom or {};
          set.__geom[ idx ] = {
               bagslots = bagslots,
               cols = cols,
               rows = rows,
               w = w,
               h = h,
          };
     end

     Satchel_PrintUtils( { "com", "bug", "Layout.ItemGrid", ( "Geom %s[ %d ]: bagslots = %d cols = %d rows = %d size = %dx%d" ):format( setKey, idx, bagslots, cols, rows, w, h ) } );
end

local function __updateViewButtons( view )
     for bagID, bagFrame in pairs( view.__satchelBagFrames or {} ) do
          for slotID, button in pairs( bagFrame.ItemButtons or {} ) do
               __updateItemButton( button, bagID, slotID );
          end
     end
end

local function __updateItemGrid( l )
     local _, _, targetView = unpack( l );
     if ( targetView ) then
          __updateViewButtons( targetView );
          return;
     end
     for _, container in ipairs( Satchel_GetAllBagFrames and Satchel_GetAllBagFrames() or { SatchelFrame } ) do
          local views = container.Content and container.Content.__satchelViews or {};
          for _, view in ipairs( views ) do
               __updateViewButtons( view );
          end
     end
end

local LAYOUT_ROUTES = {
     grid = {
          geom = __createItemGrid,
          update = __updateItemGrid,
     },
};

function Satchel_LayoutUtils( l )
     assert( type( l ) == "table", "Satchel_LayoutUtils: table required!" );
     local groupKey, subCmd = unpack( l );
     local group = LAYOUT_ROUTES[ groupKey ];
     local handler = group and group[ subCmd ];
     assert( type( handler ) == "function", ( "Satchel_LayoutUtils: unknown route '%s.%s'" ):format( tostring( groupKey ), tostring( subCmd ) ) );
     return handler( l );
end
