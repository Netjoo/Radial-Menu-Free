ESX = exports["es_extended"]:getSharedObject()


function comma_value(amount)
    local formatted = amount
    while true do  
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if k == 0 then
            break
        end
    end
    return formatted
end

lib.callback.register('nt_personalmenu:getServerData', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local bank = comma_value(xPlayer.getAccount('bank').money)
    local cash = comma_value(xPlayer.getMoney())
    local dirty = comma_value(xPlayer.getAccount('black_money').money)
    local job = xPlayer.getJob().label
    local grade = xPlayer.getJob().grade_label
    local gradename = xPlayer.getJob().grade_name
    local firstname = xPlayer.get('firstName')
    local lastname = xPlayer.get('lastName')
    local sex = xPlayer.get('sex')
    local dob = xPlayer.get('dateofbirth')
    local height = xPlayer.get('height')
    local society = xPlayer.getJob().society

    local gender
    if sex == 'm' then
        gender = "Mand"
    elseif sex == 'f' then
        gender = "Dame"
    else
        gender = "Du har ikke et gyldigt køn."
    end

    if society then
        local societyMembers = ESX.GetPlayersWithJob(society)
        local highestGrade = nil
        for _, member in ipairs(societyMembers) do
            local playerXPlayer = ESX.GetPlayerFromId(member)
            local playerGrade = playerXPlayer.getJob().grade
            if not highestGrade or playerGrade > highestGrade then
                highestGrade = playerGrade
            end
        end
    end

    return cash, bank, dirty, job, grade, gradename, firstname, lastname, gender, dob, height
end)

ESX.RegisterServerCallback("GetSocity", function(source, cb, args)
	local xPlayer = ESX.GetPlayerFromId(source)
	local society = nil
    if xPlayer ~= nil then
        local grade_name 	= xPlayer.job.grade_name
		local job_name 		= xPlayer.job.name
		if grade_name == 'boss' then
	 		local mySociety = nil
			TriggerEvent('esx_society:getSociety', job_name, function(_society)
				mySociety = _society
			end)

	  		if mySociety ~= nil then

		    	TriggerEvent('esx_addonaccount:getSharedAccount', mySociety.account, function(account)
		      		society = account.money
		    	end)
		  	end
		end
    end
    cb(society)
end)


lib.callback.register('pp:checkdead', function(source, target)
    return Player(target).state.dead
end)

