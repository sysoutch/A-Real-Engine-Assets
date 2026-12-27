-- Thermite that burns its way in, and then dies down.
local Tools = require("library/melt-gun/tools")

local Burning = {
	burns = 6, -- seconds
	dies_down = 4, -- until its last smoke is gone
}

local LIGHT = 9
local HEAT = 3.5

function Burning:go(gun, normal)
	self.gun, self.normal, self.age = gun, normal, 0
end

function Burning:update(dt)
	if dt <= 0 or not self.gun then
		return
	end
	local entity, gun = self.entity, self.gun
	self.age = self.age + dt
	if self.age > self.burns + self.dies_down then
		entity:destroy()
		return
	end
	local left = math.max(0, 1 - math.max(0, self.age - self.burns) / 1.5)
	entity:set("PointLight", { intensity = LIGHT * left * left * Tools.between(0.75, 1.25) })
	entity:tune({ volume = gun.volume * 0.8 * left, paused = left <= 0 })
	if self.age >= self.burns then
		if not self.is_out then
			self.is_out = true
			for _, part in ipairs(entity.children) do
				part:emit(false)
			end
		end
		return
	end
	local at, radius = entity.position, 0.4 * gun.size
	local down = -self.normal
	local hot = melt.heat(at + self.normal * 0.05, radius, HEAT * gun.power * dt, at + down * radius * 1.2, 0.5)
	-- Sinks into what is already gone below it.
	if hot and not melt.ray(at + self.normal * 0.05, down, 0.16) then
		entity.position = at + down * 0.25 * dt
	end
end

return Burning
