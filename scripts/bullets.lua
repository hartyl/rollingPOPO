local destroyed = {}
function BulletDestroy(bullets, i)
  destroyed[bullets[i]] = true
end

function BulletsUpdate(bullets,dt)
  for i,v in next, bullets do
    if destroyed[v] then
      bullets[i] = bullets[#bullets]
      bullets[#bullets] = nil
      destroyed[v] = nil
      goto continue
    end
    if v.timer then
      v.timer = v.timer - dt
      if v.timer < 0 then
        BulletDestroy(bullets,i)
      end
    end
    if v.gravity then
      v.pos.y = v.pos.y + v.gravity
    end
    if v.desacc then
      local desacc = v.desacc
      v.Pos = (v.Pos*desacc + v.pos*(1-desacc))
      if v.pos.y > 100 or -(v.Pos - v.pos) < 2^-3 then
        BulletDestroy(bullets,i)
        goto restart
      end
    end
    v:applyS(dt)
    ::restart::
      ::continue::
  end
end

local drawP, drawL = unpack(require 'scripts.drawMech')
function BulletsDraw(bullets, light)
  for i=#bullets,1,-1 do
    local v = bullets[i]
    drawP(v, _, light)
  end
end

local newPart = require 'scripts.part'
function NewBullet(bullets,pos, timer)
  local b = newPart(pos, .25)
  b.desacc = 1
  b.timer = timer or 10
  bullets[#bullets+1] = b
  return b
end
