-- A bolt of plasma or a charge of thermite on its way. fire.lua sends it off.
local Tools = require("library/melt-gun/tools")

local Shot = {}

local LONGEST = 8 -- seconds in the air

-- `gun` holds the settings of the gun that fired.
function Shot:go(gun, way)
	self.gun, self.age = gun, 0
	if gun.kind == "plasma" then
		self.speed, self.fall = way * 55, 0
	else
		-- A little up, as something heavy is thrown.
		self.speed, self.fall = (way + vec(0, 0.08, 0)):normalized() * 22, 9.81 * 0.6
	end
end

function Shot:update(dt)
	if dt <= 0 or not self.gun then
		return
	end
	self.speed = self.speed - vec(0, self.fall * dt, 0)
	local entity, step = self.entity, self.speed * dt
	local at = entity.position
	local hit = Tools.trace(self.gun.by, at, step:normalized(), step:length())
	if hit then
		if self.gun.kind == "plasma" then
			self:strike(hit)
		else
			self:land(hit)
		end
		entity:destroy()
		return
	end
	entity.position = at + step
	self.age = self.age + dt
	if self.age > LONGEST or self.age * self.speed:length() > self.gun.range * 3 then
		entity:destroy()
	end
end

-- Plasma cuts a crater at once.
function Shot:strike(hit)
	local gun = self.gun
	local radius, scale = 0.75 * gun.size, math.sqrt(gun.size)
	if hit.melts then
		local place = hit.point + self.speed:normalized() * radius * 0.25
		melt.blast(place, radius, gun.power, hit.normal * 6 * scale)
	end
	local blast = Tools.effect("blast", hit.point, scale, gun.color)
	Tools.face(blast, hit.normal)
	audio.play("explosion", { volume = gun.volume, pitch = 1.25, variation = 0.08, position = hit.point })
end

-- Thermite sticks and catches fire.
function Shot:land(hit)
	local gun = self.gun
	local fire = Tools.effect("burning", hit.point + hit.normal * 0.03, math.sqrt(gun.size))
	Tools.face(fire, hit.normal)
	fire:script("burning"):go(gun, hit.normal)
	table.insert(gun.shots, fire)
end

return Shot
