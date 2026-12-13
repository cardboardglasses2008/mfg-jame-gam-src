function bevelBox(x,y,w,h,_r)
    local r = math.min(w/2,h/2,_r)
    lg.rectangle('fill',x,y+r,w,h-2*r)
    lg.rectangle('fill',x+r,y,w-2*r,h)
    lg.circle('fill',x+r,y+r,r)
    lg.circle('fill',x+w-r,y+r,r)
    lg.circle('fill',x+r,y+h-r,r)
    lg.circle('fill',x+w-r,y+h-r,r)
end

function bevelBox2(x,y,w,h,_r,e)
    local x = x - e
    local y = y - e
    local w = w + e*2
    local h = h + e*2
    local r = math.min(w/2,h/2,_r)
    lg.rectangle('fill',x,y+r,w,h-2*r)
    lg.rectangle('fill',x+r,y,w-2*r,h)
    lg.circle('fill',x+r,y+r,r)
    lg.circle('fill',x+w-r,y+r,r)
    lg.circle('fill',x+r,y+h-r,r)
    lg.circle('fill',x+w-r,y+h-r,r)
end

function bevelBoxDotted(x,y,w,h,_r,f)
    local p = 0
    local function inc()
        bevelBox(x-p,y-p,w+p*2,h+p*2,_r+p)
    end
    lg.stencil(inc,'replace',1)
    p = -2
    lg.stencil(inc,'replace',0,true)
    lg.setStencilTest('equal',1)
    local r = math.min(w/2,h/2,_r)
    --bevelBox(x,y,w,h,r)
    local length = 0.04
    -- 0 is the top edge, 0.25 is after the first turn, 0.5 is after the second turn, 0.75 after the third.
    local radius = r*math.pi/2
    local perimeter = w*2 + h*2 - r*4
    local hBar = w-r
    local vBar = h-r

    local count = math.floor(perimeter / 30)
    local size = 7
    for i=0,1,1/count do
        local t = ((i+(f/1000)%(1/count))*perimeter)%perimeter
        if t%(hBar + vBar) < hBar then
            if t<hBar+vBar then
                if t<=hBar - r then
                    -- top edge
                    lg.circle('fill',x+r+t,y,size)
                else
                    -- top right turn
                    local angle = math.pi*1.5 + (1-(hBar - t)/r)*math.pi*0.5
                    lg.circle('fill',x+w-r+math.cos(angle)*r,y+r+math.sin(angle)*r,size)
                    --lg.circle('fill',x+w-r,y,4)
                end
            else
                if t<=vBar + hBar + hBar - r then
                    -- bottom edge
                    lg.circle('fill',x+w-r-(t-vBar - hBar),y+h,size)
                else
                    -- bottom left turn
                    local angle = math.pi*0.5 + (1-(hBar - (t - vBar - hBar))/r)*math.pi*0.5
                    lg.circle('fill',x+r+math.cos(angle)*r,y+h-r+math.sin(angle)*r,size)
                    --lg.circle('fill',x+w-r,y,4)
                end
            end
        else
            if t<hBar+vBar then
                if t<=hBar + vBar - r then
                    -- right edge
                    lg.circle('fill',x+w,y+r+t-hBar,size)
                else
                    -- bottom right turn
                    local angle = math.pi*0 + (1-(vBar - (t-hBar))/r)*math.pi*0.5
                    lg.circle('fill',x+w-r+math.cos(angle)*r,y+h-r+math.sin(angle)*r,size)
                    --lg.circle('fill',x+w-r,y,4)
                end
            else
                if t<=perimeter - r then
                    -- left edge
                    lg.circle('fill',x,y+h-r+(perimeter-t) - vBar,size)
                else
                    -- top left turn
                    local angle = math.pi + (1-(vBar - (t-hBar*2 - vBar))/r)*math.pi*0.5
                    lg.circle('fill',x+r+math.cos(angle)*r,y+r+math.sin(angle)*r,size)
                    --lg.circle('fill',x+w-r,y,4)
                end
            end
        end
    end
    lg.setStencilTest()
end