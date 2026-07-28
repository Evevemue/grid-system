local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AudioIds = require(ReplicatedStorage.Shared.Modules.AudioIds)

local AudioServiceClient = {}

local sounds: { [string]: Sound } = {}

local function getSound(name: string): Sound
	local sound = sounds[name]

	if sound then
		return sound
	end

	local soundId = AudioIds[name]
	assert(soundId, `Missing audio id: {name}`)

	sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = `rbxassetid://{soundId}`
	sound.Volume = 1
	sound.RollOffMaxDistance = 80
	sound.Parent = SoundService

	sounds[name] = sound

	return sound
end

function AudioServiceClient.play(name: string)
	local sound = getSound(name)
	sound:Play()
end

function AudioServiceClient.stop(name: string)
	local sound = sounds[name]

	if sound then
		sound:Stop()
	end
end

function AudioServiceClient.setVolume(name: string, volume: number)
	local sound = getSound(name)
	sound.Volume = volume
end

function AudioServiceClient.setPlaybackSpeed(name: string, speed: number)
	local sound = getSound(name)
	sound.PlaybackSpeed = speed
end

function AudioServiceClient.destroy(name: string)
	local sound = sounds[name]

	if sound then
		sound:Destroy()
		sounds[name] = nil
	end
end

return AudioServiceClient
