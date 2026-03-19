Config = Config or {}

local localeCache = {}

local function loadLocale(name)
  if localeCache[name] then return localeCache[name] end
  local path = ('locales/%s.lua'):format(name)
  local chunk, err = load(LoadResourceFile(GetCurrentResourceName(), path), ('@@%s/%s'):format(GetCurrentResourceName(), path), 't')
  if not chunk then
    print(('[nsq_garage] locale load error for %s: %s'):format(name, err or 'unknown'))
    localeCache[name] = {}
    return localeCache[name]
  end
  local ok, data = pcall(chunk)
  localeCache[name] = ok and data or {}
  return localeCache[name]
end

local function deepGet(tbl, path)
  local cur = tbl
  for key in string.gmatch(path, '[^%.]+') do
    if type(cur) ~= 'table' then return nil end
    cur = cur[key]
  end
  return cur
end

local function fmt(str, ...)
  local args = { ... }
  if #args > 0 then
    local ok, out = pcall(string.format, str, table.unpack(args))
    if ok then return out end
  end
  return str
end

function Lang(path, ...)
  local current = loadLocale(Config.Locale or 'tr')
  local fallback = loadLocale('en')
  local value = deepGet(current, path)
  if value == nil then value = deepGet(fallback, path) end
  if type(value) == 'string' then return fmt(value, ...) end
  return value or path
end

function GetLocaleTable()
  return loadLocale(Config.Locale or 'tr')
end
