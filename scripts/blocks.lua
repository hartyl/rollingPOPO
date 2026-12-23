local BLOCKS = {}

function BlockAtPos(pos)
  for i, v in next, BLOCKS do
    if v[1]-1 < pos[1] and pos[1] < v[4]+1 and
       v[2]-2 < pos[2] and pos[2] < v[5]+1 and
       v[3]-1 < pos[3] and pos[3] < v[6]+1 then
      return v
    end
  end
end

function NewBlock(x1,y1,z1,x2,y2,z2)
  table.insert(BLOCKS, {x1,y1,z1,x2,y2,z2})
end

local m = {
  {0,0,0}, {0,0,1}, {1,0,0},
  {0,0,1}, {1,0,1}, {1,0,0},

  {0,1,0}, {0,1,1}, {1,1,0},
  {0,1,1}, {1,1,1}, {1,1,0},

  {1,0,1}, {1,1,1}, {1,1,0},
  {1,0,1}, {1,1,0}, {1,0,0},

  {0,0,0}, {0,1,0}, {1,0,0},
  {0,1,0}, {1,1,0}, {1,0,0},

  {0,0,1}, {0,1,1}, {0,1,0},
  {0,0,1}, {0,1,0}, {0,0,0},

  {0,0,1}, {0,1,1}, {1,0,1},
  {0,1,1}, {1,1,1}, {1,0,1},
}

local g3d = require 'g3d'

local plane = g3d.newModel(m)
function DrawBlocks()
  for _,v in next, BLOCKS do
    plane:setScale (v[4]-v[1], v[5]-v[2], v[6]-v[3])
    plane:setTranslation(v[1], v[2], v[3])
    plane:draw()
  end
end

return BLOCKS
