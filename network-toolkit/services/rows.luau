-- A state watch resumes the scan in a fresh Noctalia callback. Each radio
-- has its own key and only one refresh in flight.
return function(key: string)
    local sequence = noctalia.state.get(key) or 0
    local resume
    noctalia.state.watch(key, function(id)
        if id == sequence and resume then resume() end
    end)

    return function(parse)
        return function(result)
            local count = 0
            local function checkpoint()
                count += 1
                if count % 32 ~= 0 then return end
                sequence += 1
                noctalia.state.set(key, sequence)
                coroutine.yield()
            end
            resume = coroutine.wrap(function()
                parse(result, checkpoint)
                resume = nil
            end)
            resume()
        end
    end
end
