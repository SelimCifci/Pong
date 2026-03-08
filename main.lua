local push = require("push")

-- Window dimensions
WIDTH = 1280
HEIGHT = 720

-- Game dimensions
VIRTUAL_WIDTH = 426
VIRTUAL_HEIGHT = 240

-- Game constants
PADDLE_SPEED = 150
BALL_SPEED = 1
ACCELERATION = 0.05

function newPlayer(x, y, width, height)
    return {
        x = x,
        y = y,
        width = width,
        height = height,
        score = 0,
        move = function(self, dt, direction)
            self.y = math.max(math.min(self.y + direction * PADDLE_SPEED * dt, VIRTUAL_HEIGHT - self.height), 0)
        end,
        reset = function(self)
            self.y = VIRTUAL_HEIGHT / 2 - self.height / 2
        end,
    }
end

function newBall()
    return {
        x = VIRTUAL_WIDTH / 2 - 2,
        y = VIRTUAL_HEIGHT / 2 - 2,
        width = 4,
        height = 4,
        dx = math.random(2) == 1 and -100 or 100, -- Set the velocity to either 100 (to the right) or -100 (to the left)
        dy = math.random(-100, 100), -- Set the vertical velocity to a random value between -100 and 100
        move = function(self, dt)
			self.x = self.x + self.dx * (BALL_SPEED + frame * ACCELERATION * dt) * dt
			self.y = math.min(math.max(self.y + self.dy * (BALL_SPEED + frame * ACCELERATION * dt) * dt, 0), VIRTUAL_HEIGHT - self.height)

            if self.y == 0 or self.y == VIRTUAL_HEIGHT - self.height then
                self.dy = self.dy * -1
            end
		end,
    }
end

function score(side)
    -- Reset and increase score when ball goes out of bounds
    if side == "right" then
        player2.score = player2.score + 1
        ball = newBall()
        ball.dx = 100 -- Serve to the right
        gameState = "start"
        frame = 0
        player1:reset()
        player2:reset()
    elseif side == "left" then
        player1.score = player1.score + 1
        ball = newBall()
        ball.dx = -100 -- Serve to the left
        gameState = "start"
        frame = 0
        player1:reset()
        player2:reset()
    end
end

function checkCollision(ball, leftP, rightP)
    if (leftP.x + leftP.width >= ball.x and
        leftP.x <= ball.x + ball.width and
        leftP.y + leftP.height >= ball.y and
        leftP.y <= ball.y + ball.height and
        ball.dx < 0) or
       (rightP.x + rightP.width >= ball.x and
        rightP.x <= ball.x + ball.width and
        rightP.y + rightP.height >= ball.y and
        rightP.y <= ball.y + ball.height and
        ball.dx > 0) then
        ball.dx = ball.dx * -1
        ball.dy = math.max(math.min(ball.dy + math.random(-25, 25), math.abs(ball.dx) * 2), math.abs(ball.dx) * -2) -- Add some randomness to the vertical velocity on collision
    end
end

function love.load()
	-- Set random seed
	math.randomseed(os.time())
    frame = 0

	-- Window settings
	local settings = {
		fullscreen = false,
		resizable = false,
		vsync = true,
	}

    love.mouse.setVisible(false)

	-- Change filter to make everything look pixelated
	love.graphics.setDefaultFilter("nearest", "nearest")
	push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WIDTH, HEIGHT, settings)

	-- Pixalated font
	smallFont = love.graphics.newFont("font.ttf", 8)
	scoreFont = love.graphics.newFont("font.ttf", 24)

	player1 = newPlayer(10, VIRTUAL_HEIGHT / 2 - 10, 5, 20)
	player2 = newPlayer(VIRTUAL_WIDTH - 10 - 5, VIRTUAL_HEIGHT / 2 - 10, 5, 20)

    ball = newBall()

	gameState = "start"
end

function love.keypressed(key)
	if key == "escape" then
		love.event.quit()
	end
    -- Serve the ball when space is pressed
    if key == "space" and gameState == "start" then
        gameState = "play"
    end
end

function love.update(dt)
    -- Paddle move inputs
	if love.keyboard.isDown("w") then
		player1.move(player1, dt, -1)
	elseif love.keyboard.isDown("s") then
		player1.move(player1, dt, 1)
	end
	if love.keyboard.isDown("up") then
		player2.move(player2, dt, -1)
	elseif love.keyboard.isDown("down") then
		player2.move(player2, dt, 1)
    end

    -- Move ball only when served
    if gameState == "play" then
	    ball.move(ball, dt)
        frame = frame + 1
    end

    -- Reset and increase score when ball goes out of bounds
    if ball.x + ball.width < 0 then
        score("right")
    elseif ball.x > VIRTUAL_WIDTH then
        score("left")
    end

    checkCollision(ball, player1, player2)
end

function love.draw()
	-- Everyghing between push:apply('start') and push:apply('end') will be scaled to fit the virtual resolution
	push:apply("start")

	love.graphics.clear(0 / 255, 0 / 255, 0 / 255, 1)

	-- Left paddle (x: 10, y: 30, widht:5, heigth:20)
	love.graphics.rectangle("fill", player1.x, player1.y, player1.width, player1.height)
	-- Right paddle (x: -10-width, y: -30-height, widht:5, heigth:20)
	love.graphics.rectangle("fill", player2.x, player2.y, player2.width, player2.height)
	-- Ball (x: 10, y: 10, width: 4, height: 4)
	love.graphics.rectangle("fill", ball.x, ball.y, 4, 4)

	-- Draw scores
	love.graphics.setFont(scoreFont)
	love.graphics.print(
		tostring(player1.score),
		VIRTUAL_WIDTH / 3 - scoreFont:getWidth(tostring(player1.score)) / 2,
		VIRTUAL_HEIGHT / 8
	)
	love.graphics.print(
		tostring(player2.score),
		VIRTUAL_WIDTH * 2 / 3 - scoreFont:getWidth(tostring(player2.score)) / 2,
		VIRTUAL_HEIGHT / 8
	)

	push:apply("end")
end

