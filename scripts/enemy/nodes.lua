require 'scripts.loveAStar.astar_good'
local drawP, drawL = unpack(require 'scripts.drawMech')
local vec = require'g3d'.vector
function DrawNodes()
  love.graphics.setColor(.2,.2,2,1)
  if Nodes[ClosestNode] then
    drawP{pos=Nodes[ClosestNode], size=3/16}
  end
  love.graphics.setColor(.1,.1,1,1)
  for _,self in next, Nodes do
    drawP({pos=self,size=1/16})
  end
end
local NODENEXUSMAXDIST = 10/4
  NodeOccupier = {}
function CalculateNodeNexii()
  NodeNexii = {}
  NodeDist = {}
  NodeOccupier = {}
  for i=#Nodes, 1, -1 do
    NodeNexii[i] = {}
    NodeDist[i] = {}
  end
  for i=#Nodes, 2, -1 do
    local node1 = vec{vec.unpack(Nodes[i])}
    for j=i-1, 1, -1 do
      local node2 = Nodes[j]
      local dist = -(node1-node2)
      if -((node1-node2)*{1,1,1}) < NODENEXUSMAXDIST then
        local ray = Plane:rayIntersection(vec.unpackD(node1, (node2-node1)*(1/dist)))
        if not ray or ray > dist then
          -- TODO make one-ways maybe
          table.insert(NodeNexii[i], j)
          table.insert(NodeNexii[j], i)
          table.insert(NodeDist[i], dist)
          table.insert(NodeDist[j], dist)
        end
      end
    end
  end
end
function DrawNodeNexii()
  love.graphics.setColor(.1,.1,.1,.5)
  for i,v in next, NodeNexii do
    for _,b in next, v do
      local node1, node2 = Nodes[i], Nodes[b]
      assert(node1, node2)
      assert(node2, node1)
      drawL(node1, node2)
    end
  end
end
function CopyNodes()
  local s = "Nodes = {"
  for _,self in next, Nodes do
    self[1] = math.floor(self[1]*10+.5)/10
    self[2] = math.floor(self[2]*10+.5)/10
    self[3] = math.floor(self[3]*10+.5)/10
    s = s .. "\n  {" .. table.concat(self,",") .. "},"
  end
  s = s .. "\n}"
  s = s .. "\nEnemies = {}"
  love.system.setClipboardText(s)
end

---A*
---@param start integer
---@param fin integer
function GetNodePath(start, fin, avoidPlayer)
  local finvec = vec{vec.unpack(Nodes[fin])}
  local map = {}
  --LOL = ""
  for i,v in next, NodeNexii do
    local d = NodeDist[i]
    local plr = avoidPlayer and (10/-(Player.position - Nodes[i])) or 0
    table.insert(map,
      newNode(i, -(finvec - Nodes[i]) + plr, v, d)
    )
    local s = ""
    for i=1,#d do
      s = s .. math.floor(d[i]) .. ","
    end
  end
    --LOL = LOL .. table.concat({i, math.floor(-(finvec - Nodes[i])), table.concat(v,","), s}, ";") .. "\n"
  --LOL = NODENEXUSMAXDIST
  --LOL = LOL .. "...."
  if #map == 0 then
    return {}
  end
 local e, p = pcall(startPathing,map, fin, start)
  if e then
    return p
  else
    --LOL = LOL .. "\n" .. p
    return {}
  end
end
