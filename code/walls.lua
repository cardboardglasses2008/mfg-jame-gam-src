Wall = {liftSpeed = 200}
Wall.__index = Wall

function Wall.new(x,y,w,h,p)
    local o = {x=x,y=y,w=w,h=h,p=p or {}}
    if p.trampoline then o.swing = 0 end
    if p.weedwall then o.vanishTimer = 0 end
    setmetatable(o,Wall)
    return o
end

function Wall:draw()
    if onScreen(self.x,self.y,self.w,self.h) then
        local inTutorial = meta.substate == 'tutorial' or meta.substate == 'microSling' or meta.substate == 'unMicroSling' or meta.substate == 'microWhistle' or meta.substate == 'tutorialIn'
    if self.p.weedwall then
        if self.hide then
            self.vanishTimer = self.vanishTimer + love.timer.getDelta()
        end
        local function stencil()
            lg.rectangle('fill',self.x,self.y,self.w,self.h)
        end

        local function tentacles()
            local maxWidth = 50
            local count = math.floor(self.w/maxWidth) + 1
            local width = self.w/count
            local maxSegHeight = 30
            local segCount = math.floor(self.h/maxSegHeight) + 1
            local height = self.h/segCount

            local gradient = -self.h/(width/2)
            local count =0
            lg.push()
            for x=0,self.w - width,width do
                lg.push()
                if self.p.rotate then
                    lg.translate(self.x + self.w,self.y+x)
                    lg.rotate(math.pi/2)
                else
                    lg.translate(self.x+x,self.y)
                end
                if count%2 == 0 then
                    lg.translate(0,self.h)
                    lg.scale(1,-1)
                end
                local n = math.max(math.min(self.vanishTimer*2 - count,1),0)
                lg.translate(0,-self.h * n^2)
                lg.shear(math.sin(f*7 + count) * n/5,0)
                for y=0,self.h-height,height do
                    local ux1,uy1 = 0-y/gradient,y
                    local ux2,uy2 = 0+width + y/gradient,y
                    local lx1,ly1 = 0-(y+height)/gradient,y+height
                    local lx2,ly2 = 0+width + (y+height)/gradient,y+height

                    local base = f
                    local u = 1
                    if self.vanishTimer*4 - count > 0 then
                        u = f
                    end
                    local a1,a2,a3,a4 = base + ux1 + u*uy1, base + ux2 + u*uy2, base + lx1 + u*ly1, base + lx2 + u*ly2
                    local wu, wl = 0.5 - math.abs(0.5 - y/self.h), 0.5 - math.abs(0.5 - (y+height)/self.h)

                    wu,wl = wu*6,wl*6

                    ux1 = ux1 + math.sin(a1)*wu
                    uy1 = uy1 + math.cos(a1)*wu
                    ux2 = ux2 + math.sin(a2)*wu
                    uy2 = uy2 + math.cos(a2)*wu
                    lx1 = lx1 + math.sin(a3)*wl
                    ly1 = ly1 + math.cos(a3)*wl
                    lx2 = lx2 + math.sin(a4)*wl
                    ly2 = ly2 + math.cos(a4)*wl
                    lg.polygon('fill',ux1,uy1,ux2,uy2,lx2,ly2,lx1,ly1)
                end
                count = count+1
                lg.pop()
            
            end
            lg.pop()
        end
        lg.push()
        lg.stencil(tentacles,'replace',1)
        lg.stencil(stencil,'increment',1,true)
        lg.setStencilTest('greater',1)
        local imgScale = 2
        lg.setColor(0.5,0.8,0.7)
        for x=trunc(self.x,128*imgScale),self.x+self.w,128*imgScale do
            for y=trunc(self.y,128*imgScale),self.y+self.h,128*imgScale do
                lg.draw(imgs.weedDust,x,y,0,imgScale)
            end
        end
        lg.setStencilTest()
        lg.pop()
    elseif self.p.liftTo then
        local margin = 5
        local width = 10
        setCol('railBack')
        bevelBox2(self.x+20,self.p.liftTo+margin,width,self.p.liftFrom - self.p.liftTo - margin*2+ self.h/2,width,4)
        bevelBox2(self.x+self.w-20 - width,self.p.liftTo+margin,width,self.p.liftFrom - self.p.liftTo - margin*2+ self.h/2,width,4)
        setCol('railFront')
        bevelBoxDotted(self.x+20,self.p.liftTo+margin,width,self.p.liftFrom - self.p.liftTo - margin*2 + self.h/2,width,-self.y)
        bevelBoxDotted(self.x+self.w-20 - width,self.p.liftTo+margin,width,self.p.liftFrom - self.p.liftTo - margin*2+ self.h/2,width,self.y)
        setCol('lift')
        lg.rectangle('fill',self.x,self.y,self.w,self.h)
        local function stencil() 
            lg.rectangle('fill',self.x,self.y,self.w,self.h)
        end
        lg.stencil(stencil,'replace',1)
        lg.setStencilTest('equal',1)
        lg.setColor(0.9,0.9,0.9,0.4)
        for i=1,self.w/15 do
            local w = 8
            local o = (self.y * (i/10)^2)%(self.w - w)
            lg.rectangle('fill',self.x - w + o,self.y,w,self.h)
        end
        lg.setStencilTest()
        local m = 4
        setCol('lift')
        lg.rectangle('fill',self.x+m,self.y+m,self.w-m*2,self.h-m*2)
        lg.push()
        lg.translate(self.w/2 + self.x, self.h/2 + self.y)
        local hspread = 5
        local vspread = 5
        local gap = 2
        if self.p.state ~= 'lifting' then
            setCol('lightsOff')
        else
            setCol('lightsOn')
        end
        lg.polygon('fill',-hspread,-gap, hspread, -gap, 0, -vspread)
        if self.p.state ~= 'unlifting' then
            setCol('lightsOff')
        else
            setCol('lightsOn')
        end
        lg.polygon('fill',-hspread,gap, hspread, gap, 0, vspread)
        lg.pop()
    elseif self.p.bridge then
        if inTutorial then
            for x=self.x,self.x+self.w,4 do
                lg.rectangle('fill',x,self.y,2,2)
            end
        else
            setCol('grass')
            for x=self.x,self.x+self.w,4 do
                local h =3+math.sin(x+f/40)
                for i,o in pairs(colliders) do
                    local spread = 15
                    if rectOverlap(o.x,o.y,o.w,o.h,x-spread,self.y-4,spread*2,4) then
                        h =2
                    end
                end
                lg.circle('fill',x,self.y-h,h)
            end
        end
    elseif self.p.trampoline then
        self.swing = math.max(self.swing - 0.1,0)
        setCol('trampoline')
        for x=self.x,self.x+self.w,3 do
            lg.circle('fill',x,self.y + math.sin((x-self.x)/self.w * math.pi) * math.sin(self.swing) * 3,2)
        end
        local function stencil()
            lg.rectangle('fill',self.x,self.y,self.w,self.h)
        end
        local function stencil2()
            -- (w/2)^2 + h^2 = r^2
            -- lets also say r-h = 10, r = h+10
            -- (w/2)^2 + h^2 = h^2 + gh + g^2
            -- (w/2)^2 = gh + g^2
            -- (w/2)^2/g - g = h
            local gap = 10
            local h = (self.w/2)^2 / gap - gap
            local r = math.sqrt(h^2 + (self.w/2)^2)
            lg.circle('fill',self.x+self.w/2,self.y-h,r)
        end
        lg.stencil(stencil,'replace',1)
        lg.stencil(stencil2,'replace',0,true)
        lg.setStencilTest('equal',1)
        local imgScale = 2
        lg.setColor(1,1,1)
        for x=trunc(self.x,128*imgScale),self.x+self.w,128*imgScale do
            for y=trunc(self.y,128*imgScale),self.y+self.h,128*imgScale do
                lg.draw(imgs.bigRock,x,y,0,imgScale)
            end
        end
        lg.setShader(randoShader)
        for x=trunc(self.x,64*imgScale),self.x+self.w,64*imgScale do
            for y=trunc(self.y,64*imgScale),self.y+self.h,64*imgScale do
                lg.draw(imgs.smallRock,x,y,0,imgScale)
            end
        end
        lg.setShader()
        lg.setStencilTest()
    elseif inTutorial then
        lg.setColor(1,1,1)
        local function stencil()
            lg.rectangle('fill',self.x,self.y,self.w,self.h)
        end
        local imgScale = 2
        lg.setColor(1,1,1)
        lg.stencil(stencil)
        lg.setStencilTest('equal',1)
        for x=trunc(self.x,128*imgScale),self.x+self.w,128*imgScale do
            for y=trunc(self.y,128*imgScale),self.y+self.h,128*imgScale do
                lg.draw(imgs.scienceDust,x,y,0,imgScale)
            end
        end
        lg.setStencilTest()
    else
        local function stencil()
            lg.rectangle('fill',self.x,self.y,self.w,self.h)
        end
        lg.stencil(stencil,'replace',1)
        lg.setStencilTest('equal',1)
        local imgScale = 2
        lg.setColor(1,1,1)
        for x=trunc(self.x,128*imgScale),self.x+self.w,128*imgScale do
            for y=trunc(self.y,128*imgScale),self.y+self.h,128*imgScale do
                lg.draw(imgs.bigRock,x,y,0,imgScale)
            end
        end
        lg.setShader(randoShader)
        for x=trunc(self.x,64*imgScale),self.x+self.w,64*imgScale do
            for y=trunc(self.y,64*imgScale),self.y+self.h,64*imgScale do
                lg.draw(imgs.smallRock,x,y,0,imgScale)
            end
        end
        lg.setShader()
        lg.setStencilTest()
        setCol('grass')
        if not touchingWall(self.x,self.y-2,self.w,2) then
            for x=self.x,self.x+self.w,4 do
                local h =3+math.sin(x+f/40)
                for i,o in pairs(colliders) do
                    local spread = 15
                    if rectOverlap(o.x,o.y,o.w,o.h,x-spread,self.y-4,spread*2,4) then
                        h =2
                    end
                end
                lg.circle('fill',x,self.y-h,h)
            end
        end
    end
    end
end

function Wall:update(dt)
    if onScreen(self.x,self.y,self.w,self.h) then
    self.ox = self.x
    self.oy = self.y
    if self.p.liftTo then
        if self.p.state == 'lifting' then
            self.y = self.y - self.liftSpeed*dt
            self.p.liftCool = self.p.liftCool - dt*60
            if self.p.liftCool < 0 then
                self.p.state = 'unlifting'
            end
            if self.y < self.p.liftTo then
                self.y = self.p.liftTo
                self.p.state = 'locked'
                self.p.newLock = true
                if meta.substate == 'liftRide' then
                    loadSubState('checkpoint')
                    sfx.charge:play()
                    p.savedBattery = p.savedBattery + p.battery
                end
                sfx.move:stop()
            end
        elseif self.p.state == 'unlifting' then
            self.y = self.y + self.liftSpeed*dt
            if self.y > self.p.liftFrom then
                self.y = self.p.liftFrom
                self.p.state = 'static'
                sfx.move:stop()
            end
        elseif self.p.state == 'locked' then
            self.p.newLock = false
        end
    elseif self.p.weedwall and not self.hide then
        local ox,oy = camx,camy
        camx,camy = math.floor(self.x/sw)*sw,math.floor(self.y/sh)*sh
        if weedsOnscreen() == 0 then
            self.hide = true
            sfx.open:play()
        end
        camx,camy = ox,oy
    end
    end
end

function Wall:push(a,dir)
    if self.hide then
        return 0
    end
    if self.p.bridge and dir~='u' then
        return 0
    end
    a.collided[dir] = true
    if dir=='l' then
        if a.name == 'enemy' then
            a.dir = 'l'
        end
        a.xs =0
        a.x = self.x - a.w
    elseif dir=='r' then
        if a.name == 'enemy' then
            a.dir = 'r'
        end
        a.xs =0
        a.x = self.x + self.w
    elseif dir=='u' then
        if a == p.col then
            p.jump.active = false
        end
        a.y = self.y - a.h
        if self.p.trampoline then
            -- s = ut + 0.5*at^2
            -- s = u*t - 0.5*gravity*t^2
            -- and: v = u + at, 0 = u + gravity*t
            -- t = -u/gravity

            -- p.y - p.bounceToPos = - u^2 / gravity - 0.5*gravity * (u^2/gravity^2)
            -- p.y - p.bounceToPos = - u^2 / gravity - 0.5*u^2/gravity
            -- p.y - p.bounceToPos = 0.5u^2/gravity
            -- sqrt(2*gravity(p.y - p.bounceToPos)) = 
            a.ys = -math.sqrt(2*gravity*(a.y - a.bounceToPos)) - 20
            sfx.bounce:stop()
            sfx.bounce:play()
            self.swing = math.pi
        else
            if not a.ogrounded then
                sfx.land:play()
            end
            a.grounded = true
            a.ys = 0
        end
        if self.p.liftTo and a==p.col then
            if self.p.state~='locked' and self.p.goal then
                loadSubState('liftRide')
            end
            if (self.p.state~='locked' or self.p.newLock) then
                self.p.state = 'lifting'
                self.p.liftCool = 2
                a.ys = -self.liftSpeed
                sfx.move:play()
            end
        end
    elseif dir=='d' then
        a.y = self.y + self.h
        a.ys =0
    end
end