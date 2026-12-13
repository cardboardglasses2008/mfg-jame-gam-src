function loadState(state)
    meta.statecount = 0
    meta.substatecount = 0
    meta.state = state
    if meta.state == 'game' then
        if meta.substate == 'tutorialIn' then
            loadMap(tutorialMap)
            tutorial.cursor = 1
            tutorial.charCount = 0
            tutorial.bugHit = {}
        else
            loadMap(currentMap)
            p.savedBattery = 0
            sfx.ambience:play()
        end
    end
end
function loadSubState(state)
    meta.substatecount = 0
    meta.substate = state
    if state == 'deadwait' then
        sfx.powerDown:play()
    end
    sfx.poison:stop()
    if state == 'pause' then
        sfx.move:stop()
    end
end

function love.load()
    require 'code/map'
    require 'code/walls'
    require 'code/colliders'
    require 'code/weeds'
    require 'code/logic'
    require 'code/graphics'
    require 'code/particles'
    lg = love.graphics
    lk = love.keyboard
    lg.setDefaultFilter('nearest','nearest')
    gravity = 900

    sw,sh = love.window.getMode()

    randoShader = lg.newShader([[vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords)
    {
        float y = fract(sin(texture_coords.x + texture_coords.y*10.0)*100000.0);
        vec4 t = Texel(tex, texture_coords);
        return vec4(t.r,t.g,t.b,y/2.0);
    }]])
    shadowShader = lg.newShader([[vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords)
    {
        vec3 col = vec3(0.2,0.3,0.3);
        vec4 t = Texel(tex, texture_coords);
        return vec4(col.r,col.g,col.b,t.a);
    }]])
    bgShader = lg.newShader([[
    uniform float f;
    vec4 effect( vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords )
    {
        float truncY = float(int(texture_coords.y * 300.0)) / 300.0;
        float truncX = float(int(texture_coords.x * 400.0)) / 400.0;
        float off = float(int(sin(truncY*6.0 + f*0.02 + truncX*5.0) * 8.0 /2.0))*2.0 ;
        vec2 newCoords = vec2(texture_coords.x + float(off)/800.0,texture_coords.y);
        vec4 texcolor = Texel(tex, newCoords);
        if (Texel(tex, texture_coords).rgb == vec3(0.0)) {
             // a discarded pixel wont be applied as the stencil.
             discard;
        }
        return texcolor * color;
    }]])

    currentMap = 'maps/level'
    tutorialMap = 'maps/tutorial'

    meta = {
        state = 'game',
        substate = 'play',
        statecount = 0,
        substatecount = 0,
    }

    imgs = {
        smallRock = lg.newImage('graphics/stoneSmall.png'),
        bigRock = lg.newImage('graphics/bgdust.png'),
        weedDust = lg.newImage('graphics/weed.png'),
        scienceDust = lg.newImage('graphics/science.png'),
        title = lg.newImage('graphics/title.png'),
        bgEnding = lg.newImage('graphics/endingbg.png'),
        fgEnding = lg.newImage('graphics/endingfg.png'),
    }
 
    colours = {
        grass = newCol(120,130,140),
        trampoline = newCol(20,150,230),
        weedTentacles = newCol(120,130,140),
        railBack = newCol(20,10,40),
        railFront = newCol(100,20,80),
        lift = newCol(200,200,200),
        lightsOff = newCol(30,30,30),
        lightsOn = newCol(230,200,30),

        pBeltOuter = newCol(130,100,80),

        pBeltInner = newCol(140,180,150),
        pDotsCircles = newCol(240,220,220),
        pDotsLines = newCol(160,120,120),
    }

    tutorial= {
        script = {
            'Introducing the AutoGarden 2000!',
            'With its high speed conveyor belts, it\ncan cross your garden in a matter of\nminutes!\n(A + D)',
            'It can also climb staircases, or jump\nover difficult terrain.\n(W)',
            'If it spots an invasive species of bug, it can pluck it off the flowers!\n(J)',
            'Too many bugs to pluck? You can always use its whistle!\n(K)',
            'Warning: The AutoGarden 2000, will,\nwhen in emergency power mode, react\nvery strongly to radioactivity and\nhave its battery drain very quickly.\nNot really worth worrying about thoug'
        },
        flowers = {
            {x=380,y=400},
            {x=260,y=400},
        },
        cursor = 1,
        charCount = 0,
    }

    wallShadows = lg.newCanvas(sw,sh)

    f=0

    res = 2

    bgCanvas = lg.newCanvas(sw/res,sh/res)
    lg.setCanvas(bgCanvas)
    for x=0,sw/res do
        for y=0,sw/res do
            if math.random(0,1) == 1 then
                lg.rectangle('fill',x,y,1,1)
            end
        end
    end
    lg.setCanvas()

    goalPos = 6600

    particles = {}
    lg.setFont(lg.newFont('PixelOperator.ttf',40))

    sfx = {
        jump = love.audio.newSource('sfx/jump2.wav','static'),
        microJump = love.audio.newSource('sfx/jump3.wav','static'),
        move = love.audio.newSource('sfx/move.wav','static'),
        open = love.audio.newSource('sfx/open.wav','static'),
        land = love.audio.newSource('sfx/land.wav','static'),
        powerDown = love.audio.newSource('sfx/powerdown.wav','static'),
        charge = love.audio.newSource('sfx/recharge.wav','static'),
        hit = love.audio.newSource('sfx/hit.wav','static'),
        whistle = love.audio.newSource('sfx/whistle.wav','static'),
        poison = love.audio.newSource('sfx/poison.wav','static'),
        latch = love.audio.newSource('sfx/latcher.wav','static'),
        microLatch = love.audio.newSource('sfx/slowlatcher.wav','static'),
        pluck = love.audio.newSource('sfx/pluck.wav','static'),
        type = love.audio.newSource('sfx/type.wav','static'),
        whitenoise = love.audio.newSource('sfx/whitenoise.wav','static'),
        start = love.audio.newSource('sfx/start.wav','static'),
        bounce = love.audio.newSource('sfx/bounce.wav','static'),
        ambience = love.audio.newSource('sfx/ambience.ogg','static'),
    }
    sfx.poison:setLooping(true)
    sfx.move:setLooping(true)
    sfx.charge:setLooping(true)
    sfx.ambience:setLooping(true)
    loadState(meta.state)
end

function love.keypressed(k)
    if meta.state == 'game' and meta.substate == 'play' and meta.statecount > 0.5 then
        if k=='w' and p.coyote > 0 and p.battery>0 then
            p.jump.active = true
            --p.battery = p.battery - 0.02
            p.coyote = 0
            p.col.ys = p.jump.speed
            sfx.jump:stop()
            sfx.jump:play()
        end
        if k=='j' and p.battery>0 then
            sfx.latch:play()
            p.coyote = 0
            p.slingTarget = nil
            for i,o in pairs(colliders) do
                if o.name == 'enemy' and o.x>camx and o.x<camx + sw and o.y>camy and o.y<camy+sh then
                    if not p.slingTarget then
                        p.slingTarget = o
                    end
                    if math.sqrt((p.slingTarget.x - p.col.x)^2 + (p.slingTarget.y - p.col.y)^2) > math.sqrt((o.x - p.col.x)^2 + (o.y - p.col.y)^2) then
                        p.slingTarget = o
                    end
                end
            end
            if p.slingTarget then
                p.battery = p.battery - 0.06
                loadSubState('sling')
                p.sx,p.sy = p.col.x,p.col.y
            end
        end
        if k=='k' and p.coyote > 0 and p.battery>0 then
            p.coyote = 0
            p.battery = p.battery - 0.06
            for i,o in pairs(colliders) do
                if o.name == 'enemy' and o.x>camx and o.x<camx + sw and o.y>camy and o.y<camy+sh then
                    if o.x+o.w/2>p.col.x+p.col.w/2 then
                        o.dir = 'r!'
                    else
                        o.dir = 'l!'
                    end
                end
            end
            loadSubState('whistle')
            sfx.whistle:play()
        end
        if k=='r' then
            loadSubState('deadwait')
        end
        if k=='escape' then
            meta.pauseCursor = 0
            loadSubState('pause')
        end
    elseif meta.state == 'title' and meta.substate ~= 'titleOut' then
        meta.saveX = -1
        meta.saveY = -1
        loadSubState('titleOut')
        sfx.start:play()
    elseif meta.state == 'game' and meta.substate == 'tutorial' then
        if k=='w' and p.col.grounded and tutorial.cursor > 2 then
            p.col.ys = -300
            sfx.microJump:play()
        end
        if k=='j' and tutorial.cursor == 4 then
            p.slingTarget = tutorial.flowers[1]
            loadSubState('microSling')
            sfx.microLatch:play()
        end
        if k=='k' and tutorial.cursor == 5 then
            loadSubState('microWhistle')
            sfx.whistle:play()
        end
    elseif meta.state == 'game' and meta.substate == 'pause' then
        if k=='escape' then
            loadSubState('play')
        end
        if k=='w' and meta.pauseCursor == 1 then
            sfx.microJump:stop()
            sfx.microJump:play()
            meta.pauseCursor = 0
        end
        if k=='s' and meta.pauseCursor == 0 then
            sfx.microJump:stop()
            sfx.microJump:play()
            meta.pauseCursor = 1
        end
        if k=='return' or k=='z' then
            sfx.hit:stop()
            sfx.hit:play()
            if meta.pauseCursor == 0 then
                love.audio.setVolume(1 - love.audio.getVolume())
            else
                loadSubState('play')
            end
        end
    end
end
function love.keyreleased(k)
    if meta.state == 'game' and meta.substate == 'play' then
        if k=='w' and p.jump.active then
            p.jump.active = false
            p.col.ys = math.max(p.col.ys, p.jump.speed * (1-p.jump.stopControl))
        end
    end
end

function input(c)
    return lk.isDown(c) and p.battery > 0
end

function love.update(dt)
    if meta.substate ~= 'pause' then
        f=f+dt
        sfx.ambience:setVolume(1)
    else
        sfx.ambience:setVolume(0.5)
    end
    meta.substatecount = meta.substatecount + dt
    meta.statecount = meta.statecount + dt
    if meta.state == 'game' then
        if meta.substate == 'play' and meta.statecount > 0.5 then
            playerInWeeds = false
            p.battery = p.battery - 0.05*dt

            if input('a') then
                p.col.xs = p.col.xs + ( - p.speed - p.col.xs) * 0.05^(dt*60)
                --p.battery = p.battery - 0.01*dt
            elseif input('d') then
                p.col.xs = p.col.xs + (   p.speed - p.col.xs) * 0.05^(dt*60)
                --p.battery = p.battery - 0.01*dt
            elseif p.col.grounded then
                p.col.xs = p.col.xs * 0.7^(dt * 60)
            else
                p.col.xs = p.col.xs * 0.95^(dt * 60)
            end
            for i,o in pairs(walls) do
                o:update(dt)
            end
            for i,o in pairs(colliders) do
                o:update(dt)
            end
            for i,o in pairs(weeds) do
                o:update(dt)
            end

            if playerInWeeds then
                if not sfx.poison:isPlaying() then
                    sfx.poison:play()
                end
            else
                sfx.poison:stop()
            end

            if not p.coyote then p.coyote = 0 end
            if p.col.grounded then p.coyote = 0.1
            else
                p.coyote = math.max(p.coyote - dt,0)
            end

            p.battery = math.max(p.battery,0)
            if p.battery == 0 then
                loadSubState('deadwait')
            end
            if meta.checkpointCount then
                meta.checkpointCount = math.min(200,meta.checkpointCount + dt)
            end
            if p.col.y < goalPos then
                p.battery = p.battery - 0.5*dt
            end
        elseif meta.substate == 'deadwait' and meta.substatecount > 1 then
            if p.col.y < goalPos then
                sfx.ambience:stop()
                if meta.substatecount > 8 then
                    loadState('title')
                    loadSubState('play')
                end
            else
                meta.state = 'game'
                meta.statecount = 0
                reloadMap(currentMap)
                loadSubState('play')
                p.col.x = meta.saveX
                p.col.y = meta.saveY
            end
        elseif meta.substate == 'tutorial' then
            if tutorial.cursor > 1 then
                if input('a') then
                    p.col.xs = p.col.xs + ( - p.slowspeed - p.col.xs) * 0.05^(dt*60)
                    --p.battery = p.battery - 0.01*dt
                elseif input('d') then
                    p.col.xs = p.col.xs + (   p.slowspeed - p.col.xs) * 0.05^(dt*60)
                    --p.battery = p.battery - 0.01*dt
                elseif p.col.grounded then
                    p.col.xs = p.col.xs * 0.7^(dt * 60)
                end
            end
            for i,o in pairs(walls) do
                o:update(dt)
            end
            for i,o in pairs(colliders) do
                o:update(dt)
            end
            
            tutorial.charCount = tutorial.charCount + dt*30
            if math.floor(tutorial.charCount) < tutorial.script[tutorial.cursor]:len() and math.floor(tutorial.charCount) > math.floor(tutorial.charCount - dt*30) then
                sfx.type:stop()
                sfx.type:play()
            end
            if tutorial.cursor == 1 then
                if tutorial.charCount >= 100 then
                    tutorial.cursor = tutorial.cursor + 1
                    tutorial.charCount = 0
                end
            elseif tutorial.cursor == 2 and p.col.x > 500 then
                if tutorial.charCount >= 100 then
                    tutorial.cursor = tutorial.cursor + 1
                    tutorial.charCount = 0
                end
            elseif tutorial.cursor == 3 and p.col.x < 500 and p.col.y < 400 then
                if tutorial.charCount >= 100 then
                    tutorial.cursor = tutorial.cursor + 1
                    tutorial.charCount = 0
                end
            elseif tutorial.cursor == 6 then
                if tutorial.charCount >= tutorial.script[6]:len() then
                    loadState('staticScare')
                    sfx.whitenoise:play()
                end
            end
        elseif meta.substate == 'microSling' then
            local s = 2

            local t = 2*(meta.substatecount*s)^2 - s*meta.substatecount
            if t>1 then
                loadSubState('unMicroSling')
                tutorial.cursor = tutorial.cursor + 1
                tutorial.charCount = 0
            end
        elseif meta.substate == 'unMicroSling' then
            tutorial.bugHit[1] = true
            local s = 2

            local t = 2*(meta.substatecount*s)^2 - s*meta.substatecount
            if t>1 then
                sfx.microLatch:stop()
                loadSubState('tutorial')
            end
        elseif meta.substate == 'sling' then
            local s = 2

            local t = 2*(meta.substatecount*s)^2 - s*meta.substatecount
            local te = 0.5
            p.col.x = p.sx + (p.slingTarget.x - p.sx) * t
            p.col.y = p.sy + (p.slingTarget.y - p.sy) * t
            if t>1 then
                sfx.latch:stop()
                p.col.x = p.slingTarget.x
                p.col.y = p.slingTarget.y
                p.col.xs,p.col.ys = (p.slingTarget.x - p.sx)*te ,(p.slingTarget.y - p.sy) * te
                loadSubState('play')
                p.slingTarget:squish()
            end
        elseif meta.substate == 'liftRide' then
    
            local goalx=nil
            for i,o in pairs(walls) do
                if o.p.liftTo and o.p.state == 'lifting' then
                    goalx = o.x+o.w/2-p.col.w/2
                    p.col.y = o.y - p.col.h
                end
            end
            p.col.x = p.col.x + (-(p.col.x) + goalx)*0.09

            p.col.xs = 0 -- p.col.xs * 0.9^(dt * 60)

            for i,o in pairs(walls) do
                o:update(dt)
            end
            p.col:update(dt)
            meta.checkpointCount = 0
        elseif meta.substate == 'checkpoint' then
            p.battery = math.min(p.battery+2*dt,1)
            for i,o in pairs(colliders) do
                o:update(dt)
            end
            p.col.ys = math.min(p.col.ys,0)
            meta.checkpointCount = meta.checkpointCount + dt
            if p.battery == 1 then
                sfx.charge:stop()
                loadSubState('play')
                meta.saveX = p.col.x
                meta.saveY = p.col.y
            end
        end 
        if meta.substate ~= 'sling' then
            camx = math.floor(p.col.x / sw)*sw
            camy = math.floor(p.col.y / sh)*sh
        end
    elseif meta.state == 'staticScare' then
        if meta.statecount > 0.5 then
            loadState('game')
            loadSubState('play')
            sfx.whitenoise:stop()
        end
    end
    for i,o in pairs(particles) do
        o:update(dt)
    end
    for i,o in pairs(particles) do
        if o.dead then
            table.remove(particles,i)
            break
        end
    end
end

function love.draw()
    lg.push()
    lg.translate(-100,-200)
    lg.scale(2,2)
    if meta.state == 'game' then
        if meta.substate == 'tutorialIn' then
            camy = -600 * math.max((1-meta.substatecount*2)^3,0)
            if (1-meta.substatecount*2)^3<= 0 then
                loadSubState('tutorial')
            end
        end
        camx = 0
        bgShader:send('f',f*60)
        lg.setShader(bgShader)
        lg.setColor(0.1,0.0,0.2)
        lg.draw(bgCanvas,0,0,0,2)
        lg.setShader()
        lg.push()
        lg.setColor(0.7,0.4,0.2,0.5)
        lg.rectangle('fill',0,0,800*p.battery,600)
        lg.translate(-camx,-camy)
        lg.setShader(bgShader)
        lg.setColor(1,1,1)
        local function stencil()
            lg.draw(imgs.bgEnding,0,goalPos - 600,0,2)
        end
        stencil()
        lg.stencil(stencil)
        lg.setStencilTest('equal',1)
        lg.setColor(1,1,1)
        lg.setShader()
        lg.draw(imgs.fgEnding,0,goalPos - 600,0,2)
        lg.setStencilTest()
        if meta.substate == 'tutorial' or meta.substate == 'microSling' or meta.substate == 'unMicroSling' or meta.substate == 'microWhistle' or meta.substate == 'tutorialIn' then
            lg.setColor(0.1,0.2,0.2)
            lg.rectangle('fill',180,280,440,280)
        end
        lg.setCanvas{wallShadows,stencil=true}
        lg.clear()
        lg.push()
        lg.translate(5,-5)
        for i,o in pairs(colliders) do
            o:draw()
        end
        for i,o in pairs(walls) do
            o:draw()
        end
        lg.pop()
        lg.setCanvas()
        lg.setShader(shadowShader)
        lg.draw(wallShadows,camx,camy)
        lg.setShader()
        for i,o in pairs(walls) do
            o:draw()
        end
        for i,o in pairs(weeds) do
            o:draw()
        end
        lg.setColor(1,1,1)
        for i,o in pairs(colliders) do
            o:draw()
        end
        for i,o in pairs(particles) do
            if not o.dead then
                o:draw()
            end
        end

        if meta.checkpointCount then
            local a = 0.8/(meta.checkpointCount*10)
            local spread = 800*(meta.checkpointCount/0.5)^2
            local spread2 = 800*((meta.checkpointCount-love.timer.getDelta())/0.5)^2
            lg.setColor(0,1,0,a)
            local function stencil()
                lg.circle('fill',p.col.x+p.col.w/2,p.col.y+p.col.h/2,spread2)
            end
            lg.stencil(stencil)
            lg.setStencilTest('equal',0)
            lg.circle('fill',p.col.x+p.col.w/2,p.col.y+p.col.h/2,spread)
            lg.setStencilTest()
        end

        lg.pop()
        if meta.substate == 'whistle' or meta.substate == 'microWhistle' then
            local a = 1-meta.substatecount/0.5
            local spread = 800*(meta.substatecount/0.5)^2
            lg.setColor(0,1,0,a)
            lg.rectangle('fill',p.col.x-camx+spread,0,5,600)
            lg.rectangle('fill',p.col.x-camx-spread,0,5,600)
            if meta.substate == 'microWhistle' then
                if math.abs(p.col.x - tutorial.flowers[2].x) < spread then
                    tutorial.bugHit[2] = true
                end
            end
            if meta.substatecount>0.5 then
                if meta.substate == 'whistle' then
                    loadSubState('play')
                else
                    tutorial.cursor = tutorial.cursor + 1
                    tutorial.charCount = 0
                    loadSubState('tutorial')
                end
            end
        end
        if meta.substate == 'tutorial' or meta.substate == 'microSling' or meta.substate == 'unMicroSling' or meta.substate == 'microWhistle' then
            for i,o in pairs(tutorial.flowers) do
                lg.setColor(1,1,1)
                for y=o.y-8,o.y,2 do
                    lg.circle('fill',o.x + math.sin(y/3+f + i),y,1)
                end
                lg.setColor(0.5,0.7,0.7)
                lg.circle('fill',o.x,o.y - 8,4)
            end

            lg.setColor(1,1,1)
            lg.printf(tutorial.script[tutorial.cursor]:sub(0,math.floor(tutorial.charCount)),100,50,600,'center')

            lg.setColor(0,0,0)
            if not tutorial.bugHit[1] then
                lg.circle('fill',tutorial.flowers[1].x+math.random(-3,3),tutorial.flowers[1].y+math.random(-3,3)-8,1)
            end
            if not tutorial.bugHit[2] then 
                for i=0,4 do
                    lg.circle('fill',tutorial.flowers[2].x+math.random(-3,3),tutorial.flowers[2].y+math.random(-3,3)-8,1)
                end
            end
        end
        if meta.substate == 'deadwait' and p.col.y < goalPos then
            lg.setColor(1,1,1)
            if meta.substatecount > 1 then
                lg.print('The end.',50,50)
            end
            if meta.substatecount > 2 then
                lg.print('You saved ' .. tostring(math.floor(p.savedBattery*100)/100) .. ' full charges.',50,150)
            end
            if meta.substatecount > 3 then
                if p.savedBattery > 4 then
                    lg.print('I didn\'t know that was possible.\nMy best was 3.98...',50,250)
                    -- my actual best is 4.26.
                elseif p.savedBattery > 3.2 then
                    lg.print('That\'s really good!',50,250)
                elseif p.savedBattery > 1.5 then
                    lg.print('That\'s pretty good.',50,250)
                else
                    lg.print('You can do better.',50,250)
                end
            end
        end

        if meta.substate == 'pause' then
            lg.setColor(0,0,0,0.5)
            lg.rectangle('fill',0,0,800,600)
            lg.setColor(1,1,1)
            lg.print('The game is paused.',50,50)
            if meta.pauseCursor == 0 then
                lg.print('> Toggle audio',100,150)
            else
                lg.print('Toggle audio',100,150)
            end
            if meta.pauseCursor == 1 then
                lg.print('> Resume',100,200)
            else
                lg.print('Resume',100,200)
            end
        end
    elseif meta.state == 'title' then
        bgShader:send('f',f*60)
        lg.setShader(bgShader)
        lg.setColor(0.1,0.0,0.2)
        lg.draw(bgCanvas,0,0,0,2)
        lg.setColor(1,1,1,math.min(math.max(meta.substatecount/0.3-1),1))
        if meta.substate == 'titleOut' then
            lg.push()
            lg.translate(0,-(20*meta.substatecount)^3)
            lg.setColor(1,1,1)
        end
        local tw = 391
        local th = 298
        lg.setShader()
        lg.draw(imgs.title,sw/2 - tw/2, sh/2 - th/2)
        if meta.substate == 'titleOut' then
            lg.pop()
            if meta.substatecount > 0.7 then
                loadSubState('tutorialIn')
                loadState('game')
            end
        end
        --lg.printf('MFG GAME BY SASHA EVANS!!!!!!!!',0,200,800,'center')
    elseif meta.state == 'staticScare' then

        res = 2

        lg.setColor(1,1,1)
        for x=0,sw/res do
            for y=0,sw/res do
                if math.random(0,1) == 1 then
                    lg.rectangle('fill',x*res,y*res,res,res)
                end
            end
        end
    end
    lg.pop()
end