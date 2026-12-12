function love.load()
    local moonshine = require("moonshine")
    effect = nil
    -- Chain the CRT and scanlines effects together
    effect = moonshine(moonshine.effects.crt)
            .chain(moonshine.effects.scanlines)
    -- Configure the CRT distortion parameters
    effect.crt.distortionFactor = {1.02, 1.02}
    effect.scanlines.opacity = 0.05

    love.math.setRandomSeed(os.time())
    local randY = love.math.random(200, love.graphics.getHeight() - 200)

    ball = {}
    ball.x = love.graphics.getWidth() / 2
    ball.y = randY
    ball.width, ball.height = 10, 10
    ball.Hspeed = 350
    ball.MaxHspeed = 500
    ball.Vspeed = 150
    ball.stop = true
    ball.timer = 3.5
    ball.paused = false
    ball.GameTimer = {seconds = 0, minutes = 0}

    local dir = love.math.random(0, 1)
    if dir == 0 then
        ball.Hspeed = -ball.Hspeed
    end

    player1 = {}
    player1.x = 50
    player1.y = love.graphics.getHeight() / 2
    player1.width, player1.height = 10, 50
    player1.speed = 300
    player1.score = 0


    player2 = {}
    player2.isbot = false
    player2.x = love.graphics.getWidth() - 50
    player2.y = love.graphics.getHeight() / 2
    player2.width, player2.height = 10, 50
    player2.speed = 300
    player2.score = 0

    state = {}
    state.menu = true
    state.play = false
    state.choose = false
    buttons = {}
    buttons.menu = {
        {text = "Play", x = love.graphics.getWidth() / 2 - 50, y = love.graphics.getHeight() / 2 - 25, width = 100, height = 50, func = function() changeGameState("choose") end},
        {text = "Exit", x = love.graphics.getWidth() / 2 - 50, y = love.graphics.getHeight() / 2 + 50, width = 100, height = 50, func = function() love.event.quit() end}}
    buttons.choose = {
        {text = "Bot", x = love.graphics.getWidth() / 2 - 200, y = love.graphics.getHeight() / 2 - 25, width = 100, height = 50, func = function() player2.isbot = true changeGameState("play") end},
        {text = "2 Players", x = love.graphics.getWidth() / 2 + 100, y = love.graphics.getHeight() / 2 - 25, width = 100, height = 50, func = function() player2.isbot = false changeGameState("play") end}
    }

    function changeGameState(states)
        state.menu = states == "menu"
        state.choose = states == "choose"
        state.play = states == "play"
    end

end
    
function love.update(dt)
    if state.menu then
        if love.mouse.isDown(1) then
            local mx, my = love.mouse.getPosition()
            for i, button in ipairs(buttons.menu) do
                if mx >= button.x and mx <= button.x + button.width and
                    my >= button.y and my <= button.y + button.height then
                    button.func()
                end
            end
        end
    elseif state.choose then
        if love.mouse.isDown(1) then
            local mx, my = love.mouse.getPosition()
            for i, button in ipairs(buttons.choose) do
                if mx >= button.x and mx <= button.x + button.width and
                    my >= button.y and my <= button.y + button.height then
                    button.func()
                end
            end
        end
    end

    if state.play then
        -- Timer logic
        if ball.stop and not ball.paused then
            ball.timer = ball.timer - dt
            if ball.timer < 1 then
                ball.timer = ball.timer - dt * 1.25
            end
            if ball.timer <= 0 then
                ball.stop = false
            end
        end
        
        -- Game timer
        if not ball.stop and not ball.paused then
            ball.GameTimer.seconds = ball.GameTimer.seconds + dt
            if ball.GameTimer.seconds >= 60 then
                ball.GameTimer.minutes = ball.GameTimer.minutes + 1
                ball.GameTimer.seconds = ball.GameTimer.seconds - 60
            end
        end

        -- Player 1's movement
        if not ball.stop and not ball.paused then
            if love.keyboard.isDown("w") then
                if player1.y > 5 then 
                    player1.y = player1.y - player1.speed * dt
                end
            elseif love.keyboard.isDown("s") then
                if player1.y < love.graphics.getHeight() - player1.height - 5 then
                    player1.y = player1.y + player1.speed * dt
                end
            end
        end
        -- Player 2's movement
        if not player2.isbot and not ball.stop and not ball.paused then
            if love.keyboard.isDown("up") then
                if player2.y > 5 then 
                    player2.y = player2.y - player2.speed * dt
                end
            elseif love.keyboard.isDown("down") then
                if player2.y < love.graphics.getHeight() - player2.height - 5 then
                    player2.y = player2.y + player2.speed * dt
                end
            end
        elseif player2.isbot and not ball.stop and not ball.paused then -- bot movement
            if ball.y + ball.height / 2 < player2.y + player2.height / 2 then
                if player2.y > 5 then 
                    player2.y = player2.y - player2.speed * dt
                end
            elseif ball.y + ball.height / 2 > player2.y + player2.height / 2 then
                if player2.y < love.graphics.getHeight() - player2.height - 5 then
                    player2.y = player2.y + player2.speed * dt
                end 
            end
        end
            -- Ball movement
        if not ball.stop and not ball.paused then
            ball.x = ball.x + ball.Hspeed * dt
            ball.y = ball.y + ball.Vspeed * dt
        end

        -- Ball collision with walls
        if ball.y <= 0 or ball.y + ball.height >= love.graphics.getHeight() then
            ball.Vspeed = -ball.Vspeed
        end

        -- Ball collision with players
        -- Player 1 (Left)
        if not ball.stop and not ball.paused and 
           ball.x <= player1.x + player1.width and 
           ball.x + ball.width >= player1.x and
           ball.y + ball.height >= player1.y and 
           ball.y <= player1.y + player1.height then

            if ball.Hspeed < 0 then -- Only bounce if moving towards the paddle
                ball.Hspeed = -ball.Hspeed * 1.05
                ball.x = player1.x + player1.width -- Snap to edge to prevent getting stuck
            end
        end

        -- Player 2 (Right)
        if not ball.stop and not ball.paused and
           ball.x + ball.width >= player2.x and 
           ball.x <= player2.x + player2.width and
           ball.y + ball.height >= player2.y and 
           ball.y <= player2.y + player2.height then

            if ball.Hspeed > 0 then -- Only bounce if moving towards the paddle
                ball.Hspeed = -ball.Hspeed * 1.05
                ball.x = player2.x - ball.width -- Snap to edge to prevent getting stuck
            end
        end

        -- Cap speed
        if math.abs(ball.Hspeed) > ball.MaxHspeed then
            ball.Hspeed = (ball.Hspeed > 0 and 1 or -1) * ball.MaxHspeed
        end

        -- Ball out of bounds
        if ball.x <= player1.x - 30 then
            player2.score = player2.score + 1
            ResetGame()
        elseif ball.x >= player2.x + 30 then
            player1.score = player1.score + 1
            ResetGame()
        end
    end
end

function ResetGame(rs)
    ball.stop = true
    ball.timer = 3.5
    ball.x = love.graphics.getWidth() / 2
    ball.y = love.math.random(200, love.graphics.getHeight() - 200)
    ball.Hspeed = 350
    ball.Vspeed = 150
    ball.timer = 3.5
    if rs then
        ball.GameTimer.minutes = 0
        ball.GameTimer.seconds = 0
        player1.score = 0
        player2.score = 0
    end
    local dir = love.math.random(0, 1)
    if dir == 0 then ball.Hspeed = -ball.Hspeed end
end

function love.keypressed(key)
    if key == "r" then
        ResetGame(true)
    elseif key == "space" then
        ball.paused = not ball.paused
    elseif key == "escape" then
        changeGameState("menu")
    end
end

function drawGame()
    if state.menu then
        love.graphics.setNewFont(30)
        for i, button in ipairs(buttons.menu) do
            love.graphics.rectangle("fill", button.x, button.y, button.width, button.height)
            love.graphics.setColor(0,0,0)
            love.graphics.printf(button.text, button.x, button.y + 10, button.width, "center")
            love.graphics.setColor(1,1,1)
        end
    end
    if state.choose then
        love.graphics.setNewFont(30)
        for i, button in ipairs(buttons.choose) do
            love.graphics.rectangle("fill", button.x, button.y, button.width, button.height)
            love.graphics.setColor(0,0,0)
            love.graphics.printf(button.text, button.x, button.y + 10, button.width, "center")
            love.graphics.setColor(1,1,1)
        end
    end
    if state.play then
        love.graphics.setColor(1, .6, .4)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
        love.graphics.setColor(1, 1, 1)
        love.graphics.setNewFont(45)
        if ball.stop and ball.timer < 3.5 then
            love.graphics.setColor(1, 0, 0)
            if not (ball.timer < 1) then
                love.graphics.print("Get Ready "..tostring(math.floor(ball.timer)).. " !", love.graphics.getWidth() / 2 - 150, love.graphics.getHeight() / 2 - 130)
            elseif not ball.paused and not ball.stop then
                love.graphics.print("Play!", love.graphics.getWidth() / 2 - 80, love.graphics.getHeight() / 2 - 130)
            end
            love.graphics.setColor(1, 1, 1)
        elseif not ball.stop then
            love.graphics.setNewFont(60)
            if ball.GameTimer.seconds < 10 then
                love.graphics.print(tostring(math.floor(ball.GameTimer.minutes)) .. ":0" .. tostring(math.floor(ball.GameTimer.seconds)), love.graphics.getWidth() / 2 - 70, 10)
            else
                love.graphics.print(tostring(math.floor(ball.GameTimer.minutes)) .. ":" .. tostring(math.floor(ball.GameTimer.seconds)), love.graphics.getWidth() / 2 - 70, 10)
            end
        end
        love.graphics.setNewFont(30)
        love.graphics.rectangle("fill", player1.x, player1.y, player1.width, player1.height)
        love.graphics.rectangle("fill", player2.x, player2.y, player2.width, player2.height)
        love.graphics.rectangle("fill", ball.x, ball.y, ball.width, ball.height)
        love.graphics.print(player2.score, love.graphics.getWidth() - love.graphics.getWidth() / 4, 10)
        love.graphics.print(player1.score, love.graphics.getWidth() / 4, 10)
    end
end
function love.draw()
    effect(function()
        drawGame()
    end)
end