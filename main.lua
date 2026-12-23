local lg = love.graphics
Timer = 0
Winw, Winh = lg.getDimensions()
BlastColor = {0,.5,0,1}
K = {}
Doors = {}
local g3d = require 'g3d'
Player = require 'scripts.player':new(0,0,0)
local mech = require 'mech'

Mech = mech
--local plains = require 'scripts.plains'
lg.setDefaultFilter("nearest", "nearest")
local cam = g3d.camera
local shaderPlaceHolder = love.graphics.newShader(
    g3d.shader.path, [[
uniform vec3 cameraPos;
varying vec3 worldPosition;
varying vec3 vertexNormal;
varying vec4 vertexColor;
vec4 effect(vec4 color, Image texture, vec2 a, vec2 b) {
  vec3 grid = floor(worldPosition+cameraPos);
  float g = mod(grid.x+grid.y+grid.z,4);
  return vertexColor - vec4((
    vertexNormal.y<=0.01?g*vec3(.5,.5,.5)+vec3(.4,.1,.1)
    :vertexNormal.y>=.99?g*vec3(.5,.5,.5)+vec3(.1,.1,.4)
    :g*vec3(.2,.5,.2)+vec3(.1,.4,.1)
  ),0);
}
]]
)
local shaderPlaceHolder2 = love.graphics.newShader(
    g3d.shader.path, [[
varying vec4 vertexColor;
uniform vec3 cameraPos;
varying vec3 worldPosition;
varying vec3 vertexNormal;
vec4 effect(vec4 color, Image texture, vec2 a, vec2 b) {
  vec3 grid = floor(worldPosition+cameraPos);
  float g = mod(grid.x+grid.y+grid.z,2);
  //return vec4((
  //  vertexNormal.y<=0.1?g*vec3(.4,.4,.4)+vec3(.01,.01,.01) // top
  //  :vertexNormal.y>=.9?g*vec3(.2,.2,.2)+vec3(.2,.2,.3) //middle
  //  :g*vec3(.2,.5,.2)+vec3(.1,.3,.1) //half
  //),1.) *
  return vertexColor * color;
}
]]
)
table.insert(g3d.shader.list, shaderPlaceHolder)
Planes = {}
local function divide(verts, f)
  local verts1, verts2 = {}, {}
  for i=1, #verts, 3 do
    if f(verts[i])
      or f(verts[i+1])
      or f(verts[i+2])
    then
      verts1[#verts1+1] = verts[i]
      verts1[#verts1+1] = verts[i+1]
      verts1[#verts1+1] = verts[i+2]
    end
    if not f(verts[i])
      or not f(verts[i+1])
      or not f(verts[i+2])
    then
      verts2[#verts2+1] = verts[i]
      verts2[#verts2+1] = verts[i+1]
      verts2[#verts2+1] = verts[i+2]
    end
  end
  return verts1, verts2
end
local planeDecor
function LoadLevel(level)
  LevelName = level
  Plane = g3d.newModel("levels/" .. level .. ".obj")
  local _
  _, planeDecor = pcall(g3d.newModel,"levels/" .. level .. "decor.obj")
  planeDecor = _ and planeDecor or Plane
  --planeDecor.shader = shaderPlaceHolder
  Doors = {}
  if Plane.empties then
  for i,v in next, Plane.empties do
    if v.drawType == "SINGLE_ARROW" then
      Doors[i] = v
    end
  end
  end
  local f12, f23, f14 =
  function (v) return v[1]<0 end,
  function (v) return v[3]<-3 end,
  function (v) return v[3]<0 end
  PlanesDiv = {f12, f23, f14}
  --local verts1, verts2 = divide(Plane.verts, f12)
  local verts3, verts4
  --verts2, verts3 = divide(verts2, f23)
  --verts1, verts4 = divide(verts1, f14)
  --Planes = {}
  --Planes[#Planes+1] = g3d.newModel(verts1)
  --Planes[#Planes+1] = g3d.newModel(verts2)
  --Planes[#Planes+1] = g3d.newModel(verts3)
  --Planes[#Planes+1] = g3d.newModel(verts4)
  Nodes = {}
  local file, err = love.filesystem.load("levels/" .. level .. ".lua")
  if not err then
    file()
    if CalculateNodeNexii then
    CalculateNodeNexii()
    end
  end
  for _,v in next, Planes do
    --v.shader = shaderPlaceHolder
  end
  cam.updateGameProjection()
  Player.collisionModels = {Planes[1]}
end
--table.insert(g3d.shader.list, shaderPlaceHolder)
CurrentLevel = 0
LoadLevel "town1"

LOL = 0

require 'scripts.bullets'
goodBullets = {}
badBullets = {}
Enemies = {}
local newEnemy = require 'scripts.enemy.basic'
--newEnemy({math.random(-10,10),0,math.random(-10,10)},.5, 1, .1)
--newEnemy({0,0,0}, 1, 2, 1)
--for _=1,5 do
--  newEnemy({math.random(-10,10),0,math.random(-10,10)}, 3, 3, 2)
--end
--newEnemy({0,0,0}, 2, 4, 5)

local odd
local function gameplayUpdate(dt)
  Timer = Timer + dt
  mech.update(dt)
  BulletsUpdate(goodBullets,dt)
  BulletsUpdate(badBullets,dt)
  cam.firstPersonMovement(dt)
  EnemyMove(Enemies, dt)
  Player:update(dt)

  odd = not odd
  if odd then
    Odd = not Odd
  end
  if K.j then K.dx = -K.j end
  if K.l then K.dx =  K.l end
  if K.i then K.dy = -K.i end
  if K.k then K.dy =  K.k end
  if K.u then K.m1 =  K.u else if not love.mouse.isDown(1) then K.m1 = nil end end
  if K.o then K.m2 =  K.o else if not love.mouse.isDown(2) then K.m2 = nil end end
  MoveCam(K.dx or 0, K.dy or 0)
end

function love.update(dt)
  gameplayUpdate(dt)
  for i,v in next, K do
    if i ~= "dy" and i ~= "dx" then
      assert(type(v)=="number", v)
      K[i] = K[i] + 1
    else
      K[i] = K[i] * .9
    end
  end
  if K.mw then
    K.mw = nil
  end
end

Scale = 2
local can = lg.newCanvas(Winw/Scale,Winh/Scale,{msaa=0})
can:setFilter("nearest","nearest")
lg.setDefaultFilter("linear","linear",8)
  CalculateNodeNexii()
local function gameplayDraw()
  lg.setCanvas{can, depth=true, stencil=true}
  lg.clear()
  cam.position:copy(cam.position + (mech.body.pos - mech.forward * .5 - cam.position) * .10)
  cam.position.y = mech.body.pos.y - ((mech.body.pos.x-cam.position.x)^2+(mech.body.pos.z-cam.position.z)^2)^.5*.5
  local dir = cam.position-mech.body.Pos
  local dist = -dir
  dir = dir * (1/dist)
  local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
    g3d.vector.unpackD(mech.body.Pos,dir)
    )
  if ray and ray < dist then
    local n = .0
    cam.position:copy{posx+nx*n, posy+ny*n, posz+nz*n}
  end
  lg.setColor(.5,.5,.5,1)
  --planeDecor.shader:send("cameraPos", cam.position)
  lg.setMeshCullMode "back"
  --lg.setColor(0,1,0,.5)
  --Planes[1]:draw()
  --lg.setColor(1,1,0,.5)
  --Planes[2]:draw()
  --lg.setColor(0,1,1,.5)
  --Planes[3]:draw()
  --lg.setColor(1,0,1,.5)
  --Planes[4]:draw()
  lg.setColor(1,1,1,1)
  --getPlane(Player.position):draw()
  lg.setMeshCullMode "none"
  planeDecor:draw()

  lg.setColor(BlastColor)
  BulletsDraw(goodBullets, {1,1,1,.2,10})
  lg.setColor(1,.5,.5,1)
  BulletsDraw(badBullets, {1,.2,.2,.3,10})
  EnemyDraw(Enemies)
  --DrawLights()
  --DrawShadows()
  if K.n then
    DrawNodeNexii()
    DrawNodes()
  end
  love.graphics.setColor(.2,.2,2,1)
  local drawP, drawL = unpack(require 'scripts.drawMech')
  love.graphics.setColor(.1,.1,1,1)
  for name,self in next, Doors do
    drawP({pos=self,size=.1})
    lg.setDepthMode("lequal", false)
    lg.print(name, 0, -8, 0, -.4, .4)
    lg.setDepthMode("lequal", true)
  end

  mech.draw()
  --plains.draw()
  lg.setCanvas()
  lg.setShader()
  lg.draw(can, 0, Winh, 0, Scale, -Scale)
  lg.setColor(1,1,1,1)
  lg.print(love.timer.getFPS(), 64,64)
  --lg.print(cam.position.x .. "\n" .. cam.position.y .. "\n" .. cam.position.z)
  lg.print(LOL or "")
  lg.setColor(1,0,0,1)
  lg.rectangle("fill", Winw/2-Player.hp*16, 0, Player.hp*32, 16)
  --lg.draw(Plane.mesh:getTexture())
end
function love.draw()
  gameplayDraw()
end

local vec = require 'g3d'.vector
function MoveCam(dx,dy)
  cam.firstPersonLook(dx, dy, true)
  local dir,pit = cam.getDirectionPitch()
  mech.forward:set(math.cos(dir),0, math.sin(dir))
  mech.right:set(-math.sin(dir),0, math.cos(dir))
end

function love.mousemoved(_, _, dx, dy)
  MoveCam(dx,dy)
  --K.dx = dx
  --K.dy = dy
end

function love.keypressed(k)
  K[k] = k == "escape" and love.event.quit() or 1
  if k == "x" then
    local exp = mech.body.pos + {math.random()*2-1,math.random()*2-1,math.random()*2-1}
    for _,v in next, mech do
      if type(v) == "table" and v.pos then
        v:push({pos = vec{vec.unpack(exp)}}, 1, .8)
      end
    end
  end
end

function love.keyreleased(k)
  K[k] = nil
end

function love.mousepressed(x,y,b,t,p)
  K["m" .. b] = 1
end
function love.mousereleased(x,y,b,t,p)
  K["m" .. b] = nil
end
function love.wheelmoved(_,y)
  K["mw"] = y > 0 and 1 or -1
end
