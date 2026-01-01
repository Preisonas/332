local ESX = exports["es_extended"]:getSharedObject()
local EVENT_KEY = 1
local COUNTDOWN_SECONDS = 5100
local ACTIVE_WINDOW_SECONDS = 300
local MONEY_COUNTDOWN_SECONDS = 30
local HARBOR_COOLDOWN_SECONDS = 30
local HARBOR_ACTIVE_SECONDS = 1200
local CAYO_EVENT_DURATION = 10800
local CAYO_COOLDOWN_SECONDS = 10800
local CAYO_START_DELAY = 10
local CAYO_BUCKET = 6050
local BUSINESS_COUNTDOWN_SECONDS = 10800
local BUSINESS_ACTIVE_SECONDS = 1200
local BUSINESS_BUCKET = 3551

local state = {
  active = true,
  nextTransition = 0
}

local cayoState = {
  active = false,
  nextTransition = 0
}
local cayoCaptureEnd = 0

local moneyState = {
  active = false,
  nextTransition = 0
}

local harborState = {
  active = false,
  nextTransition = 0
}

local businessState = {
  active = false,
  nextTransition = 0,
  endTime = 0,
  startTime = 0,
  businessId = nil,
  businessName = nil,
  businessImage = nil,
  zoneIndex = nil,
  locationTitle = nil,
  locationImage = nil
}

local harborOriginalBuckets = {}
local businessOriginalBuckets = {}
local harborFamilyCounts = {}
local harborPlayerFamily = {}
local harborCaptureEnd = 0
local harborPickupPoints = {
  { coords = vector3(33.6391, -2676.2622, 12.0451), heading = 349.9073 },
  { coords = vector3(35.3751, -2675.7131, 17.1502), heading = 2.8656 },
  { coords = vector3(22.5100, -2712.6313, 6.0060), heading = 140.9518 },
  { coords = vector3(48.6641, -2750.3931, 6.0035), heading = 73.5028 }
}
local harborPickupActive = false
local harborPickupIndex = nil
local harborPickupSchedule = {}
local businessPickupPoints = {}
local businessLocationTitles = {
  'Old Town Exchange',
  'Smuggler Yard',
  'Market Line',
  'Warehouse Row',
  'Dockside Strip',
  'North Supply',
  'South Crossing',
  'Riverside Cache'
}
local businessZones = {
  {
    title = 'Location 1',
    image = 'img/locations/location_1.jpg',
    center = vector3(711.5802, 573.8383, 129.0507),
    heading = 151.3894,
    radius = 110.0,
    pickups = {
      { coords = vector3(647.0217, 589.7569, 128.9107), heading = 165.2373 },
      { coords = vector3(665.5435, 528.8455, 130.2457), heading = 199.3790 },
      { coords = vector3(704.5261, 556.2894, 129.0459), heading = 262.3865 },
      { coords = vector3(777.7126, 545.8182, 127.5204), heading = 265.3276 },
      { coords = vector3(710.3495, 582.5093, 133.7960), heading = 349.1859 },
      { coords = vector3(689.4972, 623.9140, 128.9108), heading = 42.5885 }
    }
  },
  {
    title = 'Location 2',
    image = 'img/locations/location_2.jpg',
    center = vector3(2081.1372, 2006.8245, 89.1393),
    heading = 285.0089,
    radius = 100.0,
    pickups = {
      { coords = vector3(2114.4634, 1996.8405, 95.1009), heading = 279.4193 },
      { coords = vector3(2110.9470, 2079.9858, 90.0986), heading = 353.2807 },
      { coords = vector3(2043.6836, 2071.3799, 76.2868), heading = 68.5163 },
      { coords = vector3(1971.7041, 1982.4926, 80.2040), heading = 110.2132 },
      { coords = vector3(2085.0952, 1858.8309, 95.5958), heading = 163.1672 },
      { coords = vector3(2068.9092, 1931.5143, 83.9274), heading = 78.4936 }
    }
  },
  {
    title = 'Location 3',
    image = 'img/locations/location_3.jpg',
    center = vector3(2705.3435, 2874.2920, 37.2499),
    heading = 281.8669,
    radius = 130.0,
    pickups = {
      { coords = vector3(2705.3435, 2874.2920, 37.2499), heading = 281.8669 },
      { coords = vector3(2774.9373, 2852.9453, 35.6489), heading = 282.4842 },
      { coords = vector3(2765.5178, 2948.4333, 40.6707), heading = 337.5393 },
      { coords = vector3(2690.8481, 2982.5530, 36.2203), heading = 356.1997 },
      { coords = vector3(2620.6829, 2927.8809, 40.4220), heading = 69.8598 },
      { coords = vector3(2546.3171, 2739.4907, 43.5098), heading = 151.6396 }
    }
  },
  {
    title = 'Location 4',
    image = 'img/locations/location_4.jpg',
    center = vector3(288.3755, 2860.9924, 43.6423),
    heading = 39.9781,
    radius = 90.0,
    pickups = {
      { coords = vector3(270.2079, 2852.3909, 43.6263), heading = 97.4595 },
      { coords = vector3(296.2451, 2898.2893, 46.3786), heading = 79.5965 },
      { coords = vector3(309.0832, 2826.4041, 43.4383), heading = 125.9740 },
      { coords = vector3(281.6958, 2832.9314, 43.4978), heading = 91.9750 },
      { coords = vector3(272.9519, 2851.1736, 43.6354), heading = 42.7364 }
    }
  }
}
local businessPickupActive = false
local businessPickupIndex = nil
local businessPickupActiveByIndex = {}
local businessZoneIndex = nil

local businessPlayers = {}
local businessPlayerEntered = {}
local businessPlayerFamily = {}
local businessFamilyPoints = {}

local function broadcastHarborCounts()
  local payload = {}
  for _, entry in pairs(harborFamilyCounts) do
    payload[#payload + 1] = { name = entry.name, count = entry.count }
  end
  local remaining = 0
  if harborCaptureEnd > 0 then
    remaining = math.max(0, harborCaptureEnd - os.time())
  end
  TriggerClientEvent('mk-events:harborCounts', -1, payload, remaining)
end

local function broadcastBusinessPoints()
  local payload = {}
  for _, entry in pairs(businessFamilyPoints) do
    payload[#payload + 1] = { name = entry.name, points = entry.points }
  end
  TriggerClientEvent('mk-events:businessPoints', -1, payload)
end

local function ensureBusinessFamily(familyId, familyName)
  if not familyId or not familyName then
    return
  end
  businessFamilyPoints[familyId] = businessFamilyPoints[familyId] or { name = familyName, points = 0 }
end

local function addBusinessPoints(familyId, familyName, points)
  if not familyId or not familyName then
    return
  end
  businessFamilyPoints[familyId] = businessFamilyPoints[familyId] or { name = familyName, points = 0 }
  businessFamilyPoints[familyId].points = businessFamilyPoints[familyId].points + points
end

local function selectBusinessForWar()
  local ok, data = pcall(function()
    if exports and exports['mk-verslas'] and exports['mk-verslas'].GetRandomBusinessData then
      return exports['mk-verslas']:GetRandomBusinessData()
    end
    if exports and exports['mk-verslas3'] and exports['mk-verslas3'].GetRandomBusinessData then
      return exports['mk-verslas3']:GetRandomBusinessData()
    end
    return nil
  end)
  if not ok or not data then
    return
  end
  local businessName = data.name or data.label
  local businessId = data.id or data.business_id or businessName
  businessState.businessId = businessId
  businessState.businessName = businessName
  businessState.businessImage = data.image
end

local function ensureBusinessSelection()
  local changed = false
  if businessState.businessId == '' then
    businessState.businessId = nil
  end
  if businessState.businessName == '' then
    businessState.businessName = nil
  end
  if businessState.businessImage == '' then
    businessState.businessImage = nil
  end
  if businessState.zoneIndex and not businessZoneIndex then
    setBusinessZone(businessState.zoneIndex)
    changed = true
  elseif not businessState.zoneIndex then
    local zoneIndex = math.random(#businessZones)
    setBusinessZone(zoneIndex)
    changed = true
  end
  if not businessState.businessId then
    selectBusinessForWar()
    if businessState.businessId then
      changed = true
    end
  end
  if changed then
    persistBusiness()
  end
  return changed
end

local function pickBusinessWinner()
  local topPoints = -1
  local candidates = {}
  for familyId, entry in pairs(businessFamilyPoints) do
    local points = entry.points or 0
    if points > topPoints then
      topPoints = points
      candidates = { { id = familyId, name = entry.name } }
    elseif points == topPoints and points > 0 then
      candidates[#candidates + 1] = { id = familyId, name = entry.name }
    end
  end
  if topPoints <= 0 or #candidates == 0 then
    return nil
  end
  return candidates[math.random(#candidates)]
end

local function finalizeBusinessWar()
  local winner = pickBusinessWinner()
  if winner then
    TriggerEvent('mk-verslas:assignControlledBusiness', winner.id, winner.name)
    local businessLabel = businessState.businessName or 'Business'
    TriggerClientEvent('esx:showNotification', -1, ('Business war ended! Winner: %s (%s)'):format(winner.name, businessLabel))
  end
  businessPlayers = {}
  businessPlayerFamily = {}
  businessFamilyPoints = {}
  broadcastBusinessPoints()
  businessState.businessId = nil
  businessState.businessName = nil
  businessState.businessImage = nil
  businessState.zoneIndex = nil
  businessState.locationTitle = nil
  businessState.locationImage = nil
end

local function spawnHarborPickup()
  harborPickupIndex = math.random(#harborPickupPoints)
  harborPickupActive = true
  TriggerClientEvent('mk-events:harborPickupSpawn', -1, harborPickupPoints[harborPickupIndex])
end

local function spawnBusinessPickup()
  local available = {}
  for i = 1, #businessPickupPoints do
    if not businessPickupActiveByIndex[i] then
      available[#available + 1] = i
    end
  end
  if #available == 0 then
    return
  end
  businessPickupIndex = available[math.random(#available)]
  businessPickupActiveByIndex[businessPickupIndex] = true
  businessPickupActive = true
  TriggerClientEvent('mk-events:businessPickupSpawn', -1, businessPickupPoints[businessPickupIndex], businessPickupIndex)
end

local function resetHarborPickupSchedule()
  harborPickupSchedule = {
    [19 * 60 + 30] = true,
    [HARBOR_ACTIVE_SECONDS - (14 * 60)] = true,
    [HARBOR_ACTIVE_SECONDS - (10 * 60)] = true,
    [HARBOR_ACTIVE_SECONDS - (5 * 60)] = true,
    [HARBOR_ACTIVE_SECONDS - (3 * 60)] = true,
    [14 * 60] = true,
    [10 * 60] = true,
    [5 * 60] = true,
    [3 * 60] = true
  }
end

local function clearHarborPickup()
  harborPickupActive = false
  harborPickupIndex = nil
  TriggerClientEvent('mk-events:harborPickupClear', -1)
end

local function clearBusinessPickup()
  businessPickupActive = false
  businessPickupIndex = nil
  businessPickupActiveByIndex = {}
  TriggerClientEvent('mk-events:businessPickupClear', -1)
end

local function resetBusinessBuckets()
  for playerId, bucket in pairs(businessOriginalBuckets) do
    SetPlayerRoutingBucket(playerId, bucket)
    businessOriginalBuckets[playerId] = nil
  end
end

local function setBusinessZone(index)
  local zone = businessZones[index]
  if not zone then
    return
  end
  local locationTitle = zone.title
  if businessLocationTitles and #businessLocationTitles > 0 then
    locationTitle = businessLocationTitles[math.random(#businessLocationTitles)]
  end
  businessZoneIndex = index
  businessState.zoneIndex = index
  businessState.locationTitle = locationTitle or 'Business War'
  businessState.locationImage = zone.image
  businessPickupPoints = zone.pickups
  TriggerClientEvent('mk-events:setBusinessZone', -1, {
    x = zone.center.x,
    y = zone.center.y,
    z = zone.center.z,
    h = zone.heading,
    radius = zone.radius,
    title = locationTitle,
    image = zone.image
  })
end

local printingMachineAvailable = true
local printingMachineSpawned = false
local printingMachineData = {
  placed = false,
  coords = vector3(-547.7795, -2894.5977, 2.9928),
  heading = 430.9987,
  familyId = nil,
  spawnCoords = vector3(253.3362, 227.3782, 105.2848),
  spawnHeading = 218.0104
}

local cayoPlayersInRadius = {}
local cayoPlayersInOutpost = {}
local cayoOriginalBuckets = {}
local cayoOriginalCoords = {}

math.randomseed(os.time())

local function addItem(items, name, count)
  for i = 1, #items do
    if items[i][1] == name then
      items[i][2] = items[i][2] + count
      return
    end
  end
  items[#items + 1] = { name, count }
end

local function itemExists(name)
  return exports.ox_inventory:Items(name) ~= nil
end

local function buildAirdropItems()
  local items = {}
  local gunOptions = {
    { name = 'WEAPON_PISTOL', chance = 50 },
    { name = 'WEAPON_REVOLVER', chance = 60 },
    { name = 'WEAPON_ASSAULTRIFLE', chance = 20 }
  }

  local gunCount = 0
  for i = 1, #gunOptions do
    local option = gunOptions[i]
    if itemExists(option.name) and math.random(100) <= option.chance then
      addItem(items, option.name, 1)
      gunCount = gunCount + 1
    end
  end

  local validGuns = {}
  for i = 1, #gunOptions do
    if itemExists(gunOptions[i].name) then
      validGuns[#validGuns + 1] = gunOptions[i]
    end
  end

  while gunCount < 5 and #validGuns > 0 do
    local option = gunOptions[math.random(#gunOptions)]
    if not itemExists(option.name) then
      option = validGuns[math.random(#validGuns)]
    end
    addItem(items, option.name, 1)
    gunCount = gunCount + 1
  end

  local ammoTotal = 0
  if itemExists('ammo-9') and math.random(100) <= 10 then
    addItem(items, 'ammo-9', 30)
    ammoTotal = ammoTotal + 30
  end
  if itemExists('ammo-45') and math.random(100) <= 50 then
    addItem(items, 'ammo-45', 30)
    ammoTotal = ammoTotal + 30
  end
  if ammoTotal < 30 and itemExists('ammo-45') then
    addItem(items, 'ammo-45', 30 - ammoTotal)
    ammoTotal = 30
  end
  if ammoTotal < 30 and itemExists('ammo-9') then
    addItem(items, 'ammo-9', 30 - ammoTotal)
  end

  return items
end

local function now()
  return os.time()
end

local function getBusinessSeconds()
  if businessState.active then
    return math.max(0, math.min(BUSINESS_ACTIVE_SECONDS, businessState.endTime - now()))
  end
  return math.max(0, businessState.nextTransition - now())
end

local function getPlayerFamily(source)
  local xPlayer = ESX.GetPlayerFromId(source)
  if not xPlayer then
    return nil, nil
  end
  local familyId = nil
  local familyName = nil
  pcall(function()
    local result = MySQL.query.await('SELECT family_id FROM mk_family_members WHERE identifier = ?', { xPlayer.identifier })
    if result and result[1] then
      familyId = result[1].family_id
    end
  end)
  if familyId then
    pcall(function()
      local result = MySQL.query.await('SELECT name FROM mk_families WHERE id = ?', { familyId })
      if result and result[1] then
        familyName = result[1].name
      end
    end)
  end
  return familyId, familyName
end

local RACER_STARTS = {
  { coords = vector3(1067.8728, 3038.9465, 41.4184), heading = 191.2151 },
  { coords = vector3(-469.4698, 2743.3191, 45.4267), heading = 130.9432 },
  { coords = vector3(-408.3218, 1182.3497, 325.5661), heading = 170.9043 }
}

local RACER_TARGETS = {
  { coords = vector3(-2571.0911, 2320.0269, 33.0600), heading = 275.8769 },
  { coords = vector3(-439.6101, 2755.1697, 45.5777), heading = 288.9403 },
  { coords = vector3(436.5718, 3579.1145, 33.2385), heading = 222.5647 },
  { coords = vector3(1167.2571, 2670.6445, 37.8684), heading = 183.7830 },
  { coords = vector3(2487.5000, 1456.4836, 35.8468), heading = 167.5507 },
  { coords = vector3(2563.6965, 435.9681, 108.4556), heading = 185.4547 }
}

local racerState = {
  active = false,
  nextTransition = 0,
  start = nil,
  target = nil
}

local revolverState = {
  active = false,
  phase = 'idle',
  joined = {},
  countdownEnd = 0,
  joinTimeoutEnd = 0,
  nextTransition = 0,
  buckets = {}
}

local function updateRevolverPhase()
  if revolverState.active then
    if revolverState.phase == 'waiting' then
      return revolverState.nextTransition
    end
    if revolverState.phase == 'countdown' then
      return revolverState.countdownEnd
    end
    if revolverState.phase == 'active' then
      return revolverState.countdownEnd
    end
  end
  return revolverState.nextTransition
end

local function persistRevolver()
  MySQL.update.await([[
    INSERT INTO mk_events_revolver_state (id, active, next_transition, join_timeout_end)
    VALUES (?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      active = VALUES(active),
      next_transition = VALUES(next_transition),
      join_timeout_end = VALUES(join_timeout_end)
  ]], {
    EVENT_KEY,
    revolverState.active and 1 or 0,
    revolverState.nextTransition,
    revolverState.joinTimeoutEnd
  })
end

local function countJoined()
  local count = 0
  for _ in pairs(revolverState.joined) do
    count = count + 1
  end
  return count
end

local function broadcastRevolver()
  local joinedCount = countJoined()
  local countdown = 0
  if revolverState.phase == 'countdown' then
    countdown = math.max(0, revolverState.countdownEnd - now())
  elseif revolverState.phase == 'waiting' then
    countdown = math.max(0, revolverState.nextTransition - now())
  end
  TriggerClientEvent('mk-events:revolverState', -1, {
    active = revolverState.active,
    phase = revolverState.phase,
    joined = joinedCount,
    needed = 2,
    countdown = countdown
  })
end

local function persistRacer()
  MySQL.update.await([[
    INSERT INTO mk_events_racer_state (id, active, next_transition, start_x, start_y, start_z, start_h)
    VALUES (?, ?, ?, ?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      active = VALUES(active),
      next_transition = VALUES(next_transition),
      start_x = VALUES(start_x),
      start_y = VALUES(start_y),
      start_z = VALUES(start_z),
      start_h = VALUES(start_h)
  ]], {
    EVENT_KEY,
    racerState.active and 1 or 0,
    racerState.nextTransition,
    racerState.start and racerState.start.coords.x or nil,
    racerState.start and racerState.start.coords.y or nil,
    racerState.start and racerState.start.coords.z or nil,
    racerState.start and racerState.start.heading or nil
  })
end

local function broadcastRacerState()
  TriggerClientEvent('mk-events:racerState', -1, {
    active = racerState.active,
    seconds = math.max(0, racerState.nextTransition - now()),
    start = racerState.start
  })
end

local RACER_LOCATIONS = {
  { coords = vector3(-2571.0911, 2320.0269, 33.0600), heading = 275.8769 },
  { coords = vector3(-439.6101, 2755.1697, 45.5777), heading = 288.9403 },
  { coords = vector3(436.5718, 3579.1145, 33.2385), heading = 222.5647 },
  { coords = vector3(1167.2571, 2670.6445, 37.8684), heading = 183.7830 },
  { coords = vector3(2487.5000, 1456.4836, 35.8468), heading = 167.5507 },
  { coords = vector3(2563.6965, 435.9681, 108.4556), heading = 185.4547 }
}

local racerActive = false
local racerTarget = nil

local function persist()
  MySQL.update.await([[
    INSERT INTO mk_events_state (id, state, next_transition)
    VALUES (?, ?, ?)
    ON DUPLICATE KEY UPDATE
      state = VALUES(state),
      next_transition = VALUES(next_transition)
  ]], { EVENT_KEY, state.active and 'active' or 'cooldown', state.nextTransition })
end

local function persistMoney()
  MySQL.update.await([[
    INSERT INTO mk_events_money_state (id, active, next_transition)
    VALUES (?, ?, ?)
    ON DUPLICATE KEY UPDATE
      active = VALUES(active),
      next_transition = VALUES(next_transition)
  ]], { EVENT_KEY, moneyState.active and 1 or 0, moneyState.nextTransition })
end

local function persistCayo()
  MySQL.update.await([[
    INSERT INTO mk_events_cayo_state (id, active, next_transition, capture_end)
    VALUES (?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      active = VALUES(active),
      next_transition = VALUES(next_transition),
      capture_end = VALUES(capture_end)
  ]], { EVENT_KEY, cayoState.active and 1 or 0, cayoState.nextTransition, cayoCaptureEnd })
end

local function persistHarbor()
  MySQL.update.await([[
    INSERT INTO mk_events_harbor_state (id, active, next_transition, capture_end)
    VALUES (?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      active = VALUES(active),
      next_transition = VALUES(next_transition),
      capture_end = VALUES(capture_end)
  ]], { EVENT_KEY, harborState.active and 1 or 0, harborState.nextTransition, harborCaptureEnd })
end

local function persistBusiness()
  MySQL.update.await([[
    INSERT INTO mk_events_business_state (id, active, next_transition, end_time, start_time, business_id, business_name, business_image, zone_index)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE
      active = VALUES(active),
      next_transition = VALUES(next_transition),
      end_time = VALUES(end_time),
      start_time = VALUES(start_time),
      business_id = VALUES(business_id),
      business_name = VALUES(business_name),
      business_image = VALUES(business_image),
      zone_index = VALUES(zone_index)
  ]], {
    EVENT_KEY,
    businessState.active and 1 or 0,
    businessState.nextTransition,
    businessState.endTime,
    businessState.startTime,
    businessState.businessId,
    businessState.businessName,
    businessState.businessImage,
    businessState.zoneIndex
  })
end

local function broadcastCayoCapture()
  if cayoCaptureEnd > 0 then
    TriggerClientEvent('mk-events:cayoCaptureTimer', -1, math.max(0, cayoCaptureEnd - now()))
  end
end

local function broadcastState()
  if not businessState.businessId or not businessState.zoneIndex then
    ensureBusinessSelection()
  end
  TriggerClientEvent('mk-events:state', -1, {
    active = state.active,
    seconds = math.max(0, state.nextTransition - now()),
    phase = state.active and 'active' or 'countdown',
    harbor = {
      title = 'Harbor attack',
      active = harborState.active,
      seconds = harborState.active and 0 or math.max(0, harborState.nextTransition - now()),
      captureSeconds = harborCaptureEnd > 0 and math.max(0, harborCaptureEnd - now()) or 0
    },
    cayo = {
      title = 'Seizure of outposts on Cayo Perico',
      active = cayoState.active,
      seconds = cayoState.active and 0 or math.max(0, cayoState.nextTransition - now()),
      captureSeconds = cayoCaptureEnd > 0 and math.max(0, cayoCaptureEnd - now()) or 0
    },
    money = {
      title = 'Capture of the money printing machine',
      active = moneyState.active,
      seconds = moneyState.active and 0 or math.max(0, moneyState.nextTransition - now())
    },
    business = {
      title = 'War for business',
      active = businessState.active,
      seconds = getBusinessSeconds(),
      businessId = businessState.businessId or businessState.businessName,
      businessName = businessState.businessName,
      businessImage = businessState.businessImage,
      locationTitle = businessState.locationTitle,
      locationImage = businessState.locationImage,
      zoneIndex = businessState.zoneIndex
    },
    racer = {
      active = racerState.active,
      seconds = math.max(0, racerState.nextTransition - now()),
      start = racerState.start
    }
  })
end

local function advanceState()
  local current = now()
  if state.active then
    state.active = false
    state.nextTransition = current + COUNTDOWN_SECONDS
  else
    state.active = true
    state.nextTransition = current + ACTIVE_WINDOW_SECONDS
  end
  persist()
  broadcastState()
  if state.active then
    TriggerClientEvent('mk-events:startAirdrop', -1)
  end
end

local function catchUp()
  local current = now()
  while current >= state.nextTransition do
    if state.active then
      state.active = false
      state.nextTransition = state.nextTransition + COUNTDOWN_SECONDS
    else
      state.active = true
      state.nextTransition = state.nextTransition + ACTIVE_WINDOW_SECONDS
    end
  end
  persist()
end

MySQL.ready(function()
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_state (
      id INT NOT NULL,
      state VARCHAR(16) NOT NULL,
      next_transition BIGINT NOT NULL,
      PRIMARY KEY (id)
    )
  ]])
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_harbor_state (
      id INT NOT NULL,
      active TINYINT NOT NULL,
      next_transition BIGINT NOT NULL,
      capture_end BIGINT NOT NULL,
      PRIMARY KEY (id)
    )
  ]])
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_harbor_state ADD COLUMN capture_end BIGINT NOT NULL DEFAULT 0')
  end)
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_cayo_state (
      id INT NOT NULL,
      active TINYINT NOT NULL,
      next_transition BIGINT NOT NULL,
      capture_end BIGINT NOT NULL,
      PRIMARY KEY (id)
    )
  ]])
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_cayo_state ADD COLUMN capture_end BIGINT NOT NULL DEFAULT 0')
  end)
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_money_state (
      id INT NOT NULL,
      active TINYINT NOT NULL,
      next_transition BIGINT NOT NULL,
      PRIMARY KEY (id)
    )
  ]])
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_racer_state (
      id INT NOT NULL,
      active TINYINT NOT NULL,
      next_transition BIGINT NOT NULL,
      start_x DOUBLE NULL,
      start_y DOUBLE NULL,
      start_z DOUBLE NULL,
      start_h DOUBLE NULL,
      PRIMARY KEY (id)
    )
  ]])
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_revolver_state (
      id INT NOT NULL,
      active TINYINT NOT NULL,
      next_transition BIGINT NOT NULL,
      join_timeout_end BIGINT NOT NULL,
      PRIMARY KEY (id)
    )
  ]])
  MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS mk_events_business_state (
      id INT NOT NULL,
      active TINYINT NOT NULL,
      next_transition BIGINT NOT NULL,
      end_time BIGINT NOT NULL,
      start_time BIGINT NOT NULL DEFAULT 0,
      business_id VARCHAR(50) NULL,
      business_name VARCHAR(100) NULL,
      business_image VARCHAR(200) NULL,
      zone_index INT NULL,
      PRIMARY KEY (id)
    )
  ]])
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_business_state ADD COLUMN business_id VARCHAR(50) NULL')
  end)
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_business_state ADD COLUMN business_name VARCHAR(100) NULL')
  end)
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_business_state ADD COLUMN business_image VARCHAR(200) NULL')
  end)
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_business_state ADD COLUMN zone_index INT NULL')
  end)
  pcall(function()
    MySQL.query.await('ALTER TABLE mk_events_business_state ADD COLUMN start_time BIGINT NOT NULL DEFAULT 0')
  end)

  CreateThread(function()
    local cayoRow = MySQL.single.await('SELECT active, next_transition, capture_end FROM mk_events_cayo_state WHERE id = ?', { EVENT_KEY })
    local current = now()
    if cayoRow then
      cayoState.active = cayoRow.active == 1
      cayoState.nextTransition = tonumber(cayoRow.next_transition) or (current + CAYO_START_DELAY)
      cayoCaptureEnd = tonumber(cayoRow.capture_end) or 0
    else
      cayoState.active = false
      cayoState.nextTransition = current + CAYO_START_DELAY
      cayoCaptureEnd = 0
      persistCayo()
    end

    local harborRow = MySQL.single.await('SELECT active, next_transition, capture_end FROM mk_events_harbor_state WHERE id = ?', { EVENT_KEY })
    if harborRow then
      harborState.active = harborRow.active == 1
      harborState.nextTransition = tonumber(harborRow.next_transition) or (current + HARBOR_COOLDOWN_SECONDS)
      harborCaptureEnd = tonumber(harborRow.capture_end) or 0
    else
      harborState.active = false
      harborState.nextTransition = current + HARBOR_COOLDOWN_SECONDS
      harborCaptureEnd = 0
      persistHarbor()
    end

    local moneyRow = MySQL.single.await('SELECT active, next_transition FROM mk_events_money_state WHERE id = ?', { EVENT_KEY })
    current = now()
    if moneyRow then
      moneyState.active = moneyRow.active == 1
      moneyState.nextTransition = tonumber(moneyRow.next_transition) or (current + MONEY_COUNTDOWN_SECONDS)
    else
      moneyState.active = false
      moneyState.nextTransition = current + MONEY_COUNTDOWN_SECONDS
      persistMoney()
    end
    if moneyState.active then
      TriggerClientEvent('mk-events:spawnPrintingMachine', -1, printingMachineData.spawnCoords.x, printingMachineData.spawnCoords.y, printingMachineData.spawnCoords.z, printingMachineData.spawnHeading)
      printingMachineSpawned = true
    end

    local businessRow = MySQL.single.await('SELECT active, next_transition, end_time, start_time, business_id, business_name, business_image, zone_index FROM mk_events_business_state WHERE id = ?', { EVENT_KEY })
    current = now()
    if businessRow then
      businessState.active = businessRow.active == 1
      businessState.nextTransition = tonumber(businessRow.next_transition) or (current + BUSINESS_COUNTDOWN_SECONDS)
      businessState.endTime = tonumber(businessRow.end_time) or 0
      businessState.startTime = tonumber(businessRow.start_time) or 0
      businessState.businessId = businessRow.business_id
      businessState.businessName = businessRow.business_name
      businessState.businessImage = businessRow.business_image
      if businessState.businessId == '' then
        businessState.businessId = nil
      end
      if businessState.businessName == '' then
        businessState.businessName = nil
      end
      if businessState.businessImage == '' then
        businessState.businessImage = nil
      end
      businessState.zoneIndex = tonumber(businessRow.zone_index) or nil
      if businessState.zoneIndex then
        local zone = businessZones[businessState.zoneIndex]
        if zone then
          businessState.locationTitle = zone.title or 'Business War'
          businessState.locationImage = zone.image
          businessPickupPoints = zone.pickups
          businessZoneIndex = businessState.zoneIndex
        end
      end
      if businessState.active and not businessState.businessId then
        selectBusinessForWar()
        persistBusiness()
      end
      local businessChanged = false
      if businessState.active and businessState.startTime == 0 then
        businessState.startTime = current
        businessState.endTime = current + BUSINESS_ACTIVE_SECONDS
        businessChanged = true
      elseif businessState.active and businessState.endTime < (businessState.startTime + BUSINESS_ACTIVE_SECONDS) then
        businessState.endTime = businessState.startTime + BUSINESS_ACTIVE_SECONDS
        businessChanged = true
      end
      if businessState.active and businessState.endTime > 0 and current >= businessState.endTime then
        businessState.active = false
        businessState.endTime = 0
        businessState.startTime = 0
        businessState.nextTransition = current + BUSINESS_COUNTDOWN_SECONDS
        businessChanged = true
      elseif businessState.active and businessState.endTime == 0 then
        businessState.endTime = current + BUSINESS_ACTIVE_SECONDS
        businessState.startTime = current
        businessChanged = true
      end
      if businessChanged then
        persistBusiness()
      end
    else
      businessState.active = false
      businessState.nextTransition = current + BUSINESS_COUNTDOWN_SECONDS
      businessState.endTime = 0
      businessState.businessId = nil
      businessState.businessName = nil
      businessState.businessImage = nil
      businessState.zoneIndex = nil
      persistBusiness()
    end

    local row = MySQL.single.await('SELECT active, next_transition, join_timeout_end FROM mk_events_revolver_state WHERE id = ?', { EVENT_KEY })
    local currentTime = now()
    if row then
      revolverState.active = row.active == 1
      revolverState.nextTransition = tonumber(row.next_transition) or (currentTime + 2700)
      revolverState.joinTimeoutEnd = tonumber(row.join_timeout_end) or 0
    else
      revolverState.active = false
      revolverState.nextTransition = currentTime + 2700
      revolverState.joinTimeoutEnd = 0
      persistRevolver()
    end
    revolverState.phase = revolverState.active and 'waiting' or 'idle'
    revolverState.countdownEnd = 0
    while true do
      Wait(1000)
      local currentTime = now()
      if not revolverState.active and currentTime >= revolverState.nextTransition then
        revolverState.active = true
        revolverState.phase = 'waiting'
        revolverState.joined = {}
        revolverState.countdownEnd = 0
        revolverState.joinTimeoutEnd = 0
        persistRevolver()
        broadcastRevolver()
      end
      if revolverState.active and revolverState.phase == 'waiting' and revolverState.joinTimeoutEnd > 0 and currentTime >= revolverState.joinTimeoutEnd then
        revolverState.active = false
        revolverState.phase = 'idle'
        revolverState.joined = {}
        revolverState.countdownEnd = 0
        revolverState.joinTimeoutEnd = 0
        revolverState.nextTransition = currentTime + 2700
        persistRevolver()
        broadcastRevolver()
      end
    end
  end)

  local row = MySQL.single.await('SELECT state, next_transition FROM mk_events_state WHERE id = ?', { EVENT_KEY })
  local current = now()
  if row then
    state.active = row.state == 'active'
    state.nextTransition = tonumber(row.next_transition) or (current + COUNTDOWN_SECONDS)
    catchUp()
  else
    state.active = false
    state.nextTransition = current + COUNTDOWN_SECONDS
    persist()
  end
  if businessState.active and businessState.endTime == 0 then
    businessState.endTime = current + BUSINESS_ACTIVE_SECONDS
    persistBusiness()
  end

  CreateThread(function()
    while true do
      Wait(1000)
      if cayoState.active and now() >= cayoState.nextTransition then
        cayoState.active = false
        cayoState.nextTransition = now() + CAYO_COOLDOWN_SECONDS
        cayoCaptureEnd = 0
        persistCayo()
        TriggerClientEvent('mk-events:cayoEnded', -1)
        broadcastState()
      elseif not cayoState.active and now() >= cayoState.nextTransition then
        cayoState.active = true
        cayoState.nextTransition = now() + CAYO_EVENT_DURATION
        cayoCaptureEnd = now() + 1800
        persistCayo()
        broadcastCayoCapture()
        broadcastState()
      end
      if harborState.nextTransition > 0 then
        if harborState.active and now() >= harborState.nextTransition then
          harborState.active = false
          harborState.nextTransition = now() + HARBOR_COOLDOWN_SECONDS
          harborFamilyCounts = {}
          harborPlayerFamily = {}
          harborCaptureEnd = 0
          resetHarborPickupSchedule()
          clearHarborPickup()
          persistHarbor()
          broadcastState()
        elseif not harborState.active and now() >= harborState.nextTransition then
          harborState.active = true
          harborState.nextTransition = now() + HARBOR_ACTIVE_SECONDS
          harborCaptureEnd = now() + HARBOR_ACTIVE_SECONDS
          resetHarborPickupSchedule()
          persistHarbor()
          broadcastState()
        end
      end
      if not moneyState.active and now() >= moneyState.nextTransition then
        moneyState.active = true
        moneyState.nextTransition = 0
        printingMachineAvailable = true
        TriggerClientEvent('mk-events:spawnPrintingMachine', -1, printingMachineData.spawnCoords.x, printingMachineData.spawnCoords.y, printingMachineData.spawnCoords.z, printingMachineData.spawnHeading)
        printingMachineSpawned = true
        persistMoney()
        broadcastState()
      end
      if not businessState.active and businessState.nextTransition > 0 and now() < businessState.nextTransition then
        local changed = false
        if not businessState.zoneIndex then
          local zoneIndex = math.random(#businessZones)
          setBusinessZone(zoneIndex)
          changed = true
        end
        if not businessState.businessId then
          selectBusinessForWar()
          if businessState.businessId then
            changed = true
          end
        end
        if changed then
          persistBusiness()
          broadcastState()
        end
      end
      if businessState.active and not businessState.zoneIndex then
        local zoneIndex = math.random(#businessZones)
        setBusinessZone(zoneIndex)
        persistBusiness()
        broadcastState()
      end
      if businessState.active and not businessState.businessId then
        selectBusinessForWar()
        if businessState.businessId then
          persistBusiness()
          broadcastState()
        end
      end
      if businessState.active and businessState.endTime == 0 then
        businessState.startTime = now()
        businessState.endTime = businessState.startTime + BUSINESS_ACTIVE_SECONDS
        persistBusiness()
        broadcastState()
      end
      if businessState.active and businessState.startTime > 0 and businessState.endTime < (businessState.startTime + BUSINESS_ACTIVE_SECONDS) then
        businessState.endTime = businessState.startTime + BUSINESS_ACTIVE_SECONDS
        persistBusiness()
        broadcastState()
      end
      if businessState.active and businessState.endTime > 0 and now() >= businessState.endTime then
        businessState.active = false
        businessState.endTime = 0
        businessState.startTime = 0
        businessState.nextTransition = now() + BUSINESS_COUNTDOWN_SECONDS
        finalizeBusinessWar()
        resetBusinessBuckets()
        TriggerClientEvent('mk-events:businessEnded', -1)
        clearBusinessPickup()
        persistBusiness()
        broadcastState()
      elseif not businessState.active and now() >= businessState.nextTransition then
        businessState.nextTransition = now() + BUSINESS_COUNTDOWN_SECONDS
        persistBusiness()
        broadcastState()
      end
      if now() >= state.nextTransition then
        advanceState()
      end
    end
  end)

  CreateThread(function()
    while true do
      Wait(10000)
      if businessState.active then
        local changed = false
        for playerId in pairs(businessPlayers) do
          if GetPlayerName(playerId) then
            local familyId = businessPlayerFamily[playerId]
            local familyEntry = familyId and businessFamilyPoints[familyId]
            if familyEntry then
              addBusinessPoints(familyId, familyEntry.name, 50)
              changed = true
            end
          else
            businessPlayers[playerId] = nil
            businessPlayerFamily[playerId] = nil
          end
        end
        if changed then
          broadcastBusinessPoints()
        end
      end
    end
  end)

  CreateThread(function()
    while true do
      Wait(180000)
      if businessState.active then
        spawnBusinessPickup()
      end
    end
  end)
end)

MySQL.ready(function()
  CreateThread(function()
    local row = MySQL.single.await('SELECT active, next_transition, start_x, start_y, start_z, start_h FROM mk_events_racer_state WHERE id = ?', { EVENT_KEY })
    local current = now()
    if row then
      racerState.active = row.active == 1
      racerState.nextTransition = tonumber(row.next_transition) or (current + 1200)
      if row.start_x and row.start_y and row.start_z and row.start_h then
        racerState.start = { coords = vector3(row.start_x, row.start_y, row.start_z), heading = row.start_h }
      end
    else
      racerState.active = false
      racerState.nextTransition = current + 1200
      persistRacer()
    end
    while true do
      Wait(1000)
      if not racerState.active and now() >= racerState.nextTransition then
        racerState.active = true
        racerState.start = RACER_STARTS[math.random(#RACER_STARTS)]
        racerState.target = nil
        persistRacer()
        broadcastRacerState()
        broadcastState()
      end
    end
  end)
end)

RegisterNetEvent('mk-events:requestState', function()
  local src = source
  local businessChanged = false
  if not businessState.businessId or not businessState.zoneIndex then
    businessChanged = ensureBusinessSelection()
  end
  if (businessState.active or businessChanged) and businessZoneIndex then
    local zone = businessZones[businessZoneIndex]
    if zone then
      TriggerClientEvent('mk-events:setBusinessZone', src, {
        x = zone.center.x,
        y = zone.center.y,
        z = zone.center.z,
        h = zone.heading,
        radius = zone.radius,
        title = zone.title,
        image = zone.image
      })
    end
  end
  TriggerClientEvent('mk-events:state', src, {
    active = state.active,
    seconds = math.max(0, state.nextTransition - now()),
    phase = state.active and 'active' or 'countdown',
    harbor = {
      title = 'Harbor attack',
      active = harborState.active,
      seconds = harborState.active and 0 or math.max(0, harborState.nextTransition - now()),
      captureSeconds = harborCaptureEnd > 0 and math.max(0, harborCaptureEnd - now()) or 0
    },
    cayo = {
      title = 'Seizure of outposts on Cayo Perico',
      active = cayoState.active,
      seconds = cayoState.active and 0 or math.max(0, cayoState.nextTransition - now()),
      captureSeconds = cayoCaptureEnd > 0 and math.max(0, cayoCaptureEnd - now()) or 0
    },
    money = {
      title = 'Capture of the money printing machine',
      active = moneyState.active,
      seconds = moneyState.active and 0 or math.max(0, moneyState.nextTransition - now())
    },
    business = {
      title = 'War for business',
      active = businessState.active,
      seconds = getBusinessSeconds(),
      businessId = businessState.businessId or businessState.businessName,
      businessName = businessState.businessName,
      businessImage = businessState.businessImage,
      locationTitle = businessState.locationTitle,
      locationImage = businessState.locationImage,
      zoneIndex = businessState.zoneIndex
    },
    racer = {
      active = racerState.active,
      seconds = math.max(0, racerState.nextTransition - now()),
      start = racerState.start
    },
    revolver = {
      active = revolverState.active,
      seconds = math.max(0, revolverState.nextTransition - now())
    }
  })
end)

AddEventHandler('playerJoining', function()
  local src = source
  local businessChanged = false
  if not businessState.businessId or not businessState.zoneIndex then
    businessChanged = ensureBusinessSelection()
  end
  if (businessState.active or businessChanged) and businessZoneIndex then
    local zone = businessZones[businessZoneIndex]
    if zone then
      TriggerClientEvent('mk-events:setBusinessZone', src, {
        x = zone.center.x,
        y = zone.center.y,
        z = zone.center.z,
        h = zone.heading,
        radius = zone.radius,
        title = zone.title,
        image = zone.image
      })
    end
  end
  TriggerClientEvent('mk-events:state', src, {
    active = state.active,
    seconds = math.max(0, state.nextTransition - now()),
    phase = state.active and 'active' or 'countdown',
    harbor = {
      title = 'Harbor attack',
      active = harborState.active,
      seconds = harborState.active and 0 or math.max(0, harborState.nextTransition - now()),
      captureSeconds = harborCaptureEnd > 0 and math.max(0, harborCaptureEnd - now()) or 0
    },
    cayo = {
      title = 'Seizure of outposts on Cayo Perico',
      active = cayoState.active,
      seconds = cayoState.active and 0 or math.max(0, cayoState.nextTransition - now()),
      captureSeconds = cayoCaptureEnd > 0 and math.max(0, cayoCaptureEnd - now()) or 0
    },
    money = {
      title = 'Capture of the money printing machine',
      active = moneyState.active,
      seconds = moneyState.active and 0 or math.max(0, moneyState.nextTransition - now())
    },
    business = {
      title = 'War for business',
      active = businessState.active,
      seconds = getBusinessSeconds(),
      businessId = businessState.businessId or businessState.businessName,
      businessName = businessState.businessName,
      businessImage = businessState.businessImage,
      locationTitle = businessState.locationTitle,
      locationImage = businessState.locationImage,
      zoneIndex = businessState.zoneIndex
    },
    racer = {
      active = racerState.active,
      seconds = math.max(0, racerState.nextTransition - now()),
      start = racerState.start
    },
    revolver = {
      active = revolverState.active,
      seconds = math.max(0, revolverState.nextTransition - now())
    }
  })
  TriggerClientEvent('mk-events:racerState', src, {
    active = racerState.active,
    seconds = math.max(0, racerState.nextTransition - now()),
    start = racerState.start
  })
  if racerState.target then
    TriggerClientEvent('mk-events:racerTarget', src, racerState.target)
  end
end)

AddEventHandler('playerDropped', function()
  local src = source
  businessPlayers[src] = nil
  businessPlayerFamily[src] = nil
  businessPlayerEntered[src] = nil
end)

RegisterNetEvent('mk-events:createAirdrop', function()
  local src = source
  local items = buildAirdropItems()
  local stashId = exports.ox_inventory:CreateTemporaryStash({
    label = 'Airdrop',
    slots = 30,
    maxWeight = 50000,
    items = items
  })
  TriggerClientEvent('mk-events:airdropCreated', src, stashId)
end)

RegisterNetEvent('mk-events:airdropSound', function(coords)
  TriggerClientEvent('mk-events:airdropSound', -1, coords)
end)

RegisterNetEvent('mk-events:toggleBusiness', function()
  businessState.active = not businessState.active
  if businessState.active then
    local zoneIndex = math.random(#businessZones)
    setBusinessZone(zoneIndex)
    selectBusinessForWar()
    businessState.startTime = now()
    businessState.endTime = businessState.startTime + BUSINESS_ACTIVE_SECONDS
    businessState.nextTransition = 0
    businessPlayers = {}
    businessPlayerEntered = {}
    businessPlayerFamily = {}
    businessFamilyPoints = {}
    businessPickupActiveByIndex = {}
    broadcastBusinessPoints()
    persistBusiness()
  else
    businessState.endTime = 0
    businessState.startTime = 0
    businessState.nextTransition = now() + BUSINESS_COUNTDOWN_SECONDS
    businessPickupActiveByIndex = {}
    finalizeBusinessWar()
    resetBusinessBuckets()
    TriggerClientEvent('mk-events:businessEnded', -1)
    clearBusinessPickup()
    persistBusiness()
  end
  broadcastState()
end)

RegisterNetEvent('mk-events:startRacer', function()
  local src = source
  if not racerState.active then
    return
  end
  if not racerState.target then
    racerState.target = RACER_TARGETS[math.random(#RACER_TARGETS)]
    TriggerClientEvent('mk-events:racerTarget', -1, racerState.target)
  else
    TriggerClientEvent('mk-events:racerTarget', src, racerState.target)
  end
end)

RegisterNetEvent('mk-events:requestRacerTarget', function()
  local src = source
  if racerState.active and racerState.target then
    TriggerClientEvent('mk-events:racerTarget', src, racerState.target)
  end
end)

RegisterNetEvent('mk-events:finishRacer', function()
  local src = source
  if not racerState.active then
    return
  end
  racerState.active = false
  racerState.target = nil
  racerState.start = nil
  racerState.nextTransition = now() + 1200
  persistRacer()
  local xPlayer = ESX.GetPlayerFromId(src)
  if xPlayer then
    xPlayer.addMoney(20000)
  end
  TriggerClientEvent('esx:showNotification', -1, 'The Mad Racer got the fire off him!', 'info', 5000)
  TriggerClientEvent('mk-events:racerStop', -1)
  broadcastRacerState()
  broadcastState()
end)

RegisterNetEvent('mk-events:cayoJoin', function(coords)
  local src = source
  if not cayoState.active then
    return
  end
  cayoOriginalBuckets[src] = GetPlayerRoutingBucket(src)
  cayoOriginalCoords[src] = coords
  SetPlayerRoutingBucket(src, CAYO_BUCKET)
  TriggerClientEvent('mk-events:cayoJoined', src)
end)

RegisterNetEvent('mk-events:cayoLeave', function()
  local src = source
  if cayoOriginalBuckets[src] ~= nil then
    SetPlayerRoutingBucket(src, cayoOriginalBuckets[src])
    cayoOriginalBuckets[src] = nil
  end
  TriggerClientEvent('mk-events:cayoReturn', src, cayoOriginalCoords[src])
  cayoOriginalCoords[src] = nil
end)

RegisterNetEvent('mk-events:cayoPlayerDied', function()
  local src = source
  if cayoOriginalBuckets[src] ~= nil then
    SetPlayerRoutingBucket(src, cayoOriginalBuckets[src])
    cayoOriginalBuckets[src] = nil
  end
  TriggerClientEvent('mk-events:cayoRespawn', src, cayoOriginalCoords[src])
  cayoOriginalCoords[src] = nil
end)

RegisterNetEvent('mk-events:cayoPlayerEnteredRadius', function()
  local src = source
  cayoPlayersInRadius[src] = true
end)

RegisterNetEvent('mk-events:cayoPlayerLeftRadius', function()
  local src = source
  cayoPlayersInRadius[src] = nil
end)

RegisterNetEvent('mk-events:cayoOutpostEnter', function()
  local src = source
  cayoPlayersInOutpost[src] = true
end)

RegisterNetEvent('mk-events:cayoOutpostLeave', function()
  local src = source
  cayoPlayersInOutpost[src] = nil
end)

CreateThread(function()
  while true do
    Wait(1000)
    if cayoState.active then
      local remaining = math.max(0, cayoState.nextTransition - now())
      TriggerClientEvent('mk-events:updateCayoTimer', -1, remaining)
      if cayoCaptureEnd > 0 and now() >= cayoCaptureEnd then
        for playerId in pairs(cayoPlayersInOutpost) do
          local xPlayer = ESX.GetPlayerFromId(playerId)
          if xPlayer then
            local amount = math.random(1, 3)
            xPlayer.addInventoryItem('water', amount)
            TriggerClientEvent('esx:showNotification', playerId, ('Outpost captured! You received %sx water.'):format(amount))
          end
          if cayoOriginalBuckets[playerId] ~= nil then
            SetPlayerRoutingBucket(playerId, cayoOriginalBuckets[playerId])
            cayoOriginalBuckets[playerId] = nil
          end
          TriggerClientEvent('mk-events:cayoReturn', playerId, cayoOriginalCoords[playerId])
          cayoOriginalCoords[playerId] = nil
        end
        cayoPlayersInOutpost = {}
        cayoPlayersInRadius = {}
        cayoState.active = false
        cayoCaptureEnd = 0
        cayoState.nextTransition = now() + CAYO_COOLDOWN_SECONDS
        persistCayo()
        TriggerClientEvent('mk-events:cayoEnded', -1)
        broadcastState()
      else
        broadcastCayoCapture()
      end
    end
    if harborState.active then
      broadcastHarborCounts()
      local remaining = math.max(0, harborCaptureEnd - now())
      if harborPickupSchedule[remaining] then
        harborPickupSchedule[remaining] = nil
        spawnHarborPickup()
      end
      if remaining <= 0 then
        for playerId in pairs(harborOriginalBuckets) do
          TriggerClientEvent('mk-events:harborForceReturn', playerId)
          SetPlayerRoutingBucket(playerId, harborOriginalBuckets[playerId])
        end
        harborOriginalBuckets = {}
        harborFamilyCounts = {}
        harborPlayerFamily = {}
        harborCaptureEnd = 0
        harborState.active = false
        harborState.nextTransition = now() + HARBOR_COOLDOWN_SECONDS
        resetHarborPickupSchedule()
        clearHarborPickup()
        persistHarbor()
        broadcastState()
      end
    end
  end
end)

CreateThread(function()
  while true do
    Wait(40000)
    if harborState.active then
      spawnHarborPickup()
    end
  end
end)

RegisterCommand('moneyprint', function()
  moneyState.active = true
  moneyState.nextTransition = 0
  printingMachineAvailable = true
  TriggerClientEvent('mk-events:spawnPrintingMachine', -1, printingMachineData.spawnCoords.x, printingMachineData.spawnCoords.y, printingMachineData.spawnCoords.z, printingMachineData.spawnHeading)
  printingMachineSpawned = true
  persistMoney()
  broadcastState()
end, false)

RegisterNetEvent('mk-events:harbor', function()
  harborState.active = true
  harborState.nextTransition = now() + HARBOR_ACTIVE_SECONDS
  harborCaptureEnd = now() + HARBOR_ACTIVE_SECONDS
  resetHarborPickupSchedule()
  persistHarbor()
  broadcastState()
end)

RegisterNetEvent('mk-events:harborPickupClaim', function()
  local src = source
  if not harborState.active or not harborPickupActive or not harborPickupIndex then
    return
  end
  if GetPlayerRoutingBucket(src) ~= 9300 then
    return
  end
  local familyId = harborPlayerFamily[src]
  if not familyId then
    return
  end
  MySQL.update('UPDATE mk_families SET balance = balance + ? WHERE id = ?', { 50000, familyId })
  TriggerClientEvent('esx:showNotification', src, 'Harbor pickup claimed! +$50,000 to family balance.')
  clearHarborPickup()
end)

RegisterNetEvent('mk-events:businessPickupClaim', function(index)
  local src = source
  if not businessState.active or not businessPickupActive or not businessPickupIndex then
    return
  end
  if type(index) ~= 'number' or index < 1 or index > #businessPickupPoints then
    return
  end
  if not businessPickupActiveByIndex[index] then
    return
  end
  if not businessPlayers[src] then
    return
  end
  local familyId = businessPlayerFamily[src]
  if not familyId then
    return
  end
  local familyName = businessFamilyPoints[familyId] and businessFamilyPoints[familyId].name or nil
  if not familyName then
    local id, name = getPlayerFamily(src)
    if id ~= familyId then
      return
    end
    familyName = name
  end
  addBusinessPoints(familyId, familyName, 500)
  broadcastBusinessPoints()
  TriggerClientEvent('esx:showNotification', src, 'Business pickup claimed! +500 points to family.')
  businessPickupActiveByIndex[index] = nil
  businessPickupActive = next(businessPickupActiveByIndex) ~= nil
  TriggerClientEvent('mk-events:businessPickupClear', -1, index)
end)

RegisterNetEvent('mk-events:harborEnter', function()
  local src = source
  if harborOriginalBuckets[src] == nil then
    harborOriginalBuckets[src] = GetPlayerRoutingBucket(src)
  end
  SetPlayerRoutingBucket(src, 9300)
  if harborPlayerFamily[src] then
    return
  end
  local xPlayer = ESX.GetPlayerFromId(src)
  if xPlayer then
    local familyId = nil
    local familyName = nil
    pcall(function()
      local result = MySQL.query.await('SELECT family_id FROM mk_family_members WHERE identifier = ?', { xPlayer.identifier })
      if result and result[1] then
        familyId = result[1].family_id
      end
    end)
    if familyId then
      pcall(function()
        local result = MySQL.query.await('SELECT name FROM mk_families WHERE id = ?', { familyId })
        if result and result[1] then
          familyName = result[1].name
        end
      end)
    end
    if familyId and familyName then
      harborPlayerFamily[src] = familyId
      harborFamilyCounts[familyId] = harborFamilyCounts[familyId] or { name = familyName, count = 0 }
      harborFamilyCounts[familyId].count = harborFamilyCounts[familyId].count + 1
      broadcastHarborCounts()
    end
  end
end)

RegisterNetEvent('mk-events:harborLeave', function()
  local src = source
  if harborOriginalBuckets[src] ~= nil then
    SetPlayerRoutingBucket(src, harborOriginalBuckets[src])
    harborOriginalBuckets[src] = nil
  end
  local familyId = harborPlayerFamily[src]
  if familyId and harborFamilyCounts[familyId] then
    harborFamilyCounts[familyId].count = math.max(0, harborFamilyCounts[familyId].count - 1)
    if harborFamilyCounts[familyId].count == 0 then
      harborFamilyCounts[familyId] = nil
    end
    broadcastHarborCounts()
  end
  harborPlayerFamily[src] = nil
end)

RegisterNetEvent('mk-events:businessEnterRequest', function()
  local src = source
  if not businessState.active or businessPlayerEntered[src] then
    TriggerClientEvent('mk-events:businessEnterResult', src, false)
    return
  end
  local remaining = getBusinessSeconds()
  if remaining <= 300 then
    TriggerClientEvent('mk-events:businessEnterResult', src, false, 'late')
    return
  end
  local familyId, familyName = getPlayerFamily(src)
  if not familyId then
    TriggerClientEvent('mk-events:businessEnterResult', src, false, 'no_family')
    return
  end
  if businessOriginalBuckets[src] == nil then
    businessOriginalBuckets[src] = GetPlayerRoutingBucket(src)
  end
  SetPlayerRoutingBucket(src, BUSINESS_BUCKET)
  businessPlayerEntered[src] = true
  businessPlayers[src] = true
  businessPlayerFamily[src] = familyId
  ensureBusinessFamily(familyId, familyName)
  broadcastBusinessPoints()
  TriggerClientEvent('mk-events:businessEnterResult', src, true)
end)

RegisterNetEvent('mk-events:businessLeave', function()
  local src = source
  businessPlayers[src] = nil
  businessPlayerFamily[src] = nil
  if businessOriginalBuckets[src] ~= nil then
    SetPlayerRoutingBucket(src, businessOriginalBuckets[src])
    businessOriginalBuckets[src] = nil
  end
end)

RegisterNetEvent('mk-events:harborLeaveVehicle', function(netId)
  local src = source
  local bucket = harborOriginalBuckets[src]
  if not bucket or not netId then
    return
  end
  local entity = NetworkGetEntityFromNetworkId(netId)
  if entity and entity ~= 0 then
    SetEntityRoutingBucket(entity, bucket)
  end
end)

RegisterCommand('cayoreset', function()
  for playerId in pairs(cayoPlayersInOutpost) do
    if cayoOriginalBuckets[playerId] ~= nil then
      SetPlayerRoutingBucket(playerId, cayoOriginalBuckets[playerId])
      cayoOriginalBuckets[playerId] = nil
    end
    TriggerClientEvent('mk-events:cayoReturn', playerId, cayoOriginalCoords[playerId])
    cayoOriginalCoords[playerId] = nil
  end
  cayoPlayersInOutpost = {}
  cayoPlayersInRadius = {}
  cayoState.active = false
  cayoCaptureEnd = 0
  cayoState.nextTransition = now() + CAYO_COOLDOWN_SECONDS
  persistCayo()
  TriggerClientEvent('mk-events:cayoEnded', -1)
  broadcastState()
end, false)

RegisterCommand('harborreset', function()
  for playerId in pairs(harborOriginalBuckets) do
    TriggerClientEvent('mk-events:harborForceReturn', playerId)
    SetPlayerRoutingBucket(playerId, harborOriginalBuckets[playerId])
  end
  harborOriginalBuckets = {}
  harborFamilyCounts = {}
  harborPlayerFamily = {}
  harborCaptureEnd = 0
  harborState.active = false
  harborState.nextTransition = now() + HARBOR_COOLDOWN_SECONDS
  resetHarborPickupSchedule()
  clearHarborPickup()
  persistHarbor()
  broadcastState()
end, false)

RegisterCommand('businessreset', function()
  businessState.active = false
  businessState.endTime = 0
  businessState.startTime = 0
  businessState.nextTransition = now() + BUSINESS_COUNTDOWN_SECONDS
  businessState.businessId = nil
  businessState.businessName = nil
  businessState.businessImage = nil
  businessState.zoneIndex = nil
  businessState.locationTitle = nil
  businessState.locationImage = nil
  businessZoneIndex = nil
  businessPlayers = {}
  businessPlayerFamily = {}
  businessFamilyPoints = {}
  businessPickupActiveByIndex = {}
  resetBusinessBuckets()
  clearBusinessPickup()
  persistBusiness()
  TriggerClientEvent('mk-events:businessEnded', -1)
  broadcastState()
end, false)


RegisterCommand('racerreset', function()
  racerState.active = false
  racerState.target = nil
  racerState.start = nil
  racerState.nextTransition = now() + 1200
  persistRacer()
  TriggerClientEvent('mk-events:racerStop', -1)
  broadcastRacerState()
  broadcastState()
end, false)

RegisterCommand('revolverreset', function()
  revolverState.active = false
  revolverState.phase = 'idle'
  revolverState.joined = {}
  revolverState.countdownEnd = 0
  TriggerClientEvent('mk-events:revolverState', -1, {
    active = false,
    phase = 'idle',
    joined = 0,
    needed = 2,
    countdown = 0
  })
end, false)

RegisterNetEvent('mk-events:revolverJoin', function()
  local src = source
  if not revolverState.active then
    return
  end
  revolverState.active = true
  revolverState.joined[src] = true
  revolverState.buckets[src] = GetPlayerRoutingBucket(src)
  SetPlayerRoutingBucket(src, 6900)
  TriggerClientEvent('mk-events:revolverJoinClient', src)
  if revolverState.phase == 'idle' or revolverState.phase == 'waiting' then
    revolverState.phase = 'waiting'
  end
  if revolverState.joinTimeoutEnd == 0 then
    revolverState.joinTimeoutEnd = now() + 600
  end
  if countJoined() >= 2 and revolverState.phase == 'waiting' then
    revolverState.phase = 'countdown'
    revolverState.countdownEnd = now() + 10
  end
  persistRevolver()
  broadcastRevolver()
end)

RegisterNetEvent('mk-events:revolverPlayerDied', function()
  local src = source
  if not revolverState.joined[src] then
    return
  end
  revolverState.joined[src] = nil
  if revolverState.buckets[src] ~= nil then
    SetPlayerRoutingBucket(src, revolverState.buckets[src])
    revolverState.buckets[src] = nil
  end
  TriggerClientEvent('mk-events:revolverRespawn', src)
  SetTimeout(200, function()
    TriggerClientEvent('esx_ambulancejob:revive', src)
  end)
  local remaining = countJoined()
  if revolverState.phase == 'active' and remaining == 1 then
    for playerId in pairs(revolverState.joined) do
      if revolverState.buckets[playerId] ~= nil then
        SetPlayerRoutingBucket(playerId, revolverState.buckets[playerId])
        revolverState.buckets[playerId] = nil
      end
      TriggerClientEvent('mk-events:revolverReturn', playerId)
    end
    for playerId in pairs(revolverState.joined) do
      local xPlayer = ESX.GetPlayerFromId(playerId)
      if xPlayer then
        xPlayer.addMoney(20000)
      end
    end
    revolverState.active = false
    revolverState.phase = 'idle'
    revolverState.joined = {}
    revolverState.countdownEnd = 0
    revolverState.joinTimeoutEnd = 0
    revolverState.nextTransition = now() + 2700
  end
  persistRevolver()
  broadcastRevolver()
end)

RegisterNetEvent('mk-events:revolverLeave', function()
  local src = source
  if not revolverState.joined[src] then
    return
  end
  revolverState.joined[src] = nil
  if revolverState.buckets[src] ~= nil then
    SetPlayerRoutingBucket(src, revolverState.buckets[src])
    revolverState.buckets[src] = nil
  end
  TriggerClientEvent('mk-events:revolverReturn', src)
  persistRevolver()
  broadcastRevolver()
end)

ESX.RegisterServerCallback('mk-events:isInFamily', function(source, cb)
  if not cb then
    return
  end
  local xPlayer = ESX.GetPlayerFromId(source)
  if not xPlayer then
    cb(false)
    return
  end
  local ok, result = pcall(function()
    return MySQL.query.await('SELECT 1 FROM mk_family_members WHERE identifier = ? LIMIT 1', { xPlayer.identifier })
  end)
  cb(ok and result and #result > 0)
end)

RegisterNetEvent('mk-events:planRoute', function()
  local src = source
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then
    return
  end
  if printingMachineData.placed then
    TriggerClientEvent('mk-events:setWaypoint', src, printingMachineData.coords.x, printingMachineData.coords.y, printingMachineData.coords.z)
    TriggerClientEvent('esx:showNotification', src, 'Waypoint set to placed printing machine location')
    TriggerClientEvent('mk-events:showStealUI', src, printingMachineData.coords.x, printingMachineData.coords.y, printingMachineData.coords.z)
  else
    TriggerClientEvent('mk-events:setWaypoint', src, printingMachineData.spawnCoords.x, printingMachineData.spawnCoords.y, printingMachineData.spawnCoords.z)
    TriggerClientEvent('esx:showNotification', src, 'Waypoint set to printing machine location')
  end
end)

RegisterNetEvent('mk-events:pickupPrintingMachine', function()
  local src = source
  if not printingMachineAvailable then
    return
  end
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then
    return
  end
  printingMachineAvailable = false
  TriggerClientEvent('mk-events:removePrintingMachineProp', -1)
  TriggerClientEvent('esx:showNotification', src, 'You claimed the money printer! Go to location and place it there.')
  TriggerClientEvent('mk-events:setWaypoint', src, printingMachineData.coords.x, printingMachineData.coords.y, printingMachineData.coords.z)
  TriggerClientEvent('mk-events:showPlaceMarker', src)
  moneyState.active = false
  moneyState.nextTransition = now() + MONEY_COUNTDOWN_SECONDS
  persistMoney()
  broadcastState()
end)

RegisterNetEvent('mk-events:placePrintingMachine', function()
  local src = source
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then
    return
  end
  local familyId = nil
  pcall(function()
    local result = MySQL.query.await('SELECT family_id FROM mk_family_members WHERE identifier = ?', { xPlayer.identifier })
    if result and result[1] then
      familyId = result[1].family_id
    end
  end)
  if not familyId then
    TriggerClientEvent('esx:showNotification', src, 'You are not in a family!')
    return
  end
  printingMachineData.placed = true
  printingMachineData.familyId = familyId
  TriggerClientEvent('mk-events:placePrintingMachineProp', -1, printingMachineData.coords.x, printingMachineData.coords.y, printingMachineData.coords.z, printingMachineData.heading)
  TriggerClientEvent('esx:showNotification', src, 'Printing machine placed! Your family will earn $1,000 every minute!')
  TriggerClientEvent('mk-events:hidePlaceMarker', src)
end)

RegisterNetEvent('mk-events:stealPrintingMachine', function()
  local src = source
  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then
    return
  end
  if not printingMachineData.placed then
    TriggerClientEvent('esx:showNotification', src, 'No printing machine to steal!')
    return
  end
  local familyId = nil
  pcall(function()
    local result = MySQL.query.await('SELECT family_id FROM mk_family_members WHERE identifier = ?', { xPlayer.identifier })
    if result and result[1] then
      familyId = result[1].family_id
    end
  end)
  if familyId and printingMachineData.familyId and familyId == printingMachineData.familyId then
    TriggerClientEvent('esx:showNotification', src, 'You cannot steal your own machine!')
    return
  end
  printingMachineData.placed = false
  printingMachineData.familyId = nil
  TriggerClientEvent('mk-events:removePrintingMachineProp', -1)
  TriggerClientEvent('mk-events:showPlaceMarker', src)
  TriggerClientEvent('esx:showNotification', src, 'You stole the printing machine! Place it at the location.')
  TriggerClientEvent('mk-events:setWaypoint', src, printingMachineData.coords.x, printingMachineData.coords.y, printingMachineData.coords.z)
end)

CreateThread(function()
  while true do
    Wait(500)
    if revolverState.phase == 'countdown' and now() >= revolverState.countdownEnd then
      revolverState.phase = 'active'
      for playerId in pairs(revolverState.joined) do
        TriggerClientEvent('mk-events:revolverGiveWeapon', playerId)
      end
      broadcastRevolver()
    end
  end
end)

CreateThread(function()
  while true do
    Wait(60000)
    if printingMachineData.placed and printingMachineData.familyId then
      MySQL.update('UPDATE mk_families SET balance = balance + ? WHERE id = ?', { 1000, printingMachineData.familyId })
    end
  end
end)


AddEventHandler('onResourceStop', function(resource)
  if resource ~= GetCurrentResourceName() then
    return
  end
  persist()
  persistMoney()
  persistCayo()
end)
