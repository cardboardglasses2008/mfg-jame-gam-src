function rectOverlap(x1,y1,w1,h1,x2,y2,w2,h2)
    return (x1 < x2 + w2 and x2 < x1 + w1) and (y1 < y2 + h2 and y2 < y1 + h1)
end

function rectPoint(x1,y1,w1,h1,x,y)
    return (x1 < x and x < x1+w1) and (y1 < y and y < y1+h1)
end

function weedsOnscreen()
    local count = 0
    for i,o in pairs(weeds) do
        if o.x > camx and o.x < camx + sw and o.y > camy and o.y < camy + sh and o.active then
            count = count + 1
        end
    end
    return count
end
function onScreen(x,y,w,h)
    local r = 100
    return x+w>camx - r and x<camx + sw + r and y+h>camy - r and y < camy + sh + r
end


function touchingWall(x,y,w,h)
    for i,o in pairs(walls) do
        if rectOverlap(x,y,w,h,o.x,o.y,o.w,o.h) then
            return true
        end
    end
    return false
end

function trunc(n,s)
    return math.floor(n/s)*s
end

function setCol(name,b)
    local brightness = b or 1
    lg.setColor(colours[name][1]*brightness,colours[name][2]*brightness,colours[name][3]*brightness)
end

function newCol(r,g,b)
    return {r/255,g/255,b/255}
end