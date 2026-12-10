local AddOnName, AddOnTable = ...

local QuestObjectiveItems = {};
local KnownSlotItems = {};
local KnownItemCounts = {};
local NewItemSlots = {};
local HasInitialScan = false;

local QUEST_PREFIX_PATTERNS = {
     "^[Cc]ollect%s+%d*%s*",
     "^[Gg]ather%s+%d*%s*",
     "^[Oo]btain%s+%d*%s*",
     "^[Ff]ind%s+%d*%s*",
     "^[Bb]ring%s+%d*%s*",
};

local VALID_LEADERBOARD_TYPES = {
     item = true,
     object = true,
};

local function __normalizeName( text )
     if ( not text or text == "" ) then return nil; end
     local cleaned = tostring( text ):gsub( "|c%x%x%x%x%x%x%x%x", "" ):gsub( "|r", "" );
     cleaned = cleaned:gsub( "%s*:%s*%d+%s*/%s*%d+.*$", "" );
     for _, pattern in ipairs( QUEST_PREFIX_PATTERNS ) do
          cleaned = cleaned:gsub( pattern, "" );
     end
     cleaned = strtrim( cleaned ):lower();
     return ( cleaned ~= "" ) and cleaned or nil;
end

local function __getSlotItemInfo( bagID, slotID )
     if ( C_Container and C_Container.GetContainerItemInfo ) then
          return C_Container.GetContainerItemInfo( bagID, slotID );
     elseif ( GetContainerItemInfo ) then
          local tex, count, _, _, _, _, link, _, _, itemID = GetContainerItemInfo( bagID, slotID );
          if ( tex ) then
               return { iconFileID = tex, stackCount = count, hyperlink = link, itemID = itemID };
          end
     end
     return nil;
end

function Satchel_ScanQuestObjectives()
     wipe( QuestObjectiveItems );

     if ( C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo ) then
          local numEntries = C_QuestLog.GetNumQuestLogEntries() or 0;
          for i = 1, numEntries do
               local info = C_QuestLog.GetInfo( i );
               if ( info and not info.isHeader and info.questID ) then
                    local objectives = C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives( info.questID );
                    for _, obj in ipairs( objectives or {} ) do
                         if ( obj and obj.text and not obj.finished ) then
                              local key = __normalizeName( obj.text );
                              if ( key ) then
                                   QuestObjectiveItems[ key ] = true;
                              end
                         end
                    end
               end
          end
     elseif ( GetNumQuestLogEntries and GetQuestLogTitle ) then
          local numEntries = GetNumQuestLogEntries() or 0;
          for i = 1, numEntries do
               local title, _, _, isHeader, _, isComplete = GetQuestLogTitle( i );
               if ( title and not isHeader and not isComplete ) then
                    local numObj = GetNumQuestLeaderBoards and GetNumQuestLeaderBoards( i ) or 0;
                    for j = 1, numObj do
                         local desc, objType, finished = GetQuestLogLeaderBoard( j, i );
                         if ( desc and not finished and ( objType == nil or VALID_LEADERBOARD_TYPES[ objType ] ) ) then
                              local key = __normalizeName( desc );
                              if ( key ) then
                                   QuestObjectiveItems[ key ] = true;
                              end
                         end
                    end
               end
          end
     end
end

function Satchel_IsQuestObjectiveItem( bagID, slotID, info )
     if ( C_Container and C_Container.GetContainerItemQuestInfo ) then
          local qInfo = C_Container.GetContainerItemQuestInfo( bagID, slotID );
          if ( qInfo and ( qInfo.isQuestItem or qInfo.questID ) ) then
               return true;
          end
     elseif ( GetContainerItemQuestInfo ) then
          local isQuestItem, questID = GetContainerItemQuestInfo( bagID, slotID );
          if ( isQuestItem or questID ) then
               return true;
          end
     end

     local itemName = info and info.itemName;
     if ( not itemName and info and info.hyperlink ) then
          itemName = info.hyperlink:match( "%[(.-)%]" ) or GetItemInfo( info.hyperlink );
     end
     if ( not itemName and info and info.itemID ) then
          itemName = GetItemInfo( info.itemID );
     end

     local norm = __normalizeName( itemName );
     if ( norm and QuestObjectiveItems[ norm ] ) then
          return true;
     end
     return false;
end

function Satchel_UpdateNewItemSnapshot()
     local invBagIDs = Satchel_GetInventoryBagIDs and Satchel_GetInventoryBagIDs() or { 0, 1, 2, 3, 4 };
     local currentCounts = {};
     local slotItems = {};

     for _, bagID in ipairs( invBagIDs ) do
          local slots = ( C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots( bagID ) )
                     or ( GetContainerNumSlots and GetContainerNumSlots( bagID ) ) or 0;
          for slotID = 1, slots do
               local key = bagID .. ":" .. slotID;
               local info = __getSlotItemInfo( bagID, slotID );
               local itemID = info and info.itemID;
               if ( itemID ) then
                    local count = tonumber( info.stackCount ) or 1;
                    currentCounts[ itemID ] = ( currentCounts[ itemID ] or 0 ) + count;
                    slotItems[ key ] = itemID;
               else
                    NewItemSlots[ key ] = nil;
               end
          end
     end

     for key, itemID in pairs( slotItems ) do
          local bagID, slotID = key:match( "^(%d+):(%d+)$" );
          bagID, slotID = tonumber( bagID ), tonumber( slotID );
          local isBlizzNew = ( C_NewItems and C_NewItems.IsNewItem and C_NewItems.IsNewItem( bagID, slotID ) ) and true or false;
          if ( isBlizzNew ) then
               NewItemSlots[ key ] = true;
          elseif ( HasInitialScan and ( currentCounts[ itemID ] or 0 ) > ( KnownItemCounts[ itemID ] or 0 ) ) then
               NewItemSlots[ key ] = true;
          end
     end

     KnownItemCounts = currentCounts;
     HasInitialScan = true;
end

function Satchel_IsNewItemSlot( bagID, slotID )
     if ( C_NewItems and C_NewItems.IsNewItem and C_NewItems.IsNewItem( bagID, slotID ) ) then
          return true;
     end
     return NewItemSlots[ bagID .. ":" .. slotID ] == true;
end

function Satchel_ClearNewItemSlot( bagID, slotID )
     if ( C_NewItems and C_NewItems.RemoveNewItem ) then
          C_NewItems.RemoveNewItem( bagID, slotID );
     end
     NewItemSlots[ bagID .. ":" .. slotID ] = nil;
end

local QUEST_ROUTES = {
     scan = Satchel_ScanQuestObjectives,
     isQuest = function( q )
          local _, bagID, slotID, info = unpack( q );
          return Satchel_IsQuestObjectiveItem( bagID, slotID, info );
     end,
     snapshot = Satchel_UpdateNewItemSnapshot,
     isNew = function( q )
          local _, bagID, slotID = unpack( q );
          return Satchel_IsNewItemSlot( bagID, slotID );
     end,
     clearNew = function( q )
          local _, bagID, slotID = unpack( q );
          Satchel_ClearNewItemSlot( bagID, slotID );
     end,
};

function Satchel_QuestUtils( q )
     assert( type( q ) == "table", "Satchel_QuestUtils: table required!" );
     local intent = unpack( q );
     local handler = QUEST_ROUTES[ intent ];
     assert( type( handler ) == "function", ( "Satchel_QuestUtils: unknown route '%s'" ):format( tostring( intent ) ) );
     return handler( q );
end
