local AddOnName, AddOnTable = ...

local hookedFunctions = {};
local hookedFrames = {};
local isHooked = false;
local lastCaller = nil;
local lastCallerBag = nil;
local lastCallerTime = 0;

local BLIZZ_BAG_HOOKS = {
     "ToggleBackpack",
     "ToggleAllBags",
     "OpenAllBags",
     "OpenBackpack",
     "OpenBag",
     "ToggleBag",
     "CloseAllBags",
     "CloseBag",
     "ToggleReagentBag",
     "OpenReagentBag",
};

local SETTINGS_HOOKS = {
     { method = "SetBagTypeFilter", label = "Bag filter changed, closing Blizzard bags" },
     { method = "SetSortBagsRightToLeft", label = "Bag sort changed, closing Blizzard bags" },
     { method = "SetInsertItemsLeftToRight", label = "Bag insert order changed, closing Blizzard bags" },
};

local CALLER_BAG_RESOLVERS = {
     ToggleReagentBag = function( reagentBagID ) return reagentBagID; end,
     OpenReagentBag = function( reagentBagID ) return reagentBagID; end,
     ToggleBackpack = function() return 0; end,
     OpenBackpack = function() return 0; end,
};

local DIRECT_BAG_CALLERS = {
     OpenBag = true,
     ToggleBag = true,
     CloseBag = true,
};

local CLOSE_CALLERS = {
     CloseAllBags = true,
     CloseBag = true,
};

local OPEN_ONLY_CALLERS = {
     OpenAllBags = true,
     OpenBackpack = true,
     OpenBag = true,
     OpenReagentBag = true,
};

local function __isSatchelEnabled()
     return ( SatchelDB and SatchelDB.State == true );
end

function Satchel_AnchorFrames()
     if ( InCombatLockdown() ) then return; end
     SatchelFrame.__satchelAnchored = true;
     if ( SatchelFrame:GetNumPoints() == 0 ) then
          SatchelFrame:SetPoint( "CENTER" );
     end
     SatchelFrameContent:ClearAllPoints();
     local inset = SatchelCDB.Content;
     SatchelFrameContent:SetPoint( "TOPLEFT", SatchelFrame, "TOPLEFT", inset.inSetL, -inset.inSetT );
     SatchelFrameContent:SetPoint( "BOTTOMRIGHT", SatchelFrame, "BOTTOMRIGHT", -inset.inSetR, inset.inSetB );
     SatchelFrameContent:Show();
     SatchelFrame.__satchelContentAnchored = true;
end

function Satchel_SetupDrag()
     if ( not SatchelFrame or InCombatLockdown() ) then return; end
     SatchelFrame:SetMovable( true );
     SatchelFrame:SetClampedToScreen( true );
end

local blizzHiddenParent = CreateFrame( "Frame" );
blizzHiddenParent:Hide();

function Satchel_CloseBlizzardBags( caller )
     if ( not isHooked ) then return; end
     if ( InCombatLockdown() ) then return; end
     if ( not __isSatchelEnabled() ) then return; end
     if ( ContainerFrameCombinedBags ) then
          if ( ContainerFrameCombinedBags:GetParent() ~= blizzHiddenParent ) then
               ContainerFrameCombinedBags:SetParent( blizzHiddenParent );
          end
          if ( ContainerFrameCombinedBags:IsShown() ) then
               ContainerFrameCombinedBags:Hide();
          end
     end
     for i = 1, NUM_CONTAINER_FRAMES or 13 do
          local f = _G[ "ContainerFrame" .. i ];
          if ( f ) then
               if ( f:GetParent() ~= blizzHiddenParent ) then
                    f:SetParent( blizzHiddenParent );
               end
               if ( f:IsShown() ) then
                    f:Hide();
               end
          end
     end
end

local function __suppressBlizzContainerFrame( frame )
     if ( not frame or hookedFrames[ frame ] ) then return; end
     if ( __isSatchelEnabled() and not InCombatLockdown() ) then
          frame:SetParent( blizzHiddenParent );
     end
     frame:HookScript( "OnShow", function( self )
               if ( isHooked and __isSatchelEnabled() and not InCombatLockdown() ) then
                    if ( self:GetParent() ~= blizzHiddenParent ) then
                         self:SetParent( blizzHiddenParent );
                    end
                    self:Hide();
               end
          end
     );
     hookedFrames[ frame ] = true;
end

function Satchel_HandleBlizzardBagToggle( caller, bagID )
     if ( not isHooked ) then return; end
     if ( not __isSatchelEnabled() ) then return; end

     local reagentBagID = ( Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag ) or 5;
     local maxBagSlot = NUM_TOTAL_EQUIPPED_BAG_SLOTS or reagentBagID or 5;
     local resolver = CALLER_BAG_RESOLVERS[ caller ];
     local numBagID = resolver and resolver( reagentBagID ) or ( ( type( bagID ) == "number" ) and bagID or nil );

     if ( DIRECT_BAG_CALLERS[ caller ] and numBagID and numBagID ~= 0 and numBagID > maxBagSlot ) then
          return;
     end

     local now = GetTime();
     if ( now == lastCallerTime ) then
          Satchel_CloseBlizzardBags( caller );
          return;
     end
     lastCallerTime = now;
     lastCaller = caller;
     lastCallerBag = numBagID;

     Satchel_CloseBlizzardBags( caller );

     if ( CLOSE_CALLERS[ caller ] ) then
          Satchel_BagUtils( ( numBagID ~= nil ) and { "bag", "hideBag", numBagID } or { "bag", "hide" } );
     elseif ( OPEN_ONLY_CALLERS[ caller ] ) then
          Satchel_BagUtils( ( numBagID ~= nil ) and { "bag", "showBag", numBagID } or { "bag", "show" } );
     else
          Satchel_BagUtils( ( numBagID ~= nil ) and { "bag", "toggleBag", numBagID } or { "bag", "toggle" } );
     end
end

function Satchel_HookBlizzardBags()
     if ( isHooked ) then return; end
     for _, func in ipairs( BLIZZ_BAG_HOOKS ) do
          if ( _G[ func ] and type( _G[ func ] ) == "function" and not hookedFunctions[ func ] ) then
               hookedFunctions[ func ] = function( ... )
                    Satchel_HandleBlizzardBagToggle( func, ... );
               end;
               hooksecurefunc( func, hookedFunctions[ func ] );
          end
     end
     if ( ContainerFrameCombinedBags and ContainerFrameCombinedBags.Toggle and not hookedFunctions[ "CombinedBags.Toggle" ] ) then
          hooksecurefunc( ContainerFrameCombinedBags, "Toggle", function()
                    Satchel_HandleBlizzardBagToggle( "ToggleAllBags" );
               end
          );
          hookedFunctions[ "CombinedBags.Toggle" ] = true;
     end
     __suppressBlizzContainerFrame( ContainerFrameCombinedBags );
     for i = 1, NUM_CONTAINER_FRAMES or 13 do
          __suppressBlizzContainerFrame( _G[ "ContainerFrame" .. i ] );
     end
     if ( EventRegistry and EventRegistry.RegisterCallback and not hookedFunctions[ "EventRegistry.Bags" ] ) then
          EventRegistry:RegisterCallback( "ContainerFrame.OpenAllBags", function()
                    Satchel_HandleBlizzardBagToggle( "OpenAllBags" );
               end, AddOnName
          );
          EventRegistry:RegisterCallback( "ContainerFrame.CloseAllBags", function()
                    Satchel_HandleBlizzardBagToggle( "CloseAllBags" );
               end, AddOnName
          );
          hookedFunctions[ "EventRegistry.Bags" ] = true;
     end
     if ( ContainerFrameSettingsManager ) then
          for _, hookDef in ipairs( SETTINGS_HOOKS ) do
               local method = hookDef.method;
               local hookKey = "ContainerFrameSettingsManager." .. method;
               if ( ContainerFrameSettingsManager[ method ] and not hookedFunctions[ hookKey ] ) then
                    hookedFunctions[ hookKey ] = function()
                         Satchel_PrintUtils( { "com", "bug", "Blizz.BagSettings", hookDef.label } );
                         Satchel_CloseBlizzardBags( method );
                    end;
                    hooksecurefunc( ContainerFrameSettingsManager, method, hookedFunctions[ hookKey ] );
               end
          end
     end
     isHooked = true;
     SatchelFrame.__satchelBlizzHooks = true;
end

function Satchel_UnhookBlizzardBags()
     isHooked = false;
     for frame in pairs( hookedFrames ) do
          if ( frame and frame.SetParent and not InCombatLockdown() ) then
               frame:SetParent( UIParent );
          end
     end
end

local BLIZZ_ROUTES = {
     anchor = Satchel_AnchorFrames,
     drag = Satchel_SetupDrag,
     hook = Satchel_HookBlizzardBags,
     unhook = Satchel_UnhookBlizzardBags,
     syncBindings = function() end,
     close = function( b )
          local _, caller = unpack( b );
          Satchel_CloseBlizzardBags( caller );
     end,
};

function Satchel_BlizzUtils( b )
     assert( type( b ) == "table", "Satchel_BlizzUtils: table required!" );
     local intent = unpack( b );
     local handler = BLIZZ_ROUTES[ intent ];
     assert( type( handler ) == "function", ( "Satchel_BlizzUtils: unknown route '%s'" ):format( tostring( intent ) ) );
     return handler( b );
end
