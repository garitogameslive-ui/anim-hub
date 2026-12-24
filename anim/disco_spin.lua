return {
	name = "Disco Spin", rig = "R6", loop = true, speed = 5.0,
	step = function(t, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.Angles(0, t * 1.4, 0) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-135), 0, math.rad(25)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(35), 0, math.rad(-20)) end
	end,
}
