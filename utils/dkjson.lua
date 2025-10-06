-- dkjson.lua (v2.5) 仅用于love2d本地json解析
-- https://github.com/LuaDist/dkjson/blob/master/dkjson.lua
-- 这里只保留 decode 部分，便于嵌入
local json = {}

local function decode_error(str, idx, msg)
  error(string.format("Error at position %d: %s", idx, msg))
end

local function skip_whitespace(str, idx)
  local _, e = string.find(str, "^[ \n\r\t]*", idx)
  return (e or idx-1) + 1
end

local function parse_value(str, idx)
  idx = skip_whitespace(str, idx)
  local c = string.sub(str, idx, idx)
  if c == '{' then
    return parse_object(str, idx)
  elseif c == '[' then
    return parse_array(str, idx)
  elseif c == '"' then
    return parse_string(str, idx)
  elseif string.find("-0123456789", c, 1, true) then
    return parse_number(str, idx)
  elseif string.sub(str, idx, idx+3) == "true" then
    return true, idx+4
  elseif string.sub(str, idx, idx+4) == "false" then
    return false, idx+5
  elseif string.sub(str, idx, idx+3) == "null" then
    return nil, idx+4
  end
  decode_error(str, idx, "unexpected character '"..c.."'")
end

function parse_object(str, idx)
  local obj = {}
  idx = idx + 1
  idx = skip_whitespace(str, idx)
  if string.sub(str, idx, idx) == '}' then
    return obj, idx+1
  end
  while true do
    local key, val
    key, idx = parse_string(str, idx)
    idx = skip_whitespace(str, idx)
    if string.sub(str, idx, idx) ~= ':' then
      decode_error(str, idx, "expected ':' after key")
    end
    idx = skip_whitespace(str, idx+1)
    val, idx = parse_value(str, idx)
    obj[key] = val
    idx = skip_whitespace(str, idx)
    local c = string.sub(str, idx, idx)
    if c == '}' then
      return obj, idx+1
    elseif c ~= ',' then
      decode_error(str, idx, "expected ',' or '}'")
    end
    idx = skip_whitespace(str, idx+1)
  end
end

function parse_array(str, idx)
  local arr = {}
  idx = idx + 1
  idx = skip_whitespace(str, idx)
  if string.sub(str, idx, idx) == ']' then
    return arr, idx+1
  end
  while true do
    local val
    val, idx = parse_value(str, idx)
    arr[#arr+1] = val
    idx = skip_whitespace(str, idx)
    local c = string.sub(str, idx, idx)
    if c == ']' then
      return arr, idx+1
    elseif c ~= ',' then
      decode_error(str, idx, "expected ',' or ']' in array")
    end
    idx = skip_whitespace(str, idx+1)
  end
end

function parse_string(str, idx)
  idx = idx + 1
  local last = idx
  local s = ""
  while true do
    local c = string.sub(str, idx, idx)
    if c == '"' then
      s = s .. string.sub(str, last, idx-1)
      return s, idx+1
    elseif c == '\\' then
      s = s .. string.sub(str, last, idx-1)
      local esc = string.sub(str, idx+1, idx+1)
      if esc == '"' or esc == '\\' or esc == '/' then
        s = s .. esc
        idx = idx + 2
      elseif esc == 'b' then s = s .. '\b'; idx = idx + 2
      elseif esc == 'f' then s = s .. '\f'; idx = idx + 2
      elseif esc == 'n' then s = s .. '\n'; idx = idx + 2
      elseif esc == 'r' then s = s .. '\r'; idx = idx + 2
      elseif esc == 't' then s = s .. '\t'; idx = idx + 2
      else
        decode_error(str, idx, "invalid escape")
      end
      last = idx
    else
      idx = idx + 1
    end
  end
end

function parse_number(str, idx)
  local num, e, n
  num, e = string.match(str, '^([-]?%d+%.?%d*[eE]?[-+]?%d*)()', idx)
  if not num then decode_error(str, idx, "invalid number") end
  n = tonumber(num)
  return n, e
end

function json.decode(str)
  local val, idx = parse_value(str, 1)
  idx = skip_whitespace(str, idx)
  if idx <= #str then
    decode_error(str, idx, "trailing garbage")
  end
  return val
end

return json
