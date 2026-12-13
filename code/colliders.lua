Collider = {}
Collider.__index = Collider

function Collider.new(x,y,w,h,name)
    local o = {x=x,y=y,w=w,h=h,name = name}
    o.xs, o.ys = 0,0

    if name == 'player' then
        o.pointLerp = 0
    end

    setmetatable(o,Collider)
    table.insert(colliders,o)
    return o
end

function Collider:draw()
    if onScreen(self.x,self.y,self.w,self.h) then
    if self == p.col then
        local b = 1
        if meta.substate == 'deadwait' then
            b = math.max(1 - meta.substatecount,0.4)
        end
        if meta.substate == 'sling' then
            setCol('pBeltOuter')
            lg.setLineWidth(10)
            local grip = math.min(meta.substatecount*4,1)
            local x2,y2=p.col.x+p.col.w/2 - (p.col.x - p.slingTarget.x) * grip,p.col.y + p.col.h/2 - (p.col.y - p.slingTarget.y) * grip
            lg.line(p.col.x+p.col.w/2,p.col.y+p.col.h,x2,y2)
            lg.setLineWidth(1)
            lg.circle('fill',x2,y2,5)
        end
        if meta.substate == 'microSling' then
            setCol('pBeltOuter')
            lg.setLineWidth(10)
            local grip = math.min(meta.substatecount*2,1)
            local x2,y2=p.col.x+p.col.w/2 - (p.col.x + p.col.w/2 - p.slingTarget.x) * grip,p.col.y + p.col.h - (p.col.y + p.col.h - p.slingTarget.y) * grip
            lg.line(p.col.x+p.col.w/2,p.col.y+p.col.h,x2,y2)
            lg.setLineWidth(1)
            lg.circle('fill',x2,y2,5)
        elseif meta.substate == 'unMicroSling' then
            setCol('pBeltOuter')
            lg.setLineWidth(10)
            local grip = math.max(1-meta.substatecount*2,0)
            local x2,y2=p.col.x+p.col.w/2 - (p.col.x + p.col.w/2 - p.slingTarget.x) * grip,p.col.y + p.col.h - (p.col.y + p.col.h - p.slingTarget.y) * grip
            lg.line(p.col.x+p.col.w/2,p.col.y+p.col.h,x2,y2)
            lg.setLineWidth(1)
            lg.circle('fill',x2,y2,5)
        end
        lg.push()
        local convHeight = 10
        local convWidth = 40
        lg.translate(self.x + self.w/2,self.y + self.h - convHeight/2)
        if math.abs(self.xs) >1 and not self.grounded then
            local tn = 50
            local bn = 6
            lg.shear(0,0.02 * math.max(math.min(self.ys,tn),-tn)/math.max(math.min(self.xs,bn),-bn))
        end
        --lg.setColor(0.7,0.3,0.6)
        setCol('pBeltOuter',b)
        bevelBox(-convWidth/2,-convHeight/2,convWidth,convHeight,5)
        setCol('pBeltInner',b)
        local outer = 2
        bevelBox(-convWidth/2 + outer,-convHeight/2+ outer,convWidth - outer*2,convHeight - outer*2,5)
        outer = outer
        setCol('pBeltOuter',b)
        bevelBoxDotted(-convWidth/2 + outer,-convHeight/2+ outer,convWidth - outer*2,convHeight - outer*2,5,self.x*10)
        lg.pop()
        lg.push()
        lg.translate(self.x+self.w/2,self.y+(self.h-convHeight)/2)
        local base = f*4
        local r = 10
        local r2 = 1
        local hspread = 20
        local vspread = 10
        local x1c,y1c = math.sin(base)*r,math.cos(base)*r
        local x2c,y2c = math.sin(base+math.pi*2/3)*r,math.cos(base+math.pi*2/3)*r
        local x3c,y3c = math.sin(base+math.pi*4/3)*r,math.cos(base+math.pi*4/3)*r
        local x1l,y1l = hspread/2 + math.sin(base)*r2,vspread+math.cos(base)*r2
        local x2l,y2l = hspread/2 + math.sin(base+math.pi*2/3)*r2,-vspread-math.cos(base+math.pi*2/3)*r2
        local x3l,y3l = -hspread/2 + math.sin(base+math.pi*4/3)*r2,math.cos(base+math.pi*4/3)*r2
        local x1r,y1r = -hspread/2 + math.sin(base)*r2,vspread+math.cos(base)*r2
        local x2r,y2r = -hspread/2 + math.sin(base+math.pi*2/3)*r2,-vspread-math.cos(base+math.pi*2/3)*r2
        local x3r,y3r = hspread/2 + math.sin(base+math.pi*4/3)*r2,math.cos(base+math.pi*4/3)*r2
        local x1,y1 = x1c + (x1l - x1c) * -self.pointLerp,y1c + (y1l - y1c) * -self.pointLerp
        local x2,y2 = x2c + (x2l - x2c) * -self.pointLerp,y2c + (y2l - y2c) * -self.pointLerp
        local x3,y3 = x3c + (x3l - x3c) * -self.pointLerp,y3c + (y3l - y3c) * -self.pointLerp
        if self.pointLerp >= 0 then
            x1,y1 = x1c + (x1r - x1c) * self.pointLerp,y1c + (y1r - y1c) * self.pointLerp
            x2,y2 = x2c + (x2r - x2c) * self.pointLerp,y2c + (y2r - y2c) * self.pointLerp
            x3,y3 = x3c + (x3r - x3c) * self.pointLerp,y3c + (y3r - y3c) * self.pointLerp
        end

        local x1w,y1w = -hspread*1.5, 0
        local x2w,y2w = hspread*1.5, 0
        local x3w,y3w = 0, -vspread * 2

        local x1d,y1d = 0,0
        local x2d,y2d = 0,0
        local x3d,y3d = 0,0


        if meta.substate == 'whistle' then
            local l = 0.5 - math.abs(meta.substatecount*2 - 0.5)
            x1,y1 = x1c + (x1w - x1c) * l,y1c + (y1w - y1c) * l
            x2,y2 = x2c + (x2w - x2c) * l,y2c + (y2w - y2c) * l
            x3,y3 = x3c + (x3w - x3c) * l,y3c + (y3w - y3c) * l
        end
        if meta.substate == 'deadwait' then
            local l = math.min(meta.substatecount*2,1)
            x1,y1 = x1c + (x1d - x1c) * l,y1c + (y1d - y1c) * l
            x2,y2 = x2c + (x2d - x2c) * l,y2c + (y2d - y2c) * l
            x3,y3 = x3c + (x3d - x3c) * l,y3c + (y3d - y3c) * l
        end

        setCol('pDotsCircles',b)
        lg.circle('fill',x1,y1,3)
        lg.circle('fill',x2,y2,3)
        lg.circle('fill',x3,y3,3)
        setCol('pDotsLines',b)
        lg.line(x1,y1,x2,y2,x3,y3,x1,y1)
        --lg.circle('fill',x1l,y1l,3)
        --lg.circle('fill',x2l,y2l,3)
        --lg.circle('fill',x3l,y3l,3)
        lg.pop()
    else
        lg.setColor(1,1,1)
        --lg.rectangle('fill',self.x,self.y,self.w,self.h)
        local r = 3
        local spread=10
        for x=-r,r do
            local m = x /(2*r+1)
            if x%2==0 then
                lg.setColor(0.4,0.6,1)
            else
                lg.setColor(0.2,0.6,0.9)
            end
            lg.circle('fill',self.x+self.w/2 + m* self.w,self.y+self.h - 5 - (math.sin(self.x/20)+1)/2*spread*(math.cos(m*math.pi*2)+1),4)
        end
    end
    end
    --[[if self.bounceToPos then
        --lg.rectangle('fill',self.x,self.bounceToPos,self.w,self.h)
    end]]
end

function Collider:update(dt)
    if onScreen(self.x,self.y,self.w,self.h) then
    self.collided = {}
    self.ox, self.oy = self.x,self.y
    self.ys = self.ys + gravity *dt

    self.ogrounded = self.grounded

    if self.ys - gravity * dt <= 0 and self.ys >= 0 then
        self.bounceToPos = math.floor((self.y+self.h)/20 + 0.5)*20-self.h
    end

    if self.name == 'enemy' then
        if self.grounded then
            if self.dir == 'l' then
                if not touchingWall(self.x,self.y+self.h-2,5,5) then
                    self.dir = 'r'
                    self.x = self.ox
                end
            elseif self.dir == 'r' then
                if not touchingWall(self.x+self.w-5,self.y+self.h-2,5,5) then
                    self.dir = 'l'
                    self.x = self.ox
                end
            end

            if self.dir == 'r' then
                self.xs = 200
            elseif self.dir == 'l' then
                self.xs = -200
            end
            if self.dir == 'r!' then
                self.xs = 400
            elseif self.dir == 'l!' then
                self.xs = -400
            end
        else
            self.xs = 0
        end
    elseif self.name == 'player' then
        if lk.isDown('a') then
            self.pointLerp = self.pointLerp + (-1 - self.pointLerp) * 0.5^(dt*60)
        elseif lk.isDown('d') then
            self.pointLerp = self.pointLerp + (1 - self.pointLerp) * 0.5^(dt*60)
        else
            self.pointLerp = self.pointLerp * 0.5^(dt*60)
        end
    end

    -- check for collisions
    self.x = self.x + self.xs*dt
    self:wallCheck(true,false)
    self.y = self.y + self.ys*dt
    self.grounded = false
    self:wallCheck(false,true)

    if (self.collided['l'] and self.collided['r']) or (self.collided['u'] and self.collided['d']) then
        for i=0,20 do
            Particle.new(self.x+self.w/2,self.y+self.h/2,'playerDead')
        end
        self:squish()
    end
    end
end

function Collider:squish()
    self.x = -100
    sfx.hit:play()
    if self == p.col then
        loadSubState('deadwait')
    end
end

function Collider:wallCheck(h,v)
    local p = self
    for i,o in pairs(walls) do
        if o.ox then
            local lcross = p.x + p.w > o.x and p.ox + p.w <= o.ox
            local rcross = p.x < o.x + o.w and p.ox >= o.ox + o.w
            local ucross = p.y + p.h >= o.y and p.oy + p.h <= o.oy
            local dcross = p.y < o.y + o.h and p.oy >= o.oy + o.h
            local vstrip = p.ox+p.w > o.x and p.ox < o.ox+o.w
            local hstrip = p.oy+p.h > o.y and p.oy < o.oy+o.h
            if hstrip and h then
                if lcross and rcross then
                    if o.x > p.x then
                        o:push(self,'r')
                    else
                        o:push(self,'l')
                    end
                elseif lcross then
                    o:push(self,'l')
                elseif rcross then
                    o:push(self,'r')
                end
            elseif vstrip and v then
                if ucross and dcross then
                    if o.y > p.y then
                        o:push(self,'d')
                    else
                        o:push(self,'u')
                    end
                elseif ucross then
                    o:push(self,'u')
                elseif dcross then
                    o:push(self,'d')
                end
            else
                if (lcross or rcross) and dcross then
                    o:push(self,'d')
                end
                if (lcross or rcross) and ucross then
                    o:push(self,'u')
                end
            end
        end
    end
end