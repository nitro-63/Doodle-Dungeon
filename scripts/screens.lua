local Screens = {}
--this is all just to draw the endings so when its time ot add a better title
--and add the game over we just change the code here and use the function in the main

function Screens.load()
    Screens.titleImage = love.graphics.newImage("Assets/TitleScreen.png")
end

function Screens.drawTitle(startButton, drawButtonFn)
    love.graphics.setColor(1, 1, 1)

    if Screens.titleImage then
        love.graphics.draw(Screens.titleImage, 0, 0, 0, 1, 1)
    end

    drawButtonFn(startButton, true)
end

function Screens.drawGameOver(tempMessage, retryButton, drawButtonFn)
    love.graphics.setColor(1, 0.2, 0.2)
    love.graphics.printf("GAME OVER", 0, 180, love.graphics.getWidth(), "center")

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(tempMessage, 20, 230, love.graphics.getWidth() - 40, "center")

    drawButtonFn(retryButton, true)
end

return Screens