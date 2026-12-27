-- Exercise the HUD module embedded in the built place, without a live Roblox client.
local rb = require("@lune/roblox")
local fs = require("@lune/fs")
local lua = require("@lune/luau")
local data = rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local ui = data:GetService("StarterPlayer").StarterPlayerScripts.Campus.UI
local C = lua.load(data:GetService("ReplicatedStorage").Shared.Config.Source)()
local function create(class, parent)
	local node = rb.Instance.new(class)
	node.Parent = parent
	return node
end
local env = {
	Instance = {new = create}, Color3 = rb.Color3, Enum = rb.Enum,
	UDim2 = rb.UDim2, Vector2 = rb.Vector2,
}
local init = lua.load(ui.LevelBar.Source, {environment=env, injectGlobals=true})()
local reduced, animations = false, 0
local U = {gui={}, fonts={display=rb.Enum.Font.GothamBlack}}
function U.isReduced() return reduced end
function U.tween(node, _, props)
	animations += 1
	for key, value in props do node[key] = value end
	return {Cancel=function() end}
end
function U.frame(parent, x, y, w, h)
	local o = create("Frame", parent)
	o.Size = rb.UDim2.fromOffset(w, h)
	o.Position = rb.UDim2.fromOffset(x, y)
	return o
end
function U.label(parent) return create("TextLabel", parent) end
function U.stroke(o) return create("UIStroke",o) end
function U.gradient(o) return create("UIGradient",o) end
U.outline = U.stroke
local hud = create("Frame")
local show, resize = init(hud,U,C)
local bar = hud.LevelBar
for _,dims in {{1920,1080,false},{1280,720,false},{800,600,false},{844,390,true},{375,667,true},{320,568,true}} do
	local w,h,touch = table.unpack(dims)
	U.gui.AbsoluteSize = rb.Vector2.new(w,h)
	local s = math.clamp(math.min(w/1280,h/720),.3,2.4)
	resize(s,touch)
	local width = bar.Size.X.Offset * bar.UIScale.Scale
	assert(width < w and width > 260)
	if not touch then assert((w-width)/2 > w*.015+268*s) end
	-- Exercise the layout passed by Bootstrap, including the bottom safe area.
	local available = w - 24
	resize(s,touch,{
		portrait=h>w, landscapeTouch=touch and w>h, h=h, availW=available,
		corridorW=math.round(available*.52), levelOffsetX=0, safeTop=8, safeBot=21,
	})
	assert(bar.AnchorPoint.Y==1 and bar.Position.Y.Scale==1 and bar.Position.Y.Offset==-21)
	assert(bar.Position.X.Scale==.5 and bar.Position.X.Offset==0)
	assert(bar.Size.X.Offset*bar.UIScale.Scale<=available+0.01)
end
local panel = bar.Panel
local d = {iq=0, r=0, pending=0}
show(d)
assert(panel.Track.IQ.Text=="0 / 1 IQ" and bar.Medal.Center.Rank.Text=="0")
assert(panel.Goal.State.Text=="REBIRTH  •  LV. 4")
d.iq=0.5
show(d)
assert(panel.Track.Fill.Size.X.Scale==.5 and animations==1)
d.iq=21.25
show(d)
assert(panel.Track.IQ.Text=="0.25 / 20 IQ" and bar.Medal.Center.Rank.Text=="2" and animations==2)
reduced=true
d.iq,d.pending=81,5
show(d)
assert(panel.Goal.State.Text=="COLLECT WINS" and animations==2)
d.pending=0
show(d)
assert(panel.Goal.State.Text=="REBIRTH READY")
d.r,d.iq=1,0
show(d)
assert(panel.Track.IQ.Text=="0 / 0.625 IQ" and panel.Goal.State.Text=="REBIRTH  •  LV. 9")
d.r,d.iq=C.maxRebirths,C.maxIQ
show(d)
assert(panel.Next.Text=="MAX IQ" and panel.Goal.State.Text=="MAX REBIRTHS")
print("Level HUD passed: six calculated viewport sizes, IQ overflow, pending Wins, rebirth, cap, reduced motion")

-- The rebirth dialog must update even when the only event is automatic study.
local pressed, sent, caption
U.fonts.body = rb.Enum.Font.GothamBold
U.blue, U.purple = "3366DD", "6633DD"
U.open = function() return create("Frame") end
U.card, U.pill, U.icon, U.iconChip = U.frame, U.frame, function() end, function(parent) return create("Frame",parent) end
U.progress = function(parent) return nil, create("Frame",parent) end
U.button = function(parent, _, _, _, _, _, _, callback)
	pressed = callback
	return create("TextButton",parent)
end
U.setCaption = function(_,text) caption=text end
U.setButtonColor, U.setPulse, U.focus = function() end, function() end, function() end
env.script = {Parent={UI=U}}
env.game = {GetService=function() return {Shared={Config=C, Assets={Art={}}}} end}
env.require = function(module) return module end
local menus = lua.load(ui.Menus.Source, {environment=env, injectGlobals=true})()
local function send(action) sent=action end
d = {iq=80.5, r=0, pending=0}
menus.show("Rebirth",d,send)
pressed()
assert(not sent and caption=="Reach level 4 to rebirth")
d.iq=81
menus.refreshRebirth(d)
assert(caption=="Rebirth now!  ×2 IQ")
pressed()
assert(sent=="Rebirth")
sent=nil
menus.refreshRebirth({iq=81, r=0, pending=3})
pressed()
assert(not sent and caption=="Collect your Wins first")
menus.show("Rebirth",{iq=0,r=1,pending=0},send)
assert(caption=="Reach level 9 to rebirth")
pressed=nil
menus.show("Rebirth",{iq=0,r=C.maxRebirths,pending=0},send)
assert(not pressed)
print("Rebirth dialog passed: live threshold, pending Wins, next cycle, final cap")

-- Paging between same-kind pets must keep each preview, bonus and Toggle target.
local actions,labels,preview = {},{},nil
U.rarity={"22C55E"}
U.applyPillArt=function() end
U.viewport=function(parent) return create("Frame",parent) end
U.label=function(parent,text)
	labels[text]=true
	return create("TextLabel",parent)
end
U.button=function(parent,text,_,_,_,_,_,callback)
	actions[text]=callback
	return create("TextButton",parent)
end
local art={pet=function(_,id,uni) preview={kind=id,university=uni} end}
env.game={GetService=function() return {Shared={Config=C,Assets={Art=art}}} end}
local pets=lua.load(ui.Menus.Source,{environment=env,injectGlobals=true})()
local selected
local function toggle(action,id)
	assert(action=="Toggle")
	selected=id
end
d={wins=0,pets={{kind=1,id=5,university=false,on=true},{kind=1,id=7,university=true,on=false}}}
for _,world in {true,false} do
	d.university=world
	C.displayCampus(d)
	actions,labels={},{}
	pets.show("Pets",d,toggle)
	assert(preview.university==false and labels.SCHOOL and labels["Pencil Pet  #5"])
	actions.Unequip()
	assert(selected==5)
	actions["›"]()
	assert(preview.university and labels.UNIVERSITY and labels["Quill Scout  #7"])
	actions.Equip()
	assert(selected==7)
end
print("Pets menu passed: both campus previews and selection by individual ID")
