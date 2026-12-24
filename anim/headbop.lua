return {
	name = "Headbop", rig = "R6", loop = true, speed = 7.5,
	step = function(t, j)
		local b = math.abs(math.sin(t))
		if j.Neck then j.Neck.Transform = CFrame.new(0, b * 0.08, 0) * CFrame.Angles(math.sin(t) * 0.28, math.cos(t * 0.5) * 0.14, 0) end
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -b * 0.14, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(0, 0, math.rad(-14 - b * 12)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(0, 0, math.rad(14 + b * 12)) end
	end,
}
