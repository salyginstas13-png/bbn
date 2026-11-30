repeat task.wait() until game:IsLoaded()

local env=(type(getgenv)=="function" and getgenv()) or _G
if env and type(env.LegitHubUnload)=="function" then
	pcall(env.LegitHubUnload)
end
if env and type(env.ProHubUnload)=="function" then
	pcall(env.ProHubUnload)
end

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local MarketplaceService=game:GetService("MarketplaceService")
local HttpService=game:GetService("HttpService")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local SoundService=game:GetService("SoundService")
local Stats=game:GetService("Stats")
local CoreGui=game:GetService("CoreGui")

repeat task.wait() until Players.LocalPlayer
local LocalPlayer=Players.LocalPlayer

pcall(function() RunService:UnbindFromRenderStep("LegitHub_ThirdPersonCam") end)
pcall(function() RunService:UnbindFromRenderStep("ProHub_ThirdPersonCam") end)

local function safeHttpGet(url)
	local ok,res=pcall(function() return game:HttpGet(url) end)
	if ok and type(res)=="string" and #res>50 then return res end
	local req=(type(request)=="function" and request) or (type(http_request)=="function" and http_request) or (syn and syn.request)
	if req then
		local ok2,r=pcall(req,{Url=url,Method="GET"})
		if ok2 and type(r)=="table" and type(r.Body)=="string" then return r.Body end
	end
	return nil
end

local WindUI=(env and type(env.LegitHub_WindUI)=="table") and env.LegitHub_WindUI or nil
if not WindUI then
	for _,u in ipairs({
		"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
		"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
		"https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua"
	}) do
		local body=safeHttpGet(u)
		if body and #body>5000 and not body:find("404: Not Found") then
			local fn=loadstring(body)
			if fn then
				local okRun,lib=pcall(fn)
				if okRun and type(lib)=="table" then
					WindUI=lib
					if env then env.LegitHub_WindUI=lib end
					break
				end
			end
		end
	end
end
if not WindUI then return end

local DEFAULT_THEME_COLOR=Color3.fromRGB(255,255,255)
local InitialClockTime=Lighting.ClockTime

local State={
	SilentAim=false,SilentMode="Head",HitChance=100,ShowCircle=false,CircleColor=Color3.fromRGB(220,210,235),CircleFill=14,CircleRadius=100,NoRecoil=false,
	Lines=false,LinesColor=Color3.fromRGB(255,255,255),LinesDistance=100,
	ShowRealCrosshair=false,CrosshairColor=Color3.fromRGB(255,45,45),CrosshairSize=13,CrosshairSpeed=8,CrosshairThickness=3,
	TimeOfDay=math.clamp(math.floor(InitialClockTime+0.5),0,24),
	FpsBoost=false,PingOpt=false,Spinbot=false,SpinSpeed=50,
	CustomCrosshair=false,SpinCustomCrosshair=false,CustomChColor=Color3.fromRGB(255,255,255),CustomChSize=13,CustomChSpeed=8,CustomChThick=3,
	FlySpeed=50,FlyEnabled=false,InfiniteJump=false,NoclipEnabled=false,
	SoundsType="Hitsound",Hitsounds=false,HitsoundType="Neverlose",SoundVolume=3,
	ThemeColor=DEFAULT_THEME_COLOR,Language="Русский"
}

local UI={}
local Unloaded,isLoadingConfig,timeChangedByUser,infiniteYieldInjected=false,false,false,false
local ScriptStartTick=tick()
local Connections,Threads={},{}
local function trackConn(c) if c then table.insert(Connections,c) end return c end
local function trackThread(fn) local t=task.spawn(fn) table.insert(Threads,t) return t end

local Languages={
	["Русский"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="Ник",Age="Возраст аккаунта",Days="дн.",Injector="Инжектор",
		PlaceName="Плейс",PlaceOnline="Онлайн плейса",ServerOnline="Онлайн сервера",
		FpsLabel="FPS",PingLabel="Пинг",Ms="мс",
		Release="Релиз: 1 декабря",Stealer="Нет стиллера",Status="Статус: Работает",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="Сила заливки круга",CircleSize="Размер круга",NoRecoil="No Recoil",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="Дистанция линий",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="Размер прицела",CrosshairSpeed="Скорость вращения",CrosshairThickness="Жирность прицела",
		TimeOfDay="Время суток",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="Цвет кастомного прицела",CustomChSize="Размер кастомного прицела",CustomChSpeed="Скорость вращения прицела",CustomChThick="Жирность кастомного прицела",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="Выбор звука",SoundVolume="Громкость звуков",
		LangTitle="Язык / Language",ConfigName="Название конфига",
		SelectConfig="Выбор конфига",SaveCfg="Сохранить конфиг",LoadCfg="Загрузить конфиг",
		DeleteCfg="Удалить конфиг",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield уже заинжекчен",IYDone="Infinite Yield успешно заинжекчен"
	},
	["English"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="Nickname",Age="Account Age",Days="days",Injector="Executor",
		PlaceName="Place",PlaceOnline="Place Online",ServerOnline="Server Online",
		FpsLabel="FPS",PingLabel="Ping",Ms="ms",
		Release="Release: December 1",Stealer="No Stealer",Status="Status: Working",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="Circle Fill Opacity",CircleSize="Circle Size",NoRecoil="No Recoil",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="Lines Distance",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="Crosshair Size",CrosshairSpeed="Rotation Speed",CrosshairThickness="Crosshair Thickness",
		TimeOfDay="Time of Day",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="Custom Crosshair Color",CustomChSize="Custom Crosshair Size",CustomChSpeed="Custom Crosshair Speed",CustomChThick="Custom Crosshair Thickness",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="Sound Type",SoundVolume="Sound Volume",
		LangTitle="Language",ConfigName="Config Name",
		SelectConfig="Select Config",SaveCfg="Save Config",LoadCfg="Load Config",
		DeleteCfg="Delete Config",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield is already injected",IYDone="Infinite Yield injected"
	},
	["العربية"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="الاسم",Age="عمر الحساب",Days="يوم",Injector="الحاقن",
		PlaceName="الماب",PlaceOnline="المتصلون بالماب",ServerOnline="متصلو السيرفر",
		FpsLabel="FPS",PingLabel="البنق",Ms="ms",
		Release="الإصدار: 1 ديسمبر",Stealer="بدون ستيلر",Status="الحالة: يعمل",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="قوة لون الدائرة",CircleSize="حجم الدائرة",NoRecoil="No Recoil",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="مسافة الخطوط",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="حجم المؤشر",CrosshairSpeed="سرعة الدوران",CrosshairThickness="سمك المؤشر",
		TimeOfDay="وقت اليوم",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="لون المؤشر المخصص",CustomChSize="حجم المؤشر المخصص",CustomChSpeed="سرعة دوران المؤشر",CustomChThick="سمك المؤشر المخصص",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="نوع الصوت",SoundVolume="مستوى الصوت",
		LangTitle="اللغة / Language",ConfigName="اسم الكونفق",
		SelectConfig="اختر الكونفق",SaveCfg="حفظ الكونفق",LoadCfg="تحميل الكونفق",
		DeleteCfg="حذف الكونفق",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="تم حقن Infinite Yield مسبقاً",IYDone="تم حقن Infinite Yield"
	},
	["中文"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="昵称",Age="账号天数",Days="天",Injector="注入器",
		PlaceName="游戏名称",PlaceOnline="游戏在线",ServerOnline="服务器在线",
		FpsLabel="FPS",PingLabel="延迟",Ms="ms",
		Release="发布日期: 12月1日",Stealer="无盗号木马",Status="状态: 正常运行",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="圆圈填充强度",CircleSize="圆圈大小",NoRecoil="No Recoil",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="射线显示距离",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="准星大小",CrosshairSpeed="旋转速度",CrosshairThickness="准星粗细",
		TimeOfDay="时间调节",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="自定义准星颜色",CustomChSize="自定义准星大小",CustomChSpeed="自定义准星转速",CustomChThick="自定义准星粗细",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="音效选择",SoundVolume="音效音量",
		LangTitle="语言 / Language",ConfigName="配置名称",
		SelectConfig="选择配置",SaveCfg="保存配置",LoadCfg="加载配置",
		DeleteCfg="删除配置",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield 已经注入过了",IYDone="Infinite Yield 注入成功"
	},
	["한국어"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="닉네임",Age="계정 일수",Days="일",Injector="인젝터",
		PlaceName="플레이스",PlaceOnline="전체 동접",ServerOnline="서버 인원",
		FpsLabel="FPS",PingLabel="핑",Ms="ms",
		Release="출시: 12월 1일",Stealer="스틸러 없음",Status="상태: 작동 중",
		SilentAim="Silent Aim",SilentMode="Silent Aim Mode",HitChance="Hit Chance",
		ShowCircle="Show Silent Aim Circle",CircleColor="Silent Aim Circle Color",CircleFill="원 내부 색상 강도",CircleSize="원 크기",NoRecoil="No Recoil",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="라인 표시 거리",
		ShowRealCrosshair="Show My Real Crosshair",CrosshairColor="Color Real Crosshair",
		CrosshairSize="조준선 크기",CrosshairSpeed="회전 속도",CrosshairThickness="조준선 굵기",
		TimeOfDay="시간 조절",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",InfiniteYield="Infinite Yield",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="커스텀 조준선 색상",CustomChSize="커스텀 조준선 크기",CustomChSpeed="커스텀 조준선 회전 속도",CustomChThick="커스텀 조준선 굵기",
		FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="사운드 선택",SoundVolume="사운드 볼륨",
		LangTitle="언어 / Language",ConfigName="컨피그 이름",
		SelectConfig="컨피그 선택",SaveCfg="컨피그 저장",LoadCfg="컨피그 불러오기",
		DeleteCfg="컨피그 삭제",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield가 이미 인젝션되었습니다",IYDone="Infinite Yield 인젝션 완료"
	}
}

local function L(key)
	local pack=Languages[State.Language] or Languages["Русский"]
	return pack[key] or Languages["English"][key] or key
end

local function isDefaultWhite(col) return col.R>0.94 and col.G>0.94 and col.B>0.94 end
local function colorsEqual(a,b) return a and b and math.abs(a.R-b.R)<0.01 and math.abs(a.G-b.G)<0.01 and math.abs(a.B-b.B)<0.01 end
local guiParent=(type(gethui)=="function" and select(2,pcall(gethui))) or CoreGui

local function styleOpenPillButton()
	pcall(function()
		for _,gui in ipairs(guiParent:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name:lower():find("windui") then
				for _,obj in ipairs(gui:GetDescendants()) do
					if obj:IsA("TextLabel") and obj.Text=="LegitHub" then
						local pill=obj.Parent
						while pill and pill~=gui do
							if (pill:IsA("Frame") or pill:IsA("TextButton") or pill:IsA("ImageButton") or pill:IsA("CanvasGroup"))
								and pill.AbsoluteSize.Y>18 and pill.AbsoluteSize.Y<=56
								and pill.AbsoluteSize.X>60 and pill.AbsoluteSize.X<=260 then
								if pill.BackgroundTransparency<0.95 then
									pill.BackgroundColor3=Color3.fromRGB(14,14,17)
									pill.BackgroundTransparency=0.06
								end
								local corner=pill:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",pill)
								corner.CornerRadius=UDim.new(1,0)
								local st=pill:FindFirstChildOfClass("UIStroke")
								if st then
									st.Color=isDefaultWhite(State.ThemeColor) and Color3.fromRGB(58,58,68) or State.ThemeColor
									st.Thickness=1.3
								end
								for _,sub in ipairs(pill:GetDescendants()) do
									if sub:IsA("UICorner") then sub.CornerRadius=UDim.new(1,0)
									elseif (sub:IsA("Frame") or sub:IsA("TextButton") or sub:IsA("ImageButton") or sub:IsA("CanvasGroup"))
										and sub.BackgroundTransparency<0.95 and sub.Name~="Divider" and sub.AbsoluteSize.X>10 then
										sub.BackgroundColor3=Color3.fromRGB(14,14,17)
									elseif sub:IsA("ImageLabel") then sub.ImageColor3=State.ThemeColor end
								end
							end
							pill=pill.Parent
						end
					end
				end
			end
		end
	end)
end

local isApplyingTheme=false
local function applyWindTheme(accentCol)
	if isApplyingTheme or typeof(accentCol)~="Color3" then return end
	isApplyingTheme=true
	State.ThemeColor=accentCol
	local outlineCol=isDefaultWhite(accentCol) and Color3.fromRGB(58,58,68) or accentCol
	pcall(function()
		WindUI:AddTheme({
			Name="LegitHubDark",Accent=accentCol,Dialog=Color3.fromRGB(20,20,24),Outline=outlineCol,
			Text=Color3.fromRGB(245,245,248),Placeholder=Color3.fromRGB(145,145,155),
			Background=Color3.fromRGB(14,14,17),Button=Color3.fromRGB(32,32,38),Icon=accentCol
		})
		WindUI:SetTheme("LegitHubDark")
	end)
	styleOpenPillButton()
	isApplyingTheme=false
end

applyWindTheme(State.ThemeColor)

local Window=WindUI:CreateWindow({
	Title="LegitHub",Icon="zap",Author="LegitHub",Folder="LegitHub",
	Size=UDim2.fromOffset(600,420),Transparent=true,Theme="LegitHubDark",
	SideBarWidth=165,HideSearchBar=true,ScrollBarEnabled=true
})

pcall(function()
	Window:EditOpenButton({
		Title="LegitHub",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=1.3,
		Color=ColorSequence.new(Color3.fromRGB(14,14,17),Color3.fromRGB(14,14,17)),
		OnlyMobile=false,Enabled=true,Draggable=true
	})
end)

trackThread(function()
	for _=1,8 do styleOpenPillButton() task.wait(0.25) end
end)

local ExecutorName="Unknown"
pcall(function()
	if type(identifyexecutor)=="function" then ExecutorName=tostring(identifyexecutor())
	elseif type(getexecutorname)=="function" then ExecutorName=tostring(getexecutorname()) end
end)

local PlaceNameText,PlaceOnlineText=game.Name,"..."
trackThread(function()
	local ok,info=pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
	if ok and type(info)=="table" and info.Name then PlaceNameText=tostring(info.Name) end
	local body=safeHttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(game.GameId))
	if body then
		local okJ,dec=pcall(function() return HttpService:JSONDecode(body) end)
		if okJ and type(dec)=="table" and type(dec.data)=="table" and dec.data[1] and dec.data[1].playing then
			PlaceOnlineText=tostring(dec.data[1].playing)
			return
		end
	end
	PlaceOnlineText=tostring(#Players:GetPlayers())
end)

UI.TabMain=Window:Tab({Title=L("Main"),Icon="house"})
UI.TabCombat=Window:Tab({Title=L("Combat"),Icon="crosshair"})
UI.TabVisuals=Window:Tab({Title=L("Visuals"),Icon="eye"})
UI.TabMisc=Window:Tab({Title=L("Misc"),Icon="wrench"})
UI.TabPlayer=Window:Tab({Title=L("Player"),Icon="user"})
UI.TabSettings=Window:Tab({Title=L("Settings"),Icon="settings"})

UI.PlayerInfoPara=UI.TabMain:Paragraph({Title=L("PlayerInfo"),Desc=""})
UI.PlaceInfoPara=UI.TabMain:Paragraph({Title=L("PlaceInfo"),Desc=""})
UI.FpsPingPara=UI.TabMain:Paragraph({Title=L("FpsPingInfo"),Desc=""})
UI.ScriptInfoPara=UI.TabMain:Paragraph({Title=L("ScriptInfo"),Desc=""})

local currentFps,frameCounter,lastFpsClock=60,0,tick()
local function getPingMs()
	local ok,val=pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()+0.5) end)
	if ok and type(val)=="number" and val>0 then return val end
	local ok2,val2=pcall(function() return math.floor(LocalPlayer:GetNetworkPing()*1000+0.5) end)
	if ok2 and type(val2)=="number" and val2>=0 then return val2 end
	return 0
end

local function updateMainParagraphs()
	local srvOnline=tostring(#Players:GetPlayers()).." / "..tostring(Players.MaxPlayers)
	local pingVal=getPingMs()
	pcall(function()
		UI.PlayerInfoPara:SetTitle(L("PlayerInfo"))
		UI.PlayerInfoPara:SetDesc(L("Nick")..": "..LocalPlayer.Name.."\n"..L("Age")..": "..tostring(LocalPlayer.AccountAge).." "..L("Days").."\n"..L("Injector")..": "..ExecutorName)
		UI.PlaceInfoPara:SetTitle(L("PlaceInfo"))
		UI.PlaceInfoPara:SetDesc(L("PlaceName")..": "..PlaceNameText.."\n"..L("PlaceOnline")..": "..PlaceOnlineText.."\n"..L("ServerOnline")..": "..srvOnline)
		UI.FpsPingPara:SetTitle(L("FpsPingInfo"))
		UI.FpsPingPara:SetDesc(L("FpsLabel")..": "..tostring(currentFps).."\n"..L("PingLabel")..": "..tostring(pingVal).." "..L("Ms"))
		UI.ScriptInfoPara:SetTitle(L("ScriptInfo"))
		UI.ScriptInfoPara:SetDesc(L("Release").."\n"..L("Stealer").."\n"..L("Status"))
	end)
end

updateMainParagraphs()
trackThread(function()
	while not Unloaded do updateMainParagraphs() task.wait(0.6) end
end)

-- Custom Crosshair
if guiParent:FindFirstChild("LegitHub_CustomCrosshairGui") then guiParent.LegitHub_CustomCrosshairGui:Destroy() end
local CustomCrosshairGui=Instance.new("ScreenGui")
CustomCrosshairGui.Name="LegitHub_CustomCrosshairGui"
CustomCrosshairGui.IgnoreGuiInset=true
CustomCrosshairGui.ResetOnSpawn=false
CustomCrosshairGui.DisplayOrder=999999
CustomCrosshairGui.Enabled=false
CustomCrosshairGui.Parent=guiParent

local CustomChHolder=Instance.new("Frame")
CustomChHolder.AnchorPoint=Vector2.new(0.5,0.5)
CustomChHolder.Position=UDim2.fromScale(0.5,0.5)
CustomChHolder.Size=UDim2.fromOffset(44,44)
CustomChHolder.BackgroundTransparency=1
CustomChHolder.Parent=CustomCrosshairGui

local CustomChLines={}
local function makeCustomChLine(anchor,pos)
	local line=Instance.new("Frame")
	line.AnchorPoint=anchor
	line.Position=pos
	line.BackgroundColor3=State.CustomChColor
	line.BorderSizePixel=0
	line.Parent=CustomChHolder
	Instance.new("UICorner",line).CornerRadius=UDim.new(1,0)
	local st=Instance.new("UIStroke",line)
	st.Color=Color3.fromRGB(12,12,14)
	st.Thickness=1.1
	table.insert(CustomChLines,line)
	return line
end

local CLineTop=makeCustomChLine(Vector2.new(0.5,1),UDim2.new(0.5,0,0.5,-5))
local CLineBottom=makeCustomChLine(Vector2.new(0.5,0),UDim2.new(0.5,0,0.5,5))
local CLineLeft=makeCustomChLine(Vector2.new(1,0.5),UDim2.new(0.5,-5,0.5,0))
local CLineRight=makeCustomChLine(Vector2.new(0,0.5),UDim2.new(0.5,5,0.5,0))

local function updateCustomCrosshairStyle()
	local th=State.CustomChThick
	local len=State.CustomChSize
	local gap=math.max(3,math.floor(len*0.38))
	local holderSize=(len+gap)*2+10
	CustomChHolder.Size=UDim2.fromOffset(holderSize,holderSize)
	CLineTop.Position=UDim2.new(0.5,0,0.5,-gap)
	CLineBottom.Position=UDim2.new(0.5,0,0.5,gap)
	CLineLeft.Position=UDim2.new(0.5,-gap,0.5,0)
	CLineRight.Position=UDim2.new(0.5,gap,0.5,0)
	CLineTop.Size=UDim2.fromOffset(th,len)
	CLineBottom.Size=UDim2.fromOffset(th,len)
	CLineLeft.Size=UDim2.fromOffset(len,th)
	CLineRight.Size=UDim2.fromOffset(len,th)
	for _,line in ipairs(CustomChLines) do line.BackgroundColor3=State.CustomChColor end
end
updateCustomCrosshairStyle()

local HiddenRivalsCrosshairs=setmetatable({},{__mode="k"})
local function isRivalsCrosshairGui(obj)
	if not obj:IsA("GuiObject") then return false end
	if obj:IsDescendantOf(guiParent) then return false end
	local cur=obj
	while cur and cur~=game do
		local n=cur.Name:lower()
		if n:find("crosshair") or n:find("reticle") or n:find("hitmarker") then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function setRivalsCrosshairHidden(hide)
	pcall(function()
		local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		if hide then
			for _,d in ipairs(pg:GetDescendants()) do
				if d:IsA("GuiObject") and isRivalsCrosshairGui(d) then
					if HiddenRivalsCrosshairs[d]==nil then
						HiddenRivalsCrosshairs[d]=d.Visible
					end
					d.Visible=false
				end
			end
		else
			for obj,wasVis in pairs(HiddenRivalsCrosshairs) do
				if obj and obj.Parent then
					obj.Visible=wasVis
				end
			end
			table.clear(HiddenRivalsCrosshairs)
		end
	end)
end

local function applyCustomCrosshair(enabled)
	State.CustomCrosshair=enabled
	CustomCrosshairGui.Enabled=enabled
	setRivalsCrosshairHidden(enabled)
	if not enabled then
		CustomChHolder.Rotation=0
	end
end

task.spawn(function()
	local pg=LocalPlayer:WaitForChild("PlayerGui",10)
	if pg and not Unloaded then
		trackConn(pg.DescendantAdded:Connect(function(d)
			if State.CustomCrosshair and not Unloaded and d:IsA("GuiObject") and isRivalsCrosshairGui(d) then
				if HiddenRivalsCrosshairs[d]==nil then HiddenRivalsCrosshairs[d]=d.Visible end
				d.Visible=false
			end
		end))
	end
end)

-- Silent Aim Circle GUI
if guiParent:FindFirstChild("LegitHub_SilentCircleGui") then guiParent.LegitHub_SilentCircleGui:Destroy() end
local CircleGui=Instance.new("ScreenGui")
CircleGui.Name="LegitHub_SilentCircleGui"
CircleGui.IgnoreGuiInset=true
CircleGui.ResetOnSpawn=false
CircleGui.DisplayOrder=999999
CircleGui.Enabled=false
CircleGui.Parent=guiParent

local OuterCircle=Instance.new("Frame")
OuterCircle.AnchorPoint=Vector2.new(0.5,0.5)
OuterCircle.Position=UDim2.fromScale(0.5,0.5)
OuterCircle.Size=UDim2.fromOffset(State.CircleRadius*2,State.CircleRadius*2)
OuterCircle.BackgroundColor3=State.CircleColor
OuterCircle.BackgroundTransparency=1-(State.CircleFill/100)
OuterCircle.BorderSizePixel=0
OuterCircle.Parent=CircleGui
Instance.new("UICorner",OuterCircle).CornerRadius=UDim.new(1,0)

local OuterStroke=Instance.new("UIStroke",OuterCircle)
OuterStroke.Color=State.CircleColor
OuterStroke.Thickness=1.7
OuterStroke.Transparency=0.18

local function updateCircleVisual()
	local r=State.CircleRadius
	OuterCircle.Size=UDim2.fromOffset(r*2,r*2)
	OuterCircle.BackgroundColor3=State.CircleColor
	OuterCircle.BackgroundTransparency=1-(math.clamp(State.CircleFill,0,100)/100)
	OuterStroke.Color=State.CircleColor
end
updateCircleVisual()

-- Lines
if guiParent:FindFirstChild("LegitHub_LinesGui") then guiParent.LegitHub_LinesGui:Destroy() end
local LinesGui=Instance.new("ScreenGui")
LinesGui.Name="LegitHub_LinesGui"
LinesGui.IgnoreGuiInset=true
LinesGui.ResetOnSpawn=false
LinesGui.DisplayOrder=999997
LinesGui.Enabled=false
LinesGui.Parent=guiParent

local PlayerLines={}
local function removeLineForPlayer(plr)
	local fr=PlayerLines[plr]
	if fr then
		pcall(function() fr:Destroy() end)
		PlayerLines[plr]=nil
	end
end

local function ensureLineForPlayer(plr)
	local fr=PlayerLines[plr]
	if fr and fr.Parent then return fr end
	fr=Instance.new("Frame")
	fr.Name="LH_Line_"..plr.Name
	fr.AnchorPoint=Vector2.new(0.5,0.5)
	fr.BorderSizePixel=0
	fr.BackgroundColor3=State.LinesColor
	fr.BackgroundTransparency=0.15
	fr.Visible=false
	fr.Parent=LinesGui
	PlayerLines[plr]=fr
	return fr
end

local function updatePlayerLines()
	if not State.Lines or Unloaded then
		LinesGui.Enabled=false
		for plr,_ in pairs(PlayerLines) do removeLineForPlayer(plr) end
		return
	end
	LinesGui.Enabled=true
	local cam=workspace.CurrentCamera
	if not cam then return end
	local vp=cam.ViewportSize
	if vp.X<=0 or vp.Y<=0 then return end
	local origin=Vector2.new(vp.X*0.5,vp.Y)

	local myCh=LocalPlayer.Character
	local myRoot=myCh and (myCh:FindFirstChild("HumanoidRootPart") or myCh:FindFirstChild("Head"))
	local refPos=myRoot and myRoot.Position or cam.CFrame.Position
	local maxDist=State.LinesDistance

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer then
			local ch=plr.Character
			local hrp=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Head"))
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local isTeam=(LocalPlayer.Team~=nil and plr.Team~=nil and LocalPlayer.Team==plr.Team)
			local dist=hrp and (hrp.Position-refPos).Magnitude or math.huge
			if not ch or not hrp or (hum and hum.Health<=0) or isTeam or dist>maxDist then
				removeLineForPlayer(plr)
			else
				local sp=cam:WorldToViewportPoint(hrp.Position)
				local target2D
				if sp.Z>0 then
					target2D=Vector2.new(sp.X,sp.Y)
				else
					local invX=vp.X-sp.X
					local invY=vp.Y-sp.Y
					local dir=Vector2.new(invX,invY)-origin
					if dir.Magnitude<0.01 then dir=Vector2.new(0,-1) end
					target2D=origin+dir.Unit*math.max(vp.X,vp.Y)
				end
				local fr=ensureLineForPlayer(plr)
				local diff=target2D-origin
				local len=diff.Magnitude
				local mid=(origin+target2D)*0.5
				fr.Position=UDim2.fromOffset(mid.X,mid.Y)
				fr.Size=UDim2.fromOffset(len,1.8)
				fr.Rotation=math.deg(math.atan2(diff.Y,diff.X))
				fr.BackgroundColor3=State.LinesColor
				fr.Visible=(len>1)
			end
		end
	end
end

-- Real Crosshair GUI
if guiParent:FindFirstChild("LegitHub_RealCrosshairGui") then guiParent.LegitHub_RealCrosshairGui:Destroy() end
local RealCrosshairGui=Instance.new("ScreenGui")
RealCrosshairGui.Name="LegitHub_RealCrosshairGui"
RealCrosshairGui.IgnoreGuiInset=true
RealCrosshairGui.ResetOnSpawn=false
RealCrosshairGui.DisplayOrder=999998
RealCrosshairGui.Enabled=false
RealCrosshairGui.Parent=guiParent

local RealCrosshairHolder=Instance.new("Frame")
RealCrosshairHolder.AnchorPoint=Vector2.new(0.5,0.5)
RealCrosshairHolder.Position=UDim2.fromScale(0.5,0.5)
RealCrosshairHolder.Size=UDim2.fromOffset(44,44)
RealCrosshairHolder.BackgroundTransparency=1
RealCrosshairHolder.Parent=RealCrosshairGui

local CrosshairLines={}
local function makeCrosshairLine(anchor,pos)
	local line=Instance.new("Frame")
	line.AnchorPoint=anchor
	line.Position=pos
	line.BackgroundColor3=State.CrosshairColor
	line.BorderSizePixel=0
	line.Parent=RealCrosshairHolder
	Instance.new("UICorner",line).CornerRadius=UDim.new(1,0)
	local st=Instance.new("UIStroke",line)
	st.Color=Color3.fromRGB(12,12,14)
	st.Thickness=1.1
	table.insert(CrosshairLines,line)
	return line
end

local LineTop=makeCrosshairLine(Vector2.new(0.5,1),UDim2.new(0.5,0,0.5,-5))
local LineBottom=makeCrosshairLine(Vector2.new(0.5,0),UDim2.new(0.5,0,0.5,5))
local LineLeft=makeCrosshairLine(Vector2.new(1,0.5),UDim2.new(0.5,-5,0.5,0))
local LineRight=makeCrosshairLine(Vector2.new(0,0.5),UDim2.new(0.5,5,0.5,0))

local function updateRealCrosshairStyle()
	local th=State.CrosshairThickness
	local len=State.CrosshairSize
	local gap=math.max(3,math.floor(len*0.38))
	local holderSize=(len+gap)*2+10
	RealCrosshairHolder.Size=UDim2.fromOffset(holderSize,holderSize)
	LineTop.Position=UDim2.new(0.5,0,0.5,-gap)
	LineBottom.Position=UDim2.new(0.5,0,0.5,gap)
	LineLeft.Position=UDim2.new(0.5,-gap,0.5,0)
	LineRight.Position=UDim2.new(0.5,gap,0.5,0)
	LineTop.Size=UDim2.fromOffset(th,len)
	LineBottom.Size=UDim2.fromOffset(th,len)
	LineLeft.Size=UDim2.fromOffset(len,th)
	LineRight.Size=UDim2.fromOffset(len,th)
	for _,line in ipairs(CrosshairLines) do line.BackgroundColor3=State.CrosshairColor end
end
updateRealCrosshairStyle()

-- Player Movement (Fly, Infinite Jump, Noclip)
local NoclipOrigCollide=setmetatable({},{__mode="k"})
local wasNoclipActive,wasFlyingActive=false,false

local function restoreNoclipParts()
	for pt,orig in pairs(NoclipOrigCollide) do
		if pt and pt.Parent and pt:IsA("BasePart") then
			pcall(function() pt.CanCollide=orig end)
		end
	end
	table.clear(NoclipOrigCollide)
end

local function applyFlyState(enabled)
	State.FlyEnabled=enabled
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if enabled then
		wasFlyingActive=true
		if hrp then
			pcall(function()
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
			end)
		end
		if hum and hum.Health>0 then
			pcall(function() hum.PlatformStand=true end)
		end
	else
		if wasFlyingActive then
			wasFlyingActive=false
			if hrp then
				pcall(function()
					hrp.AssemblyLinearVelocity=Vector3.zero
					hrp.AssemblyAngularVelocity=Vector3.zero
				end)
			end
			if hum then
				pcall(function()
					hum.PlatformStand=false
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end)
			end
		end
	end
end

local function applyNoclipState(enabled)
	State.NoclipEnabled=enabled
	if enabled then
		wasNoclipActive=true
	elseif wasNoclipActive then
		wasNoclipActive=false
		restoreNoclipParts()
	end
end

trackConn(UserInputService.JumpRequest:Connect(function()
	if Unloaded or not State.InfiniteJump then return end
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health>0 then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			if hrp then
				local jumpVel=(hum.UseJumpPower and hum.JumpPower>0) and hum.JumpPower or 50
				hrp.AssemblyLinearVelocity=Vector3.new(hrp.AssemblyLinearVelocity.X,math.max(hrp.AssemblyLinearVelocity.Y,jumpVel),hrp.AssemblyLinearVelocity.Z)
			end
		end)
	end
end))

trackConn(RunService.Stepped:Connect(function()
	if Unloaded then return end
	local ch=LocalPlayer.Character
	if State.NoclipEnabled and ch then
		wasNoclipActive=true
		for _,d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") then
				if NoclipOrigCollide[d]==nil then
					NoclipOrigCollide[d]=d.CanCollide
				end
				if d.CanCollide then
					d.CanCollide=false
				end
			end
		end
	elseif wasNoclipActive then
		wasNoclipActive=false
		restoreNoclipParts()
	end
end))

-- Combat & Hitsounds
local CurrentTarget,CurrentTargetPart,CurrentTargetDist=nil,nil,0
local aimbotThread,hitRollSuccess,lastHitRollClock,lastRolledTarget,lastWeaponFireClock,lastHitsoundClock=nil,true,0,nil,0,0
local directHitStamps,lastDamagedByMe={},{}

local function evaluateHitChance(forceRoll)
	if State.HitChance>=100 then hitRollSuccess=true return true end
	if State.HitChance<=0 then hitRollSuccess=false return false end
	local now=tick()
	if forceRoll or (now-lastHitRollClock)>=0.28 then
		lastHitRollClock=now
		hitRollSuccess=(math.random(1,100)<=State.HitChance)
	end
	return hitRollSuccess
end

local function isHoldingWeapon()
	local ch=LocalPlayer.Character
	if not ch then return false end
	if ch:FindFirstChildOfClass("Tool") then return true end
	for _,obj in ipairs(ch:GetChildren()) do
		if obj:IsA("Model") and (obj:FindFirstChild("Handle") or obj:FindFirstChild("Muzzle") or obj:FindFirstChild("Barrel") or obj:FindFirstChild("Tip")) then
			return true
		end
	end
	return false
end

trackConn(UserInputService.InputBegan:Connect(function(inp,gp)
	if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
		evaluateHitChance(true)
		if not gp and isHoldingWeapon() then lastWeaponFireClock=tick() end
	end
end))

local LocalToolConns={}
local function bindLocalToolAttack(char)
	for _,cn in ipairs(LocalToolConns) do pcall(function() cn:Disconnect() end) end
	table.clear(LocalToolConns)
	if not char then return end
	local function hookTool(t)
		if t:IsA("Tool") then
			table.insert(LocalToolConns,t.Activated:Connect(function()
				lastWeaponFireClock=tick()
				evaluateHitChance(true)
			end))
		end
	end
	for _,ch in ipairs(char:GetChildren()) do hookTool(ch) end
	table.insert(LocalToolConns,char.ChildAdded:Connect(hookTool))
	if State.FlyEnabled then task.defer(applyFlyState,true) end
end
if LocalPlayer.Character then bindLocalToolAttack(LocalPlayer.Character) end
trackConn(LocalPlayer.CharacterAdded:Connect(bindLocalToolAttack))

local HitsoundIds={
	Neverlose="rbxassetid://8726881116",
	Skeet="rbxassetid://4817809188",
	Rust="rbxassetid://4764109000"
}
local function playRealHitsound()
	if not State.Hitsounds or Unloaded then return end
	local now=tick()
	if (now-lastHitsoundClock)<0.055 then return end
	lastHitsoundClock=now
	local id=HitsoundIds[State.HitsoundType] or HitsoundIds.Neverlose
	pcall(function()
		local snd=Instance.new("Sound")
		snd.SoundId=id
		snd.Volume=math.clamp(tonumber(State.SoundVolume) or 3,1,10)
		snd.Parent=SoundService
		SoundService:PlayLocalSound(snd)
		task.delay(2.5,function() if snd and snd.Parent then pcall(snd.Destroy,snd) end end)
	end)
end

local function getEnemyPlayerFromInstance(inst)
	if typeof(inst)~="Instance" then return nil end
	local cur=inst
	while cur and cur~=workspace and cur~=game do
		if cur:IsA("Model") then
			local plr=Players:GetPlayerFromCharacter(cur)
			if plr and plr~=LocalPlayer then return plr end
		end
		cur=cur.Parent
	end
	return nil
end

local function scanTableForEnemyHit(tbl,depth)
	if depth>2 or type(tbl)~="table" then return end
	for k,v in pairs(tbl) do
		if typeof(v)=="Instance" then
			local plr=getEnemyPlayerFromInstance(v)
			if plr then directHitStamps[plr]=tick() lastWeaponFireClock=tick() end
		elseif type(v)=="table" then
			scanTableForEnemyHit(v,depth+1)
		elseif type(k)=="string" and (k:lower():find("hit") or k:lower():find("damage") or k:lower():find("target")) then
			lastWeaponFireClock=tick()
		end
	end
end

pcall(function()
	if type(hookmetamethod)=="function" and type(getnamecallmethod)=="function" then
		local oldNc
		oldNc=hookmetamethod(game,"__namecall",function(self,...)
			local method=getnamecallmethod()
			if not Unloaded and not checkcaller() then
				if self==workspace and (method=="Raycast" or method=="FindPartOnRay" or method=="FindPartOnRayWithIgnoreList" or method=="FindPartOnRayWithWhitelist") then
					local res=oldNc(self,...)
					if res then
						local hitInst=(typeof(res)=="RaycastResult" and res.Instance) or (typeof(res)=="Instance" and res) or nil
						local hitPlr=hitInst and getEnemyPlayerFromInstance(hitInst)
						if hitPlr then directHitStamps[hitPlr]=tick() end
					end
					return res
				elseif (method=="FireServer" or method=="InvokeServer") and typeof(self)=="Instance" then
					local rn=self.Name:lower()
					if rn:find("shoot") or rn:find("fire") or rn:find("hit") or rn:find("damage") or rn:find("attack") or rn:find("bullet") or rn:find("weapon") or rn:find("ray") then
						lastWeaponFireClock=tick()
						scanTableForEnemyHit({...},1)
					end
				end
			end
			return oldNc(self,...)
		end)
	end
end)

local hookedHitRemotes=setmetatable({},{__mode="k"})
local function hookServerHitConfirmRemote(rem)
	if not rem or not rem:IsA("RemoteEvent") or hookedHitRemotes[rem] then return end
	local n=rem.Name:lower()
	if n:find("hitmarker") or n:find("hitconfirm") or n:find("damageindicator") or n:find("showdamage") or n=="hit" or n=="damaged" then
		hookedHitRemotes[rem]=true
		trackConn(rem.OnClientEvent:Connect(function(...)
			if not State.Hitsounds or State.SoundsType~="Hitsound" or Unloaded then return end
			local args={...}
			for i=1,#args do
				local a=args[i]
				if a==LocalPlayer or a==LocalPlayer.Name or a==LocalPlayer.UserId then playRealHitsound() return end
				if typeof(a)=="Instance" then
					local plr=getEnemyPlayerFromInstance(a)
					if plr and (LocalPlayer.Team==nil or plr.Team==nil or LocalPlayer.Team~=plr.Team) then
						lastDamagedByMe[plr]=tick()
						playRealHitsound()
						return
					end
				end
			end
			if (tick()-lastWeaponFireClock)<=0.6 then playRealHitsound() end
		end))
	end
end

for _,obj in ipairs(ReplicatedStorage:GetDescendants()) do
	if obj:IsA("RemoteEvent") then hookServerHitConfirmRemote(obj) end
end
trackConn(ReplicatedStorage.DescendantAdded:Connect(function(obj)
	if obj:IsA("RemoteEvent") then hookServerHitConfirmRemote(obj) end
end))

local function didLocalPlayerDamageEnemy(plr,char,hum)
	if not plr or plr==LocalPlayer or not char or not hum then return false end
	if LocalPlayer.Team~=nil and plr.Team~=nil and LocalPlayer.Team==plr.Team then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	local myChar=LocalPlayer.Character
	local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid")
	if not myHum or myHum.Health<=0 then return false end
	local creator=hum:FindFirstChild("creator") or char:FindFirstChild("creator")
	if creator and creator:IsA("ObjectValue") and creator.Value==LocalPlayer then return true end
	local attr=hum:GetAttribute("LastDamager") or char:GetAttribute("LastDamager") or hum:GetAttribute("Attacker") or char:GetAttribute("Attacker")
	if attr~=nil and (attr==LocalPlayer.Name or attr==LocalPlayer.UserId) then return true end
	local now=tick()
	if (now-(directHitStamps[plr] or 0))<=0.45 then return true end
	if (now-lastWeaponFireClock)<=0.35 then
		if CurrentTarget==plr then return true end
		local cam=workspace.CurrentCamera
		local targetHrp=char:FindFirstChild("HumanoidRootPart")
		if cam and targetHrp then
			local toEnemy=targetHrp.Position-cam.CFrame.Position
			if toEnemy.Magnitude>0.1 and toEnemy.Magnitude<320 and cam.CFrame.LookVector:Dot(toEnemy.Unit)>=0.96 then
				return true
			end
		end
	end
	return false
end

local PlayerConns={}
local function clearPlayerConns(plr)
	if PlayerConns[plr] then
		for _,cn in ipairs(PlayerConns[plr]) do pcall(function() cn:Disconnect() end) end
		PlayerConns[plr]=nil
	end
end

local function monitorEnemyHitsound(plr,char)
	if not plr or plr==LocalPlayer or not char or Unloaded then return end
	local hum=char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid",5)
	if not hum or Unloaded then return end
	local lastHp,deathSoundPlayed=hum.Health,false
	local function handleKillSound(damagedByUs)
		if deathSoundPlayed or not State.Hitsounds or State.SoundsType~="Deadsound" then return end
		if damagedByUs or ((tick()-(lastDamagedByMe[plr] or 0))<=1.5) then
			deathSoundPlayed=true
			playRealHitsound()
		end
	end
	local c1=hum.HealthChanged:Connect(function(newHp)
		if Unloaded then return end
		if newHp<lastHp and lastHp>0 then
			local dmgUs=didLocalPlayerDamageEnemy(plr,char,hum)
			if dmgUs then lastDamagedByMe[plr]=tick() end
			if State.Hitsounds then
				if State.SoundsType=="Hitsound" and dmgUs then playRealHitsound()
				elseif State.SoundsType=="Deadsound" and newHp<=0 then handleKillSound(dmgUs) end
			end
		end
		if newHp>0 then deathSoundPlayed=false end
		lastHp=newHp
	end)
	local c2=hum.Died:Connect(function()
		if not Unloaded then handleKillSound(didLocalPlayerDamageEnemy(plr,char,hum)) end
	end)
	PlayerConns[plr]=PlayerConns[plr] or {}
	table.insert(PlayerConns[plr],c1)
	table.insert(PlayerConns[plr],c2)
end

local function setupPlayerMonitor(plr)
	if plr==LocalPlayer then return end
	clearPlayerConns(plr)
	PlayerConns[plr]={}
	if plr.Character then task.spawn(monitorEnemyHitsound,plr,plr.Character) end
	table.insert(PlayerConns[plr],plr.CharacterAdded:Connect(function(c) monitorEnemyHitsound(plr,c) end))
end

for _,plr in ipairs(Players:GetPlayers()) do setupPlayerMonitor(plr) end
trackConn(Players.PlayerAdded:Connect(setupPlayerMonitor))

local WallCheckRP=RaycastParams.new()
WallCheckRP.FilterType=Enum.RaycastFilterType.Exclude
WallCheckRP.IgnoreWater=true

local function isTargetVisible(origin,targetPart,localChar,targetChar,cam)
	local filter={}
	if localChar then table.insert(filter,localChar) end
	if cam then table.insert(filter,cam) end
	WallCheckRP.FilterDescendantsInstances=filter
	local curOrigin=origin
	for _=1,3 do
		local dir=targetPart.Position-curOrigin
		if dir.Magnitude<0.05 then return true end
		local res=workspace:Raycast(curOrigin,dir,WallCheckRP)
		if not res then return true end
		local hit=res.Instance
		if not hit then return true end
		if targetChar and hit:IsDescendantOf(targetChar) then return true end
		if hit.Transparency>=0.98 and not hit.CanCollide then
			table.insert(filter,hit)
			WallCheckRP.FilterDescendantsInstances=filter
			curOrigin=res.Position+(dir.Unit*0.05)
		else
			return false
		end
	end
	return false
end

local function getClosestPlayer()
	local cam=workspace.CurrentCamera
	local c=LocalPlayer.Character
	local h=c and c:FindFirstChild("HumanoidRootPart")
	if not h or not cam then return nil,nil,nil,0 end
	local camOrigin=cam.CFrame.Position
	local vpCenter=Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y*0.5)
	local cl,cd,cp,cpart=nil,math.huge,nil,nil
	for _,p in ipairs(Players:GetPlayers()) do
		if p==LocalPlayer then continue end
		if LocalPlayer.Team~=nil and p.Team~=nil and LocalPlayer.Team==p.Team then continue end
		local oc=p.Character
		if not oc then continue end
		local hu=oc:FindFirstChildOfClass("Humanoid")
		if hu and hu.Health<=0 then continue end
		local oh=oc:FindFirstChild("HumanoidRootPart")
		local targetPart=(State.SilentMode=="Torso") and (oc:FindFirstChild("UpperTorso") or oc:FindFirstChild("Torso") or oh) or oc:FindFirstChild("Head")
		if not oh or not targetPart then continue end
		local hp,on=cam:WorldToViewportPoint(targetPart.Position)
		if not on or hp.Z<0.1 then continue end
		if (Vector2.new(hp.X,hp.Y)-vpCenter).Magnitude>State.CircleRadius then continue end
		local d=(oh.Position-h.Position).Magnitude
		if d<cd and d<300 then
			if not isTargetVisible(camOrigin,targetPart,c,oc,cam) then continue end
			cd,cl,cp,cpart=d,p,targetPart.Position,targetPart
		end
	end
	return cl,cp,cpart,cd
end

local function aimbotLoop()
	while State.SilentAim and not Unloaded do
		local plr,tp,tpart,dist=getClosestPlayer()
		CurrentTarget,CurrentTargetPart,CurrentTargetDist=plr,tpart,dist or 0
		if plr~=lastRolledTarget then lastRolledTarget=plr evaluateHitChance(true) end
		local cam=workspace.CurrentCamera
		if tp and cam and evaluateHitChance(false) then
			cam.CFrame=CFrame.new(cam.CFrame.Position,tp)
		end
		task.wait(0.001)
	end
end

local function toggleAimbot(v)
	State.SilentAim=v
	if aimbotThread then pcall(task.cancel,aimbotThread) aimbotThread=nil end
	if v then
		evaluateHitChance(true)
		aimbotThread=trackThread(aimbotLoop)
	else
		CurrentTarget,CurrentTargetPart,CurrentTargetDist,lastRolledTarget=nil,nil,0,nil
		RealCrosshairGui.Enabled=false
	end
end

UI.ToggleSilentAim=UI.TabCombat:Toggle({Title=L("SilentAim"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	toggleAimbot(v)
end})
UI.DropSilentMode=UI.TabCombat:Dropdown({Title=L("SilentMode"),Values={"Head","Torso"},Value="Head",Callback=function(v)
	if isLoadingConfig then return end
	State.SilentMode=v
end})
UI.SliderHitChance=UI.TabCombat:Slider({Title=L("HitChance"),Step=1,Value={Min=1,Max=100,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.HitChance=math.clamp(tonumber(v) or 100,1,100)
	evaluateHitChance(true)
end})
UI.ToggleShowCircle=UI.TabCombat:Toggle({Title=L("ShowCircle"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowCircle=v
	CircleGui.Enabled=v
end})
UI.PickerCircleColor=UI.TabCombat:Colorpicker({Title=L("CircleColor"),Default=State.CircleColor,Callback=function(c)
	if isLoadingConfig then return end
	State.CircleColor=c
	updateCircleVisual()
end})
UI.SliderCircleFill=UI.TabCombat:Slider({Title=L("CircleFill"),Step=1,Value={Min=0,Max=100,Default=14},Callback=function(v)
	if isLoadingConfig then return end
	State.CircleFill=math.clamp(tonumber(v) or 14,0,100)
	updateCircleVisual()
end})
UI.SliderCircleSize=UI.TabCombat:Slider({Title=L("CircleSize"),Step=1,Value={Min=20,Max=400,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.CircleRadius=math.clamp(tonumber(v) or 100,20,400)
	updateCircleVisual()
end})
UI.ToggleNoRecoil=UI.TabCombat:Toggle({Title=L("NoRecoil"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.NoRecoil=v
end})

-- Optimization & Visual Controls
local OrigLighting={GlobalShadows=Lighting.GlobalShadows,FogEnd=Lighting.FogEnd,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,Technology=Lighting.Technology}
local DisabledPostEffects,FpsDescConn={},nil

local function optimizePart(obj)
	if obj:IsA("BasePart") then obj.CastShadow=false
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then obj.Enabled=false end
end

local function applyFpsBoost(enabled)
	State.FpsBoost=enabled
	task.spawn(function()
		pcall(function()
			if enabled then
				OrigLighting.GlobalShadows,OrigLighting.FogEnd,OrigLighting.EnvironmentDiffuseScale,OrigLighting.EnvironmentSpecularScale,OrigLighting.Technology=Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology
				Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology=false,9e9,0,0,Enum.Technology.Compatibility
				for _,v in ipairs(Lighting:GetChildren()) do
					if v:IsA("PostEffect") and v.Enabled then DisabledPostEffects[v]=true v.Enabled=false end
				end
				local terrain=workspace:FindFirstChildOfClass("Terrain")
				if terrain then terrain.WaterWaveSize,terrain.WaterWaveSpeed,terrain.WaterReflectance,terrain.WaterTransparency=0,0,0,0 end
				if not FpsDescConn then
					FpsDescConn=trackConn(workspace.DescendantAdded:Connect(function(d) if State.FpsBoost then optimizePart(d) end end))
				end
				settings().Rendering.QualityLevel=1
				local desc=workspace:GetDescendants()
				for i=1,#desc do
					if not State.FpsBoost or Unloaded then break end
					optimizePart(desc[i])
					if i%250==0 then task.wait() end
				end
			else
				Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology=OrigLighting.GlobalShadows,OrigLighting.FogEnd,OrigLighting.EnvironmentDiffuseScale,OrigLighting.EnvironmentSpecularScale,OrigLighting.Technology
				for v in pairs(DisabledPostEffects) do if v and v.Parent then v.Enabled=true end end
				table.clear(DisabledPostEffects)
			end
		end)
	end)
end

local PingLoopThread=nil
local function applyPingOptimization(enabled)
	State.PingOpt=enabled
	if PingLoopThread then pcall(task.cancel,PingLoopThread) PingLoopThread=nil end
	pcall(function() local s=settings() if s and s:FindFirstChild("Network") then s.Network.IncomingReplicationLag=0 end end)
	if enabled then
		PingLoopThread=trackThread(function()
			while State.PingOpt and not Unloaded do
				pcall(function()
					local ch=LocalPlayer.Character
					local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
					if hrp then LocalPlayer.ReplicationFocus=hrp end
					local s=settings()
					if s and s:FindFirstChild("Network") then s.Network.IncomingReplicationLag=0 end
				end)
				task.wait(1.5)
			end
		end)
	else
		pcall(function() LocalPlayer.ReplicationFocus=nil end)
	end
end

UI.ToggleLines=UI.TabVisuals:Toggle({Title=L("Lines"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Lines=v
	updatePlayerLines()
end})
UI.PickerLinesColor=UI.TabVisuals:Colorpicker({Title=L("LinesColor"),Default=State.LinesColor,Callback=function(c)
	if isLoadingConfig then return end
	State.LinesColor=c
	updatePlayerLines()
end})
UI.SliderLinesDistance=UI.TabVisuals:Slider({Title=L("LinesDistance"),Step=1,Value={Min=50,Max=200,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.LinesDistance=math.clamp(math.floor((tonumber(v) or 100)+0.5),50,200)
	updatePlayerLines()
end})
UI.ToggleRealCrosshair=UI.TabVisuals:Toggle({Title=L("ShowRealCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowRealCrosshair=v
	if not v then RealCrosshairGui.Enabled=false end
end})
UI.PickerRealCrosshairColor=UI.TabVisuals:Colorpicker({Title=L("CrosshairColor"),Default=State.CrosshairColor,Callback=function(c)
	if isLoadingConfig then return end
	State.CrosshairColor=c
	updateRealCrosshairStyle()
end})
UI.SliderCrosshairSize=UI.TabVisuals:Slider({Title=L("CrosshairSize"),Step=1,Value={Min=4,Max=40,Default=13},Callback=function(v)
	if isLoadingConfig then return end
	State.CrosshairSize=math.clamp(tonumber(v) or 13,4,40)
	updateRealCrosshairStyle()
end})
UI.SliderCrosshairSpeed=UI.TabVisuals:Slider({Title=L("CrosshairSpeed"),Step=1,Value={Min=1,Max=30,Default=8},Callback=function(v)
	if isLoadingConfig then return end
	State.CrosshairSpeed=math.clamp(tonumber(v) or 8,1,30)
end})
UI.SliderCrosshairThickness=UI.TabVisuals:Slider({Title=L("CrosshairThickness"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.CrosshairThickness=math.clamp(tonumber(v) or 3,1,10)
	updateRealCrosshairStyle()
end})
UI.SliderTimeOfDay=UI.TabVisuals:Slider({Title=L("TimeOfDay"),Step=1,Value={Min=0,Max=24,Default=State.TimeOfDay},Callback=function(v)
	if isLoadingConfig then return end
	local val=math.clamp(math.floor((tonumber(v) or 14)+0.5),0,24)
	State.TimeOfDay=val
	timeChangedByUser=true
	Lighting.ClockTime=val
end})
UI.ToggleFpsBoost=UI.TabVisuals:Toggle({Title=L("FpsBoost"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyFpsBoost(v)
end})
UI.TogglePingOpt=UI.TabVisuals:Toggle({Title=L("PingOpt"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyPingOptimization(v)
end})

-- Misc Tab
UI.ToggleSpinbot=UI.TabMisc:Toggle({Title=L("Spinbot"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Spinbot=v
end})
UI.SliderSpinSpeed=UI.TabMisc:Slider({Title=L("SpinSpeed"),Step=1,Value={Min=1,Max=200,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.SpinSpeed=tonumber(v) or 50
end})
UI.BtnInfiniteYield=UI.TabMisc:Button({
	Title=L("InfiniteYield"),
	Callback=function()
		if infiniteYieldInjected then
			pcall(function()
				WindUI:Notify({Title="LegitHub",Content=L("IYOnce"),Duration=2.5})
			end)
			return
		end
		infiniteYieldInjected=true
		pcall(function()
			WindUI:Notify({Title="LegitHub",Content=L("IYDone"),Duration=2.5})
		end)
		task.spawn(function()
			local src=safeHttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
			if src then
				pcall(function() loadstring(src)() end)
			end
		end)
	end
})

UI.ToggleCustomCrosshair=UI.TabMisc:Toggle({Title=L("CustomCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyCustomCrosshair(v)
end})
UI.ToggleSpinCustomCh=UI.TabMisc:Toggle({Title=L("SpinCustomCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SpinCustomCrosshair=v
	if not v then CustomChHolder.Rotation=0 end
end})
UI.PickerCustomChColor=UI.TabMisc:Colorpicker({Title=L("CustomChColor"),Default=State.CustomChColor,Callback=function(c)
	if isLoadingConfig then return end
	State.CustomChColor=c
	updateCustomCrosshairStyle()
end})
UI.SliderCustomChSize=UI.TabMisc:Slider({Title=L("CustomChSize"),Step=1,Value={Min=4,Max=40,Default=13},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChSize=math.clamp(tonumber(v) or 13,4,40)
	updateCustomCrosshairStyle()
end})
UI.SliderCustomChSpeed=UI.TabMisc:Slider({Title=L("CustomChSpeed"),Step=1,Value={Min=0,Max=30,Default=8},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChSpeed=math.clamp(tonumber(v) or 8,0,30)
end})
UI.SliderCustomChThick=UI.TabMisc:Slider({Title=L("CustomChThick"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChThick=math.clamp(tonumber(v) or 3,1,10)
	updateCustomCrosshairStyle()
end})

UI.ToggleHitsounds=nil
UI.DropSoundsType=UI.TabMisc:Dropdown({Title=L("SoundsType"),Values={"Hitsound","Deadsound"},Value="Hitsound",Callback=function(v)
	if isLoadingConfig then return end
	State.SoundsType=v
	if UI.ToggleHitsounds then pcall(function() UI.ToggleHitsounds:SetTitle(v=="Deadsound" and "Deadsounds" or "Hitsounds") end) end
end})
UI.ToggleHitsounds=UI.TabMisc:Toggle({Title="Hitsounds",Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Hitsounds=v
end})
UI.DropHitsoundType=UI.TabMisc:Dropdown({Title=L("HitsoundType"),Values={"Neverlose","Skeet","Rust"},Value="Neverlose",Callback=function(v)
	if isLoadingConfig then return end
	State.HitsoundType=v
end})
UI.SliderSoundVolume=UI.TabMisc:Slider({Title=L("SoundVolume"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.SoundVolume=math.clamp(math.floor((tonumber(v) or 3)+0.5),1,10)
end})

-- Player Tab (Fly Speed, Fly, Infinite Jump, Noclip)
UI.SliderFlySpeed=UI.TabPlayer:Slider({Title=L("FlySpeed"),Step=1,Value={Min=10,Max=150,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.FlySpeed=math.clamp(math.floor((tonumber(v) or 50)+0.5),10,150)
end})
UI.ToggleFly=UI.TabPlayer:Toggle({Title=L("Fly"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyFlyState(v)
end})
UI.ToggleInfiniteJump=UI.TabPlayer:Toggle({Title=L("InfiniteJump"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.InfiniteJump=v
end})
UI.ToggleNoclip=UI.TabPlayer:Toggle({Title=L("Noclip"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyNoclipState(v)
end})

-- Configs & Settings
local ConfigFolder,SelectedConfigName,InputConfigName,MemoryConfigs="LegitHub_Configs","default","default",{}
local function ensureConfigFolder()
	pcall(function()
		if type(isfolder)=="function" and type(makefolder)=="function" and not isfolder(ConfigFolder) then
			makefolder(ConfigFolder)
		end
	end)
end

local function serializeColor(c) return {math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5)} end
local function deserializeColor(t,fb)
	if type(t)=="table" and #t>=3 then
		local r=tonumber(t[1]) or 255
		local g=tonumber(t[2]) or 255
		local b=tonumber(t[3]) or 255
		if r<=1 and g<=1 and b<=1 and (r>0 or g>0 or b>0) then
			return Color3.new(math.clamp(r,0,1),math.clamp(g,0,1),math.clamp(b,0,1))
		end
		return Color3.fromRGB(math.clamp(math.floor(r+0.5),0,255),math.clamp(math.floor(g+0.5),0,255),math.clamp(math.floor(b+0.5),0,255))
	end
	return fb
end

local function getSavedConfigList()
	local names,seen={},{}
	pcall(function()
		if type(listfiles)=="function" and type(isfolder)=="function" and isfolder(ConfigFolder) then
			local files=listfiles(ConfigFolder)
			if type(files)=="table" then
				for _,f in ipairs(files) do
					local b=tostring(f):match("([^/\\]+)%.json$")
					if b and not seen[b] then seen[b]=true table.insert(names,b) end
				end
			end
		end
	end)
	for k in pairs(MemoryConfigs) do if not seen[k] then seen[k]=true table.insert(names,k) end end
	if #names==0 then table.insert(names,"default") end
	return names
end

local function setUiElementValue(elem,val)
	if not elem then return end
	pcall(function()
		if type(elem.Set)=="function" then
			elem:Set(val)
		elseif type(elem.Select)=="function" then
			elem:Select(val)
		elseif type(elem.Update)=="function" then
			elem:Update(val)
		end
	end)
end

local function refreshConfigDropdown()
	if UI.DropConfigs and type(UI.DropConfigs.Refresh)=="function" then
		pcall(function()
			local list=getSavedConfigList()
			UI.DropConfigs:Refresh(list)
			local found=false
			for _,n in ipairs(list) do if n==SelectedConfigName then found=true break end end
			if not found and list[1] then SelectedConfigName=list[1] end
			setUiElementValue(UI.DropConfigs,SelectedConfigName)
		end)
	end
end

local function saveConfigByName(name)
	if not name or name=="" then name="default" end
	local payload={}
	for k,v in pairs(State) do payload[k]=(typeof(v)=="Color3") and serializeColor(v) or v end
	local okEnc,encoded=pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc then return end
	MemoryConfigs[name]=encoded
	SelectedConfigName=name
	task.spawn(function()
		ensureConfigFolder()
		pcall(function()
			if type(writefile)=="function" then writefile(ConfigFolder.."/"..name..".json",encoded) end
		end)
		refreshConfigDropdown()
	end)
end

local applyLanguageToUi

local function loadConfigByName(name)
	if isLoadingConfig or Unloaded then return end
	name=(name and name~="") and name or SelectedConfigName
	if not name or name=="" then return end
	SelectedConfigName=name
	isLoadingConfig=true
	task.spawn(function()
		if (tick()-ScriptStartTick)<0.5 then
			task.wait(0.5-(tick()-ScriptStartTick))
		end
		pcall(function()
			local raw=MemoryConfigs[name]
			if not raw then
				pcall(function()
					if type(readfile)=="function" and type(isfile)=="function" then
						local p=ConfigFolder.."/"..name..".json"
						if isfile(p) then raw=readfile(p) end
					end
				end)
			end
			if type(raw)~="string" or raw=="" then return end
			local ok,data=pcall(function() return HttpService:JSONDecode(raw) end)
			if not ok or type(data)~="table" then return end

			local circCol=deserializeColor(data.CircleColor,State.CircleColor)
			local lnCol=deserializeColor(data.LinesColor,State.LinesColor)
			local chCol=deserializeColor(data.CrosshairColor,State.CrosshairColor)
			local custChCol=deserializeColor(data.CustomChColor,State.CustomChColor)
			local thmCol=deserializeColor(data.ThemeColor,State.ThemeColor)

			State.SilentMode=(data.SilentMode=="Torso") and "Torso" or "Head"
			State.HitChance=math.clamp(tonumber(data.HitChance) or 100,1,100)
			State.ShowCircle=(data.ShowCircle==true)
			CircleGui.Enabled=State.ShowCircle
			State.CircleColor=circCol
			State.CircleFill=math.clamp(tonumber(data.CircleFill) or 14,0,100)
			State.CircleRadius=math.clamp(tonumber(data.CircleRadius) or 100,20,400)
			updateCircleVisual()
			State.NoRecoil=(data.NoRecoil==true)

			State.LinesColor=lnCol
			State.LinesDistance=math.clamp(math.floor((tonumber(data.LinesDistance) or 100)+0.5),50,200)
			State.Lines=(data.Lines==true)
			updatePlayerLines()

			State.CrosshairColor=chCol
			State.CrosshairSize=math.clamp(tonumber(data.CrosshairSize) or 13,4,40)
			State.CrosshairSpeed=math.clamp(tonumber(data.CrosshairSpeed) or 8,1,30)
			State.CrosshairThickness=math.clamp(tonumber(data.CrosshairThickness) or 3,1,10)
			State.ShowRealCrosshair=(data.ShowRealCrosshair==true)
			if not State.ShowRealCrosshair then RealCrosshairGui.Enabled=false end
			updateRealCrosshairStyle()

			if data.TimeOfDay~=nil then
				State.TimeOfDay=math.clamp(math.floor((tonumber(data.TimeOfDay) or State.TimeOfDay)+0.5),0,24)
				timeChangedByUser=true
				Lighting.ClockTime=State.TimeOfDay
			end

			State.SpinSpeed=math.clamp(tonumber(data.SpinSpeed) or 50,1,200)
			State.Spinbot=(data.Spinbot==true)

			State.CustomChColor=custChCol
			State.CustomChSize=math.clamp(tonumber(data.CustomChSize) or 13,4,40)
			State.CustomChSpeed=math.clamp(tonumber(data.CustomChSpeed) or 8,0,30)
			State.CustomChThick=math.clamp(tonumber(data.CustomChThick) or 3,1,10)
			State.SpinCustomCrosshair=(data.SpinCustomCrosshair==true)
			updateCustomCrosshairStyle()
			applyCustomCrosshair(data.CustomCrosshair==true)

			State.FlySpeed=math.clamp(math.floor((tonumber(data.FlySpeed) or 50)+0.5),10,150)
			State.InfiniteJump=(data.InfiniteJump==true)
			applyNoclipState(data.NoclipEnabled==true)
			applyFlyState(data.FlyEnabled==true)

			State.SoundsType=(data.SoundsType=="Deadsound") and "Deadsound" or "Hitsound"
			State.Hitsounds=(data.Hitsounds==true)
			State.HitsoundType=(HitsoundIds[data.HitsoundType] and data.HitsoundType) or "Neverlose"
			State.SoundVolume=math.clamp(math.floor((tonumber(data.SoundVolume) or 3)+0.5),1,10)

			local newSA=(data.SilentAim==true)
			if State.SilentAim~=newSA then toggleAimbot(newSA) end
			local newFB=(data.FpsBoost==true)
			if State.FpsBoost~=newFB then applyFpsBoost(newFB) end
			local newPO=(data.PingOpt==true)
			if State.PingOpt~=newPO then applyPingOptimization(newPO) end

			if type(data.Language)=="string" and Languages[data.Language] and State.Language~=data.Language then
				State.Language=data.Language
				if applyLanguageToUi then applyLanguageToUi() end
			end

			setUiElementValue(UI.DropLanguage,State.Language)
			setUiElementValue(UI.ToggleSilentAim,State.SilentAim)
			setUiElementValue(UI.DropSilentMode,State.SilentMode)
			setUiElementValue(UI.SliderHitChance,State.HitChance)
			setUiElementValue(UI.ToggleShowCircle,State.ShowCircle)
			setUiElementValue(UI.PickerCircleColor,State.CircleColor)
			setUiElementValue(UI.SliderCircleFill,State.CircleFill)
			setUiElementValue(UI.SliderCircleSize,State.CircleRadius)
			setUiElementValue(UI.ToggleNoRecoil,State.NoRecoil)
			task.wait()

			setUiElementValue(UI.ToggleLines,State.Lines)
			setUiElementValue(UI.PickerLinesColor,State.LinesColor)
			setUiElementValue(UI.SliderLinesDistance,State.LinesDistance)
			setUiElementValue(UI.SliderCrosshairSize,State.CrosshairSize)
			setUiElementValue(UI.SliderCrosshairSpeed,State.CrosshairSpeed)
			setUiElementValue(UI.SliderCrosshairThickness,State.CrosshairThickness)
			setUiElementValue(UI.PickerRealCrosshairColor,State.CrosshairColor)
			setUiElementValue(UI.ToggleRealCrosshair,State.ShowRealCrosshair)
			setUiElementValue(UI.SliderTimeOfDay,State.TimeOfDay)
			setUiElementValue(UI.ToggleFpsBoost,State.FpsBoost)
			setUiElementValue(UI.TogglePingOpt,State.PingOpt)
			task.wait()

			setUiElementValue(UI.SliderSpinSpeed,State.SpinSpeed)
			setUiElementValue(UI.ToggleSpinbot,State.Spinbot)
			setUiElementValue(UI.ToggleCustomCrosshair,State.CustomCrosshair)
			setUiElementValue(UI.ToggleSpinCustomCh,State.SpinCustomCrosshair)
			setUiElementValue(UI.PickerCustomChColor,State.CustomChColor)
			setUiElementValue(UI.SliderCustomChSize,State.CustomChSize)
			setUiElementValue(UI.SliderCustomChSpeed,State.CustomChSpeed)
			setUiElementValue(UI.SliderCustomChThick,State.CustomChThick)
			setUiElementValue(UI.DropSoundsType,State.SoundsType)
			pcall(function() UI.ToggleHitsounds:SetTitle(State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds") end)
			setUiElementValue(UI.DropHitsoundType,State.HitsoundType)
			setUiElementValue(UI.SliderSoundVolume,State.SoundVolume)
			setUiElementValue(UI.ToggleHitsounds,State.Hitsounds)
			task.wait()

			setUiElementValue(UI.SliderFlySpeed,State.FlySpeed)
			setUiElementValue(UI.ToggleFly,State.FlyEnabled)
			setUiElementValue(UI.ToggleInfiniteJump,State.InfiniteJump)
			setUiElementValue(UI.ToggleNoclip,State.NoclipEnabled)
			task.wait()

			if not colorsEqual(State.ThemeColor,thmCol) then
				applyWindTheme(thmCol)
				setUiElementValue(UI.PickerThemeColor,thmCol)
			end
		end)
		isLoadingConfig=false
	end)
end

local function deleteConfigByName(name)
	if not name or name=="" then return end
	MemoryConfigs[name]=nil
	pcall(function()
		if type(delfile)=="function" and type(isfile)=="function" then
			local p=ConfigFolder.."/"..name..".json"
			if isfile(p) then delfile(p) end
		end
	end)
	refreshConfigDropdown()
end

UI.DropLanguage=UI.TabSettings:Dropdown({Title=L("LangTitle"),Values={"Русский","English","العربية","中文","한국어"},Value="Русский",Callback=function(v)
	if not isLoadingConfig and Languages[v] then State.Language=v if applyLanguageToUi then applyLanguageToUi() end end
end})
UI.PickerThemeColor=UI.TabSettings:Colorpicker({Title=L("ThemeColor"),Default=State.ThemeColor,Callback=function(c) if not isLoadingConfig then applyWindTheme(c) end end})
UI.InputCfg=UI.TabSettings:Input({Title=L("ConfigName"),Placeholder="default",Callback=function(txt) if txt and txt~="" then InputConfigName=txt end end})
UI.DropConfigs=UI.TabSettings:Dropdown({Title=L("SelectConfig"),Values=getSavedConfigList(),Value=getSavedConfigList()[1] or "default",Callback=function(v) SelectedConfigName=v end})
UI.BtnSaveCfg=UI.TabSettings:Button({Title=L("SaveCfg"),Callback=function() saveConfigByName(InputConfigName) end})
UI.BtnLoadCfg=UI.TabSettings:Button({Title=L("LoadCfg"),Callback=function() loadConfigByName(SelectedConfigName) end})
UI.BtnDeleteCfg=UI.TabSettings:Button({Title=L("DeleteCfg"),Callback=function() deleteConfigByName(SelectedConfigName) end})

local function unloadScript()
	if Unloaded then return end
	Unloaded=true
	State.SilentAim,State.ShowCircle,State.Lines,State.ShowRealCrosshair,State.Spinbot,State.NoRecoil,State.Hitsounds,State.CustomCrosshair,State.SpinCustomCrosshair,State.FlyEnabled,State.InfiniteJump,State.NoclipEnabled=false,false,false,false,false,false,false,false,false,false,false,false
	if aimbotThread then pcall(task.cancel,aimbotThread) aimbotThread=nil end
	for _,c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	table.clear(Connections)
	for _,cn in ipairs(LocalToolConns) do pcall(function() cn:Disconnect() end) end
	table.clear(LocalToolConns)
	for plr in pairs(PlayerConns) do clearPlayerConns(plr) end
	for _,t in ipairs(Threads) do pcall(task.cancel,t) end
	table.clear(Threads)
	for _,plr in ipairs(Players:GetPlayers()) do removeLineForPlayer(plr) end
	restoreNoclipParts()
	pcall(function()
		local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand=false
		end
	end)
	if State.FpsBoost then applyFpsBoost(false) end
	if State.PingOpt then applyPingOptimization(false) end
	setRivalsCrosshairHidden(false)
	if timeChangedByUser then pcall(function() Lighting.ClockTime=InitialClockTime end) end
	for _,g in ipairs({CircleGui,LinesGui,RealCrosshairGui,CustomCrosshairGui}) do pcall(function() if g and g.Parent then g:Destroy() end end) end
	pcall(function() Window:Destroy() end)
	if env then env.LegitHubUnload=nil end
end
if env then env.LegitHubUnload=unloadScript end

UI.BtnUnload=UI.TabSettings:Button({Title=L("Unload"),Callback=unloadScript})

applyLanguageToUi=function()
	updateMainParagraphs()
	pcall(function() UI.TabMain:SetTitle(L("Main")) end)
	pcall(function() UI.TabCombat:SetTitle(L("Combat")) end)
	pcall(function() UI.TabVisuals:SetTitle(L("Visuals")) end)
	pcall(function() UI.TabMisc:SetTitle(L("Misc")) end)
	pcall(function() UI.TabPlayer:SetTitle(L("Player")) end)
	pcall(function() UI.TabSettings:SetTitle(L("Settings")) end)
	pcall(function() UI.ToggleSilentAim:SetTitle(L("SilentAim")) end)
	pcall(function() UI.DropSilentMode:SetTitle(L("SilentMode")) end)
	pcall(function() UI.SliderHitChance:SetTitle(L("HitChance")) end)
	pcall(function() UI.ToggleShowCircle:SetTitle(L("ShowCircle")) end)
	pcall(function() UI.PickerCircleColor:SetTitle(L("CircleColor")) end)
	pcall(function() UI.SliderCircleFill:SetTitle(L("CircleFill")) end)
	pcall(function() UI.SliderCircleSize:SetTitle(L("CircleSize")) end)
	pcall(function() UI.ToggleNoRecoil:SetTitle(L("NoRecoil")) end)
	pcall(function() UI.ToggleLines:SetTitle(L("Lines")) end)
	pcall(function() UI.PickerLinesColor:SetTitle(L("LinesColor")) end)
	pcall(function() UI.SliderLinesDistance:SetTitle(L("LinesDistance")) end)
	pcall(function() UI.ToggleRealCrosshair:SetTitle(L("ShowRealCrosshair")) end)
	pcall(function() UI.PickerRealCrosshairColor:SetTitle(L("CrosshairColor")) end)
	pcall(function() UI.SliderCrosshairSize:SetTitle(L("CrosshairSize")) end)
	pcall(function() UI.SliderCrosshairSpeed:SetTitle(L("CrosshairSpeed")) end)
	pcall(function() UI.SliderCrosshairThickness:SetTitle(L("CrosshairThickness")) end)
	pcall(function() UI.SliderTimeOfDay:SetTitle(L("TimeOfDay")) end)
	pcall(function() UI.ToggleFpsBoost:SetTitle(L("FpsBoost")) end)
	pcall(function() UI.TogglePingOpt:SetTitle(L("PingOpt")) end)
	pcall(function() UI.ToggleSpinbot:SetTitle(L("Spinbot")) end)
	pcall(function() UI.SliderSpinSpeed:SetTitle(L("SpinSpeed")) end)
	pcall(function() UI.BtnInfiniteYield:SetTitle(L("InfiniteYield")) end)
	pcall(function() UI.ToggleCustomCrosshair:SetTitle(L("CustomCrosshair")) end)
	pcall(function() UI.ToggleSpinCustomCh:SetTitle(L("SpinCustomCrosshair")) end)
	pcall(function() UI.PickerCustomChColor:SetTitle(L("CustomChColor")) end)
	pcall(function() UI.SliderCustomChSize:SetTitle(L("CustomChSize")) end)
	pcall(function() UI.SliderCustomChSpeed:SetTitle(L("CustomChSpeed")) end)
	pcall(function() UI.SliderCustomChThick:SetTitle(L("CustomChThick")) end)
	pcall(function() UI.SliderFlySpeed:SetTitle(L("FlySpeed")) end)
	pcall(function() UI.ToggleFly:SetTitle(L("Fly")) end)
	pcall(function() UI.ToggleInfiniteJump:SetTitle(L("InfiniteJump")) end)
	pcall(function() UI.ToggleNoclip:SetTitle(L("Noclip")) end)
	pcall(function() UI.DropSoundsType:SetTitle(L("SoundsType")) end)
	pcall(function() UI.ToggleHitsounds:SetTitle(State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds") end)
	pcall(function() UI.DropHitsoundType:SetTitle(L("HitsoundType")) end)
	pcall(function() UI.SliderSoundVolume:SetTitle(L("SoundVolume")) end)
	pcall(function() UI.DropLanguage:SetTitle(L("LangTitle")) end)
	pcall(function() UI.PickerThemeColor:SetTitle(L("ThemeColor")) end)
	pcall(function() UI.InputCfg:SetTitle(L("ConfigName")) end)
	pcall(function() UI.DropConfigs:SetTitle(L("SelectConfig")) end)
	pcall(function() UI.BtnSaveCfg:SetTitle(L("SaveCfg")) end)
	pcall(function() UI.BtnLoadCfg:SetTitle(L("LoadCfg")) end)
	pcall(function() UI.BtnDeleteCfg:SetTitle(L("DeleteCfg")) end)
	pcall(function() UI.BtnUnload:SetTitle(L("Unload")) end)
end

trackConn(Players.PlayerRemoving:Connect(function(plr)
	clearPlayerConns(plr)
	removeLineForPlayer(plr)
	directHitStamps[plr]=nil
	lastDamagedByMe[plr]=nil
	if CurrentTarget==plr then CurrentTarget,CurrentTargetPart,CurrentTargetDist=nil,nil,0 end
end))

local lastCamLook,crosshairAngle,customChAngle=nil,0,0
trackConn(RunService.RenderStepped:Connect(function(rawDt)
	if Unloaded then return end
	local dt=math.min(rawDt,0.05)

	frameCounter=frameCounter+1
	local now=tick()
	if (now-lastFpsClock)>=0.5 then
		currentFps=math.floor(frameCounter/(now-lastFpsClock)+0.5)
		frameCounter=0
		lastFpsClock=now
	end

	local cam=workspace.CurrentCamera
	if State.NoRecoil and cam then
		local curLook=cam.CFrame.LookVector
		if lastCamLook and not State.SilentAim then
			local dy=curLook.Y-lastCamLook.Y
			if dy>0.008 and dy<0.18 and math.abs(curLook.X-lastCamLook.X)<0.03 then
				cam.CFrame=CFrame.new(cam.CFrame.Position,cam.CFrame.Position+Vector3.new(curLook.X,lastCamLook.Y,curLook.Z).Unit)
			end
		end
		lastCamLook=cam.CFrame.LookVector
	else
		lastCamLook=nil
	end

	if State.CustomCrosshair then
		if State.SpinCustomCrosshair and State.CustomChSpeed>0 then
			customChAngle=(customChAngle+(dt*State.CustomChSpeed*45))%360
			CustomChHolder.Rotation=customChAngle
		else
			customChAngle=0
			CustomChHolder.Rotation=0
		end
	else
		customChAngle=0
		CustomChHolder.Rotation=0
	end

	if State.ShowRealCrosshair and State.SilentAim and CurrentTargetPart and CurrentTargetPart.Parent and cam then
		local sp,on=cam:WorldToViewportPoint(CurrentTargetPart.Position)
		if on and sp.Z>0.1 then
			crosshairAngle=(crosshairAngle+(dt*State.CrosshairSpeed*45))%360
			RealCrosshairHolder.Position=UDim2.fromOffset(sp.X,sp.Y)
			RealCrosshairHolder.Rotation=crosshairAngle
			RealCrosshairGui.Enabled=true
		else
			RealCrosshairGui.Enabled=false
		end
	else
		RealCrosshairGui.Enabled=false
	end

	updatePlayerLines()
end))

trackConn(RunService.Heartbeat:Connect(function(rawDt)
	if Unloaded then return end
	local dt=math.min(rawDt,0.05)

	if timeChangedByUser and Lighting.ClockTime~=State.TimeOfDay then
		Lighting.ClockTime=State.TimeOfDay
	end

	local ch=LocalPlayer.Character
	if not ch then return end
	local hrp=ch:FindFirstChild("HumanoidRootPart")
	local hum=ch:FindFirstChildOfClass("Humanoid")

	if State.FlyEnabled and hrp and hum and hum.Health>0 then
		wasFlyingActive=true
		local cam=workspace.CurrentCamera
		local moveDir=hum.MoveDirection
		local vel=Vector3.zero
		if cam and moveDir.Magnitude>0.01 then
			local camLook=cam.CFrame.LookVector
			local camRight=cam.CFrame.RightVector
			local flatLook=Vector3.new(camLook.X,0,camLook.Z)
			if flatLook.Magnitude>0.001 then flatLook=flatLook.Unit else flatLook=Vector3.zero end
			local flatRight=Vector3.new(camRight.X,0,camRight.Z)
			if flatRight.Magnitude>0.001 then flatRight=flatRight.Unit else flatRight=Vector3.zero end
			local forwardAmt=moveDir:Dot(flatLook)
			local rightAmt=moveDir:Dot(flatRight)
			local desired=(camLook*forwardAmt+flatRight*rightAmt)
			if desired.Magnitude>0.001 then
				vel=vel+desired.Unit*math.min(desired.Magnitude,1)*State.FlySpeed
			end
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
			vel=vel+Vector3.new(0,State.FlySpeed,0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
			vel=vel-Vector3.new(0,State.FlySpeed,0)
		end
		pcall(function()
			hum.PlatformStand=true
			hrp.AssemblyLinearVelocity=Vector3.zero
			hrp.AssemblyAngularVelocity=Vector3.zero
			hrp.CFrame=hrp.CFrame+(vel*dt)
		end)
	elseif wasFlyingActive then
		wasFlyingActive=false
		pcall(function()
			if hrp then
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
			end
			if hum then
				hum.PlatformStand=false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end

	if State.Spinbot and hrp and hum and hum.Health>0 then
		hrp.CFrame=hrp.CFrame*CFrame.Angles(0,math.rad(State.SpinSpeed),0)
	end
end))
