local vec = require 'g3d'.vector
return function(path)
  local fcurves = {Left = {}, Right = {}, Middle = {}}
  local file = love.filesystem.read(path)
  local pos = "Middle"
  local boneName = nil
  local scale = 2/8
  for line in file:gmatch '(.-)\n' do
    if line:find '^%u' then
      boneName = line:match "^%u +(.+)$"
      if boneName:find "Left" then
        boneName = boneName:sub(5)
        fcurves.Left[boneName] = {}
        pos = "Left"
      elseif boneName:find "Right" then
        boneName = boneName:sub(6)
        fcurves.Right[boneName] = {}
        pos = "Right"
      else
        fcurves.Middle[boneName] = {}
        pos = "Middle"
      end
    else
      local d1, d2, d3 = line:match '^(.-) (.-) (.-)$'
      if tonumber(d1) then
        assert(fcurves[pos])
        table.insert(fcurves[pos][boneName], { tonumber(d1) * scale, -tonumber(d3) * scale, tonumber(d2) * scale })
      end
    end
  end
  local head = fcurves.Middle.Head
  local neck = fcurves.Middle.Neck
  local spine1 = fcurves.Middle.Spine1
  local spine2 = fcurves.Middle.Spine2
  for p1, p2 in next, {
    [neck]=head, [spine1]=spine2,
    [fcurves.Left.ToeBase]=fcurves.Left.Toe_End,
    [fcurves.Right.ToeBase]=fcurves.Right.Toe_End,
    [fcurves.Left.Foot]=fcurves.Left.ToeBase,
    [fcurves.Right.Foot]=fcurves.Right.ToeBase,
  } do
    for i,v in next, p1 do
      p2[i] = {vec.add(vec.unpackD(p2[i] , v))}
    end
  end
  return fcurves
end
