return {
	name = "Dance", rig = "R6", loop = true, speed = 6.2,
	step = function(t, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, math.abs(math.sin(t)) * 0.2, 0) * CFrame.Angles(0, math.sin(t * 0.5) * 0.35, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.sin(t) * 0.45, 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(-math.sin(t) * 0.45, 0, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-70 + math.cos(t) * 28), 0, math.rad(-18)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-70 - math.cos(t) * 28), 0, math.rad(18)) end
	end,
}
