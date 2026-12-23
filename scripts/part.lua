local vec = require 'g3d'.vector
local unpack = vec.unpack
---@class part
local PART = {}
PART.__index = PART

local gravity = vec { 0, .1, 0 }

function PART:getFloor()
  return 0 - self.size
end

function getPlane(pos)
  return Plane
  --return PlanesDiv[1](pos) and (PlanesDiv[3](pos) and Planes[1] or Planes[4]) or
  --PlanesDiv[2](pos) and Planes[2] or Planes[3]
end
function PART:applyG(dt, slide)
  local rayMargin = -.1
  local Plane = getPlane(self.pos)
  --LOL = Plane == Planes[1] and 1 or Plane == Planes[2] and 2 or Plane==Planes[3] and 3 or 4
  --local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
  --  self.pos.x, self.pos.y-rayMargin, self.pos.z,
  --  0,1,0
  --)
  if ray and ray < 1/4-rayMargin then
    if ny < -.1 then
      self.air = math.max(self.air - dt*2, 0)
      self.gnd = 1
      --self.pos = self.Pos + {nx/10,-ny/10,nz/10}
      self.pos.y = self.pos.y-1/4+ray
      self.Pos.y = math.min(self.pos.y, self.Pos.y)
      if slide then
        self.Pos = self.Pos + (self.pos - self.Pos) * slide
        --self.Pos:copy(self.pos)
      end
    elseif ny > .1 then
      self.pos = (self.Pos + {posx,posy,posz})*.5
    end
  else
    self.air = 1
    self.gnd = math.max(self.gnd - dt*2, 0)
    self.pos = self.pos + gravity * dt
  end
end

function PART:applyS(dt)
  local Pos = self.pos
  self.pos = self.pos + self.pos - self.Pos
  self.Pos = Pos
end

--[[ function PART:stick(other)
  self.pos = other.pos + {
    vec.scale(32,vec.normalize(
    vec.unpack(self.pos - other.pos)
  ))} end]]
function PART:dstick(other, length, weight)
  weight = weight or .5
  local aweight = 1 - weight
  local mid = self.pos * weight + other.pos * aweight
  self.pos = mid + length * aweight *
      vec { vec.normalize(unpack(self.pos - mid)) }
  other.pos = mid + length * weight *
      vec { vec.normalize(unpack(other.pos - mid)) }
  --local gnd = math.max(self.gnd, other.gnd)
  --self.gnd = gnd
  --other.gnd = gnd
  --[[
  local delta = length *
  vec{vec.normalize( unpack(self.pos - mid))}
  self.pos = mid + delta * aweight
  other.pos = mid - delta * weight
  --]]
  return mid
end

function PART:push(other, length, weight)
  if -(self.pos - other.pos) > length then return end
  return self:dstick(other, length, weight)
end

function PART:pull(other, length, weight)
  if -(self.pos - other.pos) < length then return end
  return self:dstick(other, length, weight)
end

function PART:transferS(other, dir, weight)
  weight = weight or 1
  self.pos = self.pos + dir * weight
  other.pos = other.pos - dir * (2 - weight)
end

---@param pos vector
---@param size number
---@param len number?
return function(pos, size, len)
  return setmetatable({
    pos = vec(pos),
    Pos = vec { vec.unpack(pos) },
    air = 0,
    gnd = 0,
    size = size,
    len = len,
    last = vec(pos),
    next = vec(pos),
    parent = nil,
    weight = 1,
  }, PART)
end
