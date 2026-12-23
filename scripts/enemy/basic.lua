local newPart = require 'scripts.part'
require 'scripts.enemy.nodes'
local vec = require 'g3d'.vector
local soundHit = love.audio.newSource("sounds/enemyHit.ogg", "stream")

function EnemyDamage(enemy, self, hp)
  soundHit:stop()
  soundHit:play()
  if self.stun then
    hp = hp * 2
  end
  self.hp = self.hp - hp
  if self.hp <= 0 then
    if NodeOccupier[self.lastNode] == self then
      NodeOccupier[self.lastNode] = nil
    end
    enemy[self.index] = enemy[#enemy]
    enemy[self.index].index = self.index
    enemy[#enemy] = nil
  end
end
function EnemyStun(self, time)
  self.stun = time
end

function EnemyMove(enemy, dt)
  for _,self in next, enemy do
    if self.cooldown <= 0 then
      if self.stun then
        self.cooldown = self.Cooldown or 1.5
        self.stun = self.stun - 1
        if self.stun <= 0 then self.stun = nil end
      else
        local d = -(self.pos - Player.position)
        if d <= self.range then
          if (not self.objective == 3 or self.Pos.y < self.pos.y) then
            self.cooldown = self.Cooldown or 1.5
            d = (self.pos - Player.position - Player.speed * (d * 10))
            if self.shootHorizonally then
              d = d * {1,0.2,1}
            end
            local ray = Plane:rayIntersection(vec.unpackD(
              self.pos,
              d*(1/-d)))
            if (not ray or ray > -d) then
              local b = NewBullet(badBullets, self.pos, self.range)
              b.Pos = self.pos + d * (dt/-d * 10)
              b.damage = self.damage
              if self.fallShot then
                --b.gravity = self.fallShot
                --b.pos.y = b.pos.y - .4
              end
            end
          end
        end
      end
    else
      self.cooldown = self.cooldown - dt * math.random(1,2)
    end
    if K.g then
      self.pos:copy(Nodes[self.lastNode])
    end
    local objective = self.objective
    if self.objective == 4 then
      if -(self.pos - Nodes[Mech.targets[1][1]]) < self.range then
      --if -(self.pos - Player.position) < self.range then
      --if -(self.pos - Nodes[Mech.targets[4][1]]) >
         ---(self.pos - ) then
        objective = 4
      else
        objective = 1
      end
    end
    local vacant = 1
    local tar = Mech.targets[objective]
    while NodeOccupier[tar[vacant]] and NodeOccupier[tar[vacant]]~=self do
      vacant = vacant + 1
      if #tar < vacant then
        vacant = #tar
        break
      end
    end
    if self.target ~= tar[vacant] then
      self.target = tar[vacant]
      self.path = GetNodePath(
        self.path[self.current]
        and self.path[self.current].pathLoc
        or self.lastNode,
        self.target,
        self.objective == 2
      )
      self.current = 1
      local a = self.path
        s = ""
      for j=1, #a do
        for i, v in next,a[j] do
          s = s .. i .. ";" .. tostring(v) .. "\n"
        end
        s = s .. "\n"
      end
      --LOL = #a
    end
    --TODO change or remove this i guess
    --if self.panic > 3 then
    --  self.pos:copy(Nodes[(self.path[self.current] or {pathLoc = 1}).pathLoc])
    --  self.Pos:copy(self.pos)
    --end
    if #self.path > 0 then
      local distToNode = -(Nodes[self.path[self.current].pathLoc]-self.pos)
      if distToNode<3/8 then
        if self.objective == 3 then
          self.pos.y = self.pos.y -2*dt
        end
        self.current = self.current+1
        if not self.path[self.current] then
          self.current = self.current -1
        end
        --LOL = self.current
        self.panic = 0
      else
        self.panic = self.panic+dt
      end
      if NodeOccupier[self.lastNode] == self then
        NodeOccupier[self.lastNode] = nil
      end
      self.lastNode = self.path[self.current].pathLoc
      if NodeOccupier[self.lastNode] == nil then
        NodeOccupier[self.lastNode] = self
      end
    end
    local n = Nodes[self.lastNode]
    local K = not self.stun and {
      left = n[3]>self.pos.z,
      right = n[3]<self.pos.z,
      forward = n[1]<self.pos.x,
      back = n[1]>self.pos.x,
      up = n[2]<self.pos.y,
      down = n[2]>self.pos.y,
    } or {}
    self.Pos.x = self.Pos.x-(self.Pos.x - self.pos.x)/30
    self.Pos.y = self.Pos.y-(self.Pos.y - self.pos.y)/30
    self.Pos.z = self.Pos.z-(self.Pos.z - self.pos.z)/30
    local spd = self.speed
    self.pos.x = self.pos.x + ((K.forward   and -spd or 0) + (K.back and spd or 0))*dt
    self.pos.y = self.pos.y + ((K.up   and -spd or 0) + (K.down and spd or 0))*dt
    self.pos.z = self.pos.z + ((K.left and spd or 0) + (K.right and -spd or 0))*dt
    for i, bullet in next, goodBullets do
      local radius = bullet.size*3
      -- collision easy apparently
      if bullet.pos.x > self.pos.x-radius and
         bullet.pos.x < self.pos.x+radius and
        bullet.pos.y > self.pos.y-radius*2 and
        bullet.pos.y < self.pos.y+radius*2 and
         bullet.pos.z > self.pos.z-radius and
         bullet.pos.z < self.pos.z+radius then
        self.Pos.x = self.Pos.x+(bullet.Pos.x-bullet.pos.x)*.2
        self.Pos.y = self.Pos.y+(bullet.Pos.y-bullet.pos.y)*.2
        self.Pos.z = self.Pos.z+(bullet.Pos.z-bullet.pos.z)*.2
        EnemyDamage(enemy, self, bullet.size * 8)
        LOL = self.hp
        BulletDestroy(goodBullets, i)
      end
    end
    self:applyS(dt)
  end
end

local drawP = unpack(require 'scripts.drawMech')
function EnemyDraw(enemy)
  for i=#enemy,1,-1 do
    local self = enemy[i]
    if self.cooldown < .5 and Odd then
      love.graphics.setColor(1,1,1,1)
      --TODO forward
      drawP({pos=self.pos + (self.pos-self.Pos)*5, size=.10}, nil, {1, .3, .3, .1, 10/16})
    end
    if self.stun and Odd then
    --if -(self.pos - Player.position) < self.range then
      love.graphics.setColor(1,1,1,1)
    else
      if self.objective == 1 then
        love.graphics.setColor(1,.2,.2,1)
      elseif self.objective == 2 then
        love.graphics.setColor(.2,1,.2,1)
      elseif self.objective == 3 then
        love.graphics.setColor(.2,.2,1,1)
      elseif self.objective == 4 then
        love.graphics.setColor(1,.2,1,1)
      end
    end
    --Capybara:lookAtFrom(self.pos, Player.position)
    --Capybara:draw()
    drawP(self, nil, {1, .3, .3, .1, 10/16})
    --love.graphics.setColor(.1,.1,.1,1)
    --drawP({pos=Nodes[v.path[v.current] and v.path[v.current].pathLoc or 1],size=2})
  end
end

return function (enemy, pos, speed, objective, hp, range, shootHorizonally, damage, fallShot, cooldown)
  local self = newPart(pos, 1/4)
  self.path = {}
  self.current = 1
  --TODO pick nearest Node to self
  local dist = math.huge
  for i,node in next, Nodes do
    local d2 = -(self.pos - node)
    if d2 < dist then
      dist = d2
      self.lastNode = i
      NodeOccupier[self.lastNode] = self
    end
  end
  self.panic = 0
  self.objective = objective
  self.speed = speed
  self.index = #enemy+1
  self.hp = hp
  self.range = range
  enemy[self.index] = self
  self.cooldown = 0
  self.Cooldown = cooldown
  self.shootHorizonally = shootHorizonally
  assert(damage, "enemy needs damage")
  self.damage = damage
  self.fallShot = fallShot
  return self
end
