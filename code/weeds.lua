Weed = {}
Weed.__index = Weed

-- Someone's been smoking the wacky Ganja weed.
-- I SAID SOMEONE'S BEEN SMOKING THE WACKY GANJA WEED.

function Weed.new(x,y)
    local o = {x=x,y=y, boxes = {},active = true,deadCount = 0}
    setmetatable(o,Weed)
    table.insert(weeds,o)
    return o
end

function Weed:update(dt)
    if onScreen(self.x,self.y,0,0) then
    if self.active then
        self.deadCount = 0
        for i,o in pairs(self.boxes) do
            if rectOverlap(o.x,o.y,o.w,o.h,p.col.x,p.col.y,p.col.w,p.col.h) then
                p.battery = p.battery - 0.35*dt
                playerInWeeds = true
                break
            end
        end
        if math.abs(self.x - p.col.x-p.col.w/2) + math.abs(self.y - p.col.y-p.col.h/2) < 20 then
            self.active = false
            sfx.pluck:play()
        end
    else
        self.deadCount = self.deadCount + dt*30
    end
    end
end

function Weed:draw()
    if onScreen(self.x,self.y,0,0) then
    local function stencil()
        for i,o in pairs(self.boxes) do
            bevelBox(o.x,o.y,o.w,o.h,20)
        end
    end
    local function stencil2()
        local s = self.deadCount^2
        lg.polygon('fill',self.x-s,self.y,self.x,self.y-s,self.x+s,self.y,self.x,self.y+s)
    end
    lg.stencil(stencil,'replace',1)
    lg.stencil(stencil2,'replace',0,true)
    lg.setStencilTest('equal',1)
    lg.setColor(0.8,0.1,0.6,0.4)
    lg.rectangle('fill',camx,camy,800,600)
    lg.setStencilTest()
    lg.setColor(0.3,0.7,0.5)
    if self.deadCount ==0 then
        lg.circle('fill',self.x,self.y,10)
    end
    for i=0,3 do
        local a = i*math.pi/2
        local r = 8+math.max(math.sin(f*5+a/3),0)*2 + self.deadCount
        local r2 = math.max( 5 - self.deadCount/4,0)
        lg.circle('fill',self.x + math.sin(a)*r,self.y+math.cos(a)*r,r2)
    end
    end
end