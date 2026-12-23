local g3d = require "g3d"
local vec = g3d.vector
local accumulate = 0

local Player = {}
Player.__index = Player

function Player:new(x, y, z)
  self = setmetatable({}, Player)
  self.position = vec{ x, y, z }
  self.speed = vec{ 0, 0, 0 }
  self.lastSpeed = vec{ 0, 0, 0 }
  self.normal = vec{ 0, 1, 0 }
  self.radius = 0.2
  self.onGround = 0
  self.stepDownSize = 0.075
  self.collisionModels = {}
  self.release = 0
  self.spin = 0
  self.spinSpeed = 10
  self.hp = 10

  return self
end

function Player:addCollisionModel(model)
  table.insert(self.collisionModels, model)
  return model
end

-- collide against all models in my collision list
-- and return the collision against the closest one
function Player:collisionTest(sphere)
  local bestLength, bx, by, bz, bnx, bny, bnz, objectName
  bestLength = math.huge
  local mx, my, mz = vec.unpack(self.speed)

  for i = #self.collisionModels, 1, -1 do
    local model = self.collisionModels[i]
    if not sphere then
      local dir = self.speed * (1/-self.speed)
      --TODO this still does nothing
      local len, x, y, z, nx, ny, nz, oN = model:rayIntersection(
        self.position[1],
        self.position[2] + 0.10,
        self.position[3],
        vec.unpack(dir)
        --self.position[1] + mx,
        --self.position[2] + my - 0.15,
        --self.position[3] + mz,
      )


      if len and (len < -self.speed + self.radius and len < bestLength) then
        bestLength, bx, by, bz, bnx, bny, bnz, objectName = len, x, y, z, nx, ny, nz, oN
      end
    else
      local len, x, y, z, nx, ny, nz, oN = model:sphereIntersection(
        --self.position[1] + mx,
        --self.position[2] + my - 0.15,
        --self.position[3] + mz,
        self.position[1] + mx,
        self.position[2] + my + 0.10,
        self.position[3] + mz,
        0.2
      )
      if len and (len < bestLength) then
        bestLength, bx, by, bz, bnx, bny, bnz, objectName = len, x, y, z, nx, ny, nz, oN
      end
    end
  end

  if bx then
    return bestLength, bx, by, bz, bnx, bny, bnz, objectName
  end
end

local capyHurt = love.audio.newSource("sounds/capyHit.ogg", "stream")
function Player:damage(damage)
  self.hp = self.hp - damage
  if self.hp <= 0 then
    -- endgame
    self.hp = 10
    self.position:set(0,-1,0)
    Enemies = {}
  else
    capyHurt:stop()
    capyHurt:play()
  end
end

function Player:slide(sphere)
  local mx, my, mz = vec.unpack(self.speed)
  local len, _, _, _, nx, ny, nz, objectName = self:collisionTest(sphere)
  --LOL =  objectName
  if objectName == "Danger" then
    -- restart i guess
    -- TODO find a safe node nearby
    self.position:set(0,-1,0)
    self.speed:set(0,0,0)
    self:damage(1)
    return nx, ny, nz
  end


  local ignoreSlopes = ny and ny < -0.7

  if len then
    local speedLength = (mx ^ 2 + my ^ 2 + mz ^ 2) ^ .5

    if speedLength > 0 then
      local xNorm, yNorm, zNorm = mx / speedLength, my / speedLength, mz / speedLength
      local dot = xNorm * nx + yNorm * ny + zNorm * nz
      local xPush, yPush, zPush = nx * dot, ny * dot, nz * dot

      -- modify output vector based on normal
      self.speed[2] = (yNorm - yPush) * speedLength
      if ignoreSlopes then my = 0 end

      if not ignoreSlopes then
        self.speed[1] = (xNorm - xPush) * speedLength
        self.speed[3] = (zNorm - zPush) * speedLength
      end
    end

    -- rejections
    self.position[2] = self.position[2] - ny * (len - self.radius)

    if not ignoreSlopes then
      self.position[1] = self.position[1] - nx * (len - self.radius)
      self.position[3] = self.position[3] - nz * (len - self.radius)
    end
  end

  return nx, ny, nz
end

function Player:update(dt)
  self.collisionModels[1] = getPlane(self.position)
  -- collect inputs
  local moveX, moveY = 0, 0
  local speed = 0.005 * 60
  local friction = 0.75
  local gravity = 0.005 * 60
  local jump = .16 * 60
  local maxFallSpeed = 0.2

  -- friction
  self.speed[1] = self.speed[1] * friction
  self.speed[3] = self.speed[3] * friction

  -- do some trigonometry on the inputs to make movement relative to camera's direction
  -- also to make the player not move faster in diagonal directions

  local nx, ny, nz

  -- wall movement and collision check
  accumulate = accumulate + dt
  accumulate = 1
  if accumulate > 1/60 then
    -- gravity
    self.speed[2] = self.speed[2] + gravity * dt
    moveY = - (K.w and 1 or 0) + (K.s and 1 or 0)
    moveX = - (K.a and 1 or 0) + (K.d and 1 or 0)
    if K.r then self.position:set(0,-1,0) end
    if K.space and self.onGround>0 then
      if not K.lctrl then
        self.spin = math.pi*2
      end
      self.speed[2] = self.speed[2] - jump * dt
      self.onGround = 0
    end
    if not K.space then
      self.speed.y = self.speed.y + .3 * dt
    end
    if K.lctrl then
      self.speed.y = self.speed.y + .2 * dt
    end
    if self.speed.y > 0 then
      self.speed.y = self.speed.y + .1*dt
    end
    if moveX ~= 0 or moveY ~= 0 then
      local angle = math.atan2(-moveX, -moveY)
      local direction = -g3d.camera.getDirectionPitch()
      local speed = speed * (K.lshift and .25 or K.lctrl and 2 or 1)
      local directionX, directionZ = math.cos(direction + angle) * speed * dt, math.sin(direction + angle + math.pi) * speed * dt

      self.speed[1] = self.speed[1] + directionX
      self.speed[3] = self.speed[3] + directionZ
    end
    self:slide()
    nx, ny, nz = self:slide(1)
    -- ground check
    self.onGround = (ny and ny < -0.7) and 1 or self.onGround - dt
    if self.onGround == 1 then
      self.spin = 0
    end
    accumulate = 0
    self.position:copy(self.position + self.speed)
  end

  for i = 1, 3 do
    self.lastSpeed[i] = self.speed[i]
    Mech.body.pos[i] = self.position[i]
  end
  if self.spin > 0 then
    self.spin = self.spin - dt * self.spinSpeed
  else
    self.spin = 0
  end
  self.spinSpeed = self.spinSpeed + (10 - self.spinSpeed)/20
end

return Player
