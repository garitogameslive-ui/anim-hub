return {
	name = "Sugar in My Tongue", rig = "R6", loop = true, speed = 5.4,
	step = function(t, j)
		local w = math.sin(t)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(w * 0.14, -math.abs(w) * 0.12, 0) * CFrame.Angles(math.rad(6), w * 0.28, w * 0.12) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-8), -w * 0.25, math.rad(14) * w) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-105), math.rad(20), math.rad(28 + w * 18)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-25), 0, math.rad(-22 - w * 12)) end
	end,
}
