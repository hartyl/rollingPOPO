local g3d = require 'g3d'
local lg = love.graphics
local line = g3d.newModel {
  { 0, 0, 0 },
  { 0,.1, 0 },
  { 0, 0, 0 },
}
local tw = -(2 ^ 8)
local ver = { { 0, tw, 0 } }
local resolution = 4
for i = 0, math.pi * 2, math.pi * 2 / resolution do
  ver[#ver + 1] = { math.cos(i)/10, 0, math.sin(i)/10 }
end
--ver[#ver+1] = {math.cos(0),0,math.sin(0)}
local shadow = g3d.newModel(ver --)--
, nil, nil, nil, nil, nil, nil, "fan")
local light = g3d.newModel"assets/wavefront/soccerball.obj"
--[[
shadow.mesh:setVertexMap{
  1,2,4,
  1,3,4,
  1,3,5,
  1,5,2,
  --3,2,4,
} --]]
--shadow:setRotation(math.pi / 4, math.pi / 4, math.pi / 4)

local circle = g3d.newModel("assets/wavefront/circle.obj")
--local dir = {1,1,1}
local sPos = { { 0, 0, 0 } }
local lPos = { { 0, 0, 0, 0,0,0,0,0 } }
shadow:instanciate(sPos)
local function myStencilFunction()
  lg.draw(shadow.mesh)
end
local function myStencilFunctionL()
  --ñoght
  lg.draw(light.mesh)
end
--local can = lg.newCanvas()
local function drawS(self, size)
  --sPos = {}
  local p = { g3d.vector.unpack(self.pos) }
  p[4] = self.size +size - 1
  sPos[#sPos+1] = p
end
local function drawLi(self, drawLight)
    assert(type(drawLight)=="table")
    assert(drawLight[1])
    assert(drawLight[2])
    assert(drawLight[3])
    assert(drawLight[4])
    local p = { g3d.vector.unpack(self.pos) }
    p[4] = drawLight[1] or 1
    p[5] = drawLight[2] or 1
    p[6] = drawLight[3] or 1
    p[7] = drawLight[4] or 1
    p[8] = -self.size*drawLight[5]
    lPos[#lPos+1] = p
end
shadow.shader = lg.newShader(g3d.shader.path, [[
vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords){
  return color;
}]])

table.insert(g3d.shader.list, shadow.shader)
--shadow:setScale(.4)
function DrawShadows()
  --shadow:instanciate(sPos, { { "InstancePosition", "float", 3 } })
  --do return end
  local color = { lg.getColor() }
  lg.setStencilTest("equal", 0)
  lg.setColor(0, 0, 0, .1)
  lg.setShader(shadow.shader)
  lg.setDepthMode("lequal", false)
  --lg.setBlendMode("multiply", "premultiplied")
  for _, pos in next, sPos do
    shadow:setScale(pos[4] or 0)
    shadow:setTranslation(g3d.vector.unpack(pos))
    shadow:updateMatrixTranslation()
    shadow.shader:send("modelMatrix", shadow.matrix)
    lg.setMeshCullMode "back"
    lg.stencil(myStencilFunction, "replace")
    lg.setMeshCullMode "front"
    lg.draw(shadow.mesh)
    --break
  end
  --lg.setBlendMode"alpha"

  lg.setMeshCullMode "none"
  lg.setStencilTest()
  lg.setColor(color)
  lg.setDepthMode("lequal", true)
  sPos = {}
end
function DrawLights()
  --shadow:instanciate(sPos, { { "InstancePosition", "float", 3 } })
  --do return end
  local color = { lg.getColor() }
  lg.setStencilTest("equal", 0)
  lg.setColor(1, 1, 1, .1)
  lg.setShader(shadow.shader)
  lg.setDepthMode("gequal", false)
  lg.setBlendMode("add")
  for _, pos in next, lPos do
    assert(pos[5], #pos)
    love.graphics.setColor(pos[4],pos[5],pos[6],pos[7])
    shadow:setScale(pos[8] or 0)
    shadow:setTranslation(g3d.vector.unpack(pos))
    shadow:updateMatrixTranslation()
    shadow.shader:send("modelMatrix", shadow.matrix)
    lg.setMeshCullMode "front"
    lg.stencil(myStencilFunctionL, "replace")
    lg.setMeshCullMode "back"
    lg.draw(light.mesh)
    --break
  end
  lg.setBlendMode"alpha"
  lg.setMeshCullMode "none"
  lg.setStencilTest()
  lg.setColor(color)
  lg.setDepthMode("lequal", true)
  lPos = {}
end


local function drawP(self, drawShadow, drawLight)
  local d, p = g3d.camera.getDirectionPitch()
  circle:setRotation(-p, math.pi / 2 - d, 0)
  circle.translation:copy(self.pos)
  circle:setScale(self.size)
  circle:draw()
  --lg.circle("line", self.pos.x, self.pos.y+self.pos.z/2, size)
  if drawShadow then
    drawS(self, drawShadow)
  end
  if drawLight then
    drawLi(self, drawLight)
  end
end

local function drawL(self, other)
  line.translation:copy(self)
  --.x, self.pos.y+self.pos.z/2, other.pos.x, other.pos.y+other.pos.z/2) =
  line.mesh:setVertices({ other - line.translation }, 3, 1)
  line:draw()
  --lg.line(self.pos.x, self.pos.y+self.pos.z/2, other.pos.x, other.pos.y+other.pos.z/2)
end

return { drawP, drawL }
