return function(mod)
  local Profile = require("src.core.game3.profile")

  -- Change only the supported Gen III profiles before saves are loaded.
  -- Profiles are cached by the engine and reapplied when the game changes.
  local profiles = {}
  for _, version in ipairs({ "ruby", "sapphire", "emerald", "firered", "leafgreen" }) do
    local row = Profile.of(version)
    if row and row.id == version and row.bag and row.bag.capacity then
      profiles[row.bag] = true
      for pocket in pairs(row.bag.capacity) do
        row.bag.capacity[pocket] = math.huge
      end
    end
  end

  -- The active model may already have copied its capacity table before the
  -- mod loaded. Keep that live copy in sync without changing other games.
  local ItemsData = require("src.core.game3.items_data")
  local function syncActive()
    if profiles[ItemsData._bagModel] then
      for pocket in pairs(ItemsData.CAPACITY) do
        ItemsData.CAPACITY[pocket] = math.huge
      end
    end
  end
  syncActive()
  mod.events:on("game.ready", syncActive)
end
