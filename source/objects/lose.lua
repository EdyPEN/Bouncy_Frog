local loses = {}

function CreateLose(World, x, y, w, h)
    local lose = {}
    lose.body = love.physics.newBody(World, x + (w/2), y + (h/2),"static")
    lose.shape = love.physics.newRectangleShape(w, h)
    lose.fixture = love.physics.newFixture(lose.body, lose.shape, 1)

    lose.fixture:setSensor(true)
    lose.fixture:setUserData("lose")

    table.insert(loses, lose)
end

function CleanLose()
    for _, obj in ipairs(loses) do
        obj.body:destroy()
    end
    loses = {}
end