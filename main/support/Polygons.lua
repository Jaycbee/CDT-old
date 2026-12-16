--Contains Legacy code from when I used the tringulation algorithim for Roblox
--Implements custom cache system for triangle parts to be re-used 

local PolygonHandler = {}
PolygonHandler.__index = PolygonHandler
local Drawtriangle = require(script.DrawTriangle)
local DT = require(script.DT)
local Polygon  = {}




local function ScreenTo3DPlane(Pos, viewport, camera, Depth, Gui_Inset)
	local Cam_Size = Vector2.new(viewport.AbsoluteSize.X , viewport.AbsoluteSize.Y - (Gui_Inset or 0))
	local Height = Cam_Size.Y
	local Width = Cam_Size.X	
	local AspectRatio = (Cam_Size.X / Cam_Size.Y)
	local Cam_Pos = camera.CFrame.p
	local Scale = Cam_Pos.Z
	local fx = (2 * Scale) * (Pos.x / (Width - 1)) - (Scale * 1);
	local fy = (2 * Scale) * (Pos.y / (Height - 1)) - (Scale * 1);
	local yfov = math.rad(camera.FieldOfView)
	local Tangent = math.tan((yfov / 2));
	local NX = ((AspectRatio * Tangent * fx) + Cam_Pos.X)
	local NY = (-Tangent * fy) + Cam_Pos.Y
	local NZ = Depth or 0
	return Vector3.new(NX , NY , NZ)
end 



local function LocalMousePos(MousePos, Viewport)
	local MouseX = MousePos.X - Viewport.AbsolutePosition.X
	local MouseY = MousePos.Y - Viewport.AbsolutePosition.Y
	return Vector2.new(MouseX, MouseY)
end



local function CreateCameraIN(vp, fov, vec)
	local camera = Instance.new("Camera")
	camera.Parent = vp
	vp.CurrentCamera = camera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(vec) 
	camera.FieldOfView  = 1
	return camera
end





function PolygonHandler.new()
	return Polygon, setmetatable(PolygonHandler, Polygon )
end


function Polygon:Place(ref, index, position, Cons) 
	if self.Vertices then
		local LocalPos = LocalMousePos(position, self.vp) 
		local Pos3d = ScreenTo3DPlane( LocalPos, self.vp, self.cam)
		local Vec = Vector3.new(Pos3d.X, 0, Pos3d.Y)
		if Cons then
			if self.ConsVertices == nil then
				self.ConsVertices = {}
			end
			if self.ConsVertices[ref] == nil then
				self.ConsVertices[ref] = {}
			end
			self.ConsVertices[ref][index] = Vec
			self.Vertices[index]  = Vec
		else
			self.Vertices[index]  = Vec
		end
	end
end





function Polygon:Triangulate()
	local Vertices = {}
	local ConsVertices = {}
	for _, v in pairs(self.Vertices) do
		table.insert(Vertices, v)
	end
	for _, Table in pairs(self.ConsVertices or {}) do
		local t = {}
		for index, v in pairs(Table) do
			table.insert(t , Vector2.new(v.x, v.z) )
		end
		table.insert(ConsVertices, t)
	end

	if #Vertices > 2 then
		local tempVertices = {}
		for i, v in ipairs(ConsVertices) do
			tempVertices[i] =  DT.Sort(v)
		end
		local Trigulation = DT.Triangulate( tempVertices, Vertices )
		local index =  #Trigulation + 1

		if self.TriangleCache[index] then
			for i = index, #self.TriangleCache , 1 do
				self.TriangleCache[i][1].Transparency = 1
				self.TriangleCache[i][2].Transparency = 1
			end
		end

		for _, Triangle in ipairs(Trigulation) do
			local V1 = Vector3.new(Triangle.p1.x,  Triangle.p1.y, 1)
			local V2 = Vector3.new(Triangle.p2.x, Triangle.p2.y, 1)
			local V3 = Vector3.new(Triangle.p3.x, Triangle.p3.y, 1)
			local Hole = Triangle._In_hole 
			if not (self.TriangleCache[_]) then
				local wb, wc = Drawtriangle.Create(V1, V2, V3, self.Color, self.vp)
				self.TriangleCache[_] =  {
					wb,
					wc
				}
				if Hole then
					wb.Transparency = 1
					wc.Transparency = 1
				end
			  elseif self.TriangleCache[_] then
				local wb = self.TriangleCache[_][1]
				local wc = self.TriangleCache[_][2]
				Drawtriangle.Create(V1, V2, V3, self.Color, self.vp, wb, wc)
				if not Hole  then
					wb.Transparency = 0
					wc.Transparency = 0
				else
					wb.Transparency = 1
					wc.Transparency = 1
				end
			end
		end
	end
end

function Polygon:Create(Viewport, Color, vec)
	self.Vertices = {}
	self.ConsVertices =  nil
	self.Color = Color
	self.vp = Viewport
	self.TriangleCache = {}
	self.cam = CreateCameraIN(Viewport, 70, vec)
	return self
end




return PolygonHandler
