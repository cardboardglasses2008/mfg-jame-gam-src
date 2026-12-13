function tryLayer(map,layerName,loader)
    for d,l in pairs(map.layers) do
        if l.name == layerName then
            for i,o in pairs(l.objects) do
                loader(o)
            end
        end
    end
end

function loadMap(filename)
    walls = {}
    colliders = {}
    weeds = {}
    p = {battery = 1, speed = 300, slowspeed = 100, jump = {active=false, speed = -400, stopControl = 0.6}}
    local map = require(filename)
    local function loadWalls(o)
        table.insert(walls,Wall.new(o.x,o.y,o.width,o.height,o.properties))
    end
    local function loadStart(o)
        p.col = Collider.new(o.x,o.y,20,30,'player')
        if meta.saveX == -1 then meta.saveX, meta.saveY = o.x,o.y end
    end
    local function loadLifts(o)
        table.insert(walls,Wall.new(o.x,o.y+o.height-20,o.width,20,{liftTo = o.y,liftFrom = o.y+o.height-20,goal = o.properties.goal}))
    end
    local function loadWeeds(o)
        Weed.new(o.x,o.y)
    end
    local function loadBaddies(o)
        e = Collider.new(o.x,o.y,30,30,'enemy')
        if o.properties.right then e.dir = 'r'
        else e.dir = 'l' end
    end
    local function loadWeedZones(o)
        for b,w in pairs(weeds) do
            local match = false
            if rectPoint(o.x,o.y,o.width,o.height,w.x,w.y) then
                match = true
            end
            for i,p in pairs(w.boxes) do
                if rectOverlap(p.x,p.y,p.w,p.h,o.x,o.y,o.width,o.height) then
                    match = true
                end
            end
            if match then
                local already = false
                for q,g in pairs(w.boxes) do
                    if (g.x==o.x and g.y==o.y and g.w==o.width and g.h==o.height) then
                        already = true
                    end
                end
                if not already then
                    research = true
                    table.insert(w.boxes,{x=o.x,y=o.y,w=o.width,h=o.height})
                end
            end
        end
    end
    tryLayer(map,'lifts',loadLifts)
    tryLayer(map,'walls',loadWalls)
    tryLayer(map,'spawn',loadStart)
    tryLayer(map,'weeds',loadWeeds)
    tryLayer(map,'baddies',loadBaddies)

    local research = true
    for i=0,30 do
        research = false
        tryLayer(map,'weedzones',loadWeedZones)
    end
    
    camx = math.floor(p.col.x / sw)*sw
    camy = math.floor(p.col.y / sh)*sh
end

function reloadMap(filename)
    colliders = {}
    weeds = {}
    p = {battery = 1, savedBattery = p.savedBattery, speed = 300, jump = {active=false, speed = -400, stopControl = 0.6}}
    local map = require(filename)
    local function loadStart(o)
        p.col = Collider.new(o.x,o.y,20,30,'player')
        if meta.saveX == -1 then meta.saveX, meta.saveY = o.x,o.y end
    end
    local function loadWeeds(o)
        Weed.new(o.x,o.y)
    end
    local function loadBaddies(o)
        e = Collider.new(o.x,o.y,30,30,'enemy')
        if o.properties.right then e.dir = 'r'
        else e.dir = 'l' end
    end

    for i,o in pairs(walls) do
        if o.p.liftTo then
            if not (o.p.state =='locked' and o.p.goal) then o.y = o.p.liftFrom o.p.state = 'unlifting' end
        end
        if (o.p.weedwall) then o.hide = false
            o.vanishTimer = 0
        end
    end
    local function loadWeedZones(o)
        for b,w in pairs(weeds) do
            local match = false
            if rectPoint(o.x,o.y,o.width,o.height,w.x,w.y) then
                match = true
            end
            for i,p in pairs(w.boxes) do
                if rectOverlap(p.x,p.y,p.w,p.h,o.x,o.y,o.width,o.height) then
                    match = true
                end
            end
            if match then
                local already = false
                for q,g in pairs(w.boxes) do
                    if (g.x==o.x and g.y==o.y and g.w==o.width and g.h==o.height) then
                        already = true
                    end
                end
                if not already then
                    research = true
                    table.insert(w.boxes,{x=o.x,y=o.y,w=o.width,h=o.height})
                end
            end
        end
    end
    tryLayer(map,'spawn',loadStart)
    tryLayer(map,'weeds',loadWeeds)
    tryLayer(map,'baddies',loadBaddies)
    for i=0,30 do
        tryLayer(map,'weedzones',loadWeedZones)
    end
    
    camx = math.floor(p.col.x / sw)*sw
    camy = math.floor(p.col.y / sh)*sh
end
