-- A light that goes out. The object, or its part "Light", has it.
local Tools = require("library/melt-gun/tools")

local Flash = {
	seconds = 0.12,
	stays = 0, -- seconds until the rest of it is gone, too
}

function Flash:start()
	self.light = Tools.part(self.entity, "Light") or self.entity
	self.bright = self.light:get("PointLight").intensity
	self.age = 0
end

function Flash:update(dt)
	self.age = self.age + dt
	local left = math.max(0, 1 - self.age / self.seconds)
	self.light:set("PointLight", { intensity = self.bright * left * left })
	if self.age > math.max(self.seconds, self.stays) then
		self.entity:destroy()
	end
end

return Flash
