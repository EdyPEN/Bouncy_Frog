function PrintText(text, minutes, integer, decimal, x, y)
    if text == "Normal" then
        love.graphics.print("You Win! \n\n Press R to restart or ESC to quit" , x, y)
        
    elseif text == "NormalTimer" then
        if minutes < 10 then
            if integer < 10 then
                love.graphics.print("You Win! \n\n Time: 0"..minutes..":0"..integer.."."..decimal.."\n\nPress R to restart or ESC to quit" , x, y)
            else
                love.graphics.print("You Win! \n\n Time: 0"..minutes..":"..integer.."."..decimal.."\n\nPress R to restart or ESC to quit" , x, y)
            end
        else
            if integer < 10 then
                love.graphics.print("You Win! \n\n Time: "..minutes..":0"..integer.."."..decimal.."\n\nPress R to restart or ESC to quit" , x, y)
            else
                love.graphics.print("You Win! \n\n Time: "..minutes..":"..integer.."."..decimal.."\n\nPress R to restart or ESC to quit" , x, y)
            end
        end

    elseif text == "Speedster" then
        if minutes < 10 then
            if integer < 10 then
                love.graphics.print("You Win! \n\n Time: 0"..minutes..":0"..integer.. "." ..decimal.."\n\nAmazing time! We hope you liked our game and that running through it was fun!\n\nWe hope to see you some other time...Maybe with some birds...\n\nWell you know the drill, Press R to restart or ESC to quit ;)" , x, y)
            else
                love.graphics.print("You Win! \n\n Time: 0"..minutes..":"..integer.. "." ..decimal.."\n\nAmazing time! We hope you liked our game and that running through it was fun!\n\nWe hope to see you some other time...Maybe with some birds...\n\nWell you know the drill, Press R to restart or ESC to quit ;)" , x, y)
            end
        else
            if integer < 10 then
                love.graphics.print("You Win! \n\n Time: "..minutes..":0"..integer.. "." ..decimal.."\n\nAmazing time! We hope you liked our game and that running through it was fun!\n\nWe hope to see you some other time...Maybe with some birds...\n\nWell you know the drill, Press R to restart or ESC to quit ;)" , x, y)
            else
                love.graphics.print("You Win! \n\n Time: "..minutes..":"..integer.. "." ..decimal.."\n\nAmazing time! We hope you liked our game and that running through it was fun!\n\nWe hope to see you some other time...Maybe with some birds...\n\nWell you know the drill, Press R to restart or ESC to quit ;)" , x, y)
            end
        end
        
    elseif text == "FilthyCheater" then
        love.graphics.print("You Lose! \n\n Time: 999\n\nI know what you did >:( \n\n Press ESC and get outta here, or R if you want, you're still a cheater though\n\nYeah that's right, thought I'd let you get away with it, punk?\n\nYou did this, you chose this path, now you'll suffer the consequences\n\nOh hi professor, ignore all the messages above :D" , x, y)
        
    elseif text == "Weird" then
        love.graphics.print("Wh- H- How did you get here..?\n\nI- I'd leave if I were you...\n\njust huh... press ESC I guess..?\n\nBye..." , x, y)
    end
end