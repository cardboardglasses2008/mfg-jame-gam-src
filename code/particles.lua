Particle = {}
Particle.__index = Particle

function Particle.new(x,y,name)
    local o = {x=x,y=y,name=name,t=0}
    setmetatable(o,Particle)
    if name == 'playerDead' then
        o.d = math.random(0,100)/50 * math.pi
    end
    table.insert(particles,o)
end

function Particle:update(dt)
    if self.name == 'playerDead' then
        self.x = self.x + math.sin(self.d)*60*dt
        self.y = self.y + math.cos(self.d)*60*dt
        self.t = math.min(self.t + dt/2,0.2)
        if self.t == 0.2 then
            self.dead = true
        end
    end
end

function Particle:draw()
    if self.name == 'playerDead' then
        lg.circle('fill',self.x,self.y,(0.2 - self.t)*20)
    end
end