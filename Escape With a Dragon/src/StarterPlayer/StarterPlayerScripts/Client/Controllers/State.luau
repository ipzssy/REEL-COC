--!strict
-- Dernier état public reçu du serveur. Lecture seule côté client.
local Net = require(game.ReplicatedStorage.Shared.Net)

local State = {}
State.Current = nil :: { [string]: any }?
State.Changed = Instance.new("BindableEvent")

function State.start()
	Net.event("StateSync").OnClientEvent:Connect(function(s)
		State.Current = s
		State.Changed:Fire(s)
	end)
end

return State
