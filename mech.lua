ClosestNode = 1
local vec = require 'g3d'.vector
--local col = require 'g3d'.collisions
local cam = require 'g3d'.camera
local newPart = require 'scripts.part'
--local bullets = require 'scripts.bullets'
local mech
local hipLen
Capybara = require 'g3d'.newModel("assets/wavefront/capybara.obj")
do
  local s = 1 / 8
  hipLen = .3 * s
  mech = {
    body = newPart({ 0, 0, 0 }, 2 * s),
    hip1 = newPart({ 8, 0, 0 }, .25 * s),
    hip2 = newPart({ -8, 0, 0 }, .25 * s),
    foreArm1 = newPart({ 0, -2, 0 }, .15 * s, .9),
    foreArm2 = newPart({ 0, -2, 0 }, .15 * s, .9),
    arm1 = newPart({ 0, -2, 0 }, .25 * s, .9),
    arm2 = newPart({ 0, -2, 0 }, .25 * s, .9),
    blast = newPart({ 0, -2, 0 }, .25 * s, .9),
    knee1 = newPart({ 0, -2, 0 }, .25 * s, .9),
    knee2 = newPart({ 0, -2, 0 }, .25 * s, .9),
    foot1 = newPart({ 0, -2, 0 }, .25 * s, .9),
    foot2 = newPart({ 0, -2, 0 }, .25 * s, .9),
    tummy = newPart({ 0, -1, 0 }, .15 * s),
    chest = newPart({ 0, 1, 0 }, hipLen * .5 * .6),
    shoulder1 = newPart({ 0, 1, 0 }, .15 * s),
    shoulder2 = newPart({ 0, 1, 0 }, .15 * s),
    head = newPart({ 0, 1, 0 }, .25 * s),
  }
end
local body = mech.body
body.parent = { pos = { 0, 0, 0 } }
mech.hip1.parent = body
mech.hip2.parent = body
mech.knee1.parent = mech.hip1
mech.knee2.parent = mech.hip2
mech.foot1.parent = mech.knee1
mech.foot2.parent = mech.knee2
mech.tummy.parent = body
mech.chest.parent = mech.tummy
mech.head.parent = mech.chest
mech.shoulder1.parent = mech.chest
mech.foreArm1.parent = mech.shoulder1
mech.arm1.parent = mech.foreArm1
mech.shoulder2.parent = mech.chest
mech.foreArm2.parent = mech.shoulder2
mech.arm2.parent = mech.foreArm2
mech.blast.parent = mech.arm2
mech.forward = vec { 0, 0, -1 }
mech.right = vec { 1, 0, 0 }
mech.up = vec { 0, -1, 0 }
mech.tummy.len = hipLen
mech.chest.len = hipLen * .5
mech.head.len = hipLen * .5

--local shoulderLen = .6
local animations = {
  walking = require 'scripts.animation' "animations/Walking.obj",
  crouchWalking = require 'scripts.animation' "animations/Crouch Walking.obj",
  shooting = require 'scripts.animation' "animations/Shooting.obj",
  stopWalking = require 'scripts.animation' "animations/Stop Walking.obj",
  sliding = require 'scripts.animation' "animations/Sliding.obj",
  run = require 'scripts.animation' "animations/run.obj",
}
for i,v in next, animations do v.name = i end
local fcurves = animations.stopWalking
local frame = 1
local iframe = 0
local mirror = false
local speed = 1
local mul = .3

local catchDir = vec{0,0,0}

function mech.update(dt)
  local xMove, zMove =
  (K.a and -1 or 0) + (K.d and 1 or 0),
  (K.w and 1 or 0) + (K.s and -1 or 0)
  frame = frame + 24 * dt * speed
  iframe = math.floor(frame)
  if xMove ~= 0 or zMove ~= 0 then
    fcurves = K.lctrl and animations.run or animations.walking
  end
  if K.lshift then
    fcurves = animations.crouchWalking
  end
  if iframe >= #fcurves.Middle["Hips"] then
    local loop = true
    if fcurves == animations.walking
      or fcurves == animations.run
      or fcurves == animations.crouchWalking
      or fcurves == animations.shooting then
      if fcurves ~= animations.crouchWalking then
        if not (xMove ~= 0 or zMove ~= 0) then
          fcurves = animations.stopWalking
        end
        mirror = not mirror
      elseif not K.lshift then
        fcurves = animations.stopWalking
      elseif not (xMove ~= 0 or zMove ~= 0) then
        --frame = #fcurves.Middle["Hips"] - 1
        loop = false
      end
    elseif fcurves == animations.stopWalking then
      if (xMove ~= 0 or zMove ~= 0) then
        mirror = not mirror
      else
        loop = false
        --frame = #fcurves.Middle["Hips"] - 1
        mech.foot1.air = 0
        mech.foot2.air = 0
      end
    end
    if loop then
      frame = 1
      iframe = -1
    else
      frame = iframe
    end
  end
  --LOL = iframe
  mul = mul + ((K.b and 1 or 0) - (K.v and 1 or 0)) * .001
  local function lFcurve(self, boneName, _fcurves, _frame, _mirror)
    self.mirror = _mirror or mirror
    self.frame = _frame and ((self.frame or 1) + 24*dt*speed) or frame
    if self.iframe ~= math.floor(self.frame) then
      -- sometimes frame skips several frames because of lag
      self.iframe = math.floor(self.frame)
      local pos
      local s
      if boneName:find "Left" then
        s = boneName:sub(5)
        pos = self.mirror and "Left" or "Right"
      elseif boneName:find "Right" then
        s = boneName:sub(6)
        pos = self.mirror and "Right" or "Left"
      else
        s = boneName
        pos = "Middle"
      end
      self.last = self.next
      _fcurves = _fcurves or fcurves
      self.fcurves = _fcurves or self.fcurves
      --TODO low speed single frame for petrified or smthng
      if not self.fcurves[pos][s][self.iframe] then
        self.frame = 1
        self.iframe = 1
        --self.mirror = not self.mirror
        --else
        --  --iframe = 1
      end
      --assert(self.fcurves[pos][s][self.iframe], table.concat({ pos, s, iframe, self.fcurves.name}, "; "))
      local n = vec(self.fcurves[pos][s][self.iframe])
      local m = (self.mirror and -1 or 1)
      local len = -(vec { n.z, 0, n.x }) * m
      local ang = math.atan2(n.z, n.x) * m + cam.getDirectionPitch()
      self.next = vec { -math.sin(ang) * len, n.y, math.cos(ang) * len }
      --self.len = -(self.next)
    end
    local r
    local pf = self.frame - self.iframe
    -- linear interpolation, my beloved
    r = self.last * (1 - pf) + self.next * pf
    -- unused verlet stuff
    --local spd = self.pos - self.Pos
    --local delta = (r + self.parent.pos - self.pos) * (mul * (str or 1)) - spd * .1
    --local pspd = self.parent.pos - self.parent.Pos
    self.pos = self.parent.pos + r
  end
  lFcurve(mech.chest, "Spine2")
  lFcurve(mech.tummy, "Spine")
  lFcurve(mech.hip1, "LeftUpLeg")
  lFcurve(mech.hip2, "RightUpLeg")
  lFcurve(mech.head, "Head")
  lFcurve(mech.shoulder1, "LeftShoulder")
  lFcurve(mech.shoulder2, "RightShoulder")
  lFcurve(mech.knee1, "LeftLeg")
  lFcurve(mech.knee2, "RightLeg")
  lFcurve(mech.foot1, "LeftFoot")
  lFcurve(mech.foot2, "RightFoot")
  lFcurve(mech.foreArm1, "LeftForeArm")
  lFcurve(mech.arm1, "LeftHand")
  if Player.release then
    local f = math.min(K.m1 or 1, 10)
    mech.foreArm2.frame = f
    mech.arm2.frame = f
    mech.blast.frame = f
    local blastAnim = animations.walking
    lFcurve(mech.foreArm2, "RightForeArm", blastAnim, 1, 1)
    lFcurve(mech.arm2, "RightHand", blastAnim, 1, 1)
    lFcurve(mech.blast, "RightHand", blastAnim, 1, 1)
  else
    lFcurve(mech.foreArm2, "RightForeArm")
    lFcurve(mech.arm2, "RightHand")
    lFcurve(mech.blast, "RightHand")
  end

  local control = .9
  --body.pos = (body.pos + (mech.forward * zMove + mech.right * xMove) * dt * (K.lctrl and .3 or .1)) * control +
  --vec { body.Pos.x, body.pos.y, body.Pos.z } * (1 - control)
  if xMove ~= 0 or zMove ~= 0 then
    --body:applyG(dt, .01)
    --body.pos = (body.pos*(1-body.gnd) + vec {body.Pos.x, body.pos.y, body.Pos.z}*(body.gnd))
  else
    --body:applyG(dt)
  end
  Player.release = Player.release or 0
  --TODO blast distance from hand variable
  local mult = math.min(1.5, Player.release /5* dt)
  mech.blast.size = (mult)/4
  if not K.m1 and Player.release > 0 and #goodBullets < 3 then
    local _, p = cam.getDirectionPitch()
    local b = NewBullet(goodBullets, body.pos)
    b.size = b.size * (mult+.5)
    local angleLimit = math.pi/4
    if p > angleLimit then
      b.Pos = Player.position + mech.up * .5
      Player.speed.y = math.min(.01, Player.speed.y)
      Player.spin = math.pi
      Player.spinSpeed = .1
    elseif p > -angleLimit then
      --b.Pos = Player.position - mech.forward * .5
      b.Pos = Player.position + (cam.position - cam.target) * .5
    else
      b.Pos = Player.position - mech.up * .5
      mult = math.min(2, Player.release /2.5* dt)
      b.size = b.size * (mult+1)
    end
    Player.speed:set(vec.add(vec.unpackD(Player.speed,(b.Pos-b.pos)*mult)))
    Player.speed.y = math.max(-.2,math.min(Player.speed.y, .2))
    b.desacc = .97
  end
  Player.release = K.m1
  if K.z == 1 then
    -- create new node
    Nodes[#Nodes + 1] = { vec.unpack(body.pos + { 0, 1/16, 0 }) }
    CalculateNodeNexii()
  end
  for _,enemy in next, Enemies do
    -- stomp
    if not enemy.stun and Player.onGround < .5 and Player.speed.y > 0 then
      if -(enemy.pos - Player.position) < .7 then
        Player.speed.y = -.22 * 60 * dt
        Player.spin = math.pi*2
        if K.m1 then
          K.m1 = 999
          Player.release = 999
        end
        EnemyStun(enemy, 2)
        --EnemyDamage(Enemies, enemy, 999)
      end
    end
  end
  if K.m == 1 then
    local r = math.random(1,4)
    if K["1"] then r=1 end
    if K["2"] then r=2 end
    if K["3"] then r=3 end
    if K["4"] then r=4 end
    require 'scripts.enemy.basic' (
      Enemies, {0,0,0}, r==1 and 2/16 or r==2 and 4/16 or r==4 and 1/16 or 2/16,
      r, 8, r==1 and 2 or 5, r == 1,
      r == 1 and 5 or r==2 and 3 or r==3 and 4 or r==4 and 2, --damage
      .1, r==1 and 1 or nil
    )
  end
  --todo sort them instead to have more info saved\
  mech.targets = mech.targets or {}
  ClosestNodes = {}
  BehindNodes = {}
  CatchNodes = {}
  for i = #Nodes, 1, -1 do
    ClosestNodes[i] = i
    BehindNodes[i] = i
    CatchNodes[i] = i
  end
  table.sort(ClosestNodes, function (a, b)
    local dista = -(body.pos - Nodes[a])
    local distb = -(body.pos - Nodes[b])
    return dista<distb
  end)
  ClosestNode = ClosestNodes[1]
  mech.targets[1] = ClosestNodes
  local tarPos = body.pos - mech.forward * 2
  table.sort(BehindNodes, function (a, b)
    local dista = -(tarPos - Nodes[a])
    local distb = -(tarPos - Nodes[b])
    return dista<distb
  end)
  mech.targets[2] = BehindNodes
  local dir = (body.Pos - body.pos) * {1,0,1}
  if -(dir) > 0 then
    catchDir = body.pos + dir * 3
  end
  table.sort(ClosestNodes, function (a, b)
    local dista = -(catchDir - Nodes[a])
    local distb = -(catchDir - Nodes[b])
    return dista<distb
  end)
  mech.targets[3] = ClosestNodes
  FurtherestNodes = {}
  local j = 1
  for i = #Nodes, 1, -1 do
    FurtherestNodes[j] = ClosestNodes[i]
    j = j + 1
  end
  mech.targets[4] = FurtherestNodes
  if K.x == 1 then
    -- move nearest node
    if next(Nodes) then
      local v = Player.position + vec{ 0, 1/16, 0 }
      Nodes[ClosestNode][1] = v[1]
      Nodes[ClosestNode][2] = v[2]
      Nodes[ClosestNode][3] = v[3]
      CalculateNodeNexii()
    end
  end
  if K.c == 1 and K.lctrl then
    CopyNodes()
  end
  for i, v in next, badBullets do
    if -(v.pos - body.pos) < v.size + .2 then
      if Shield and -(v.Pos - (body.pos + mech.forward)) <
        -(v.Pos - (body.pos - mech.forward)) then
        body.pos = body.pos + (v.pos - v.Pos) * .4
        v.Pos = v.pos - (v.Pos - v.pos)
      else
        Player:damage(v.damage)
        BulletDestroy(badBullets, i)
      end
    end
  end
  local raydir = vec {
    body.pos.x - body.Pos.x, 0, body.pos.z - body.Pos.z
  }
  local raydist = -raydir
  if raydist > 0 then
    raydir = raydir * (1 / raydist)
    local Plane = getPlane(body.Pos)
    --local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
    --  body.Pos.x, body.Pos.y, body.Pos.z,
    --  vec.unpack(raydir)
    --)

    if ray and ray <= .1 + raydist then
      body.pos.x = body.Pos.x + nx * (ray * (0.1 + raydist))
      body.pos.z = body.Pos.z + nz * (ray * (0.1 + raydist))
      --body.Pos.x = body.pos.x
      --body.Pos.z = body.pos.z
    end
  end
  --if BlockAtPos {body.Pos.x, body.Pos.y, body.pos.z} then
  --if Plane:capsuleIntersection(
  --  body.Pos.x, body.Pos.y-.15, body.pos.z,
  --  body.Pos.x, body.Pos.y+.5,  body.pos.z,
  --  .2) == 0 then
  --  --body.pos.z = body.Pos.z
  --end
  if K.space then
    --if body.gnd > .5 then
    --  body.pos = body.pos + { 0, -3 * dt, 0 }
    --  body.gnd = 0
    --end
  else
  end
  if K.r then
    --body.pos = vec { 0, -2, 0 }
    LOL = 0
  end
  if K.f then
    Player.speed.y = Player.speed.y - .3 * dt
  end
  if K.v == 1 then
    --for i,v in next, Nodes do
    --  local a = v[3]
    --  v[3] = v[1]
    --  v[1] = a
    --end
    --CalculateNodeNexii()
  end
  if K.b == 1 then
    --for i,v in next, Nodes do
    --  v[3] = -v[3]
    --end
    --CalculateNodeNexii()
  end
  if K.e == 1 then
    --TODO take this somewhere
    local nearestDoor = ""
    local doorDist = math.huge
    for i,v in next, Doors do
      if -(body.pos-v)<doorDist then
        doorDist = -(body.pos-v)
        nearestDoor = i
      end
    end
    Doors = {}
    local levelName = LevelName
    LoadLevel(nearestDoor:sub(2))
    local foundDoor = false
    local lol = ""
    local lal = 0
    for i, door in next, Doors do
      lol = lol .. "\n i:" .. i
      lol = lol .. "\n v:" .. table.concat(door, ",")
      lal = lal + 1
      if i:sub(2) == levelName then
        Player.position:set(vec.unpack(door))
        body.pos:copy(door)
        body.Pos:copy(door)
        foundDoor = true
        break
      end
    end
    assert(foundDoor, [[Door not found;
    levelName: ]] .. levelName .. " LevelName: " .. LevelName .. " nearestDoor: " .. nearestDoor
      .. "\n lol: ".. lol
      .. "\n lal: ".. lal
    )
  end
  body:applyS(dt)
end

local drawP = unpack(require 'scripts.drawMech')
local lg = love.graphics

function mech.draw()
  lg.setColor(1,1,1,1)
  --Capybara:setTranslation(mech.body.pos.x,mech.body.pos.y,mech.body.pos.z)
  if Player.spin > 0 then
    Capybara:lookAtFrom(mech.body.pos,
      mech.body.pos +
      mech.up * math.sin(Player.spin) + mech.forward * math.cos(Player.spin)
      ,
      --{0,-1,0}
      mech.up * math.cos(Player.spin) - mech.forward * math.sin(Player.spin)
    )
  else
    if -Player.speed > .01 then
      Capybara:lookAtFrom(mech.body.pos, mech.body.pos + cam.target - cam.position, {0,-1,0})
    end
  end
  --Capybara:draw()
  --do return end
  --drawP(body)
  lg.setColor(.7, .7, .7, 1)
  drawP(mech.tummy, .1, { 1, 1, 1, .2, 50 })
  drawP(mech.chest, .1, { 1, 1, 1, .2, 50 })
  drawP(mech.head)
  lg.setColor(0, 0, 0, 1)
  drawP(mech.hip1, .1)
  drawP(mech.knee1, .1)
  drawP(mech.foot1, .1)
  --drawP(mech.foreArm2, .1)
  --drawP(mech.arm2, .1)
  lg.setColor(BlastColor)
  --drawP(mech.blast)
  --drawL(hip1.pos, knee1.pos)
  lg.setColor(.3, .3, .2, 1)
  drawP(mech.shoulder1, 1)
  lg.setColor(.2, .2, .2, 1)
  drawP(mech.hip2, .1)
  drawP(mech.knee2, .1)
  drawP(mech.foot2, .1)
  --drawP(mech.arm1, .1)
  --drawP(mech.foreArm1, .1)
  --drawL(hip2.pos, knee2.pos)
  lg.setColor(.2, .3, .3, 1)
  drawP(mech.shoulder2, .1)
  lg.setColor(1, 1, 1, 1)

  --drawL(body.pos, body.pos + mech.forward * 10)
  --drawL(body.pos, body.pos + mech.right * 10)
  --drawL({ pos = knee1.right + knee1.pos }, knee1)
  --drawL({ pos = knee2.right + knee2.pos }, knee2)
  --local p1 = mech.knee1.pos
  --local p2 = mech.hip2.pos
  --drawL({ 1, - -(p1 - p2), 0 }, { 1, 0, 0 })

  --lg.line(0, body.getFloor(0), Winw, body.getFloor(Winw))
  --lg.print(knee1.gnd .. "\n" .. knee2.gnd)
  lg.setShader()
  lg.print(mul, 64, 32)
end

return mech
