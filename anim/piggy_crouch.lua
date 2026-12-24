return {
	name = "Piggy Crouch", rig = "R6", loop = false, speed = 1.0,
	step = function(_, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -0.95, 0.15) * CFrame.Angles(math.rad(12), 0, 0) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-10), 0, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-58), 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-58), 0, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-22), 0, math.rad(-12)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-22), 0, math.rad(12)) end
	end,
}
