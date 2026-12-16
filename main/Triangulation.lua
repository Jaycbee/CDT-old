
local CDT = {}


local NewClass = function(GlobalMessage, Name,   ...)
	if Name == nil then
		Name = ""
	end
	if GlobalMessage then
		print("Class "..Name.." Created")
	end
	
	local Class = {}
	Class.__index = Class
	Class.__call = function(_, ...) 
		return Class:new(...)
	end
	
	function Class:new(...)
		local newint = setmetatable({}, Class)
		Class.__normal(newint, ...) -- base constructer/.__init
		return newint
	end
	
	return setmetatable(Class, {
		__call = Class.__call
	})
end


local function quatCross(a, b, c) --Heron's Algorithim
	local p = (a + b + c) * (a + b - c) * (a - b + c) * (-a + b + c)
	return math.sqrt(p)
end


---------------------------------------------------------------------------------------------------
local Edge = NewClass(false)
local Triangle = NewClass(false)
local Point = NewClass(false)
------------------------------------------------------------------------------------------------

function Point:Dist2(p)
	local dx, dy = (self.x - p.x), (self.y - p.y)
	return dx * dx + dy * dy
end


function Point:DistanceTo(p)
	return math.sqrt(self:Dist2(p))
end



function Edge:length()
	return self.p1:DistanceTo(self.p2)
end



local function quatCross(a, b, c) --Heron's Algorithim
	local p = (a + b + c) * (a + b - c) * (a - b + c) * (-a + b + c)
	return math.sqrt(p)
end



function Edge:IS_same(Edge)
	return (( (self.p1 == Edge.p1) ) and (self.p2 == Edge.p2)) or ((self.p1 == Edge.p2) and (self.p2 == Edge.p1))
end



function Edge:ClostToSame(Edge)
	local P1X = math.abs(self.p1.x - Edge.p1.x )
	local P1Y = math.abs(self.p1.y - Edge.p1.y )
	local P2X = math.abs(self.p2.x - Edge.p2.x )
	local P2Y = math.abs(self.p2.y - Edge.p2.y )
	return (P1X < .01  and P1Y < .01) or  (P1X < .01  and P2Y < .01)
end





function isBetween(a, b, c)
	local crossproduct = (c.y - a.y) * (b.x - a.x) - (c.x - a.x) * (b.y - a.y)
	if math.abs(crossproduct) > .001  then
		return false
	end 
		
	local  dotproduct = (c.x - a.x) * (b.x - a.x) + (c.y - a.y) * (b.y - a.y)
	if dotproduct < 0 then 
		return false
	end
	local squaredlengthba = (b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y)
	if dotproduct > squaredlengthba then
		return false
	end		
	return true
end	



function Triangle:GetCenter()
	local X_Center = (self.p1.x + self.p2.x + self.p3.x) / 3
	local Y_Center = (self.p1.y + self.p2.y + self.p3.y) / 3
	return Vector2.new(X_Center, Y_Center)	
end



local function PointWithinArea(Point, Points)
	local Side
	for i = 1, #Points do
		local Point0 = Points[i]
		local Point1 = Points[i == #Points and 1 or i + 1]
		local Value = (Point1 - Point0):Cross(Point - Point0) > 0
		if Side ~= nil and Value ~= Side then
			return false
		end
		Side = Value
	end
	return true
end



local function CrossingsMultiplyTest(pgon, tx, ty)
	local i, yflag0, yflag1, inside_flag
	local vtx0, vtx1
 
	local numverts = #pgon
 
	vtx0 = pgon[numverts]
	vtx1 = pgon[1]
 
	-- get test bit for above/below X axis
	yflag0 = ( vtx0.y >= ty )
	inside_flag = false
 
	for i = 2, numverts + 1 do
		yflag1 = ( vtx1.y >= ty )
 
		if ( yflag0 ~= yflag1 ) then

			if ( ((vtx1.y - ty) * (vtx0.x - vtx1.x) >= (vtx1.x - tx) * (vtx0.y - vtx1.y)) == yflag1 ) then
				inside_flag =  not inside_flag
			end
		end
 
		-- Move to the next pair of vertices, retaining info as possible.
		yflag0  = yflag1
		vtx0    = vtx1
		vtx1    = pgon[i]
	end
 
	return  inside_flag
end



function Edge:__normal(p1, p2)
	self.p1 = p1;
	self.p2 = p2
end

function Point:__normal(x, y)
	self.x = x or 0 ;
	self.y = y or 0;
	self.ID = "unknown"
end


function Triangle:__normal(p1, p2, p3, Tables)
	self.p1 = p1 ;
	self.p2 = p2 ;
	self.p3 = p3
	self.e1 =  Edge(p1, p2 );
	self.e2 = Edge(p2, p3);
	self.e3 = Edge(p3, p1)

	local  pos = self:GetCenter() 
	if Tables then
		for _ , Table in ipairs(Tables) do
			if Table and #Table > 2 and not self._In_hole  then
				self._In_hole = CrossingsMultiplyTest(Table, pos.x , pos.y )
			end	 	
		end
	end
end
	

--------------------------------------------------------------------------------------------------


function Triangle:GetCircumCenter() ---math!!!
	local p1, p2, p3 = self.p1, self.p2, self.p3
	local D =  ( p1.x * (p2.y - p3.y) +
               p2.x * (p3.y - p1.y) +
               p3.x * (p1.y - p2.y)) * 2
	local x = (( p1.x * p1.x + p1.y * p1.y) * (p2.y - p3.y) +
             ( p2.x * p2.x + p2.y * p2.y) * (p3.y - p1.y) +
             ( p3.x * p3.x + p3.y * p3.y) * (p1.y - p2.y))
	local y = (( p1.x * p1.x + p1.y * p1.y) * (p3.x - p2.x) +
             ( p2.x * p2.x + p2.y * p2.y) * (p1.x - p3.x) +
             ( p3.x * p3.x + p3.y * p3.y) * (p2.x - p1.x))
	return (x / D), (y / D)
end

function Triangle:GetSideLengths()
	return self.e1:length(), self.e2:length(), self.e3:length()
end


function Point:isInCircle(cx, cy, r)
	local dx = (cx - self.x)
	local dy = (cy - self.y)
	return ((dx * dx + dy * dy) <= (r * r))
end

function Triangle:GetCircumRadius()
	local a, b, c = self:GetSideLengths()
	return ((a * b * c) / quatCross(a, b, c))
end


function Triangle:inCircumCircle(p)
	return p:isInCircle(self:GetCircumCircle())
end

function Triangle:GetCircumCircle()
	local x, y = self:GetCircumCenter()
	local r = self:GetCircumRadius()
	return x, y, r
end


function GetOuterMostVertices(vertices, minX, minY, maxX, maxY)
	for i = 1, #vertices do
		local vertex = vertices[i]
		vertex.ID = i
		if vertex.x < minX then
			minX = vertex.x
		end
		if vertex.y < minY then
			minY = vertex.y
		end
		if vertex.x > maxX then
			maxX = vertex.x
		end
		if vertex.y > maxY then
			maxY = vertex.y
		end
	end
	return minX, minY, maxX, maxY
end


CDT.DT = {
	ConvexHueristic = 1e3,
	Point = Point,
	Edge = Edge,
	Triangle = Triangle,
}



function CDT.Triangulate(cons, ...)


	
	local vectors = ...
	local 	vertices = {}


	
	if typeof(vectors) == "table" then
		
		for i, v in ipairs(vectors) do
			if typeof(v) == ("Vector3") then
				table.insert(vertices, Point(v.X, v.Z))
			elseif typeof(v) == ("Vector2") then
				table.insert(vertices, Point(v.X, v.Y))
			end		
		end
	end
	
	
	local Number_vertices = #vertices
	local MaxToTriangulate = 3  
	local ReturnValue = vertices 	

	
	if Number_vertices < MaxToTriangulate then
		print("Not Enough Vertices, Base Vertices Returned ")
		return ReturnValue, false
	elseif Number_vertices == MaxToTriangulate  then
		return {
			Triangle(table.unpack(vertices))
		}, true
	end
	 	

	
	local gtthreshold = Number_vertices * 4   	
	local minX, minY = vertices[1].x, vertices[1].y
	local maxX, maxY = minX, minY	

	
----Create our Convex Hull	
	minX, minY, maxX, maxY = GetOuterMostVertices(vertices, minX, minY, maxX, maxY)		
	local dx, dy = (maxX - minX) * CDT.DT.ConvexHueristic , (maxY - minY) * CDT.DT.ConvexHueristic
	local MaxDelta = math.max(dx, dy)	
	local MidX, MidY = (minX + maxX) * 0.5, (minY + maxY) * 0.5
	
	

	local p1 = Point(MidX - 2 * MaxDelta, MidY - MaxDelta)
	local p2 = Point(MidX, MidY + 2 * MaxDelta)
	local p3 = Point(MidX + 2 * MaxDelta, MidY - MaxDelta)	
 
	p1.ID, p2.ID, p3.ID = Number_vertices + 1, Number_vertices + 2, Number_vertices + 3
	vertices[p1.ID] = p1
	vertices[p2.ID] = p2
	vertices[p3.ID] = p3

	
	local Triangles = {}	

		
	Triangles[#Triangles + 1] = Triangle(vertices[Number_vertices + 1],  vertices[Number_vertices + 2], vertices[Number_vertices + 3], cons)
   
	for i = 1, Number_vertices do
		
		local Edges = {}
		local Number_Triangles = #Triangles 
		
		
		for j = #Triangles, 1, -1 do
			local CurrentTriangle = Triangles[ j ]
			if CurrentTriangle:inCircumCircle(vertices[i]) then
				Edges[#Edges + 1] = CurrentTriangle.e1
				Edges[#Edges + 1] = CurrentTriangle.e2
				Edges[#Edges + 1] = CurrentTriangle.e3
				table.remove(Triangles, j )
			end
		end
		
		
		for j = #Edges - 1, 1, -1 do
			for k = #Edges, j + 1, -1 do
				if Edges[j] and Edges[k] and Edges[j]:IS_same(Edges[k]) then -- if it is the same edge the remove it
					table.remove(Edges, j) 
					table.remove(Edges, k - 1)
				end
			end
		end
		
		
		for j = 1, #Edges do
			local n = #Triangles
			if not (n <= gtthreshold) then
				warn("Made Too many triangles!")
			end
			Triangles[n + 1] = Triangle(Edges[j].p1, Edges[j].p2, vertices[i], cons)
		end
   
	end
	
	
	for i = #Triangles, 1, -1 do
		local triangle = Triangles[i]
		if (triangle.p1.ID > Number_vertices or 
        triangle.p2.ID > Number_vertices or 
        triangle.p3.ID > Number_vertices ) then
			table.remove(Triangles, i)
		end
	end

	
	for i = 1, 3 do 
		table.remove(vertices)
	end
	
	return Triangles, true
	
end



function CDT.GetVectors(parts)
	local TempTable = {}
	for _, v in pairs(parts) do
		if v then
			table.insert(TempTable, v.Position)
		end
	end
	return TempTable
end



function CDT.GetDT()
	return  CDT.DT
end




--[[function GetCenterPointOfPoints(points)
    local pointsSum = {x = 0, y = 0}
    for i = 1, #points do pointsSum.x = pointsSum.x + points[i].x; pointsSum.y = pointsSum.y + points[i].y end
    return {x = pointsSum.x / #points, y = pointsSum.y / #points}
end




function CDT.SortPointsClockwise(points)
    local centerPoint = GetCenterPointOfPoints(points)
   pointsCenterPoint = centerPoint
    table.sort(points, GetIsLess)
    return points
end--]]


function CDT.MergeTables( ...)
	local newtable = {}
	local TableToMerge = {
		...
	}
	for _, Table in pairs(TableToMerge) do
		for index, val in pairs(Table ) do
			if val then
				table.insert(newtable, val)
			end
		end
	end
	return newtable
end




function GetCenterPointOfPoints(points)
	local pointsSum = {
		x = 0,
		y = 0
	}
	for i = 1, #points do
		pointsSum.x = pointsSum.x + points[i].x;
		pointsSum.y = pointsSum.y + points[i].y
	end
	return {
		x = pointsSum.x / #points,
		y = pointsSum.y / #points
	}
end




function CDT.Sort(points)
	local TempTable = {}
	local Center =  GetCenterPointOfPoints(points)
	
	for i = 1, #points, 1 do
		local p = points[i]
		table.insert(TempTable, {
			p,
			math.atan2(p.y - Center.y, p.x - Center.x)
		}) 
	end 
	
	table.sort(TempTable, function(a, b)
		return a[2] > b[2]
	end)
	
	local NewTable = {}
	
	for i, v in pairs(TempTable) do
		NewTable[i] = v[1]
	end
	
	return NewTable
end



		--[[for __,ConstriantedEdge in pairs(constraints) do
		   for _,CurTriangle  in pairs(Triangles) do
			 for i, CurEdge in pairs(CurTriangle) do
				
			if ConstriantedEdge and (CurEdge.p1 and CurEdge.p2) and CurEdge:ClostToSame(ConstriantedEdge) then
					
				 else
					----Find Intersecting edges
		  end
	     end
	end
end--]]



return CDT
