print("[FILL] boot 0/6 file loaded, running...")
local function __slMain()
	local Players          = game:GetService("Players")
	local RunService       = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local TweenService     = game:GetService("TweenService")
	local Lighting         = game:GetService("Lighting")
	local Debris           = game:GetService("Debris")
	local HttpService      = game:GetService("HttpService")
	local ContentProvider  = game:GetService("ContentProvider")
	local Workspace        = workspace
	local LocalPlayer = Players.LocalPlayer
	local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")
	local Mouse       = LocalPlayer:GetMouse()
	print("[FILL] boot 1/6 services ok")
	local RUN_TOKEN = {}
	if type(_G.__Fill_CLEANUP) == "function" then pcall(_G.__Fill_CLEANUP) end
	_G.__Fill_RUN = RUN_TOKEN
	local function slAlive()
		return _G.__Fill_RUN == RUN_TOKEN
	end
	local function Fill_ON(signal)
		return {
			Connect = function(_, fn)
				return signal:Connect(function(...)
					if _G.__Fill_RUN ~= RUN_TOKEN then return end
					return fn(...)
				end)
			end,
		}
	end
	_G.__Fill_CLEANUP = function()
		if _G.__Fill_RUN ~= RUN_TOKEN then return end
		_G.__Fill_RUN = nil
		if _G.__Fill_GUI then
			pcall(function() _G.__Fill_GUI:Destroy() end)
			_G.__Fill_GUI = nil
		end
	end
	function getCamera()
		local cam = workspace.CurrentCamera
		if not cam then
			repeat task.wait() until workspace.CurrentCamera
			cam = workspace.CurrentCamera
		end
		return cam
	end
	local CONFIG_FILE  = "Fill.json"
	local CONFIGS_FILE = "Fill_Configs.json"
	local MUSIC_FILE   = "Fill_Music.json"
	local HAS_FS = (type(writefile) == "function") and (type(readfile) == "function")
	local DefaultConfig = {
		AccentColor = {16, 185, 129},
		BackgroundColor = {15, 18, 20},
		Transparency = 0.22,
		CornerRadius = 6,
		UIScale = 1,
		CompactMode = false,
		Language = "UA",
		Animation = "Back",
		AnimationDuration = 0.28,
		MiniMenuPos = {90, 90},
		MiniMusicPos = {190, 90},
		SoundEnabled = true,
		SoundVolume = 3.0,
		MusicVolume = 1.0,
		HitSound = "Default",
		DeathSound = "Default",
		DeathSoundVolume = 1.0,
		TriggerFOV = 90,
		TriggerRange = 600,
		TriggerDelay = 0.03,
		TriggerTeamCheck = true,
		TriggerVisibleOnly = true,
		TriggerHold = true,
		Wallbang = false,
		AimAssistStrength = 0.35,
		AimAssistFOV = 180,
		AimVisibleOnly = true,
		AutoClickerCPS = 15,
		AuraRange = 16,
		AuraTeamCheck = true,
		SilentAimFOV = 150,
		SilentAimHitChance = 100,
		SilentAimMaxDist = 500,
		SilentAimPart = "Head",
		SilentAimMode = "Both",
		SilentAimVisibleOnly = false,
		SilentAimTeamCheck = false,
		SilentAimNPC = true,
		SilentAimShowTarget = false,
		SilentAimDebug = false,
		SilentAimIgnoreWalls = true,
		SilentAimExpand = true,
		GlowEnabled = true,
		ShadowEnabled = true,
		BlurEnabled = false,
		LiquidGlass = true,
		LiquidGlassStrength = 0.58,
		LiquidGlassBlur = 0.28,
		LiquidGlassTint = 0.18,
		LiquidGlassSpecular = 0.42,
		LiquidGlassNoise = 0.10,
		LiquidGlassRefraction = 0.24,
		LiquidGlassBorder = 0.55,
		PulseEffect = true,
		CardHoverEffect = true,
		NewYearTheme = false,
		TitleBarGlow = true,
		ShowTooltips = true,
		ShowToasts = true,
		AutoSave = true,
		AutoSaveInterval = 30,
		LicenseKey = "",
		TrialStart = 0,
		CinemaBars = false,
		VideoFOV = 70,
		AgentHUD = false,
		AgentGreetings = false,
		GreetingText = "",
		CustomNick = false,
		CustomNickText = "",
		NameTag = false,
		BackgroundImage = "None",
		BackgroundImageTransparency = 0.72,
		EspMaxDistance = 1000,
		EspTeamCheck = true,
		EspTeamColor = true,
		HexSpeed = 60,
		HexSmooth = 0.18,
		HexSize = 120,
		HexLineThickness = 2,
		HexTransparency = 0,
		HexBgTransparency = 0.8,
		HexBgColor = {20, 20, 30},
		HexLineColor = nil,
		Brightness = 2,
		ClockTime = 14,
		FogEnd = 1000,
		ColorContrast = 0,
		ColorSaturation = 0,
		ColorHue = 0,
		ColorTint = 0,
		DeathEffect = "Blood + Grave",
		HudEnabled = false,
		HudPos = {24, 140},
		TargetESP = false,
		TargetMark = "F",
		WingsOwned = false,
		WingsEquipped = false,
		HaloOwned = false,
		HaloEquipped = false,
		BootsOwned = false,
		BootsEquipped = false,
		OrbOwned = false,
		OrbEquipped = false,
		CapeOwned = false,
		CapeEquipped = false,
		FeatureBinds = {},
		Pinned = {},
		StealthKey = "End",
		Coins = 0,
		Kills = 0,
		AimSmooth = 0.35,
		AimPrediction = 0.05,
		WorldParticlesMode = "Fireflies",
	}
	function deepCopy(tbl)
		if type(tbl) ~= "table" then return tbl end
		local out = {}
		for k, v in next, tbl do out[k] = deepCopy(v) end
		return out
	end
	local Config = deepCopy(DefaultConfig)
	function clampNum(v, min, max, fallback)
		if type(v) ~= "number" or v ~= v then return fallback end
		if v < min then return min end
		if v > max then return max end
		return v
	end
	function loadConfig()
		if not HAS_FS then return end
		local ok, data = pcall(function()
			if isfile(CONFIG_FILE) then
				return HttpService:JSONDecode(readfile(CONFIG_FILE))
			end
			return nil
		end)
		if ok and type(data) == "table" then
			for k, v in next, data do
				if Config[k] ~= nil and type(v) == type(Config[k]) then
					Config[k] = v
				end
			end
		end
	end
	function saveConfig()
		if HAS_FS then
			-- Executor: save locally via writefile
			pcall(function()
				writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
			end)
		elseif FillCosmeticsRemote then
			-- Studio / real game: save on the server via DataStore
			pcall(function()
				FillCosmeticsRemote:FireServer({
					Coins = Config.Coins or 0,
					Kills = Config.Kills or 0,
					WingsOwned = Config.WingsOwned == true,
					WingsEquipped = Config.WingsEquipped == true,
					HaloOwned = Config.HaloOwned == true,
					HaloEquipped = Config.HaloEquipped == true,
					BootsOwned = Config.BootsOwned == true,
					BootsEquipped = Config.BootsEquipped == true,
					OrbOwned = Config.OrbOwned == true,
					OrbEquipped = Config.OrbEquipped == true,
					CapeOwned = Config.CapeOwned == true,
					CapeEquipped = Config.CapeEquipped == true,
					CustomSwordOwned = Config.CustomSwordOwned == true,
					CustomSwordEquipped = Config.CustomSwordEquipped == true,
					FeatureBinds = type(Config.FeatureBinds) == "table" and Config.FeatureBinds or {},
					LicenseKey = tostring(Config.LicenseKey or ""),
					TrialStart = tonumber(Config.TrialStart) or 0,
				})
			end)
		end
	end
	loadConfig()
	if type(Config.FeatureBinds) ~= "table" then Config.FeatureBinds = {} end
	if type(Config.Pinned) ~= "table" then Config.Pinned = {} end
	Config.Transparency       = clampNum(Config.Transparency, 0, 0.5, 0.04)
	Config.LiquidGlassStrength = clampNum(Config.LiquidGlassStrength, 0, 1, 0.58)
	Config.LiquidGlassBlur     = clampNum(Config.LiquidGlassBlur, 0, 1, 0.28)
	Config.LiquidGlassTint     = clampNum(Config.LiquidGlassTint, 0, 1, 0.18)
	Config.LiquidGlassSpecular = clampNum(Config.LiquidGlassSpecular, 0, 1, 0.42)
	Config.LiquidGlassNoise    = clampNum(Config.LiquidGlassNoise, 0, 1, 0.10)
	Config.LiquidGlassRefraction = clampNum(Config.LiquidGlassRefraction, 0, 1, 0.24)
	Config.LiquidGlassBorder   = clampNum(Config.LiquidGlassBorder, 0, 1, 0.55)
	if type(Config.LiquidGlass) ~= "boolean" then Config.LiquidGlass = true end
	Config.CornerRadius       = clampNum(Config.CornerRadius, 0, 30, 14)
	Config.UIScale            = clampNum(Config.UIScale, 0.7, 1.4, 1)
	Config.SoundVolume        = clampNum(Config.SoundVolume, 0, 10, 3)
	Config.MusicVolume        = clampNum(Config.MusicVolume, 0, 5, 1)
	Config.DeathSoundVolume   = clampNum(Config.DeathSoundVolume, 0, 5, 1)
	Config.Brightness         = clampNum(Config.Brightness, 0, 10, 2)
	Config.ClockTime          = clampNum(Config.ClockTime, 0, 24, 14)
	Config.FogEnd             = clampNum(Config.FogEnd, 0, 100000, 1000)
	Config.ColorContrast      = clampNum(Config.ColorContrast, -1, 1, 0)
	Config.ColorSaturation    = clampNum(Config.ColorSaturation, -1, 1, 0)
	Config.ColorHue           = clampNum(Config.ColorHue, 0, 1, 0)
	Config.ColorTint          = clampNum(Config.ColorTint, 0, 1, 0)
	Config.HexSpeed           = clampNum(Config.HexSpeed, 0, 720, 60)
	Config.HexSmooth          = clampNum(Config.HexSmooth, 0.01, 1, 0.18)
	Config.HexSize            = clampNum(Config.HexSize, 40, 400, 120)
	Config.HexLineThickness   = clampNum(Config.HexLineThickness, 1, 8, 2)
	Config.EspMaxDistance     = clampNum(Config.EspMaxDistance, 50, 5000, 1000)
	if type(Config.EspTeamCheck) ~= "boolean" then Config.EspTeamCheck = true end
	if type(Config.EspTeamColor) ~= "boolean" then Config.EspTeamColor = true end
	Config.TriggerFOV         = clampNum(Config.TriggerFOV, 10, 600, 90)
	Config.TriggerRange       = clampNum(Config.TriggerRange, 50, 3000, 600)
	Config.TriggerDelay       = clampNum(Config.TriggerDelay, 0.01, 0.5, 0.03)
	if type(Config.TriggerTeamCheck) ~= "boolean" then Config.TriggerTeamCheck = true end
	if type(Config.TriggerVisibleOnly) ~= "boolean" then Config.TriggerVisibleOnly = true end
	if type(Config.TriggerHold) ~= "boolean" then Config.TriggerHold = true end
	if type(Config.Wallbang) ~= "boolean" then Config.Wallbang = false end
	Config.AimAssistStrength  = clampNum(Config.AimAssistStrength, 0.02, 1, 0.35)
	Config.AimAssistFOV       = clampNum(Config.AimAssistFOV, 20, 800, 180)
	Config.AutoClickerCPS     = clampNum(Config.AutoClickerCPS, 1, 60, 15)
	Config.AuraRange          = clampNum(Config.AuraRange, 5, 80, 16)
	if type(Config.AimVisibleOnly) ~= "boolean" then Config.AimVisibleOnly = true end
	if type(Config.AuraTeamCheck) ~= "boolean" then Config.AuraTeamCheck = true end
	Config.SilentAimFOV        = clampNum(Config.SilentAimFOV, 10, 800, 150)
	Config.SilentAimHitChance  = clampNum(Config.SilentAimHitChance, 1, 100, 100)
	Config.SilentAimMaxDist    = clampNum(Config.SilentAimMaxDist, 50, 3000, 500)
	if type(Config.SilentAimPart) ~= "string" then Config.SilentAimPart = "Head" end
	if type(Config.SilentAimMode) ~= "string" then Config.SilentAimMode = "Both" end
	if type(Config.SilentAimVisibleOnly) ~= "boolean" then Config.SilentAimVisibleOnly = false end
	if type(Config.SilentAimTeamCheck) ~= "boolean" then Config.SilentAimTeamCheck = false end
	if type(Config.SilentAimNPC) ~= "boolean" then Config.SilentAimNPC = true end
	if type(Config.SilentAimShowTarget) ~= "boolean" then Config.SilentAimShowTarget = false end
	if type(Config.SilentAimDebug) ~= "boolean" then Config.SilentAimDebug = false end
	if type(Config.SilentAimIgnoreWalls) ~= "boolean" then Config.SilentAimIgnoreWalls = true end
	if type(Config.SilentAimExpand) ~= "boolean" then Config.SilentAimExpand = true end
	if type(Config.MiniMenuPos) ~= "table" then Config.MiniMenuPos = {90, 90} end
	if type(Config.MiniMusicPos) ~= "table" then Config.MiniMusicPos = {190, 90} end
	local Locale = {
		Combat = {"Бій", "Combat", "Бой"},
		BedWars = {"BedWars", "BedWars", "BedWars"},
		Customization = {"Кастомізація", "Customization", "Кастомизация"},
		CustomSword = {"Кастомний меч", "Custom Sword", "Кастомный меч"},
		BedWarsDesc = {"Кастомізація предметів BedWars", "BedWars item customization", "Кастомизация предметов BedWars"},
		BuySword = {"Купити меч", "Buy sword", "Купить меч"},
		HideModelTool = {"Інструмент невидимості", "Invisibility Tool", "Инструмент невидимости"},
		HideModelHint = {"Клацніть на Part, щоб сховати його модель", "Click a Part to hide its model", "Нажмите на Part, чтобы скрыть модель"},
		ModelHidden = {"Модель приховано", "Model hidden", "Модель скрыта"},
		SelectObject = {"Виберіть об'єкт", "Select an object", "Выберите объект"},
		FreeCam = {"Вільна камера", "Free Cam", "Свободная камера"},
		FeatureSettings = {"Налаштування функції", "Feature settings", "Настройки функции"},
		Keybind = {"Прив'язка клавіші", "Keybind", "Привязка клавиши"},
		PressKey = {"Натисніть клавішу", "Press a key", "Нажмите клавишу"},
		Unbind = {"Прибрати прив'язку", "Unbind", "Убрать привязку"},
		NoneKey = {"Не прив'язано", "Not bound", "Не привязано"},
		Movement = {"Рух", "Movement", "Движение"},
		Visuals = {"Візуал", "Visuals", "Визуал"},
		Misc = {"Різне", "Misc", "Разное"},
		Music = {"Музика", "Music", "Музыка"},
		Configs = {"Конфіги", "Configs", "Конфиги"},
		Settings = {"Налаштування", "Settings", "Настройки"},
		CombatDesc = {"Прицілювання, аура та хітбокс", "Aim, aura and hitbox tools", "Прицеливание, аура и хитбокс"},
		MovementDesc = {"Політ, швидкість і фізика", "Flight, speed and physics", "Полёт, скорость и физика"},
		VisualsDesc = {"ESP, світло та ефекти світу", "ESP, lighting and world effects", "ESP, свет и эффекты мира"},
		MiscDesc = {"Утиліти та скріншоти", "Utilities and screenshots", "Утилиты и скриншоты"},
		MusicDesc = {"Бумбокс і збережені треки", "Boombox and saved tracks", "Бумбокс и сохранённые треки"},
		ConfigsDesc = {"Збереження та завантаження налаштувань", "Save and load your setups", "Сохранение и загрузка настроек"},
		SettingsDesc = {"Інтерфейс, звуки та оточення", "Interface, sounds and environment", "Интерфейс, звуки и окружение"},
		On = {"УВІМК", "ON", "ВКЛ"},
		Off = {"ВИМК", "OFF", "ВЫКЛ"},
		Enabled = {"Увімкнено", "Enabled", "Включено"},
		Disabled = {"Вимкнено", "Disabled", "Выключено"},
		Loading = {"Завантаження", "Loading", "Загрузка"},
		Ready = {"Готово", "Ready", "Готово"},
		Save = {"Зберегти", "Save", "Сохранить"},
		Saved = {"Збережено", "Saved", "Сохранено"},
		Reset = {"Скинути", "Reset", "Сбросить"},
		Close = {"Закрити", "Close", "Закрыть"},
		Cancel = {"Скасувати", "Cancel", "Отмена"},
		Delete = {"Видалити", "Delete", "Удалить"},
		Apply = {"Застосувати", "Apply", "Применить"},
		Test = {"Тест", "Test", "Тест"},
		None = {"Немає", "None", "Нет"},
		Default = {"Стандарт", "Default", "Стандарт"},
		Custom = {"Свій", "Custom", "Свой"},
		Random = {"Випадково", "Random", "Случайно"},
		Copy = {"Копіювати", "Copy", "Копировать"},
		Copied = {"Скопійовано", "Copied", "Скопировано"},
		Preview = {"Перегляд", "Preview", "Просмотр"},
		Page = {"Сторінка", "Page", "Страница"},
		Search = {"Пошук функцій…", "Search features…", "Поиск функций…"},
		SearchHint = {"Почніть вводити назву функції", "Start typing a feature name", "Начните вводить название функции"},
		NoResults = {"Нічого не знайдено", "Nothing found", "Ничего не найдено"},
		Results = {"Результати", "Results", "Результаты"},
		PressF1 = {"Right Shift / F1 — меню • Ctrl+F — пошук", "Right Shift / F1 — menu • Ctrl+F — search", "Right Shift / F1 — меню • Ctrl+F — поиск"},
		KillAura = {"Kill Aura", "Kill Aura", "Kill Aura"},
		Aimbot = {"Aimbot", "Aimbot", "Aimbot"},
		AimFOV = {"Радіус прицілювання", "Aim FOV", "Радиус прицела"},
		Hitbox = {"Hitbox", "Hitbox", "Hitbox"},
		TriggerBot = {"Trigger Bot", "Trigger Bot", "Trigger Bot"},
		Wallbang = {"Простріл крізь стіни", "Wallbang", "Прострел сквозь стены"},
		TriggerFOVName = {"Радіус тригера", "Trigger FOV", "Радиус триггера"},
		TriggerRangeName = {"Дальність тригера", "Trigger Range", "Дальность триггера"},
		TriggerDelayName = {"Затримка (менше = швидше)", "Delay (lower = faster)", "Задержка (меньше = быстрее)"},
		TriggerTeamCheckName = {"Ігнорувати союзників", "Ignore teammates", "Игнорировать союзников"},
		TriggerVisibleName = {"Тільки в зоні видимості", "Visible targets only", "Только в зоне видимости"},
		TriggerHoldName = {"Режим затискання", "Hold mode", "Режим зажатия"},
		AimAssist = {"Допомога прицілу", "Aim Assist", "Помощь прицелу"},
		AimAssistStrengthName = {"Сила прицілу", "Aim strength", "Сила прицела"},
		AimAssistFOVName = {"Радіус прицілу", "Aim radius", "Радиус прицела"},
		AimVisibleName = {"Тільки видимі", "Visible only", "Только видимые"},
		AutoClicker = {"Автоклікер", "Auto Clicker", "Автокликер"},
		AutoClickerCPSName = {"Кліків за секунду", "Clicks per second", "Кликов в секунду"},
		AutoEquip = {"Авто-зброя", "Auto Equip", "Авто-оружие"},
		AuraRangeName = {"Радіус аури", "Aura range", "Радиус ауры"},
		AuraTeamCheckName = {"Аура: ігнорувати союзників", "Aura: ignore teammates", "Аура: игнорировать союзников"},
		CombatExtra = {"Бойові функції", "Combat", "Боевые функции"},
		AntiAim = {"Anti-Aim", "Anti-Aim", "Anti-Aim"},
		CustomAim = {"Кастомний приціл", "Custom Aim", "Кастомный прицел"},
		Hexagon = {"Шестикутник", "Hexagon", "Шестиугольник"},
		SilentAim = {"Silent Aim", "Silent Aim", "Silent Aim"},
		SilentFOVName = {"Радіус Silent Aim", "Silent Aim FOV", "Радиус Silent Aim"},
		SilentHitChanceName = {"Шанс влучання (%)", "Hit chance (%)", "Шанс попадания (%)"},
		SilentMaxDistName = {"Макс. дистанція", "Max distance", "Макс. дистанция"},
		SilentPartName = {"Частина тіла", "Target part", "Часть тела"},
		SilentModeName = {"Режим перехоплення", "Intercept mode", "Режим перехвата"},
		SilentVisibleName = {"Тільки видимі", "Visible only", "Только видимые"},
		SilentTeamName = {"Ігнорувати союзників", "Ignore teammates", "Игнорировать союзников"},
		SilentNPCName = {"Цілитись у NPC", "Target NPCs", "Целиться в NPC"},
		SilentShowName = {"Показувати ціль", "Show target", "Показывать цель"},
		SilentWallName = {"Крізь стіни", "Through walls", "Сквозь стены"},
		SilentDebugName = {"Дебаг у консоль", "Debug console", "Дебаг в консоль"},
		SilentExpandName = {"Збільшувати хітбокс", "Expand hitbox", "Увеличивать хитбокс"},
		Fly = {"Політ", "Fly", "Полёт"},
		FlySpeed = {"Швидкість польоту", "Fly Speed", "Скорость полёта"},
		Speed = {"Швидкість", "Speed", "Скорость"},
		JumpPower = {"Сила стрибка", "Jump Power", "Сила прыжка"},
		Gravity = {"Гравітація", "Gravity", "Гравитация"},
		Spin = {"Обертання", "Spin", "Вращение"},
		JumpCircle = {"Коло стрибка", "Jump Circle", "Круг прыжка"},
		Stats = {"Статистика", "Stats", "Статистика"},
		StatsDesc = {"FPS, пінг, HP, позиція та гравці наживо", "Live FPS, ping, HP, position and players", "FPS, пинг, HP, позиция и игроки вживую"},
		FPS = {"FPS", "FPS", "FPS"},
		Ping = {"Пінг", "Ping", "Пинг"},
		Health = {"Здоров'я", "Health", "Здоровье"},
		Position = {"Позиція", "Position", "Позиция"},
		PlayersOnline = {"Гравці", "Players", "Игроки"},
		Cosmetics = {"Косметика", "Cosmetics", "Косметика"},
		CosmeticsDesc = {"Крила, політ та маркери", "Wings, flight and markers", "Крылья, полёт и маркеры"},
		Wings = {"Крила", "Wings", "Крылья"},
		Coins = {"Монети", "Coins", "Монеты"},
		Kills = {"Вбивства", "Kills", "Убийства"},
		BuyWings = {"Купити крила", "Buy wings", "Купить крылья"},
		Equip = {"Екіпірувати", "Equip", "Экипировать"},
		Unequip = {"Зняти", "Unequip", "Снять"},
		Owned = {"Куплено", "Owned", "Куплено"},
		NotEnoughCoins = {"Недостатньо монет", "Not enough coins", "Недостаточно монет"},
		BuyFirst = {"Спочатку купіть крила", "Buy the wings first", "Сначала купите крылья"},
		Halo = {"Ореол", "Halo", "Ореол"},
		BuyHalo = {"Купити ореол", "Buy halo", "Купить ореол"},
		BuyHaloFirst = {"Спочатку купіть ореол", "Buy the halo first", "Сначала купите ореол"},
		ToastHaloOn = {"Ореол одягнено", "Halo equipped", "Ореол надет"},
		ToastHaloOff = {"Ореол знято", "Halo removed", "Ореол снят"},
		Boots = {"Світні черевики", "Glow Boots", "Светящиеся ботинки"},
		BuyBoots = {"Купити черевики", "Buy boots", "Купить ботинки"},
		BuyBootsFirst = {"Спочатку купіть черевики", "Buy the boots first", "Сначала купите ботинки"},
		ToastBootsOn = {"Черевики одягнено (+4 швидкість)", "Boots equipped (+4 speed)", "Ботинки надеты (+4 скорость)"},
		ToastBootsOff = {"Черевики знято", "Boots removed", "Ботинки сняты"},
		Orb = {"Сфера-компаньйон", "Orbit Orb", "Сфера-компаньон"},
		BuyOrb = {"Купити сферу", "Buy orb", "Купить сферу"},
		BuyOrbFirst = {"Спочатку купіть сферу", "Buy the orb first", "Сначала купите сферу"},
		ToastOrbOn = {"Сферу одягнено", "Orb equipped", "Сфера надета"},
		ToastOrbOff = {"Сферу знято", "Orb removed", "Сфера снята"},
		Cape = {"Плащ", "Cape", "Плащ"},
		BuyCape = {"Купити плащ", "Buy cape", "Купить плащ"},
		BuyCapeFirst = {"Спочатку купіть плащ", "Buy the cape first", "Сначала купите плащ"},
		ToastCapeOn = {"Плащ одягнено", "Cape equipped", "Плащ надет"},
		ToastCapeOff = {"Плащ знято", "Cape removed", "Плащ снят"},
		FlyHint = {"Двічі Space — політ", "Double Space — fly", "Дважды Space — полёт"},
		TargetESP = {"Маркер цілі", "Target ESP", "Маркер цели"},
		TargetMark = {"Символ маркера (F)", "Target mark (F)", "Символ маркера (F)"},
		HudEnabled = {"HUD на екрані", "On-screen HUD", "HUD на экране"},
		CurrentSpeed = {"Швидкість", "Speed", "Скорость"},
		CurrentJump = {"Стрибок", "Jump", "Прыжок"},
		WallHack = {"WallHack", "WallHack", "WallHack"},
		BoxESP = {"Коробка", "Box ESP", "Коробка"},
		NameESP = {"Імена", "Name ESP", "Имена"},
		HealthBar = {"Смуга HP", "Health Bar", "Полоса HP"},
		Tracers = {"Трасери", "Tracers", "Трассеры"},
		ESP = {"ESP", "ESP", "ESP"},
		EspDistance = {"Дальність ESP", "ESP Distance", "Дальность ESP"},
		EspTeamCheckName = {"WH: ігнорувати союзників", "WH: ignore teammates", "WH: игнорировать союзников"},
		EspTeamColorName = {"WH: союзники іншим кольором", "WH: colour teammates", "WH: союзники другим цветом"},
		XRay = {"X-Ray", "X-Ray", "X-Ray"},
		WallRemover = {"Прибрати стіни", "Wall Remover", "Убрать стены"},
		RedWorld = {"Червоний світ", "Red World", "Красный мир"},
		Textures = {"Текстури", "Textures", "Текстуры"},
		Billboard = {"Білборд", "Billboard", "Билборд"},
		ChinaHat = {"Китайський капелюх", "China Hat", "Китайская шляпа"},
		FOV = {"Кут огляду", "Field of View", "Угол обзора"},
		Aspect = {"Співвідношення", "Aspect Ratio", "Соотношение"},
		FullBright = {"Яскраве світло", "Full Bright", "Яркий свет"},
		NoFog = {"Без туману", "No Fog", "Без тумана"},
		SkyEffect = {"Небо", "Sky", "Небо"},
		Bloom = {"Bloom", "Bloom", "Bloom"},
		DOF = {"Глибина різкості", "Depth of Field", "Глубина резкости"},
		SunRays = {"Сонячні промені", "Sun Rays", "Солнечные лучи"},
		Chromatic = {"Хроматика", "Chromatic", "Хроматика"},
		Vignette = {"Віньєтка", "Vignette", "Виньетка"},
		MotionBlur = {"Розмиття руху", "Motion Blur", "Размытие движения"},
		TrailEffect = {"Слід", "Trail", "След"},
		GlowPulse = {"Пульсація рамки", "Border Pulse", "Пульсация рамки"},
		RainbowAccent = {"Веселковий акцент", "Rainbow Accent", "Радужный акцент"},
		NeonWorld = {"Неоновий світ", "Neon World", "Неоновый мир"},
		GlassWorld = {"Скляний світ", "Glass World", "Стеклянный мир"},
		MetallicWorld = {"Металевий світ", "Metallic World", "Металлический мир"},
		GhostWorld = {"Світ привидів", "Ghost World", "Мир призраков"},
		RainbowWorld = {"Веселковий світ", "Rainbow World", "Радужный мир"},
		RainEffect = {"Дощ", "Rain", "Дождь"},
		SnowEffect = {"Сніг", "Snow", "Снег"},
		FireAura = {"Вогняна аура", "Fire Aura", "Огненная аура"},
		Scanlines = {"Смуги", "Scanlines", "Полосы"},
		CRT = {"CRT", "CRT", "CRT"},
		NightVision = {"Нічний зір", "Night Vision", "Ночное зрение"},
		ThermalVision = {"Тепловізор", "Thermal Vision", "Тепловизор"},
		Negative = {"Негатив", "Negative", "Негатив"},
		Sepia = {"Сепія", "Sepia", "Сепия"},
		Wireframe = {"Каркас", "Wireframe", "Каркас"},
		ScreenShake = {"Тряска екрану", "Screen Shake", "Тряска экрана"},
		HitMarker = {"Хіт-маркер", "Hit Marker", "Хит-маркер"},
		HitSound = {"Звук попадання", "Hit Sound", "Звук попадания"},
		DeathAnimation = {"Смертельні анімації", "Death Animation", "Смертельные анимации"},
		DeathEffect = {"Ефект смерті", "Death Effect", "Эффект смерти"},
		DeathSound = {"Звук смерті", "Death Sound", "Звук смерти"},
		DeathScreen = {"Екран смерті", "Death Screen", "Экран смерти"},
		YouDied = {"Ви померли!", "You died!", "Вы умерли!"},
		KilledBy = {"Вас убив", "Killed by", "Вас убил"},
		DiedGeneric = {"Ви загинули", "You died", "Вы погибли"},
		Continue = {"Продовжити", "Continue", "Продолжить"},
		Screenshot = {"Скріншот", "Screenshot", "Скриншот"},
		TakeScreenshot = {"Зробити скріншот", "Take Screenshot", "Сделать скриншот"},
		ScreenshotHint = {"Кнопка ховає меню та робить знімок екрана", "Hides the menu and captures the screen", "Прячет меню и делает снимок экрана"},
		ScreenshotSaved = {"Скріншот готовий", "Screenshot ready", "Скриншот готов"},
		ScreenshotFail = {"Ваш executor не підтримує скріншоти", "Your executor does not support screenshots", "Ваш executor не поддерживает скриншоты"},
		ScreenshotHidden = {"Меню сховано на 4 секунди — робіть знімок", "Menu hidden for 4s — capture now", "Меню скрыто на 4 секунды — делайте снимок"},
		CamPos = {"Позиція камери", "Camera Position", "Позиция камеры"},
		Teleport = {"Телепорт", "Teleport", "Телепорт"},
		FPSBoost = {"FPS Boost", "FPS Boost", "FPS Boost"},
		Optimization = {"Оптимізація", "Optimization", "Оптимизация"},
		OptimizationDesc = {"Компресія текстур, далекі блоки та FPS", "Texture compression, distant culling and FPS", "Компрессия текстур, дальние блоки и FPS"},
		TexCompress = {"Компресія текстур", "Texture Compression", "Компрессия текстур"},
		DistCull = {"Далекі блоки не вантажити", "Distant Culling", "Дальние блоки не грузить"},
		Fps100 = {"100 FPS + плавна картинка", "100 FPS + Smooth", "100 FPS + плавная картинка"},
		NoShadows = {"Без тіней", "No Shadows", "Без теней"},
		NoTextures = {"Без текстур на блоках", "No Textures", "Без текстур на блоках"},
		NoParticles = {"Без частинок", "No Particles", "Без частиц"},
		NoTrailsBeams = {"Без слідів і променів", "No Trails/Beams", "Без следов и лучей"},
		NoPostFX = {"Без пост-ефектів", "No Post FX", "Без пост-эффектов"},
		WaterLow = {"Проста вода", "Simple Water", "Простая вода"},
		NoDecor = {"Без декорацій терейну", "No Terrain Decorations", "Без декораций террейна"},
		NoAccessories = {"Без аксесуарів гравців", "No Player Accessories", "Без аксессуаров игроков"},
		CullDist = {"Дистанція приховування", "Cull Distance", "Дистанция скрытия"},
		Move = {"Рухати", "Move", "Двигать"},
		MusicPlayer = {"Музичний плеєр", "Music Player", "Музыкальный плеер"},
		MusicID = {"ID музики", "Music ID", "ID музыки"},
		PlayMusic = {"Грати", "Play", "Играть"},
		PauseMusic = {"Пауза", "Pause", "Пауза"},
		StopMusic = {"Стоп", "Stop", "Стоп"},
		SaveMusic = {"Зберегти трек", "Save Track", "Сохранить трек"},
		SavedMusic = {"Збережені треки", "Saved Tracks", "Сохранённые треки"},
		NoMusic = {"Немає збережених треків", "No saved tracks", "Нет сохранённых треков"},
		NowPlaying = {"Зараз грає", "Now playing", "Сейчас играет"},
		Volume = {"Гучність", "Volume", "Громкость"},
		EnterMusicID = {"Введіть ID музики", "Enter a music ID", "Введите ID музыки"},
		MusicPlaying = {"Відтворюється", "Playing", "Играет"},
		MusicPaused = {"Пауза", "Paused", "Пауза"},
		MusicSaved = {"Трек збережено", "Track saved", "Трек сохранён"},
		MusicDeleted = {"Трек видалено", "Track deleted", "Трек удалён"},
		CreateConfig = {"Створити конфіг", "Create Config", "Создать конфиг"},
		ConfigName = {"Назва конфігу", "Config Name", "Имя конфига"},
		Create = {"Створити", "Create", "Создать"},
		SavedConfigs = {"Збережені конфіги", "Saved Configs", "Сохранённые конфиги"},
		Load = {"Завантажити", "Load", "Загрузить"},
		Overwrite = {"Перезаписати", "Overwrite", "Перезаписать"},
		NoConfigs = {"Немає збережених конфігів", "No saved configs", "Нет сохранённых конфигов"},
		NothingEnabled = {"— нічого не включено —", "— nothing enabled —", "— ничего не включено —"},
		Interface = {"Інтерфейс", "Interface", "Интерфейс"},
		Effects = {"Ефекти", "Effects", "Эффекты"},
		Behavior = {"Поведінка", "Behavior", "Поведение"},
		Environment = {"Оточення", "Environment", "Окружение"},
		ColorGrading = {"Кольорокорекція", "Color Grading", "Цветокоррекция"},
		HexReticle = {"Приціл-шестикутник", "Hexagon Reticle", "Прицел-шестиугольник"},
		Transparency = {"Прозорість вікна", "Window Transparency", "Прозрачность окна"},
		CornerRadius = {"Радіус кутів", "Corner Radius", "Радиус углов"},
		UIScale = {"Масштаб UI", "UI Scale", "Масштаб UI"},
		Language = {"Мова", "Language", "Язык"},
		Animation = {"Анімація", "Animation", "Анимация"},
		AnimDuration = {"Тривалість анімації", "Animation Duration", "Длительность анимации"},
		CompactMode = {"Компактний режим", "Compact Mode", "Компактный режим"},
		Tooltips = {"Підказки", "Tooltips", "Подсказки"},
		Toasts = {"Сповіщення", "Toasts", "Уведомления"},
		Glow = {"Світіння", "Glow", "Свечение"},
		Shadow = {"Тінь", "Shadow", "Тень"},
		Blur = {"Розмиття фону", "Background Blur", "Размытие фона"},
		LiquidGlass = {"Liquid Glass", "Liquid Glass", "Liquid Glass"},
		LiquidGlassDesc = {"Ефект скла з підсвіткою, зерном і заломленням", "Glass UI effect with highlights, noise and refraction", "Эффект стекла с подсветкой, зерном и преломлением"},
		LiquidGlassStrength = {"Сила ефекту скла", "Glass Strength", "Сила эффекта стекла"},
		LiquidGlassBlur = {"Розмиття фону", "Backdrop Blur", "Размытие фона"},
		LiquidGlassTint = {"Відтінок скла", "Glass Tint", "Оттенок стекла"},
		LiquidGlassSpecular = {"Блик / Specular", "Specular Highlight", "Блик / Specular"},
		LiquidGlassNoise = {"Шум / зерно", "Noise / Grain", "Шум / зерно"},
		LiquidGlassRefraction = {"Заломлення / хвиля", "Refraction / Wave", "Преломление / волна"},
		LiquidGlassBorder = {"Світіння краю", "Border Glow", "Свечение края"},
		LiquidGlassMode = {"Режим скла", "Glass Mode", "Режим стекла"},
		LiquidGlassPresetSoft = {"М'який", "Soft", "Мягкий"},
		LiquidGlassPresetFrosted = {"Матове", "Frosted", "Матовый"},
		LiquidGlassPresetCrystal = {"Кристал", "Crystal", "Кристалл"},
		LiquidGlassPresetLiquid = {"Рідкий", "Liquid", "Жидкий"},
		LiquidGlassApply = {"Застосувати пресет", "Apply Preset", "Применить пресет"},
		Pulse = {"Пульсація", "Pulse", "Пульсация"},
		CardHover = {"Ефект наведення", "Card Hover", "Эффект наведения"},
		TitleGlow = {"Світіння заголовка", "Title Glow", "Свечение заголовка"},
		Sound = {"Звуки", "Sound", "Звуки"},
		SoundVolume = {"Гучність звуку", "Sound Volume", "Громкость звука"},
		AutoSave = {"Автозбереження", "Auto Save", "Автосохранение"},
		AutoSaveInt = {"Інтервал збереження", "Save Interval", "Интервал сохранения"},
		BackgroundImage = {"Картинка фону", "Background Image", "Картинка фона"},
		BgImageTransparency = {"Прозорість картинки", "Image Transparency", "Прозрачность картинки"},
		BackgroundColor = {"Колір фону", "Background Color", "Цвет фона"},
		AccentColor = {"Акцентний колір", "Accent Color", "Акцентный цвет"},
		Brightness = {"Яскравість", "Brightness", "Яркость"},
		ClockTime = {"Час доби", "Time of Day", "Время суток"},
		FogEnd = {"Дистанція туману", "Fog Distance", "Дистанция тумана"},
		Contrast = {"Контраст", "Contrast", "Контраст"},
		Saturation = {"Насиченість", "Saturation", "Насыщенность"},
		Hue = {"Відтінок", "Hue", "Оттенок"},
		Tint = {"Тонування", "Tint", "Тонирование"},
		HexSpeed = {"Швидкість обертання", "Rotation Speed", "Скорость вращения"},
		HexSmooth = {"Плавність прицілювання", "Aim Smoothness", "Плавность прицела"},
		HexSize = {"Розмір шестикутника", "Hexagon Size", "Размер шестиугольника"},
		HexLineThickness = {"Товщина ліній", "Line Thickness", "Толщина линий"},
		HexTransparency = {"Прозорість ліній", "Line Transparency", "Прозрачность линий"},
		HexBgTransparency = {"Прозорість фону", "Background Transparency", "Прозрачность фона"},
		HexLineColor = {"Колір ліній", "Line Color", "Цвет линий"},
		HexBgColor = {"Колір фону", "Background Color", "Цвет фона"},
		ToastWelcome = {"FILL завантажено", "FILL loaded", "FILL загружено"},
		ToastWelcomeSub = {"Right Shift або F1 — відкрити меню", "Press Right Shift or F1 to open the menu", "Right Shift или F1 — открыть меню"},
		ToastConfigCreated = {"Конфіг створено", "Config created", "Конфиг создан"},
		ToastConfigLoaded = {"Конфіг завантажено", "Config loaded", "Конфиг загружен"},
		ToastConfigDeleted = {"Конфіг видалено", "Config deleted", "Конфиг удалён"},
		ToastConfigSaved = {"Конфіг перезаписано", "Config overwritten", "Конфиг перезаписан"},
		ToastConfigExists = {"Такий конфіг вже існує", "This config already exists", "Такой конфиг уже есть"},
		ToastEmptyName = {"Введіть назву конфігу", "Enter a config name", "Введите имя конфига"},
		ToastSettingsSaved = {"Налаштування збережено", "Settings saved", "Настройки сохранены"},
		ToastSettingsReset = {"Налаштування скинуто", "Settings reset", "Настройки сброшены"},
		ToastScreenshot = {"Скріншот", "Screenshot", "Скриншот"},
		ToastCopied = {"Скопійовано в буфер", "Copied to clipboard", "Скопировано в буфер"},
		ToastNoSound = {"Звук недоступний", "Sound unavailable", "Звук недоступен"},
		ToastWingsOn = {"КРИЛА ВКЛЮЧЕНІ", "WINGS ENABLED", "КРЫЛЬЯ ВКЛЮЧЕНЫ"},
		ToastWingsOff = {"КРИЛА ВИКЛЮЧЕНІ", "WINGS DISABLED", "КРЫЛЬЯ ВЫКЛЮЧЕНЫ"},
	}
	function L(key)
		local row = Locale[key]
		if not row then return tostring(key) end
		local idx = 1
		if Config.Language == "EN" then idx = 2 elseif Config.Language == "RU" then idx = 3 end
		return row[idx] or row[1] or tostring(key)
	end
	-- ==== Extended locale keys (must exist before any UI is built) ====
	Locale.Palette        = {"Палітра", "Palette", "Палитра"}
	Locale.ThemeCustom    = {"Своя тема (RGB)", "Custom theme (RGB)", "Своя тема (RGB)"}
	Locale.ThemeAccentR   = {"Акцент • червоний", "Accent • red", "Акцент • красный"}
	Locale.ThemeAccentG   = {"Акцент • зелений", "Accent • green", "Акцент • зелёный"}
	Locale.ThemeAccentB   = {"Акцент • синій", "Accent • blue", "Акцент • синий"}
	Locale.ThemeBgR       = {"Фон • червоний", "Background • red", "Фон • красный"}
	Locale.ThemeBgG       = {"Фон • зелений", "Background • green", "Фон • зелёный"}
	Locale.ThemeBgB       = {"Фон • синій", "Background • blue", "Фон • синий"}
	Locale.ThemeBgHex     = {"Фон HEX (#RRGGBB)", "Background HEX (#RRGGBB)", "Фон HEX (#RRGGBB)"}
	Locale.ThemeAccentHex = {"Акцент HEX (#RRGGBB)", "Accent HEX (#RRGGBB)", "Акцент HEX (#RRGGBB)"}
	Locale.ThemeHexBad    = {"Невірний HEX-код", "Invalid HEX code", "Неверный HEX-код"}
	Locale.SaveSettings   = {"Зберегти налаштування", "Save settings", "Сохранить настройки"}
	Locale.ResetSettings  = {"Скинути налаштування", "Reset settings", "Сбросить настройки"}
	Locale.SoundTest      = {"Перевірити звук", "Test sound", "Проверить звук"}
	Locale.DeathCustom    = {"Свій ID звуку", "Custom sound ID", "Свой ID звука"}
	Locale.BgCustom       = {"Свій ID зображення", "Custom image ID", "Свой ID изображения"}
	Locale.EspCustomHint  = {"Вставте ID або посилання", "Paste an ID or link", "Вставьте ID или ссылку"}
	Locale.Video            = {"Відео", "Video", "Видео"}
	Locale.Agent           = {"Агент", "Agent", "Агент"}
	Locale.Individuality   = {"Індивідуальність", "Individuality", "Индивидуальность"}
	Locale.VideoDesc       = {"Кінорежим і камера", "Cinema mode and camera", "Кинорежим и камера"}
	Locale.AgentDesc       = {"HUD-помічник і привітання", "Assistant HUD and greetings", "HUD-помощник и приветствия"}
	Locale.IndividualityDesc = {"Свій нік і табличка над головою", "Custom nick and name tag", "Свой ник и табличка над головой"}
	Locale.CinemaBars      = {"Кінобалки (letterbox)", "Cinema bars (letterbox)", "Кинобалки (letterbox)"}
	Locale.VideoFOV        = {"Кут огляду (FOV)", "Field of view (FOV)", "Угол обзора (FOV)"}
	Locale.AgentHUD        = {"HUD агента (FPS/пінг)", "Agent HUD (FPS/ping)", "HUD агента (FPS/пинг)"}
	Locale.AgentGreetings  = {"Привітання при запуску", "Greeting on start", "Приветствие при запуске"}
	Locale.AgentGreetingText = {"Текст привітання", "Greeting text", "Текст приветствия"}
	Locale.CustomNick      = {"Свій нік", "Custom nick", "Свой ник"}
	Locale.CustomNickText  = {"Введіть нік…", "Enter a nick…", "Введите ник…"}
	Locale.NameTag         = {"Табличка над головою", "Name tag overhead", "Табличка над головой"}
	Locale.License         = {"Ліцензія", "License", "Лицензия"}
	Locale.LicenseKeyHint  = {"Введіть ключ…", "Enter your key…", "Введите ключ…"}
	Locale.Activate        = {"Активувати", "Activate", "Активировать"}
	Locale.LicenseActive   = {"Ключ активовано — повний доступ відкрито", "Key activated — full access unlocked", "Ключ активирован — полный доступ открыт"}
	Locale.LicenseTrial    = {"Тріал: залишилось %s дн.", "Trial: %s days left", "Триал: осталось %s дн."}
	Locale.LicenseExpired  = {"Тріал завершився — введіть ключ, щоб відкрити функції", "Trial ended — enter a key to unlock features", "Триал закончился — введите ключ, чтобы открыть функции"}
	Locale.LicenseActivated = {"Доступ відкрито!", "Access unlocked!", "Доступ открыт!"}
	Locale.LicenseInvalid  = {"Невірний ключ", "Invalid key", "Неверный ключ"}
	Locale.LicenseLocked   = {"Функція заблокована — потрібен ключ", "Feature locked — key required", "Функция заблокирована — нужен ключ"}
	Locale.Share          = {"Поділитися конфігом", "Share config", "Поделиться конфигом"}
	Locale.ImportConfig   = {"Імпорт конфігу за ID", "Import config by ID", "Импорт конфига по ID"}
	Locale.ImportConfigHint = {"Вставте ID конфігу…", "Paste a config ID…", "Вставьте ID конфига…"}
	Locale.Import         = {"Імпорт", "Import", "Импорт"}
	Locale.ConfigImported = {"Конфіг імпортовано від %s", "Config imported from %s", "Конфиг импортирован от %s"}
	Locale.ConfigShared   = {"ID конфігу скопійовано в буфер", "Config ID copied to clipboard", "ID конфига скопирован в буфер обмена"}
	Locale.ShareIdManual  = {"Скопіюйте ID вручну:", "Copy the ID manually:", "Скопируйте ID вручную:"}
	Locale.InvalidConfigId = {"Невірний ID конфігу", "Invalid config ID", "Неверный ID конфига"}
	Locale.Stealth         = {"Стелс-режим", "Stealth mode", "Стелс-режим"}
	Locale.StealthHint     = {"Ховає меню та всі ефекти одним клавішем", "Hides the menu and all effects with one key", "Скрывает меню и все эффекты одной клавишей"}
	Locale.StealthKey      = {"Клавіша стелсу", "Stealth key", "Клавиша стелса"}
	Locale.StealthKeyBind  = {"Прив'язати клавішу стелсу", "Bind stealth key", "Привязать клавишу стелса"}
	Locale.StealthOff      = {"Стелс вимкнено", "Stealth disabled", "Стелс выключен"}
	Locale.PinnedToTop     = {"Закріплено вгорі ♥", "Pinned to top ♥", "Закреплено сверху ♥"}
	Locale.Unpinned       = {"Відкріплено", "Unpinned", "Откреплено"}
	Locale.NewYear         = {"Тема Нового року (гірлянда)", "New Year theme (garland)", "Тема Нового года (гирлянда)"}
	local Theme = {
		Text = Color3.fromRGB(236, 238, 248),
		Muted = Color3.fromRGB(141, 146, 168),
		Dim = Color3.fromRGB(94, 99, 120),
		Card = Color3.fromRGB(27, 29, 40),
		CardHi = Color3.fromRGB(36, 39, 53),
		Line = Color3.fromRGB(52, 56, 76),
		Green = Color3.fromRGB(74, 222, 128),
		Red = Color3.fromRGB(248, 113, 113),
		Amber = Color3.fromRGB(251, 191, 36),
		White = Color3.fromRGB(255, 255, 255),
	}
	function accentColor()
		local c = (States and States.RainbowAccent and G.RainbowColor)
			or Config.AccentColor or {138, 92, 255}
		return Color3.fromRGB(math.clamp(c[1] or 138, 0, 255), math.clamp(c[2] or 92, 0, 255), math.clamp(c[3] or 255, 0, 255))
	end
	function accentDark(mul)
		local c = accentColor()
		local m = mul or 0.45
		return Color3.new(c.R * m, c.G * m, c.B * m)
	end
	function bgColor()
		local c = Config.BackgroundColor or {14, 15, 21}
		return Color3.fromRGB(c[1] or 14, c[2] or 15, c[3] or 21)
	end
	function mix(a, b, t)
		return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
	end
	local EasingStyles = {
		None = Enum.EasingStyle.Linear,
		Smooth = Enum.EasingStyle.Quad,
		Back = Enum.EasingStyle.Back,
		Bounce = Enum.EasingStyle.Bounce,
		Elastic = Enum.EasingStyle.Elastic,
		Quad = Enum.EasingStyle.Quad,
		Sine = Enum.EasingStyle.Sine,
		Cubic = Enum.EasingStyle.Cubic,
		Quint = Enum.EasingStyle.Quint,
	}
	function animStyle()
		return EasingStyles[Config.Animation] or Enum.EasingStyle.Back
	end
	function animInfo(duration, style, dir)
		return TweenInfo.new(duration or Config.AnimationDuration or 0.28, style or animStyle(), dir or Enum.EasingDirection.Out)
	end
	function tw(obj, duration, props, style, dir)
		local tween = TweenService:Create(obj, animInfo(duration, style, dir), props)
		tween:Play()
		return tween
	end
	function mk(class, props, parent)
		local obj = Instance.new(class)
		if props then
			for k, v in next, props do
				obj[k] = v
			end
		end
		if parent then obj.Parent = parent end
		return obj
	end
	function corner(obj, radius)
		return mk("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, obj)
	end
	function stroke(obj, color, thickness, transparency, mode)
		return mk("UIStroke", {
			Color = color or Theme.Line,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
		}, obj)
	end
	function padding(obj, top, right, bottom, left)
		return mk("UIPadding", {
			PaddingTop = UDim.new(0, top or 0),
			PaddingRight = UDim.new(0, right or 0),
			PaddingBottom = UDim.new(0, bottom or 0),
			PaddingLeft = UDim.new(0, left or 0),
		}, obj)
	end
	function listLayout(obj, paddingPx, order)
		return mk("UIListLayout", {
			Padding = UDim.new(0, paddingPx or 8),
			SortOrder = order or Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}, obj)
	end
	function gridLayout(obj, cellW, cellH, gap)
		return mk("UIGridLayout", {
			CellSize = UDim2.new(0, cellW, 0, cellH),
			CellPadding = UDim2.new(0, gap or 10, 0, gap or 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirectionMaxCells = 0,
		}, obj)
	end
	local accentListeners = {}
	local languageListeners = {}
	function onAccent(fn) table.insert(accentListeners, fn) end
	function fireAccent()
		local c = accentColor()
		for _, fn in next, accentListeners do
			pcall(fn, c)
		end
	end
	function onLanguage(fn) table.insert(languageListeners, fn) end
	function fireLanguage()
		for _, fn in next, languageListeners do
			pcall(fn)
		end
	end
	local SoundLibrary = {
		Click      = "rbxasset://sounds/button.wav",
		Classic    = "rbxassetid://12221967",
		Hover      = "rbxasset://sounds/clickfast.wav",
		ToggleOn   = "rbxasset://sounds/switch.wav",
		ToggleOff  = "rbxasset://sounds/button.wav",
		Open       = "rbxasset://sounds/electronicpingshort.wav",
		Close      = "rbxasset://sounds/snap.wav",
		Success    = "rbxasset://sounds/electronicpingshort.wav",
		Error      = "rbxasset://sounds/bass.mp3",
		Hit        = "rbxassetid://5801257793",
		Slider     = "rbxasset://sounds/clickfast.wav",
		TabSwitch  = "rbxasset://sounds/switch.wav",
		MenuAppear = "rbxasset://sounds/electronicpingshort.wav",
	}
	local FallbackSound = "rbxasset://sounds/switch.wav"
	local BadSounds = {}
	function isSoundId(id)
		return type(id) == "string" and (id:match("^rbxassetid://%d+$") ~= nil or id:match("^rbxasset://") ~= nil)
	end
	function validateSounds(ids)
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(ids, function(contentId, status)
					if status ~= Enum.AssetFetchStatus.Success then
						BadSounds[contentId] = true
					end
				end)
			end)
		end)
	end
	do
		local ids = {}
		for _, id in next, SoundLibrary do
			if type(id) == "string" and id:match("^rbxassetid://%d+$") then table.insert(ids, id) end
		end
		validateSounds(ids)
	end
	function playSound(name, pitch, volumeScale)
		if not Config.SoundEnabled then return end
		pcall(function()
			local id = SoundLibrary[name] or name
			if not isSoundId(id) then id = SoundLibrary.Click end
			if BadSounds[id] then id = FallbackSound end
			local snd = Instance.new("Sound")
			snd.SoundId = id
			snd.Volume = math.clamp((Config.SoundVolume or 3) * (volumeScale or 1), 0, 10)
			snd.PlaybackSpeed = pitch or 1
			snd.Parent = G.ScreenGui
			snd:Play()
			Debris:AddItem(snd, 3)
		end)
	end
	G = {}
	G.FeatureBinds = type(Config.FeatureBinds) == "table" and Config.FeatureBinds or {}
	G.FeatureActions = {}

	-- ===== License / key system (nickname-based) =====
	do
		local TRIAL_DAYS = 3
		local TRIAL_SECONDS = TRIAL_DAYS * 86400
		if type(Config.TrialStart) ~= "number" or Config.TrialStart <= 0 then
			Config.TrialStart = os.time()
			saveConfig()
		end
		if type(Config.LicenseKey) ~= "string" then Config.LicenseKey = "" end

		local nick = LocalPlayer.Name or "User"
		local function firstChar()
			return nick:sub(1, 1):upper()
		end
		local function lastAlnum()
			for i = #nick, 1, -1 do
				local c = nick:sub(i, i)
				if c:match("%w") then return c:upper() end
			end
			return "X"
		end

		-- Key format: first letter of nickname + random alphanum (6+) + last letter/digit of nickname
		local function validateKey(key)
			if type(key) ~= "string" then return false end
			key = key:gsub("%s", "")
			if #key < 8 or #key > 64 then return false end
			local firstOk = key:sub(1, 1):upper() == firstChar()
			local lastOk = key:sub(-1):upper() == lastAlnum()
			local mid = key:sub(2, -2)
			local midOk = (#mid >= 6) and (mid:match("^%w+$") ~= nil)
			return firstOk and lastOk and midOk
		end

		local function computeState()
			if Config.LicenseKey ~= "" and validateKey(Config.LicenseKey) then
				return "licensed"
			end
			if (os.time() - Config.TrialStart) < TRIAL_SECONDS then
				return "trial"
			end
			return "expired"
		end

		local RestrictedPages = {
			Visuals = true,
			Cosmetics = true,
			Music = true,
			Optimization = true,
		}

		G.License = {
			state = computeState(),
			trialStart = Config.TrialStart,
			trialDays = TRIAL_DAYS,
			restricted = RestrictedPages,
			validate = validateKey,
			remainingDays = function()
				local left = TRIAL_SECONDS - (os.time() - Config.TrialStart)
			return math.max(math.ceil(left / 86400), 0)
			end,
		}
		function G.isPageAllowed(name)
			if G.License.state == "licensed" then return true end
			if RestrictedPages[name] and G.License.state == "expired" then return false end
			return true
		end
	end
	pcall(function()
		local old = PlayerGui:FindFirstChild("CustomCheatMenu")
		if old then old:Destroy() end
		local core = game:GetService("CoreGui")
		for _, name in next, { "Fill", "Fill_Suite_v4" } do
			local oldGui = PlayerGui:FindFirstChild(name)
			if oldGui then oldGui:Destroy() end
			local oldCore = core:FindFirstChild(name)
			if oldCore then oldCore:Destroy() end
		end
	end)
	G.ScreenGui = mk("ScreenGui", {
		Name = "Fill",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
	})
	pcall(function() G.ScreenGui.Parent = PlayerGui end)
	if not G.ScreenGui.Parent then
		pcall(function() G.ScreenGui.Parent = game:GetService("CoreGui") end)
	end
	_G.__Fill_GUI = G.ScreenGui
	print("[FILL] boot 2/6 gui created")
	G.ESP_Container = mk("Folder", {Name = "Fill_ESP"}, G.ScreenGui)
	G.OverlayContainer = mk("Folder", {Name = "Fill_Overlays"}, G.ScreenGui)
	G.BootLabel = mk("TextLabel", {
		Name = "Fill_BootStatus",
		Size = UDim2.new(0, 320, 0, 26),
		Position = UDim2.new(0, 10, 1, -38),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.35,
		Text = "FILL boot 2/6",
		TextColor3 = Color3.fromRGB(120, 255, 160),
		Font = Enum.Font.Code,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 1000,
	}, G.ScreenGui)
	corner(G.BootLabel, 6)
	padding(G.BootLabel, 0, 8, 0, 8)
	function G.bootStep(s)
		if G.BootLabel and G.BootLabel.Parent then
			G.BootLabel.Text = "FILL " .. tostring(s)
		end
	end
	G.bootStep("boot 2/6")
	local Toast = {}
	Toast.icons = {success = "✦", error = "✕", info = "◈", warn = "⚠"}
	Toast.colors = {
		success = Theme.Green,
		error = Theme.Red,
		info = nil,
		warn = Theme.Amber,
	}
	Toast.order = 0
	G.ToastContainer = mk("Frame", {
		Name = "Toasts",
		Size = UDim2.new(0, 330, 1, -40),
		Position = UDim2.new(1, -348, 0, 142),
		BackgroundTransparency = 1,
		ZIndex = 500,
	}, G.ScreenGui)
	listLayout(G.ToastContainer, 8)
	local toastLayout = G.ToastContainer:FindFirstChildOfClass("UIListLayout")
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	function showToast(title, message, kind, duration)
		if not Config.ShowToasts then return end
		kind = kind or "info"
		duration = duration or 2.6
		Toast.order = Toast.order + 1
		local tint = Toast.colors[kind] or accentColor()
		local toast = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 58),
			BackgroundColor3 = Color3.fromRGB(18, 19, 27),
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			Position = UDim2.new(1, 60, 0, 0),
			ClipsDescendants = true,
			ZIndex = 501,
			LayoutOrder = Toast.order,
		}, G.ToastContainer)
		corner(toast, 12)
		local st = stroke(toast, tint, 1.2, 0.55)
		mk("Frame", {
			Size = UDim2.new(0, 4, 1, -14),
			Position = UDim2.new(0, 7, 0, 7),
			BackgroundColor3 = tint,
			BorderSizePixel = 0,
			ZIndex = 502,
		}, toast)
		local icon = mk("TextLabel", {
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(0, 19, 0.5, -19),
			BackgroundTransparency = 1,
			Text = Toast.icons[kind] or "•",
			TextColor3 = tint,
			Font = Enum.Font.GothamBlack,
			TextSize = 17,
			ZIndex = 502,
		}, toast)
		mk("TextLabel", {
			Size = UDim2.new(1, -66, 0, 18),
			Position = UDim2.new(0, 52, 0, 9),
			BackgroundTransparency = 1,
			Text = tostring(title or ""),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 502,
		}, toast)
		mk("TextLabel", {
			Size = UDim2.new(1, -66, 0, 16),
			Position = UDim2.new(0, 52, 0, 28),
			BackgroundTransparency = 1,
			Text = tostring(message or ""),
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 502,
		}, toast)
		local barBg = mk("Frame", {
			Size = UDim2.new(1, -26, 0, 3),
			Position = UDim2.new(0, 13, 1, -6),
			BackgroundColor3 = Color3.fromRGB(38, 40, 54),
			BorderSizePixel = 0,
			ZIndex = 502,
		}, toast)
		corner(barBg, 2)
		local bar = mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = tint,
			BorderSizePixel = 0,
			ZIndex = 503,
		}, barBg)
		corner(bar, 2)
		tw(toast, 0.32, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Back)
		tw(bar, duration, {Size = UDim2.new(0, 0, 1, 0)}, Enum.EasingStyle.Linear)
		tw(icon, 0.4, {TextSize = 17, Rotation = 360}, Enum.EasingStyle.Back)
		task.delay(duration, function()
			if not toast.Parent then return end
			local out = TweenService:Create(toast, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 60, 0, 0),
				BackgroundTransparency = 1,
			})
			Fill_ON(out.Completed):Connect(function() if toast.Parent then toast:Destroy() end end)
			out:Play()
			st.Transparency = 1
		end)
		return toast
	end
	function toastSuccess(t, m) showToast(t, m, "success", 2.4) end
	function toastError(t, m) showToast(t, m, "error", 3) end
	function toastInfo(t, m) showToast(t, m, "info", 2.4) end
	function toastWarn(t, m) showToast(t, m, "warn", 3) end
	local Splash = mk("Frame", {
		Size = UDim2.new(0, 360, 0, 210),
		Position = UDim2.new(0.5, -180, 0.5, -105),
		BackgroundColor3 = bgColor(),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 900,
	}, G.ScreenGui)
	corner(Splash, 20)
	local splashStroke = stroke(Splash, accentColor(), 2, 1)
	local splashLogo = mk("Frame", {
		Size = UDim2.new(0, 64, 0, 64),
		Position = UDim2.new(0.5, -32, 0, 34),
		BackgroundColor3 = accentColor(),
		BorderSizePixel = 0,
		Rotation = 45,
		ZIndex = 901,
	}, Splash)
	corner(splashLogo, 16)
	splashLogoStroke = stroke(splashLogo, Color3.fromRGB(255, 255, 255), 1.5, 0.6)
	local splashLetter = mk("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		Rotation = -45,
		BackgroundTransparency = 1,
		Text = "S",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBlack,
		TextSize = 34,
		ZIndex = 902,
	}, splashLogo)
	local splashTitle = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 26),
		Position = UDim2.new(0, 0, 0, 112),
		BackgroundTransparency = 1,
		Text = "FILL",
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamBlack,
		TextSize = 22,
		ZIndex = 901,
	}, Splash)
	local splashSub = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 0, 138),
		BackgroundTransparency = 1,
		Text = L("Loading") .. "…",
		TextColor3 = Theme.Muted,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		ZIndex = 901,
	}, Splash)
	local splashBarBg = mk("Frame", {
		Size = UDim2.new(0, 240, 0, 4),
		Position = UDim2.new(0.5, -120, 1, -34),
		BackgroundColor3 = Color3.fromRGB(44, 46, 62),
		BorderSizePixel = 0,
		ZIndex = 901,
	}, Splash)
	corner(splashBarBg, 2)
	local splashBar = mk("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = accentColor(),
		BorderSizePixel = 0,
		ZIndex = 902,
	}, splashBarBg)
	corner(splashBar, 2)
	task.spawn(function()
		tw(Splash, 0.3, {BackgroundTransparency = 0.05})
		tw(splashStroke, 0.3, {Transparency = 0.1})
		for i = 1, 14 do
			splashBar.Size = UDim2.new(i / 14, 0, 1, 0)
			splashSub.Text = L("Loading") .. "… " .. math.floor(i / 14 * 100) .. "%"
			task.wait(0.05)
		end
		splashSub.Text = L("Ready")
		task.wait(0.18)
		tw(Splash, 0.35, {BackgroundTransparency = 1})
		tw(splashStroke, 0.35, {Transparency = 1})
		tw(splashLetter, 0.35, {TextTransparency = 1})
		tw(splashTitle, 0.35, {TextTransparency = 1})
		tw(splashSub, 0.35, {TextTransparency = 1})
		task.wait(0.35)
		Splash.Visible = false
	end)
	States = {
		Aura = false, Aim = false, Hitbox = false, TriggerBot = false, AntiAim = false,
		CustomAim = false, Hexagon = false,
		AimAssist = false, AutoClicker = false, AutoEquip = false,
		Fly = false, Spin = false, JumpCircle = false, Gravity = false,
		WH = false, BoxESP = false, NameESP = false, HealthBar = false, Tracers = false,
		XRay = false, Wall = false, RedWorld = false, Textures = false,
		BillboardEffect = false, ChinaHat = false,
		FullBright = false, NoFog = false, SkyEffect = false, Bloom = false, DOF = false,
		SunRays = false, Chromatic = false, Vignette = false, MotionBlur = false,
		TrailEffect = false, GlowPulse = false, RainbowAccent = false,
		HudEnabled = false, TargetESP = false, Wings = false, Halo = false,
		NeonWorld = false, GlassWorld = false, MetallicWorld = false, GhostWorld = false,
		RainbowWorld = false,
		RainEffect = false, SnowEffect = false, FireAura = false,
		Scanlines = false, CRT = false, NightVision = false, ThermalVision = false,
		Negative = false, Sepia = false, Wireframe = false, ScreenShake = false,
		HitMarker = false, DeathAnimation = false, DeathScreen = false,
		SilentAim = false,
		FreeCam = false,
		TexCompress = false, DistCull = false, Fps100 = false,
		NoShadows = false, NoTextures = false, NoParticles = false, NoTrailsBeams = false,
		NoPostFX = false, WaterLow = false, NoDecor = false, NoAccessories = false,
	}
	Setters = {}
	Registry = {}
	Cards = {}
	function registerFeature(entry)
		table.insert(Registry, entry)
		return entry
	end
	-- ============================================================================
	-- COMPACT MULTI-PANEL DROPDOWN CLICKGUI
	-- ============================================================================
	local HEADER_H, SIDEBAR_W, CONTENT_X, CONTENT_W, CONTENT_Y = 0, 0, 0, 0, 0
	local PANEL_W = 124
	local PANEL_HEADER_H = 24
	local MODULE_H = 19

	local Window = mk("Frame", {
		Name = "ClickGuiRoot",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		ZIndex = 1,
	}, G.ScreenGui)
	G.Window = Window
	local windowScale = mk("UIScale", {Scale = Config.UIScale}, Window)
	G.WindowScale = windowScale
	local windowStroke = mk("UIStroke", {
		Color = accentColor(),
		Thickness = 1,
		Transparency = 0.92,
	}, Window)
	windowStroke.Enabled = false

	-- Background Blur (Gaussian/Kawase style via Lighting.BlurEffect)
	local clickBlur = Lighting:FindFirstChild("Fill_ClickGUI_Blur")
	if not clickBlur then
		clickBlur = Instance.new("BlurEffect")
		clickBlur.Name = "Fill_ClickGUI_Blur"
		clickBlur.Size = 0
		clickBlur.Enabled = true
		clickBlur.Parent = Lighting
	end
	G.ClickBlur = clickBlur
	G.applyLiquidGlass = function() end

	-- Top Hover Description Bar (single centered line, subtle text shadow)
	local hoverDescLabel = mk("TextLabel", {
		Name = "HoverDesc",
		Size = UDim2.new(0, 620, 0, 20),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = Color3.fromRGB(240, 244, 248),
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		TextStrokeTransparency = 0.45,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 50,
	}, Window)
	function G.SetHoverDesc(txt)
		hoverDescLabel.Text = tostring(txt or "")
	end
	function G.ClearHoverDesc()
		hoverDescLabel.Text = ""
	end

	-- Crisp White 2D Vector Icon Builder (11px-13px, 1.5px stroke, zero emojis)
	local function drawVectorIcon(parent, kind, sizePx)
		local s = sizePx or 12
		local holder = mk("Frame", {
			Name = "Icon",
			Size = UDim2.new(0, s, 0, s),
			BackgroundTransparency = 1,
			ZIndex = (parent.ZIndex or 10) + 1,
		}, parent)
		local c = Color3.fromRGB(255, 255, 255)
		local function line(w, h, x, y, rot)
			local f = mk("Frame", {
				Size = UDim2.new(0, w, 0, h),
				Position = UDim2.new(0, x, 0, y),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = c,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				Rotation = rot or 0,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(f, 1)
			return f
		end
		if kind == "Combat" then
			local ring = mk("Frame", {
				Size = UDim2.new(0, s - 2, 0, s - 2),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(ring, s)
			stroke(ring, c, 1.4, 0.15)
			line(1.5, s, s/2, s/2, 0)
			line(s, 1.5, s/2, s/2, 0)
		elseif kind == "Movement" then
			line(6, 1.5, s/2 - 1, s/2 - 2, 35)
			line(6, 1.5, s/2 - 1, s/2 + 2, -35)
			line(6, 1.5, s/2 + 3, s/2 - 2, 35)
			line(6, 1.5, s/2 + 3, s/2 + 2, -35)
		elseif kind == "Visuals" then
			local eye = mk("Frame", {
				Size = UDim2.new(0, s - 1, 0, s - 5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(eye, 6)
			stroke(eye, c, 1.4, 0.15)
			local pupil = mk("Frame", {
				Size = UDim2.new(0, 3, 0, 3),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = c,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(pupil, 3)
		elseif kind == "Cosmetics" then
			local d = mk("Frame", {
				Size = UDim2.new(0, s - 4, 0, s - 4),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Rotation = 45,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(d, 2)
			stroke(d, c, 1.4, 0.15)
		elseif kind == "Configs" then
			line(s - 2, 1.5, s/2, 3, 0)
			line(s - 2, 1.5, s/2, s/2, 0)
			line(s - 2, 1.5, s/2, s - 3, 0)
		elseif kind == "Search" then
			local lens = mk("Frame", {
				Size = UDim2.new(0, 7, 0, 7),
				Position = UDim2.new(0, 1, 0, 1),
				BackgroundTransparency = 1,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(lens, 7)
			stroke(lens, c, 1.4, 0.15)
			line(4.5, 1.5, s - 2.5, s - 2.5, 45)
		else
			-- Crisp 3-bar / gear-like minimal icon
			local box = mk("Frame", {
				Size = UDim2.new(0, s - 3, 0, s - 3),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = holder.ZIndex,
			}, holder)
			corner(box, 3)
			stroke(box, c, 1.4, 0.15)
			line(4, 1.5, s/2, s/2, 0)
		end
		return holder
	end

	-- Floating Bottom Dock (Search + Language Switcher + Accent Color Palette)
	local bottomDock = mk("Frame", {
		Name = "BottomDock",
		Size = UDim2.new(0, 440, 0, 30),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -28),
		BackgroundColor3 = Color3.fromRGB(15, 18, 20),
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ZIndex = 40,
	}, Window)
	corner(bottomDock, 6)
	stroke(bottomDock, Color3.fromRGB(255, 255, 255), 1, 0.92)
	mk("ImageLabel", {
		Name = "Shadow",
		Size = UDim2.new(1, 20, 1, 20),
		Position = UDim2.new(0, -10, 0, -8),
		BackgroundTransparency = 1,
		Image = "rbxassetid://1316045217",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 118, 118),
		ZIndex = 39,
	}, bottomDock)

	local dockSearchIcon = drawVectorIcon(bottomDock, "Search", 11)
	dockSearchIcon.Position = UDim2.new(0, 10, 0.5, -5)
	local dockSearchInput = mk("TextBox", {
		Name = "DockSearch",
		Size = UDim2.new(0, 165, 1, -6),
		Position = UDim2.new(0, 26, 0, 3),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = L("Search"),
		PlaceholderColor3 = Color3.fromRGB(140, 148, 156),
		TextColor3 = Color3.fromRGB(240, 244, 248),
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 41,
	}, bottomDock)
	onLanguage(function() dockSearchInput.PlaceholderText = L("Search") end)
	G.DockSearchInput = dockSearchInput

	-- Divider
	mk("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		Position = UDim2.new(0, 198, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 41,
	}, bottomDock)

	-- Language Switcher (UA / EN / RU)
	local dockLangs = mk("Frame", {
		Size = UDim2.new(0, 96, 1, -6),
		Position = UDim2.new(0, 206, 0, 3),
		BackgroundTransparency = 1,
		ZIndex = 41,
	}, bottomDock)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 3),
	}, dockLangs)
	local dockLangBtns = {}
	for _, code in ipairs({"UA", "EN", "RU"}) do
		local lb = mk("TextButton", {
			Size = UDim2.new(0, 28, 0, 18),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = (Config.Language == code) and 0.78 or 1,
			Text = code,
			TextColor3 = (Config.Language == code) and accentColor() or Color3.fromRGB(160, 168, 176),
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			AutoButtonColor = false,
			ZIndex = 42,
		}, dockLangs)
		corner(lb, 4)
		Fill_ON(lb.MouseButton1Click):Connect(function()
			Config.Language = code
			playSound("TabSwitch", 1.3, 0.5)
			fireLanguage()
			saveConfig()
		end)
		dockLangBtns[code] = lb
	end
	local function refreshDockLang()
		for code, lb in next, dockLangBtns do
			local active = (Config.Language == code)
			lb.BackgroundColor3 = accentColor()
			lb.BackgroundTransparency = active and 0.78 or 1
			lb.TextColor3 = active and accentColor() or Color3.fromRGB(160, 168, 176)
		end
	end
	onLanguage(refreshDockLang)
	onAccent(refreshDockLang)

	-- Divider
	mk("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		Position = UDim2.new(0, 308, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 41,
	}, bottomDock)

	-- Quick Accent Color Palette Picker
	local dockPalette = mk("Frame", {
		Size = UDim2.new(0, 120, 1, -6),
		Position = UDim2.new(0, 316, 0, 3),
		BackgroundTransparency = 1,
		ZIndex = 41,
	}, bottomDock)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
	}, dockPalette)
	local paletteColors = {
		{16, 185, 129},  -- Emerald (#10B981)
		{13, 148, 136},  -- Teal (#0D9488)
		{6, 182, 212},   -- Cyan
		{99, 102, 241},  -- Indigo
		{244, 63, 94},   -- Rose
		{245, 158, 11},  -- Amber
	}
	for _, rgb in ipairs(paletteColors) do
		local sw = mk("TextButton", {
			Size = UDim2.new(0, 12, 0, 12),
			BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3]),
			Text = "",
			AutoButtonColor = false,
			ZIndex = 42,
		}, dockPalette)
		corner(sw, 6)
		stroke(sw, Color3.fromRGB(255, 255, 255), 1, 0.7)
		Fill_ON(sw.MouseButton1Click):Connect(function()
			Config.AccentColor = {rgb[1], rgb[2], rgb[3]}
			playSound("Click", 1.2, 0.35)
			if refreshTheme then pcall(refreshTheme) end
			saveConfig()
		end)
	end
	local backdrop = mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = bgColor(),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, Window)
	local backdropGradient = mk("UIGradient", {
		Rotation = 115,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 28, 42)),
			ColorSequenceKeypoint.new(0.45, bgColor()),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 16)),
		}),
	}, backdrop)
	corner(backdrop, Config.CornerRadius)
	G.BackdropGradient = backdropGradient
	local bgImage = mk("ImageLabel", {
		Name = "BackgroundImage",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 2,
	}, Window)
	corner(bgImage, Config.CornerRadius)
	G.BackgroundImage = bgImage
	local bgDark = mk("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, Window)
	corner(bgDark, Config.CornerRadius)
	G.BackgroundDarkener = bgDark

	-- Liquid Glass overlay (layered: tint + refraction + specular + noise + edge glow)
	G.Glass = mk("Frame", {
		Name = "LiquidGlass",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
		ClipsDescendants = true,
	}, Window)
	corner(G.Glass, Config.CornerRadius)
	G.GlassStroke = stroke(G.Glass, Color3.fromRGB(255, 255, 255), 1.2, 0.72)

	-- soft tint wash
	G.GlassTint = mk("Frame", {
		Name = "Tint",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(180, 210, 255),
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, G.Glass)
	corner(G.GlassTint, Config.CornerRadius)
	G.GlassTintGrad = mk("UIGradient", {
		Rotation = 110,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(200, 225, 255)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(170, 150, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 170, 255)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.45, 0.75),
			NumberSequenceKeypoint.new(1, 0.55),
		}),
	}, G.GlassTint)

	-- refracted "liquid" blobs using soft radial image
	G.GlassBlobA = mk("ImageLabel", {
		Name = "BlobA",
		Size = UDim2.new(0, 520, 0, 320),
		Position = UDim2.new(0, -60, 0, -40),
		BackgroundTransparency = 1,
		Image = "rbxassetid://5028857084",
		ImageColor3 = Color3.fromRGB(180, 220, 255),
		ImageTransparency = 0.86,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 5,
	}, G.Glass)
	G.GlassBlobB = mk("ImageLabel", {
		Name = "BlobB",
		Size = UDim2.new(0, 420, 0, 280),
		Position = UDim2.new(1, -360, 0.35, 0),
		BackgroundTransparency = 1,
		Image = "rbxassetid://5028857084",
		ImageColor3 = accentColor(),
		ImageTransparency = 0.9,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 5,
	}, G.Glass)
	G.GlassBlobC = mk("ImageLabel", {
		Name = "BlobC",
		Size = UDim2.new(0, 260, 0, 180),
		Position = UDim2.new(0.35, 0, 1, -160),
		BackgroundTransparency = 1,
		Image = "rbxassetid://5028857084",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = 0.92,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 5,
	}, G.Glass)

	-- specular top highlight
	G.GlassSpecular = mk("ImageLabel", {
		Name = "Specular",
		Size = UDim2.new(1.2, 0, 0, 180),
		Position = UDim2.new(-0.1, 0, 0, -40),
		BackgroundTransparency = 1,
		Image = "rbxassetid://5028857084",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = 0.78,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 6,
	}, G.Glass)
	G.GlassSpecularGrad = mk("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.55, 0.7),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, G.GlassSpecular)

	-- diagonal sheen line
	G.GlassSheen = mk("Frame", {
		Name = "Sheen",
		Size = UDim2.new(0, 180, 1.6, 0),
		Position = UDim2.new(0, -220, -0.3, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		Rotation = 18,
		ZIndex = 6,
	}, G.Glass)
	G.GlassSheenGrad = mk("UIGradient", {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.55),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(0.55, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, G.GlassSheen)

	-- noise/grain overlay
	G.GlassNoise = mk("ImageLabel", {
		Name = "Noise",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = "rbxassetid://9968344105",
		ImageTransparency = 0.93,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.new(0, 128, 0, 128),
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ZIndex = 7,
	}, G.Glass)
	corner(G.GlassNoise, Config.CornerRadius)

	-- inner border highlight (glass edge)
	G.GlassInner = mk("Frame", {
		Name = "InnerEdge",
		Size = UDim2.new(1, -2, 1, -2),
		Position = UDim2.new(0, 1, 0, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, G.Glass)
	corner(G.GlassInner, math.max((Config.CornerRadius or 14) - 1, 0))
	G.GlassInnerStroke = stroke(G.GlassInner, Color3.fromRGB(255, 255, 255), 1, 0.82)

	-- bottom shadow for depth
	G.GlassBottomShade = mk("Frame", {
		Name = "BottomShade",
		Size = UDim2.new(1, 0, 0, 120),
		Position = UDim2.new(0, 0, 1, -120),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.92,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, G.Glass)
	G.GlassBottomGrad = mk("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0.35),
		}),
	}, G.GlassBottomShade)

	G.GlassBlur = {Enabled = false, Size = 0} -- compatibility shim (used by applyUiBlur)

	function G.applyLiquidGlass()
		local enabled = Config.LiquidGlass == true
		local strength = math.clamp(tonumber(Config.LiquidGlassStrength) or 0.58, 0, 1)
		local blur = math.clamp(tonumber(Config.LiquidGlassBlur) or 0.28, 0, 1)
		local tintA = math.clamp(tonumber(Config.LiquidGlassTint) or 0.18, 0, 1)
		local spec = math.clamp(tonumber(Config.LiquidGlassSpecular) or 0.42, 0, 1)
		local noise = math.clamp(tonumber(Config.LiquidGlassNoise) or 0.10, 0, 1)
		local refr = math.clamp(tonumber(Config.LiquidGlassRefraction) or 0.24, 0, 1)
		local border = math.clamp(tonumber(Config.LiquidGlassBorder) or 0.55, 0, 1)

		G.Glass.Visible = enabled
		G.GlassInner.Visible = enabled
		G.GlassNoise.Visible = enabled
		G.GlassSpecular.Visible = enabled
		G.GlassSheen.Visible = enabled
		G.GlassBlobA.Visible = enabled
		G.GlassBlobB.Visible = enabled
		G.GlassBlobC.Visible = enabled

		if not enabled then
			-- restore a simpler solid look
			backdrop.BackgroundTransparency = math.clamp((Config.Transparency or 0.04) + 0.02, 0, 0.6)
			bgDark.BackgroundTransparency = 0.78
			windowStroke.Transparency = Config.GlowEnabled and 0.3 or 0.85
			return
		end

		local c = accentColor()
		local baseT = math.clamp((Config.Transparency or 0.04), 0, 0.5)
		-- More "glass": keep backdrop visible but translucent and tinted.
		local backdropT = math.clamp(baseT + 0.10 - blur * 0.06, 0.02, 0.72)
		backdrop.BackgroundTransparency = backdropT
		backdrop.BackgroundColor3 = mix(bgColor(), Color3.fromRGB(210, 225, 255), 0.06 + tintA * 0.10)
		bgDark.BackgroundTransparency = math.clamp(0.62 - strength * 0.28 + blur * 0.10, 0.18, 0.9)

		G.GlassTint.BackgroundTransparency = math.clamp(0.82 - tintA * 0.38, 0.35, 0.95)
		G.GlassTint.BackgroundColor3 = mix(Color3.fromRGB(220, 235, 255), c, 0.10 + tintA * 0.22)
		G.GlassTintGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.32, mix(Color3.fromRGB(205, 228, 255), c, 0.12)),
			ColorSequenceKeypoint.new(0.58, mix(Color3.fromRGB(160, 190, 255), c, 0.35)),
			ColorSequenceKeypoint.new(1, mix(Color3.fromRGB(130, 165, 255), c, 0.18)),
		})
		G.GlassTintGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, math.clamp(0.25 - strength * 0.1, 0.05, 0.8)),
			NumberSequenceKeypoint.new(0.45, math.clamp(0.65 - tintA * 0.15, 0.2, 0.95)),
			NumberSequenceKeypoint.new(1, math.clamp(0.45 - strength * 0.12, 0.1, 0.9)),
		})

		local blobT = math.clamp(0.95 - refr * 0.28 - strength * 0.10, 0.55, 0.96)
		G.GlassBlobA.ImageTransparency = blobT
		G.GlassBlobB.ImageTransparency = math.clamp(blobT + 0.03, 0, 1)
		G.GlassBlobC.ImageTransparency = math.clamp(blobT + 0.06, 0, 1)
		G.GlassBlobA.ImageColor3 = mix(Color3.fromRGB(210, 235, 255), c, 0.18)
		G.GlassBlobB.ImageColor3 = mix(Color3.fromRGB(190, 170, 255), c, 0.45)
		G.GlassBlobC.ImageColor3 = Color3.fromRGB(255, 255, 255)

		G.GlassSpecular.ImageTransparency = math.clamp(0.90 - spec * 0.45, 0.25, 0.95)
		G.GlassSpecular.ImageColor3 = Color3.fromRGB(255, 255, 255)
		G.GlassSheen.BackgroundTransparency = math.clamp(0.96 - spec * 0.24, 0.62, 0.98)
		G.GlassSheenGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, math.clamp(0.78 - spec * 0.30, 0.25, 1)),
			NumberSequenceKeypoint.new(0.5, math.clamp(0.42 - spec * 0.28, 0.08, 0.9)),
			NumberSequenceKeypoint.new(0.55, math.clamp(0.78 - spec * 0.30, 0.25, 1)),
			NumberSequenceKeypoint.new(1, 1),
		})

		G.GlassNoise.ImageTransparency = math.clamp(0.985 - noise * 0.16, 0.78, 0.99)
		local tile = math.floor(96 + (1 - noise) * 96)
		G.GlassNoise.TileSize = UDim2.new(0, tile, 0, tile)

		G.GlassStroke.Color = mix(Color3.fromRGB(255, 255, 255), c, 0.25)
		G.GlassStroke.Transparency = math.clamp(0.88 - border * 0.55, 0.18, 0.92)
		G.GlassInnerStroke.Color = Color3.fromRGB(255, 255, 255)
		G.GlassInnerStroke.Transparency = math.clamp(0.92 - border * 0.45 - spec * 0.10, 0.35, 0.96)

		G.GlassBottomShade.BackgroundTransparency = math.clamp(0.96 - strength * 0.14, 0.72, 0.98)

		-- match corners
		local r = math.max((Config.CornerRadius or 14) - 1, 0)
		local cc = G.GlassInner:FindFirstChildOfClass("UICorner")
		if cc then cc.CornerRadius = UDim.new(0, r) end
		for _, obj in ipairs({G.Glass, G.GlassTint, G.GlassNoise}) do
			local ccn = obj:FindFirstChildOfClass("UICorner")
			if ccn then ccn.CornerRadius = UDim.new(0, Config.CornerRadius or 14) end
		end

		-- make main stroke feel like glass edge
		windowStroke.Color = mix(Color3.fromRGB(220, 235, 255), c, 0.30)
		windowStroke.Transparency = math.clamp(0.65 - border * 0.35, 0.08, 0.8)
	end

	-- subtle liquid motion
	task.spawn(function()
		local t = 0
		while G.Glass and G.Glass.Parent do
			t += task.wait(0.03)
			if Config.LiquidGlass and G.Window.Visible then
				local refr = math.clamp(tonumber(Config.LiquidGlassRefraction) or 0.24, 0, 1)
				local spec = math.clamp(tonumber(Config.LiquidGlassSpecular) or 0.42, 0, 1)
				local ox = math.sin(t * 0.35) * (8 + refr * 18)
				local oy = math.cos(t * 0.27) * (6 + refr * 14)
				G.GlassBlobA.Position = UDim2.new(0, -60 + ox, 0, -40 + oy)
				G.GlassBlobB.Position = UDim2.new(1, -360 - ox * 0.8, 0.35, oy * 0.5)
				G.GlassBlobC.Position = UDim2.new(0.35, ox * 0.5, 1, -160 - oy * 0.7)
				G.GlassBlobA.Rotation = math.sin(t * 0.18) * (2 + refr * 8)
				G.GlassBlobB.Rotation = math.cos(t * 0.16) * (3 + refr * 10)

				local sheenX = -260 + ((t * (18 + spec * 28)) % (G.Window.AbsoluteSize.X + 520))
				G.GlassSheen.Position = UDim2.new(0, sheenX, -0.3, 0)
				G.GlassSheen.Rotation = 18 + math.sin(t * 0.2) * 2

				-- gentle tint drift
				G.GlassTintGrad.Rotation = 110 + math.sin(t * 0.12) * 8
			end
		end
	end)

	local aurora = {}
	local auroraCfg = {
		{x = -120, y = -140, r = 12, img = "rbxassetid://6014261993", tr = 0.88},
		{x = 520, y = 240, r = -18, img = "rbxassetid://6014261993", tr = 0.93},
		{x = 200, y = -60, r = 8, img = "rbxassetid://6197068909", tr = 0.9},
	}
	for i, c in ipairs(auroraCfg) do
		local glow = mk("ImageLabel", {
			Name = "Aurora" .. i,
			Size = UDim2.new(0, 420, 0, 420),
			Position = UDim2.new(0, c.x, 0, c.y),
			BackgroundTransparency = 1,
			Image = c.img,
			ImageColor3 = accentColor(),
			ImageTransparency = c.tr,
			ZIndex = 2,
			Rotation = c.r,
		}, Window)
		table.insert(aurora, glow)
	end
	-- Жива автора: повільно плаває та обертається
	task.spawn(function()
		local t = 0
		while Window.Parent do
			t += task.wait(0.03)
			for i, glow in ipairs(aurora) do
				local b = auroraCfg[i]
				if b then
					glow.Rotation = b.r + math.sin(t * 0.35 + i * 1.7) * 9
					glow.Position = UDim2.new(
						0, b.x + math.sin(t * 0.22 + i * 2.1) * 26,
						0, b.y + math.cos(t * 0.17 + i * 1.3) * 20
					)
				end
			end
		end
	end)
	vignetteImg = mk("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = "rbxassetid://5554236805",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 4,
	}, Window)
	local Header = mk("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, HEADER_H),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, Window)
	mk("Frame", {
		Size = UDim2.new(1, -28, 0, 1),
		Position = UDim2.new(0, 14, 1, -1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.92,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, Header)
	local hdrLine = Header:FindFirstChildWhichIsA("Frame")
	if hdrLine then
		mk("UIGradient", {
			Rotation = 0,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0.2),
				NumberSequenceKeypoint.new(0.75, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, hdrLine)
	end
	local logoBox = mk("Frame", {
		Size = UDim2.new(0, 34, 0, 34),
		Position = UDim2.new(0, 20, 0.5, -17),
		BackgroundColor3 = accentColor(),
		BorderSizePixel = 0,
		Rotation = 45,
		ZIndex = 12,
	}, Header)
	corner(logoBox, 9)
	logoStroke = stroke(logoBox, Color3.fromRGB(255, 255, 255), 1.2, 0.65)
	logoGradient = mk("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, accentDark(0.6)),
		}),
	}, logoBox)
	-- Мерехтіння логотипа: градієнт повільно обертається
	task.spawn(function()
		while Window.Parent do
			local grad = logoBox:FindFirstChildOfClass("UIGradient")
			if grad then
				for r = 90, 450, 6 do
					if not Window.Parent then break end
					grad.Rotation = r
					task.wait(0.05)
				end
			else
				task.wait(1)
			end
		end
	end)
	mk("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		Rotation = -45,
		BackgroundTransparency = 1,
		Text = "S",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
		ZIndex = 13,
	}, logoBox)
	__fillBrand = mk("TextLabel", {
		Size = UDim2.new(0, 120, 0, 20),
		Position = UDim2.new(0, 64, 0.5, -20),
		BackgroundTransparency = 1,
		Text = "FILL",
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamBlack,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
	}, Header)
	__fillVersion = mk("TextLabel", {
		Size = UDim2.new(0, 120, 0, 14),
		Position = UDim2.new(0, 64, 0.5, 1),
		BackgroundTransparency = 1,
		Text = "v1.0 • FILL",
		TextColor3 = Theme.Muted,
		Font = Enum.Font.GothamMedium,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
	}, Header)
	function windowButton(glyph, xOffset, hoverColor)
		local btn = mk("TextButton", {
			Size = UDim2.new(0, 30, 0, 30),
			Position = UDim2.new(1, xOffset, 0.5, -15),
			BackgroundColor3 = Color3.fromRGB(44, 47, 62),
			BackgroundTransparency = 1,
			Text = glyph,
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			AutoButtonColor = false,
			ZIndex = 14,
		}, Header)
		corner(btn, 15)
		stroke(btn, Theme.Line, 1, 0.6)
		Fill_ON(btn.MouseEnter):Connect(function()
			playSound("Hover", 1.6, 0.35)
			tw(btn, 0.14, {BackgroundTransparency = 0.1, TextColor3 = hoverColor or Theme.Text})
		end)
		Fill_ON(btn.MouseLeave):Connect(function()
			tw(btn, 0.14, {BackgroundTransparency = 1, TextColor3 = Theme.Muted})
		end)
		return btn
	end
	local CloseBtn = windowButton("✕", -44, Theme.Red)
	local MinBtn = windowButton("—", -80, Theme.Text)
	local searchBox = mk("Frame", {
		Name = "Search",
		Size = UDim2.new(0, 250, 0, 34),
		Position = UDim2.new(1, -372, 0.5, -17),
		BackgroundColor3 = Color3.fromRGB(16, 17, 25),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, Header)
	corner(searchBox, 10)
	local searchStroke = stroke(searchBox, Theme.Line, 1, 0.5)
	G.SearchStroke = searchStroke
	mk("TextLabel", {
		Size = UDim2.new(0, 24, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = "⌕",
		TextColor3 = Theme.Muted,
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		ZIndex = 14,
	}, searchBox)
	local searchInput = mk("TextBox", {
		Size = UDim2.new(1, -44, 1, 0),
		Position = UDim2.new(0, 34, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = L("Search"),
		PlaceholderColor3 = Theme.Dim,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 14,
	}, searchBox)
	G.SearchInput = searchInput
	local Sidebar = mk("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 0, 0, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 6,
	}, Window)
	corner(Sidebar, 16)
	stroke(Sidebar, Theme.Line, 1, 0.65)
	G.Sidebar = Sidebar
	local navHolder = mk("ScrollingFrame", {
		Name = "NavScroll",
		Size = UDim2.new(1, -12, 1, -64),
		Position = UDim2.new(0, 6, 0, 6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = accentColor(),
		ScrollBarImageTransparency = 0.35,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	}, Sidebar)
	G.NavScroll = navHolder
	listLayout(navHolder, 3)
	padding(navHolder, 0, 7, 2, 0)
	onAccent(function(c)
		navHolder.ScrollBarImageColor3 = c
	end)
	local sidebarFooter = mk("Frame", {
		Size = UDim2.new(1, -16, 0, 44),
		Position = UDim2.new(0, 8, 1, -50),
		BackgroundTransparency = 1,
		ZIndex = 7,
	}, Sidebar)
	__fillHint = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = "R-SHIFT / F1  •  CTRL + F",
		TextColor3 = Theme.Dim,
		Font = Enum.Font.GothamMedium,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 8,
	}, sidebarFooter)
	local langRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.new(0, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, sidebarFooter)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4),
	}, langRow)
	local langButtons = {}
	for _, code in ipairs({"UA", "EN", "RU"}) do
		local b = mk("TextButton", {
			Size = UDim2.new(0, 34, 1, 0),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 1,
			Text = code,
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			AutoButtonColor = false,
			ZIndex = 9,
		}, langRow)
		corner(b, 6)
		Fill_ON(b.MouseButton1Click):Connect(function()
			Config.Language = code
			playSound("TabSwitch", 1.3, 0.5)
			fireLanguage()
			saveConfig()
		end)
		langButtons[code] = b
	end
	function refreshLangButtons()
		for code, btn in next, langButtons do
			if Config.Language == code then
				btn.BackgroundTransparency = 0.75
				btn.TextColor3 = accentColor()
			else
				btn.BackgroundTransparency = 1
				btn.TextColor3 = Theme.Dim
			end
		end
	end
	onLanguage(refreshLangButtons)
	onAccent(refreshLangButtons)
	refreshLangButtons()
	local Content = mk("Frame", {
		Name = "Content",
		Size = UDim2.new(0, CONTENT_W, 1, -CONTENT_Y - 14),
		Position = UDim2.new(0, CONTENT_X, 0, CONTENT_Y),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 6,
	}, Window)
	local pageTitle = mk("TextLabel", {
		Size = UDim2.new(0, 300, 0, 24),
		Position = UDim2.new(0, 2, 0, -32),
		BackgroundTransparency = 1,
		Text = "Combat",
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamBlack,
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
	}, Content)
	local pageSub = mk("TextLabel", {
		Size = UDim2.new(0, 420, 0, 16),
		Position = UDim2.new(0, 3, 0, -8),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = Theme.Muted,
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
	}, Content)
	local pageBadge = mk("TextLabel", {
		Size = UDim2.new(0, 92, 0, 22),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, -30),
		BackgroundColor3 = accentColor(),
		BackgroundTransparency = 0.88,
		Text = "0 ON",
		TextColor3 = accentColor(),
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		ZIndex = 7,
	}, Content)
	corner(pageBadge, 8)
	stroke(pageBadge, accentColor(), 1, 0.6)
	G.PageBadge = pageBadge
	local NavItems = {
		{page = "Combat", icon = ""},
		{page = "Movement", icon = ""},
		{page = "Visuals", icon = ""},
		{page = "Cosmetics", icon = ""},
		{page = "Misc", icon = ""},
		{page = "Optimization", icon = ""},
		{page = "Stats", icon = ""},
		{page = "Music", icon = ""},
		{page = "Configs", icon = ""},
		{page = "Video", icon = ""},
		{page = "Agent", icon = ""},
		{page = "Individuality", icon = ""},
		{page = "Settings", icon = ""},
	}
	local Pages = {}
	local NavButtons = {}
	local ActivePage = nil
	function isPageForMode(_page)
		return true
	end
	function applyModeToNav() end

	local PageDescriptions = {
		Combat = {"CombatDesc", "Aim, aura and hitbox tools"},
		Movement = {"MovementDesc", "Flight, speed and physics"},
		Visuals = {"VisualsDesc", "ESP, lighting and world effects"},
		Cosmetics = {"CosmeticsDesc", "Wings, flight and markers"},
		Misc = {"MiscDesc", "Utilities and screenshots"},
		Optimization = {"OptimizationDesc", "Texture compression, distant culling and FPS"},
		Stats = {"StatsDesc", "Live FPS, ping, HP and players"},
		Music = {"MusicDesc", "Boombox and saved tracks"},
		Video = {"VideoDesc", "Cinema mode and camera"},
		Agent = {"AgentDesc", "Assistant HUD and greetings"},
		Individuality = {"IndividualityDesc", "Custom nick and name tag"},
		Configs = {"ConfigsDesc", "Save and load your setups"},
		Settings = {"SettingsDesc", "Interface, sounds and environment"},
	}
	local primaryOrder = {
		Combat = 1, Movement = 2, Visuals = 3, Cosmetics = 4, Misc = 5, Configs = 6, Settings = 7,
	}
	local secondaryOrder = {
		Optimization = 1, Stats = 2, Music = 3, Video = 4, Agent = 5, Individuality = 6,
	}
	function createPage(name, _useGrid)
		local pIdx = primaryOrder[name]
		local sIdx = secondaryOrder[name]
		local startX, startY, startOpen
		if pIdx then
			startX = 24 + (pIdx - 1) * (PANEL_W + 8)
			startY = 48
			startOpen = true
		else
			local idx = sIdx or 1
			startX = 24 + (idx - 1) * (PANEL_W + 8)
			startY = 490
			startOpen = false
		end

		local DEFAULT_PANEL_H = 260
		local panel = mk("Frame", {
			Name = name .. "Panel",
			Size = UDim2.new(0, PANEL_W, 0, startOpen and (PANEL_HEADER_H + DEFAULT_PANEL_H) or PANEL_HEADER_H),
			Position = UDim2.new(0, startX, 0, startY),
			BackgroundColor3 = Color3.fromRGB(15, 18, 20),
			BackgroundTransparency = 0.22,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Visible = true,
			Active = true,
			ZIndex = 10,
		}, Window)
		corner(panel, 6)
		stroke(panel, Color3.fromRGB(255, 255, 255), 1, 0.92)

		-- Soft drop shadow behind each floating column
		mk("ImageLabel", {
			Name = "Shadow",
			Size = UDim2.new(1, 22, 1, 22),
			Position = UDim2.new(0, -11, 0, -9),
			BackgroundTransparency = 1,
			Image = "rbxassetid://1316045217",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.55,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(10, 10, 118, 118),
			ZIndex = 9,
		}, panel)

		-- Panel Header (24px, draggable, collapsible on right-click)
		local pHeader = mk("Frame", {
			Name = "Header",
			Size = UDim2.new(1, 0, 0, PANEL_HEADER_H),
			BackgroundColor3 = Color3.fromRGB(15, 18, 20),
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 12,
		}, panel)
		corner(pHeader, 6)
		local pAccentLine = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 1.5),
			Position = UDim2.new(0, 0, 1, -1.5),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			ZIndex = 13,
		}, pHeader)
		onAccent(function(c) pAccentLine.BackgroundColor3 = c end)

		local iconHolder = drawVectorIcon(pHeader, name, 11)
		iconHolder.Position = UDim2.new(0, 7, 0.5, -5)

		local pTitle = mk("TextLabel", {
			Size = UDim2.new(1, -26, 1, 0),
			Position = UDim2.new(0, 23, 0, 0),
			BackgroundTransparency = 1,
			Text = L(name),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0.6,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 13,
		}, pHeader)
		onLanguage(function() pTitle.Text = L(name) end)

		local savedH = PANEL_HEADER_H + DEFAULT_PANEL_H
		-- Draggable header & right-click collapse
		local dragging, dragStart, startPos = false, nil, nil
		Fill_ON(pHeader.InputBegan):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				dragStart = input.Position
				startPos = panel.Position
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				local body = panel:FindFirstChild(name .. "Page")
				if body then
					local open = not body.Visible
					body.Visible = open
					if open then
						panel.Size = UDim2.new(0, panel.AbsoluteSize.X, 0, savedH)
					else
						savedH = math.max(panel.AbsoluteSize.Y, PANEL_HEADER_H + 80)
						panel.Size = UDim2.new(0, panel.AbsoluteSize.X, 0, PANEL_HEADER_H)
					end
				end
			end
		end)
		Fill_ON(UserInputService.InputChanged):Connect(function(input)
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement and dragStart then
				local delta = input.Position - dragStart
				panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
		Fill_ON(UserInputService.InputEnded):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end)

		local page = mk("ScrollingFrame", {
			Name = name .. "Page",
			Size = UDim2.new(1, 0, 1, -PANEL_HEADER_H),
			Position = UDim2.new(0, 0, 0, PANEL_HEADER_H),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = accentColor(),
			ScrollBarImageTransparency = 0.35,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = startOpen,
			ClipsDescendants = true,
			ZIndex = 11,
		}, panel)
		listLayout(page, 2)
		padding(page, 3, 3, 4, 3)

		-- Resize handle (bottom-right corner)
		local resizeHandle = mk("Frame", {
			Name = "ResizeHandle",
			Size = UDim2.new(0, 18, 0, 18),
			Position = UDim2.new(1, -18, 1, -18),
			BackgroundTransparency = 1,
			Active = true,
			Visible = startOpen,
			ZIndex = 30,
		}, panel)
		local rhLine = mk("Frame", {
			Size = UDim2.new(0, 8, 0, 2),
			Position = UDim2.new(0.5, 1, 0.5, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = -45,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = 31,
		}, resizeHandle)
		corner(rhLine, 1)
		local resizing, resStart, resSize = false, nil, nil
		Fill_ON(resizeHandle.InputBegan):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				resizing = true
				resStart = Vector2.new(input.Position.X, input.Position.Y)
				local sc = math.max(windowScale.Scale or 1, 0.2)
				resSize = Vector2.new(panel.AbsoluteSize.X / sc, panel.AbsoluteSize.Y / sc)
			end
		end)
		Fill_ON(UserInputService.InputChanged):Connect(function(input)
			if resizing and input.UserInputType == Enum.UserInputType.MouseMovement and resStart then
				local sc = math.max(windowScale.Scale or 1, 0.2)
				local dx = (input.Position.X - resStart.X) / sc
				local dy = (input.Position.Y - resStart.Y) / sc
				local nw = math.clamp(resSize.X + dx, 110, 360)
				local nh = math.clamp(resSize.Y + dy, PANEL_HEADER_H + 80, 560)
				savedH = nh
				panel.Size = UDim2.new(0, nw, 0, nh)
			end
		end)
		Fill_ON(UserInputService.InputEnded):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				resizing = false
			end
		end)
		Pages[name] = page
		return page
	end
	function setNavState(name)
		for pname, btn in next, NavButtons do
			local active = (pname == name)
			local fill = btn:FindFirstChild("Fill")
			local indicator = btn:FindFirstChild("Indicator")
			local label = btn:FindFirstChild("Label")
			local icon = btn:FindFirstChild("Icon")
			if fill then
				tw(fill, 0.18, {BackgroundTransparency = active and 0.78 or 1})
			end
			local bs = btn:FindFirstChildOfClass("UIStroke")
			if bs then
				bs.Color = accentColor()
				tw(bs, 0.18, {Transparency = active and 0.35 or 1})
			end
			if indicator then
				indicator.BackgroundColor3 = accentColor()
				tw(indicator, 0.18, {Size = active and UDim2.new(0, 4, 0, 22) or UDim2.new(0, 3, 0, 0)})
				local glow = indicator:FindFirstChild("Glow")
				if glow then
					tw(glow, 0.18, {BackgroundTransparency = active and 0.5 or 1})
				end
			end
			if label then
				label.TextColor3 = active and Theme.Text or Theme.Muted
			end
			if icon then
				icon.TextColor3 = active and accentColor() or Theme.Dim
			end
		end
		-- auto-scroll the sidebar so the selected tab is always visible
		local activeBtn = NavButtons[name]
		if activeBtn and navHolder and navHolder:IsA("ScrollingFrame") then
			local scale = (windowScale and windowScale.Scale) or 1
			local viewH = navHolder.AbsoluteWindowSize.Y
			local cur = navHolder.CanvasPosition.Y
			local top = (activeBtn.AbsolutePosition.Y - navHolder.AbsolutePosition.Y) / scale + cur
			local bottom = top + activeBtn.AbsoluteSize.Y / scale
			if viewH > 0 then
				if top < cur then
					tw(navHolder, 0.18, {CanvasPosition = Vector2.new(0, math.max(0, top))}, Enum.EasingStyle.Quad)
				elseif bottom > cur + viewH then
					tw(navHolder, 0.18, {CanvasPosition = Vector2.new(0, bottom - viewH)}, Enum.EasingStyle.Quad)
				end
			end
		end
	end
	function updateBadge()
		local count = 0
		for _, v in next, States do
			if v == true then count = count + 1 end
		end
		pageBadge.Text = tostring(count) .. " ON"
		pageBadge.TextColor3 = accentColor()
		local st = pageBadge:FindFirstChildOfClass("UIStroke")
		if st then st.Color = accentColor() end
		pageBadge.BackgroundColor3 = accentColor()
	end
	local DetachedWindows = {}
	function showPage(name)
		if not Pages[name] then return end
		if G.isPageAllowed and not G.isPageAllowed(name) then
			if G.toastLicenseLocked then pcall(G.toastLicenseLocked) end
			return
		end
		if G.activePopup then pcall(G.activePopup) end
		if hideConfigPreview then pcall(hideConfigPreview) end
			if closeScreenshotPreview then pcall(closeScreenshotPreview) end
		if hideSearch then pcall(hideSearch) end
		local targetPage = Pages[name]
		if targetPage and targetPage.Parent ~= Content then
			local win = DetachedWindows[name]
			if win then
				for _, w in next, DetachedWindows do
					if w ~= win then w.ZIndex = 200 end
				end
				win.ZIndex = 300
				playSound("TabSwitch", 1.15, 0.4)
			end
			return
		end
		for pname, page in next, Pages do
			if page.Parent == Content then
				page.Visible = (pname == name)
			end
		end
		ActivePage = name
		setNavState(name)
		pageTitle.Text = L(name)
		local desc = PageDescriptions[name]
		pageSub.Text = desc and L(desc[1]) or ""
		updateBadge()
		local page = Pages[name]
		page.Position = UDim2.new(0, 8, 0, 0)
		tw(page, 0.22, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quad)
	end
	function detachPage(name, pos)
		local page = Pages[name]
		if not page or DetachedWindows[name] then return end
		if G.isPageAllowed and not G.isPageAllowed(name) then
			if G.toastLicenseLocked then pcall(G.toastLicenseLocked) end
			return
		end
		local win = mk("Frame", {
			Name = "Fill_Detach_" .. name,
			Size = UDim2.new(0, 430, 0, 330),
			Position = UDim2.new(0, math.clamp(pos.X - 215, 4, math.max(4, getCamera().ViewportSize.X - 434)), 0, math.clamp(pos.Y - 16, 4, math.max(4, getCamera().ViewportSize.Y - 334))),
			BackgroundColor3 = bgColor(),
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = true,
			ZIndex = 200,
		}, G.ScreenGui)
		corner(win, 12)
		stroke(win, accentColor(), 1.4, 0.35)
		local bar = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Color3.fromRGB(20, 21, 30),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 201,
		}, win)
		corner(bar, 12)
		mk("TextLabel", {
			Size = UDim2.new(1, -60, 0, 34),
			Position = UDim2.new(0, 14, 0, 0),
			BackgroundTransparency = 1,
			Text = L(name),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 202,
		}, bar)
		local closeBtn = mk("TextButton", {
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(1, -30, 0, 4),
			BackgroundColor3 = Color3.fromRGB(46, 49, 66),
			Text = "✕",
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			AutoButtonColor = false,
			ZIndex = 202,
		}, bar)
		corner(closeBtn, 8)
		local body = mk("Frame", {
			Size = UDim2.new(1, 0, 1, -34),
			Position = UDim2.new(0, 0, 0, 34),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 200,
		}, win)
		page.Parent = body
		page.Size = UDim2.new(1, 0, 1, 0)
		page.Visible = true
		local barDragging = false
		local barDragStart, barStartPos
		Fill_ON(bar.InputBegan):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				barDragging = true
				barDragStart = input.Position
				barStartPos = win.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if barDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - barDragStart
				win.Position = UDim2.new(
					barStartPos.X.Scale, barStartPos.X.Offset + delta.X,
					barStartPos.Y.Scale, barStartPos.Y.Offset + delta.Y
				)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				barDragging = false
			end
		end)
		Fill_ON(closeBtn.MouseButton1Click):Connect(function()
			reattachPage(name)
		end)
		DetachedWindows[name] = win
		playSound("Open", 1, 0.5)
		if ActivePage == name then
			for _, it in ipairs(NavItems) do
				if not DetachedWindows[it.page] and Pages[it.page] then
					showPage(it.page)
					break
				end
			end
		end
	end
	function reattachPage(name)
		local win = DetachedWindows[name]
		local page = Pages[name]
		if page then
			page.Parent = Content
			page.Size = UDim2.new(1, 0, 1, 0)
			page.Visible = (ActivePage == name)
		end
		if win then win:Destroy() end
		DetachedWindows[name] = nil
		playSound("Close", 1, 0.5)
	end
	function createNavButton(item, order)
		local btn = mk("TextButton", {
			Name = item.page,
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = order,
			ZIndex = 8,
		}, navHolder)
		corner(btn, 10)
		local btnStroke = stroke(btn, accentColor(), 1, 1)
		local fill = mk("Frame", {
			Name = "Fill",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, btn)
		corner(fill, 10)
		mk("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 143, 165)),
			}),
		}, fill)
		local indicator = mk("Frame", {
			Name = "Indicator",
			Size = UDim2.new(0, 3, 0, 0),
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = accentColor(),
			BorderSizePixel = 0,
			ZIndex = 10,
		}, btn)
		corner(indicator, 2)
		local glow = mk("Frame", {
			Name = "Glow",
			Size = UDim2.new(0, 10, 1, 6),
			Position = UDim2.new(0, -3, 0.5, -3),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 9,
		}, indicator)
		corner(glow, 5)
		local icon = mk("TextLabel", {
			Name = "Icon",
			Size = UDim2.new(0, 26, 1, 0),
			Position = UDim2.new(0, 14, 0, 0),
			BackgroundTransparency = 1,
			Text = item.icon,
			TextColor3 = Theme.Dim,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			ZIndex = 9,
		}, btn)
		local label = mk("TextLabel", {
			Name = "Label",
			Size = UDim2.new(1, -46, 1, 0),
			Position = UDim2.new(0, 42, 0, 0),
			BackgroundTransparency = 1,
			Text = L(item.page),
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
		}, btn)
		Fill_ON(btn.MouseEnter):Connect(function()
			if ActivePage ~= item.page then
				playSound("Hover", 1.7, 0.25)
				tw(fill, 0.14, {BackgroundTransparency = 0.93})
			end
		end)
		Fill_ON(btn.MouseLeave):Connect(function()
			if ActivePage ~= item.page then
				tw(fill, 0.14, {BackgroundTransparency = 1})
			end
		end)
		local dragMoved = false
		local draggingNav = false
		local navDragStart = nil
		Fill_ON(btn.InputBegan):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				draggingNav = true
				dragMoved = false
				navDragStart = input.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if draggingNav and input.UserInputType == Enum.UserInputType.MouseMovement and navDragStart then
				if (input.Position - navDragStart).Magnitude > 14 then
					dragMoved = true
				end
			end
		end)
		Fill_ON(btn.InputEnded):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and draggingNav then
				draggingNav = false
				if dragMoved then
					local pos = input.Position
					local wpos = Window.AbsolutePosition
					local wsize = Window.AbsoluteSize
					if pos.X < wpos.X or pos.X > wpos.X + wsize.X or pos.Y < wpos.Y or pos.Y > wpos.Y + wsize.Y then
						detachPage(item.page, pos)
					end
				end
			end
		end)
		Fill_ON(btn.MouseButton1Click):Connect(function()
			if dragMoved then return end
			if ActivePage == item.page then return end
			playSound("TabSwitch", 1.15, 0.4)
			showPage(item.page)
		end)
		onLanguage(function() label.Text = L(item.page) end)
		onAccent(function()
			fill.BackgroundColor3 = accentColor()
			indicator.BackgroundColor3 = accentColor()
		end)
		NavButtons[item.page] = btn
		return btn
	end
	for i, item in ipairs(NavItems) do
		createNavButton(item, i)
		createPage(item.page, item.page == "Combat" or item.page == "Movement" or item.page == "Visuals" or item.page == "Misc" or item.page == "Optimization" or item.page == "Stats")
	end
	for pname, btn in next, NavButtons do
		if G.isPageAllowed then btn.Visible = G.isPageAllowed(pname) end
	end
	function newCard(parent, titleKey, _icon, order)
		local card = mk("Frame", {
			Name = "Card_" .. titleKey,
			Size = UDim2.new(1, 0, 0, MODULE_H),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = order or 0,
			ZIndex = 12,
		}, parent)
		local rowBtn = mk("TextButton", {
			Name = "RowBtn",
			Size = UDim2.new(1, 0, 0, MODULE_H),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 13,
		}, card)
		corner(rowBtn, 4)

		-- Subtle vertical emerald glow bar on the left when enabled
		local glowBar = mk("Frame", {
			Name = "GlowBar",
			Size = UDim2.new(0, 2, 0, MODULE_H - 4),
			Position = UDim2.new(0, 1, 0, 2),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 14,
		}, rowBtn)
		corner(glowBar, 2)

		local title = mk("TextLabel", {
			Size = UDim2.new(1, -22, 1, 0),
			Position = UDim2.new(0, 7, 0, 0),
			BackgroundTransparency = 1,
			Text = L(titleKey),
			TextColor3 = Color3.fromRGB(220, 224, 230),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0.65,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 14,
		}, rowBtn)

		local dots = mk("TextLabel", {
			Name = "Dots",
			Size = UDim2.new(0, 14, 1, 0),
			Position = UDim2.new(1, -15, 0, 0),
			BackgroundTransparency = 1,
			Text = "...",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0.45,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			Visible = false,
			ZIndex = 14,
		}, rowBtn)

		-- Hidden status label for compatibility with existing callers
		local status = mk("TextLabel", {
			Size = UDim2.new(0, 0, 0, 0),
			Visible = false,
			BackgroundTransparency = 1,
			Text = L("Off"),
		}, card)

		-- Accordion settings container
		local acc = mk("Frame", {
			Name = "Accordion",
			Size = UDim2.new(1, 0, 0, 0),
			Position = UDim2.new(0, 0, 0, MODULE_H),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(10, 12, 14),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Visible = false,
			ClipsDescendants = true,
			ZIndex = 12,
		}, card)
		corner(acc, 4)
		listLayout(acc, 2)
		padding(acc, 3, 3, 4, 3)

		onLanguage(function()
			title.Text = L(titleKey)
			if status:GetAttribute("On") then status.Text = L("On") else status.Text = L("Off") end
		end)
		onAccent(function(c)
			rowBtn.BackgroundColor3 = c
			glowBar.BackgroundColor3 = c
		end)

		Fill_ON(rowBtn.MouseEnter):Connect(function()
			if not status:GetAttribute("On") then
				tw(rowBtn, 0.12, {BackgroundTransparency = 0.92})
			end
			if G.SetHoverDesc then
				G.SetHoverDesc(L(titleKey .. "Desc") ~= (titleKey .. "Desc") and L(titleKey .. "Desc") or L(titleKey))
			end
		end)
		Fill_ON(rowBtn.MouseLeave):Connect(function()
			if not status:GetAttribute("On") then
				tw(rowBtn, 0.12, {BackgroundTransparency = 1})
			end
			if G.ClearHoverDesc then G.ClearHoverDesc() end
		end)
		Fill_ON(rowBtn.MouseButton2Click):Connect(function()
			if #acc:GetChildren() > 2 then
				acc.Visible = not acc.Visible
				playSound("Click", 1.1, 0.25)
			end
		end)

		return {
			Card = card,
			Stroke = stroke(rowBtn, Color3.fromRGB(255, 255, 255), 1, 1),
			Status = status,
			Click = rowBtn,
			Title = title,
			Glyph = glowBar,
			Accordion = acc,
			Dots = dots,
			SetVisualOn = function(on)
				status:SetAttribute("On", on)
				status.Text = on and L("On") or L("Off")
				tw(rowBtn, 0.16, {BackgroundTransparency = on and 0.82 or 1})
				tw(glowBar, 0.16, {BackgroundTransparency = on and 0 or 1})
				tw(title, 0.16, {TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(220, 224, 230)})
			end,
		}
	end
	function flashCard(card)
		local st = card:FindFirstChildOfClass("UIStroke")
		if not st then return end
		task.spawn(function()
			for _ = 1, 2 do
				tw(st, 0.16, {Transparency = 0, Thickness = 2, Color = accentColor()})
				task.wait(0.18)
				tw(st, 0.16, {Transparency = 0.6, Thickness = 1, Color = Theme.Line})
				task.wait(0.16)
			end
		end)
	end
	function buildPopup(anchor, items, onPick, current)
		if G.activePopup then
			G.activePopup()
			G.activePopup = nil
		end
		local viewport = getCamera().ViewportSize
		local rowH = 28
		local visible = math.min(#items, 8)
		local height = visible * rowH + 12
		local ap = anchor.AbsolutePosition
		local as = anchor.AbsoluteSize
		local px = math.clamp(ap.X, 6, math.max(viewport.X - 220, 6))
		local py = ap.Y + as.Y + 6
		if py + height > viewport.Y - 8 then py = math.max(ap.Y - height - 6, 8) end
		local guard = mk("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 940,
		}, G.ScreenGui)
		local popup = mk("Frame", {
			Size = UDim2.new(0, 210, 0, height),
			Position = UDim2.new(0, px, 0, py),
			BackgroundColor3 = Color3.fromRGB(16, 17, 24),
			BackgroundTransparency = 0.02,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			ZIndex = 950,
		}, G.ScreenGui)
		corner(popup, 10)
		local pst = stroke(popup, accentColor(), 1.2, 0.35)
		local scroll = mk("ScrollingFrame", {
			Size = UDim2.new(1, -8, 1, -8),
			Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = accentColor(),
			CanvasSize = UDim2.new(0, 0, 0, #items * rowH),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ZIndex = 951,
		}, popup)
		listLayout(scroll, 0)
		local function close()
			guard:Destroy()
			popup:Destroy()
			G.activePopup = nil
		end
		G.activePopup = close
		Fill_ON(guard.MouseButton1Click):Connect(close)
		for i, item in ipairs(items) do
			local label = tostring(item)
			local active = (tostring(current) == label)
			local b = mk("TextButton", {
				Size = UDim2.new(1, -4, 0, rowH - 2),
				Position = UDim2.new(0, 2, 0, (i - 1) * rowH),
				BackgroundColor3 = accentColor(),
				BackgroundTransparency = active and 0.7 or 1,
				Text = label,
				TextColor3 = active and Color3.fromRGB(255, 255, 255) or Theme.Muted,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				AutoButtonColor = false,
				ZIndex = 952,
				LayoutOrder = i,
			}, scroll)
			corner(b, 6)
			Fill_ON(b.MouseEnter):Connect(function()
				if not active then
					b.BackgroundColor3 = Color3.fromRGB(46, 49, 66)
					b.BackgroundTransparency = 0.15
					b.TextColor3 = Theme.Text
				end
			end)
			Fill_ON(b.MouseLeave):Connect(function()
				if not active then
					b.BackgroundColor3 = accentColor()
					b.BackgroundTransparency = 1
					b.TextColor3 = Theme.Muted
				end
			end)
			Fill_ON(b.MouseButton1Click):Connect(function()
				close()
				if onPick then pcall(onPick, item) end
			end)
		end
		onAccent(function(c)
			if popup.Parent then pst.Color = c end
		end)
		return close
	end
	function buildFeatureSettings(anchor, cfg, getOn, toggleOn)
		if G.activePopup then pcall(G.activePopup) end
		G.FeatureBinds = G.FeatureBinds or {}
		local viewport = getCamera().ViewportSize
		local width, height = 240, 184
		local ap = anchor.AbsolutePosition
		local px = math.clamp(ap.X + 20, 6, math.max(viewport.X - width - 6, 6))
		local py = math.clamp(ap.Y + 20, 6, math.max(viewport.Y - height - 6, 6))
		local guard = mk("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 960,
		}, G.ScreenGui)
		local panel = mk("Frame", {
			Size = UDim2.new(0, width, 0, height),
			Position = UDim2.new(0, px, 0, py),
			BackgroundColor3 = Color3.fromRGB(16, 17, 24),
			BackgroundTransparency = 0.02,
			BorderSizePixel = 0,
			ZIndex = 961,
		}, G.ScreenGui)
		corner(panel, 12)
		local pst = stroke(panel, accentColor(), 1.2, 0.35)
		mk("TextLabel", {
			Size = UDim2.new(1, -20, 0, 28),
			Position = UDim2.new(0, 10, 0, 8),
			BackgroundTransparency = 1,
			Text = L("FeatureSettings"),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 962,
		}, panel)
		local title = mk("TextLabel", {
			Size = UDim2.new(1, -20, 0, 18),
			Position = UDim2.new(0, 10, 0, 34),
			BackgroundTransparency = 1,
			Text = L(cfg.title),
			TextColor3 = accentColor(),
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 962,
		}, panel)
		local status = mk("TextLabel", {
			Size = UDim2.new(1, -20, 0, 22),
			Position = UDim2.new(0, 10, 0, 58),
			BackgroundTransparency = 1,
			Text = getOn and (getOn() and L("On") or L("Off")) or "",
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 962,
		}, panel)
		local bindBtn = mk("TextButton", {
			Size = UDim2.new(1, -20, 0, 36),
			Position = UDim2.new(0, 10, 0, 88),
			BackgroundColor3 = Color3.fromRGB(42, 45, 60),
			Text = "",
			AutoButtonColor = false,
			ZIndex = 962,
		}, panel)
		corner(bindBtn, 8)
		stroke(bindBtn, Theme.Line, 1, 0.5)
		local bindLabel = mk("TextLabel", {
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.new(0, 8, 0, 0),
			BackgroundTransparency = 1,
			Text = "",
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			ZIndex = 963,
		}, bindBtn)
		local function refreshBind()
			local codeName = G.FeatureBinds[cfg.id]
			bindLabel.Text = L("Keybind") .. ": " .. (codeName or L("NoneKey"))
		end
		refreshBind()
		local unbind = mk("TextButton", {
			Size = UDim2.new(1, -20, 0, 34),
			Position = UDim2.new(0, 10, 0, 132),
			BackgroundColor3 = Color3.fromRGB(48, 51, 68),
			Text = L("Unbind"),
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			AutoButtonColor = false,
			ZIndex = 962,
		}, panel)
		corner(unbind, 8)
		local close
		close = function()
			if guard.Parent then guard:Destroy() end
			if panel.Parent then panel:Destroy() end
			G.activePopup = nil
		end
		G.activePopup = close
		Fill_ON(guard.MouseButton1Click):Connect(close)
		Fill_ON(bindBtn.MouseButton1Click):Connect(function()
			bindLabel.Text = L("PressKey")
			G.FeatureBindCapture = cfg.id
		end)
		Fill_ON(unbind.MouseButton1Click):Connect(function()
			G.FeatureBinds[cfg.id] = nil
			if Config.FeatureBinds then Config.FeatureBinds[cfg.id] = nil end
			refreshBind()
			pcall(saveConfig)
			playSound("Click", 1.1, 0.4)
		end)
		onAccent(function(c)
			if panel.Parent then pst.Color = c end
			title.TextColor3 = c
		end)
		onLanguage(function()
			title.Text = L(cfg.title)
			refreshBind()
			unbind.Text = L("Unbind")
		end)
		return close
	end
	function ToggleCard(parent, cfg)
		local id = cfg.id
		local pageName = cfg.page
		local base = newCard(parent, cfg.title, cfg.icon, cfg.order)
		local card = base.Card
		local track = mk("Frame", {
			Size = UDim2.new(0, 42, 0, 20),
			Position = UDim2.new(1, -54, 1, -30),
			BackgroundColor3 = Color3.fromRGB(52, 55, 72),
			BorderSizePixel = 0,
			ZIndex = 10,
		}, card)
		corner(track, 10)
		local trackStroke = stroke(track, Color3.fromRGB(72, 76, 96), 1, 0.4)
		local knob = mk("Frame", {
			Size = UDim2.new(0, 16, 0, 16),
			Position = UDim2.new(0, 2, 0.5, -8),
			BackgroundColor3 = Color3.fromRGB(210, 213, 226),
			BorderSizePixel = 0,
			ZIndex = 11,
		}, track)
		corner(knob, 8)
		mk("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 199, 214)),
			}),
		}, knob)
		local gear = nil
		if cfg.options then
			gear = mk("TextButton", {
				Size = UDim2.new(0, 18, 0, 18),
				Position = UDim2.new(1, -28, 0, 10),
				BackgroundColor3 = Color3.fromRGB(46, 49, 66),
				BackgroundTransparency = 0,
				Text = "⚙",
				TextColor3 = accentColor(),
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				AutoButtonColor = false,
				ZIndex = 12,
			}, card)
			corner(gear, 6)
		end
		local heart = mk("TextButton", {
			Name = "PinHeart",
			Size = UDim2.new(0, 18, 0, 18),
			Position = gear and UDim2.new(1, -50, 0, 10) or UDim2.new(1, -28, 0, 10),
			BackgroundColor3 = Color3.fromRGB(46, 49, 66),
			BackgroundTransparency = 0,
			Text = "♥",
			TextColor3 = Theme.Dim,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			AutoButtonColor = false,
			ZIndex = 12,
		}, card)
		corner(heart, 6)
		local glowStroke = stroke(card, accentColor(), 2.5, 1)
		glowStroke.Name = "PinGlow"
		local pinToken = 0
		local pinned = false
		local function setPin(on, silent)
			pinned = on and true or false
			if pinned then
				Config.Pinned[id] = true
			else
				Config.Pinned[id] = nil
			end
			card.LayoutOrder = pinned and -100000 or (cfg.order or 0)
			pinToken += 1
			local myToken = pinToken
			if pinned then
				heart.TextColor3 = accentColor()
				heart.BackgroundColor3 = accentColor()
				heart.BackgroundTransparency = 0.82
				task.spawn(function()
					while pinToken == myToken and card.Parent do
						tw(glowStroke, 0.55, {Transparency = 0.15})
						task.wait(0.6)
						if pinToken ~= myToken then break end
						tw(glowStroke, 0.55, {Transparency = 0.75})
						task.wait(0.6)
					end
					if pinToken ~= myToken then glowStroke.Transparency = 1 end
				end)
			else
				heart.TextColor3 = Theme.Dim
				heart.BackgroundColor3 = Color3.fromRGB(46, 49, 66)
				heart.BackgroundTransparency = 0
				glowStroke.Transparency = 1
			end
			if not silent then
				playSound("Click", 1.4, 0.5)
				if pinned then
					toastSuccess(L(cfg.title), L("PinnedToTop"))
				else
					toastInfo(L(cfg.title), L("Unpinned"))
				end
				saveConfig()
			end
		end
		onAccent(function(c)
			glowStroke.Color = c
			if pinned then
				heart.TextColor3 = c
				heart.BackgroundColor3 = c
			end
		end)
		Fill_ON(heart.MouseButton1Click):Connect(function()
			setPin(not pinned)
		end)
		setPin(Config.Pinned[id] == true, true)
		local isOn = false
		local function refreshVisual()
			if isOn then
				tw(track, 0.18, {BackgroundColor3 = accentColor()})
				tw(trackStroke, 0.18, {Color = accentColor(), Transparency = 0.2})
				tw(knob, 0.2, {Position = UDim2.new(1, -18, 0.5, -8)}, Enum.EasingStyle.Back)
				base.Status.Text = L("On")
				base.Status.TextColor3 = accentColor()
				base.Status:SetAttribute("On", true)
				tw(base.Stroke, 0.18, {Color = accentColor(), Transparency = 0.45})
			else
				tw(track, 0.18, {BackgroundColor3 = Color3.fromRGB(52, 55, 72)})
				tw(trackStroke, 0.18, {Color = Color3.fromRGB(72, 76, 96), Transparency = 0.4})
				tw(knob, 0.2, {Position = UDim2.new(0, 2, 0.5, -8)}, Enum.EasingStyle.Back)
				base.Status.Text = L("Off")
				base.Status.TextColor3 = Theme.Dim
				base.Status:SetAttribute("On", false)
				tw(base.Stroke, 0.18, {Color = Theme.Line, Transparency = 0.6})
			end
			if gear then
				gear.TextColor3 = isOn and accentColor() or Theme.Dim
			end
		end
		local function set(on, silent)
			isOn = on and true or false
			States[id] = isOn
			refreshVisual()
			updateBadge()
			if cfg.onChanged then pcall(cfg.onChanged, isOn) end
			if not silent then
				if isOn then
					playSound("ToggleOn", 1.05, 0.5)
					toastSuccess(L(cfg.title), L("Enabled"))
				else
					playSound("ToggleOff", 0.95, 0.45)
					toastInfo(L(cfg.title), L("Disabled"))
				end
			end
		end
		Setters[id] = set
		Fill_ON(base.Click.MouseButton1Click):Connect(function()
			set(not isOn)
		end)
		if pageName == "Combat" then
			Fill_ON(base.Click.MouseButton2Click):Connect(function()
				buildFeatureSettings(card, cfg, function() return isOn end)
			end)
		end
		if gear and cfg.options then
			Fill_ON(gear.MouseButton1Click):Connect(function()
				playSound("Click", 1.2, 0.5)
				local values = cfg.options.Values
				local names = {}
				for i, v in ipairs(values) do names[i] = tostring(v) end
				buildPopup(gear, names, function(picked)
					if cfg.options.Set then pcall(cfg.options.Set, picked) end
					if cfg.options.Preview then pcall(cfg.options.Preview, picked) end
					playSound("Click", 1.3, 0.4)
				end, cfg.options.Get and cfg.options.Get() or names[1])
			end)
		end
		onAccent(function()
			if isOn then
				track.BackgroundColor3 = accentColor()
				trackStroke.Color = accentColor()
				base.Status.TextColor3 = accentColor()
			end
			if gear and isOn then gear.TextColor3 = accentColor() end
		end)
		registerFeature({
			key = cfg.title,
			page = pageName,
			card = card,
			kind = "toggle",
			id = id,
			isOn = function() return isOn end,
		})
		return {
			Card = card,
			Set = set,
			IsOn = function() return isOn end,
			Get = function() return isOn end,
		}
	end
	function ActionCard(parent, cfg)
		cfg.id = cfg.id or cfg.title
		local base = newCard(parent, cfg.title, cfg.icon, cfg.order)
		local card = base.Card
		local value = cfg.values[1]
		local index = 1
		local valueLbl = mk("TextLabel", {
			Size = UDim2.new(1, -70, 0, 16),
			Position = UDim2.new(0, 12, 1, -30),
			BackgroundTransparency = 1,
			Text = tostring(value),
			TextColor3 = accentColor(),
			Font = Enum.Font.GothamBlack,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		}, card)
		local arrow = mk("TextLabel", {
			Size = UDim2.new(0, 18, 0, 18),
			Position = UDim2.new(1, -28, 1, -31),
			BackgroundTransparency = 1,
			Text = "›",
			TextColor3 = Theme.Dim,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			ZIndex = 10,
		}, card)
		local function apply(v, silent)
			value = v
			valueLbl.Text = tostring(v)
			if cfg.onChanged then pcall(cfg.onChanged, v) end
			if not silent then playSound("Click", 1.15, 0.5) end
		end
		G.FeatureActions = G.FeatureActions or {}
		G.FeatureActions[cfg.id] = function()
			index = index + 1
			if index > #cfg.values then index = 1 end
			apply(cfg.values[index])
		end
		Fill_ON(base.Click.MouseButton1Click):Connect(function()
			index = index + 1
			if index > #cfg.values then index = 1 end
			apply(cfg.values[index])
			tw(valueLbl, 0.15, {TextTransparency = 0.5})
			task.delay(0.15, function() tw(valueLbl, 0.15, {TextTransparency = 0}) end)
		end)
		if cfg.page == "Combat" then
			Fill_ON(base.Click.MouseButton2Click):Connect(function()
				buildFeatureSettings(card, cfg, function() return false end, function() apply(cfg.values[index]) end)
			end)
		end
		if cfg.initial then
			for i, v in ipairs(cfg.values) do
				if tostring(v) == tostring(cfg.initial) then
					index = i
					value = v
					valueLbl.Text = tostring(v)
					break
				end
			end
		end
		onAccent(function() valueLbl.TextColor3 = accentColor() end)
		registerFeature({key = cfg.title, page = cfg.page, card = card, kind = "action"})
		return {
			Card = card,
			Apply = apply,
			Get = function() return value end,
		}
	end
	function StatsCard(parent, cfg)
		local base = newCard(parent, cfg.title or "Stats", "▦", cfg.order)
		local card = base.Card
		local speedLbl = mk("TextLabel", {
			Size = UDim2.new(1, -24, 0, 16),
			Position = UDim2.new(0, 12, 0, 48),
			BackgroundTransparency = 1,
			Text = L("CurrentSpeed") .. ": --",
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamMedium,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 10,
		}, card)
		local jumpLbl = mk("TextLabel", {
			Size = UDim2.new(1, -24, 0, 16),
			Position = UDim2.new(0, 12, 0, 66),
			BackgroundTransparency = 1,
			Text = L("CurrentJump") .. ": --",
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamMedium,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 10,
		}, card)
		task.spawn(function()
			while card.Parent do
				task.wait(0.15)
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum then
					speedLbl.Text = L("CurrentSpeed") .. ": " .. math.floor(hum.WalkSpeed)
					jumpLbl.Text = L("CurrentJump") .. ": " .. math.floor(hum.JumpPower)
				else
					speedLbl.Text = L("CurrentSpeed") .. ": --"
					jumpLbl.Text = L("CurrentJump") .. ": --"
				end
			end
		end)
		onLanguage(function()
			if not speedLbl:GetAttribute("v") then speedLbl.Text = L("CurrentSpeed") .. ": --" end
			if not jumpLbl:GetAttribute("v") then jumpLbl.Text = L("CurrentJump") .. ": --" end
		end)
		return {Card = card}
	end
	function Section(parent, titleKey)
		local section = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, parent)
		corner(section, 14)
		stroke(section, Theme.Line, 1, 0.6)
		padding(section, 14, 14, 14, 14)
		listLayout(section, 10)
		local head = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, section)
		local bar = mk("Frame", {
			Size = UDim2.new(0, 3, 0, 14),
			Position = UDim2.new(0, 0, 0, 3),
			BackgroundColor3 = accentColor(),
			BorderSizePixel = 0,
			ZIndex = 9,
		}, head)
		corner(bar, 2)
		local label = mk("TextLabel", {
			Size = UDim2.new(1, -14, 1, 0),
			Position = UDim2.new(0, 12, 0, 0),
			BackgroundTransparency = 1,
			Text = L(titleKey),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
		}, head)
		onLanguage(function() label.Text = L(titleKey) end)
		onAccent(function() bar.BackgroundColor3 = accentColor() end)
		return section
	end
	local ActiveSlider = nil
	function Slider(parent, cfg)
		local holder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, parent)
		local label = mk("TextLabel", {
			Size = UDim2.new(0.6, 0, 0, 18),
			BackgroundTransparency = 1,
			Text = L(cfg.title),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
		}, holder)
		local valueLbl = mk("TextLabel", {
			Size = UDim2.new(0.4, 0, 0, 18),
			Position = UDim2.new(0.6, 0, 0, 0),
			BackgroundTransparency = 1,
			Text = "0",
			TextColor3 = accentColor(),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 9,
		}, holder)
		local bar = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 6),
			Position = UDim2.new(0, 0, 0, 28),
			BackgroundColor3 = Color3.fromRGB(46, 49, 66),
			BorderSizePixel = 0,
			ZIndex = 9,
		}, holder)
		corner(bar, 3)
		local fill = mk("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = accentColor(),
			BorderSizePixel = 0,
			ZIndex = 10,
		}, bar)
		corner(fill, 3)
		local knob = mk("Frame", {
			Size = UDim2.new(0, 12, 0, 12),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			ZIndex = 11,
		}, bar)
		corner(knob, 6)
		local clickArea = mk("TextButton", {
			Size = UDim2.new(1, 12, 1, 10),
			Position = UDim2.new(0, -6, 0, -5),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 12,
		}, holder)
		local step = cfg.step or 0.01
		local minV, maxV = cfg.min, cfg.max
		local current = math.clamp(cfg.value or minV, minV, maxV)
		local function format(v)
			if step >= 1 then return tostring(math.floor(v + 0.5)) end
			return string.format("%.2f", v)
		end
		local function setVisual(v)
			local span = (maxV - minV)
			local alpha = span > 0 and (v - minV) / span or 0
			fill.Size = UDim2.new(alpha, 0, 1, 0)
			knob.Position = UDim2.new(alpha, 0, 0.5, 0)
			valueLbl.Text = format(v)
		end
		local function set(v, silent)
			v = math.clamp(v, minV, maxV)
			if step > 0 then v = math.floor(v / step + 0.5) * step end
			current = v
			setVisual(v)
			if cfg.onChanged then pcall(cfg.onChanged, v) end
			if not silent then playSound("Slider", 1.35, 0.25) end
		end
		local function updateFromX(x)
			local x0 = bar.AbsolutePosition.X
			local w = math.max(bar.AbsoluteSize.X, 1)
			local alpha = math.clamp((x - x0) / w, 0, 1)
			set(minV + (maxV - minV) * alpha, true)
		end
		Fill_ON(clickArea.InputBegan):Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				ActiveSlider = {update = updateFromX, finish = function() end}
				updateFromX(input.Position.X)
			end
		end)
		setVisual(current)
		onAccent(function()
			fill.BackgroundColor3 = accentColor()
			valueLbl.TextColor3 = accentColor()
		end)
		onLanguage(function() label.Text = L(cfg.title) end)
		return {
			Holder = holder,
			Set = set,
			Get = function() return current end,
		}
	end
	Fill_ON(UserInputService.InputChanged):Connect(function(input)
		if ActiveSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			ActiveSlider.update(input.Position.X)
		end
	end)
	Fill_ON(UserInputService.InputEnded):Connect(function(input)
		if ActiveSlider and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			ActiveSlider = nil
			playSound("Slider", 1.5, 0.2)
		end
	end)
	function Selector(parent, cfg)
		local holder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, parent)
		local label = mk("TextLabel", {
			Size = UDim2.new(0.42, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = L(cfg.title),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
		}, holder)
		local btn = mk("TextButton", {
			Size = UDim2.new(0.56, 0, 1, 0),
			Position = UDim2.new(0.44, 0, 0, 0),
			BackgroundColor3 = Color3.fromRGB(40, 43, 58),
			Text = "",
			AutoButtonColor = false,
			ZIndex = 9,
		}, holder)
		corner(btn, 8)
		local bst = stroke(btn, Theme.Line, 1, 0.5)
		local valueLbl = mk("TextLabel", {
			Size = UDim2.new(1, -26, 1, 0),
			Position = UDim2.new(0, 10, 0, 0),
			BackgroundTransparency = 1,
			Text = tostring(cfg.value or ""),
			TextColor3 = accentColor(),
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 10,
		}, btn)
		mk("TextLabel", {
			Size = UDim2.new(0, 16, 1, 0),
			Position = UDim2.new(1, -18, 0, 0),
			BackgroundTransparency = 1,
			Text = "›",
			TextColor3 = Theme.Dim,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			ZIndex = 10,
		}, btn)
		local function pick(v)
			valueLbl.Text = tostring(v)
			if cfg.onChanged then pcall(cfg.onChanged, v) end
		end
		Fill_ON(btn.MouseButton1Click):Connect(function()
			playSound("Click", 1.2, 0.4)
			buildPopup(btn, cfg.values, function(v)
				pick(v)
				if cfg.onPreview then pcall(cfg.onPreview, v) end
			end, cfg.get and cfg.get() or valueLbl.Text)
		end)
		Fill_ON(btn.MouseEnter):Connect(function() tw(btn, 0.14, {BackgroundColor3 = Color3.fromRGB(50, 54, 72)}) end)
		Fill_ON(btn.MouseLeave):Connect(function() tw(btn, 0.14, {BackgroundColor3 = Color3.fromRGB(40, 43, 58)}) end)
		onAccent(function()
			valueLbl.TextColor3 = accentColor()
			bst.Color = accentColor()
		end)
		onLanguage(function() label.Text = L(cfg.title) end)
		return {Holder = holder, Set = pick, Get = function() return valueLbl.Text end}
	end
	function ToggleRow(parent, cfg)
		local holder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, parent)
		local label = mk("TextLabel", {
			Size = UDim2.new(1, -70, 1, 0),
			BackgroundTransparency = 1,
			Text = L(cfg.title),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
		}, holder)
		local track = mk("Frame", {
			Size = UDim2.new(0, 38, 0, 18),
			Position = UDim2.new(1, -38, 0.5, -9),
			BackgroundColor3 = Color3.fromRGB(52, 55, 72),
			BorderSizePixel = 0,
			ZIndex = 9,
		}, holder)
		corner(track, 9)
		local knob = mk("Frame", {
			Size = UDim2.new(0, 14, 0, 14),
			Position = UDim2.new(0, 2, 0.5, -7),
			BackgroundColor3 = Color3.fromRGB(210, 213, 226),
			BorderSizePixel = 0,
			ZIndex = 10,
		}, track)
		corner(knob, 7)
		local click = mk("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 11,
		}, holder)
		local isOn = cfg.value and true or false
		local function refresh()
			if isOn then
				track.BackgroundColor3 = accentColor()
				knob.Position = UDim2.new(1, -16, 0.5, -7)
			else
				track.BackgroundColor3 = Color3.fromRGB(52, 55, 72)
				knob.Position = UDim2.new(0, 2, 0.5, -7)
			end
		end
		refresh()
		Fill_ON(click.MouseButton1Click):Connect(function()
			isOn = not isOn
			refresh()
			playSound(isOn and "ToggleOn" or "ToggleOff", 1.1, 0.35)
			if cfg.onChanged then pcall(cfg.onChanged, isOn) end
		end)
		onAccent(function() if isOn then track.BackgroundColor3 = accentColor() end end)
		onLanguage(function() label.Text = L(cfg.title) end)
		return {Holder = holder, Set = function(v) isOn = v and true or false; refresh() end, Get = function() return isOn end}
	end
	function Button(parent, cfg)
		local btn = mk("TextButton", {
			Size = UDim2.new(1, 0, 0, cfg.height or 38),
			BackgroundColor3 = cfg.primary and accentColor() or Color3.fromRGB(42, 45, 60),
			Text = L(cfg.title),
			TextColor3 = cfg.primary and Color3.fromRGB(255, 255, 255) or Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			AutoButtonColor = false,
			ZIndex = 9,
		}, parent)
		corner(btn, 9)
		if not cfg.primary then stroke(btn, Theme.Line, 1, 0.5) end
		Fill_ON(btn.MouseEnter):Connect(function()
			if cfg.primary then
				tw(btn, 0.14, {BackgroundColor3 = mix(accentColor(), Color3.fromRGB(255, 255, 255), 0.15)})
			else
				tw(btn, 0.14, {BackgroundColor3 = Color3.fromRGB(52, 56, 76)})
			end
			playSound("Hover", 1.7, 0.2)
		end)
		Fill_ON(btn.MouseLeave):Connect(function()
			tw(btn, 0.14, {BackgroundColor3 = cfg.primary and accentColor() or Color3.fromRGB(42, 45, 60)})
		end)
		Fill_ON(btn.MouseButton1Click):Connect(function()
			playSound(cfg.sound or "Click", 1.1, 0.5)
			if cfg.onClick then pcall(cfg.onClick) end
		end)
		onAccent(function()
			if cfg.primary then btn.BackgroundColor3 = accentColor() end
		end)
		onLanguage(function() btn.Text = L(cfg.title) end)
		return btn
	end
	function TextInput(parent, cfg)
		local box = mk("TextBox", {
			Size = UDim2.new(1, 0, 0, cfg.height or 38),
			BackgroundColor3 = Color3.fromRGB(40, 43, 58),
			BorderSizePixel = 0,
			Text = cfg.text or "",
			PlaceholderText = L(cfg.placeholder or "Search"),
			PlaceholderColor3 = Theme.Dim,
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 9,
		}, parent)
		corner(box, 9)
		padding(box, 0, 12, 0, 12)
		stroke(box, Theme.Line, 1, 0.55)
		Fill_ON(box.Focused):Connect(function()
			tw(box, 0.15, {BackgroundColor3 = Color3.fromRGB(48, 52, 70)})
		end)
		Fill_ON(box.FocusLost):Connect(function(enter)
			tw(box, 0.15, {BackgroundColor3 = Color3.fromRGB(40, 43, 58)})
			if enter and cfg.onSubmit then pcall(cfg.onSubmit, box.Text) end
		end)
		onLanguage(function() box.PlaceholderText = L(cfg.placeholder or "Search") end)
		return box
	end
	local TargetCache = {}
	local LastCache = 0
	local npcModels = {}
	function slPartOf(char)
		if not char then return nil end
		local p = char:FindFirstChild("HumanoidRootPart")
		if p and p:IsA("BasePart") then return p end
		p = char.PrimaryPart
		if p and p:IsA("BasePart") then return p end
		for _, name in next, { "UpperTorso", "Torso", "Chest", "Trunk", "Head" } do
			local q = char:FindFirstChild(name)
			if q and q:IsA("BasePart") then return q end
		end
		for _, d in next, char:GetChildren() do
			if d:IsA("BasePart") then return d end
		end
		return nil
	end
	function slHumOf(char)
		if not char then return nil end
		local h = char:FindFirstChildOfClass("Humanoid")
		if h then return h end
		for _, d in next, char:GetDescendants() do
			if d:IsA("Humanoid") then return d end
		end
		return nil
	end
	function slHeadOf(char)
		if not char then return nil end
		local h = char:FindFirstChild("Head")
		if h and h:IsA("BasePart") then return h end
		for _, name in next, { "UpperTorso", "Torso", "Chest", "Trunk" } do
			local q = char:FindFirstChild(name)
			if q and q:IsA("BasePart") then return q end
		end
		for _, d in next, char:GetDescendants() do
			if d.Name == "Head" and d:IsA("BasePart") then return d end
		end
		return slPartOf(char)
	end
	function slIsPlayerRig(model)
		local m = model
		for _ = 1, 5 do
			if not m then return false end
			if Players:GetPlayerFromCharacter(m) then return true end
			m = m.Parent
		end
		return false
	end
	function slRegisterNpc(hum)
		if not hum or not hum.Parent then return end
		local model = hum.Parent
		local depth = 0
		while model and not model:IsA("Model") and depth < 6 do
			model = model.Parent
			depth = depth + 1
		end
		if model and model:IsA("Model") and model ~= Workspace then
			if model ~= LocalPlayer.Character then
				npcModels[model] = true
			end
		end
	end
	function slRescanNpcs()
		pcall(function()
			for _, d in next, Workspace:GetDescendants() do
				if d:IsA("Humanoid") then slRegisterNpc(d) end
			end
		end)
	end
	for _, d in next, Workspace:GetDescendants() do
		if d:IsA("Humanoid") then slRegisterNpc(d) end
	end
	Fill_ON(Workspace.DescendantAdded):Connect(function(d)
		if d:IsA("Humanoid") then slRegisterNpc(d) end
	end)
	G.npcScanAt = os.clock()
	pcall(function()
		local n = 0
		for _ in next, npcModels do n = n + 1 end
		print("[FILL] NPC targeting ready - " .. tostring(n) .. " rig(s) in Workspace")
	end)
	local targetListCache, targetListAt = nil, 0
	function getTargets()
		local now = os.clock()
		if targetListCache and now - targetListAt < 0.1 then
			return targetListCache
		end
		if now - (G.npcScanAt or 0) > 15 then
			G.npcScanAt = now
			slRescanNpcs()
		end
		if now - LastCache > 0.5 then
			TargetCache = {}
			local seen = {}
			local my = LocalPlayer.Character
			for _, plr in next, Players:GetPlayers() do
				local ch = plr.Character
				if ch and ch ~= my and not seen[ch] then
					seen[ch] = true
					TargetCache[#TargetCache + 1] = ch
				end
			end
			for model in next, npcModels do
				if not model.Parent then
					npcModels[model] = nil
				elseif model ~= my and not seen[model] and not slIsPlayerRig(model)
					and not (my and model:IsDescendantOf(my)) then
					seen[model] = true
					TargetCache[#TargetCache + 1] = model
				end
			end
			LastCache = now
		end
		local out = targetListCache or {}
		local n = 0
		for _, char in next, TargetCache do
			local hum = slHumOf(char)
			if char.Parent and hum and hum.Health > 0 and slPartOf(char) then
				n = n + 1
				out[n] = char
			end
		end
		for i = n + 1, #out do out[i] = nil end
		targetListCache, targetListAt = out, now
		return out
	end
	function getCharacterFromTarget(inst)
		if not inst then return nil end
		local node = inst
		for _ = 1, 6 do
			node = node.Parent
			if not node or node == Workspace then return nil end
			if node:FindFirstChildOfClass("Humanoid") then return node end
		end
		return nil
	end
	function normalizeAsset(text)
		text = tostring(text or "")
		text = text:gsub("%s+", "")
		if text == "" then return "" end
		if text:match("^%d+$") then return "rbxassetid://" .. text end
		if text:match("^rbxassetid://") or text:match("^rbxasset://") or text:match("^rbxthumb://") then
			return text
		end
		-- Підтримка посилань: https://www.roblox.com/library/12345 тощо
		local urlId = text:match("roblox%.com/[%a%-]+/(%d+)") or text:match("roblox%.com/%d+/(%d+)")
		if urlId then return "rbxassetid://" .. urlId end
		-- Витягнути числовий ід з будь-якого рядка (напр. "ID: 123456789")
		local num = text:match("(%d+)")
		if num and #num >= 6 then return "rbxassetid://" .. num end
		return ""
	end
	local espData = {}
	function destroyEsp(char)
		local data = espData[char]
		if not data then return end
		for _, inst in next, data do
			if typeof(inst) == "Instance" then
				pcall(function() inst:Destroy() end)
			end
		end
		espData[char] = nil
	end
	function clearEsp()
		for char in next, espData do
			destroyEsp(char)
		end
		espData = {}
	end
	function createEsp(char, head, hrp)
		local data = {}
		local accent = accentColor()
		if States.WH then
			local hl = mk("Highlight", {
				Name = "Fill_Highlight",
				Adornee = char,
				FillTransparency = 1,
				OutlineColor = accent,
				OutlineTransparency = 0.05,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			}, G.ESP_Container)
			data.Highlight = hl
		end
		if States.BoxESP then
			local box = mk("SelectionBox", {
				Name = "Fill_Box",
				Adornee = hrp,
				LineThickness = 0.035,
				Color3 = accent,
				SurfaceTransparency = 1,
			}, hrp)
			data.Box = box
		end
		if States.NameESP then
			local gui = mk("BillboardGui", {
				Name = "Fill_Name",
				Adornee = head,
				Size = UDim2.new(0, 160, 0, 34),
				StudsOffset = Vector3.new(0, 2.4, 0),
				AlwaysOnTop = true,
				MaxDistance = Config.EspMaxDistance or 1000,
			}, head)
			local nl = mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Text = char.Name,
				TextColor3 = accent,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextStrokeTransparency = 0.35,
				ZIndex = 2,
			}, gui)
			local dl = mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 14),
				Position = UDim2.new(0, 0, 0, 15),
				BackgroundTransparency = 1,
				Text = "",
				TextColor3 = Color3.fromRGB(235, 235, 245),
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				TextStrokeTransparency = 0.35,
				ZIndex = 2,
			}, gui)
			data.NameGui = gui
			data.NameLabel = nl
			data.DistanceLabel = dl
		end
		if States.HealthBar then
			local gui = mk("BillboardGui", {
				Name = "Fill_Health",
				Adornee = head,
				Size = UDim2.new(0, 70, 0, 8),
				StudsOffset = Vector3.new(0, 1.9, 0),
				AlwaysOnTop = true,
				MaxDistance = Config.EspMaxDistance or 1000,
			}, head)
			local bg = mk("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = Color3.fromRGB(20, 21, 30),
				BorderSizePixel = 0,
			}, gui)
			corner(bg, 4)
			local fill = mk("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = Theme.Green,
				BorderSizePixel = 0,
			}, bg)
			corner(fill, 4)
			data.HealthGui = gui
			data.HealthFill = fill
		end
		if States.Tracers then
			local line = mk("Frame", {
				Name = "Fill_Tracer",
				BackgroundColor3 = accent,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 3,
			}, G.ESP_Container)
			data.Tracer = line
		end
		espData[char] = data
		return data
	end
	function drawTracer(line, fromPos, toPos)
		local delta = toPos - fromPos
		line.Size = UDim2.new(0, delta.Magnitude, 0, 1.4)
		line.Position = UDim2.new(0, (fromPos.X + toPos.X) / 2, 0, (fromPos.Y + toPos.Y) / 2)
		line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	end
	function updateEsp()
		local anyOn = States.WH or States.BoxESP or States.NameESP or States.HealthBar or States.Tracers
		if not anyOn then
			if next(espData) then clearEsp() end
			return
		end
		local sig = table.concat({
			tostring(States.WH), tostring(States.BoxESP), tostring(States.NameESP),
			tostring(States.HealthBar), tostring(States.Tracers),
		}, "|")
		if G.espSig ~= sig then
			G.espSig = sig
			if next(espData) then clearEsp() end
		end
		local seen = {}
		local cam = getCamera()
		for _, char in next, getTargets() do
			local hrp = slPartOf(char)
			local head = slHeadOf(char) or hrp
			local hum = slHumOf(char)
			if head and hrp and hum then
				local plr = Players:GetPlayerFromCharacter(char)
				local skip = Config.EspTeamCheck and plr and isTeammate(plr)
				if not skip then
					seen[char] = true
					local data = espData[char]
					if not data then
						data = createEsp(char, head, hrp)
					end
					local accent = accentColor()
					if Config.EspTeamColor and plr and isTeammate(plr) then
						accent = Theme.Green
					end
					local maxDist = Config.EspMaxDistance or 1000
					if data.NameGui then data.NameGui.MaxDistance = maxDist end
					if data.HealthGui then data.HealthGui.MaxDistance = maxDist end
					if data.Highlight then data.Highlight.OutlineColor = accent end
					if data.Box then data.Box.Color3 = accent end
					if data.NameLabel then
						data.NameLabel.TextColor3 = accent
						local distance = math.floor((cam.CFrame.Position - head.Position).Magnitude)
						data.DistanceLabel.Text = tostring(distance) .. "m  •  " .. math.floor(hum.Health) .. " HP"
					end
					if data.HealthFill then
						local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						data.HealthFill.Size = UDim2.new(ratio, 0, 1, 0)
						data.HealthFill.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - ratio)), math.floor(210 * ratio), 90)
					end
					if data.Tracer and data.Tracer.Parent then
						local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
						if onScreen then
							data.Tracer.Visible = true
							data.Tracer.BackgroundColor3 = accent
							local origin = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
							drawTracer(data.Tracer, origin, Vector2.new(pos.X, pos.Y))
						else
							data.Tracer.Visible = false
						end
					end
				end -- not skipped (WH team check)
			end
		end
		for char in next, espData do
			if not seen[char] or not char.Parent then
				destroyEsp(char)
			end
		end
	end
	Fill_ON(RunService.RenderStepped):Connect(function()
		if States.WH or States.BoxESP or States.NameESP or States.HealthBar or States.Tracers then
			local now = os.clock()
			if now < (G.espNextAt or 0) then return end
			G.espNextAt = now + 0.033
			updateEsp()
		elseif next(espData) then
			clearEsp()
		end
	end)
	G.npcDebugLabel = mk("TextLabel", {
		Name = "NpcDebug",
		Size = UDim2.new(0, 460, 0, 22),
		Position = UDim2.new(0, 12, 0, 58),
		BackgroundColor3 = Color3.fromRGB(14, 17, 26),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Text = "",
		TextColor3 = Color3.fromRGB(170, 255, 200),
		Font = Enum.Font.Code,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
		ZIndex = 70,
	}, G.ScreenGui)
	padding(G.npcDebugLabel, 0, 8, 0, 8)
	function npcDebugCount()
		local n = 0
		for _ in next, npcModels do n = n + 1 end
		return n
	end
	task.spawn(function()
		while task.wait(0.25) do
			if not slAlive() then break end
			local lbl = G.npcDebugLabel
			if lbl then
				if States.NpcDebug then
					local list = getTargets()
					local players, npcs = 0, 0
					local nearest, nd = nil, math.huge
					local myPos = getCamera().CFrame.Position
					for _, c in next, list do
						if Players:GetPlayerFromCharacter(c) then
							players = players + 1
						else
							npcs = npcs + 1
						end
						local p = slPartOf(c)
						if p then
							local d = (p.Position - myPos).Magnitude
							if d < nd then
								nd = d
								nearest = c
							end
						end
					end
					lbl.Visible = true
					lbl.Text = "TARGETS " .. tostring(#list)
						.. "  (players " .. tostring(players) .. " / NPC " .. tostring(npcs) .. ")"
						.. "   registry " .. tostring(npcDebugCount())
						.. (nearest and ("   nearest: " .. tostring(nearest.Name) .. "  " .. tostring(math.floor(nd)) .. "m") or "   nearest: -")
				elseif lbl.Visible then
					lbl.Visible = false
				end
			end
		end
	end)
	G.lastClickTime = 0
	G.triggerLast = 0
	function visualBurst(position, color)
		local part = mk("Part", {
			Name = "Fill_Burst",
			Size = Vector3.new(1, 1, 1),
			Transparency = 1,
			Anchored = true,
			CanCollide = false,
			CFrame = CFrame.new(position),
		}, Workspace)
		local emitter = mk("ParticleEmitter", {
			Texture = "rbxassetid://2758168369",
			Color = ColorSequence.new(color or accentColor()),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.9),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = NumberRange.new(0.25, 0.55),
			Speed = NumberRange.new(8, 20),
			SpreadAngle = Vector2.new(180, 180),
			Rate = 0,
			LightEmission = 1,
		}, part)
		emitter:Emit(24)
		Debris:AddItem(part, 1.5)
	end
	task.spawn(function()
		while task.wait(0.1) do
			if not slAlive() then break end
			if States.Aura then
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local range = tonumber(Config.AuraRange) or 16
				if hrp then
					for _, target in next, getTargets() do
						local hum = slHumOf(target)
						local thrp = slPartOf(target)
						if hum and hum.Health > 0 and thrp
							and (hrp.Position - thrp.Position).Magnitude <= range
							and not (Config.AuraTeamCheck and isTeammate(Players:GetPlayerFromCharacter(target))) then
							G.lastClickTime = os.clock()
							local tool = char:FindFirstChildOfClass("Tool")
							if tool then pcall(function() tool:Activate() end) end
							visualBurst(thrp.Position, accentColor())
							break
						end
					end
				end
			end
		end
	end)
	G.AimFOV = 150
	local fovGui = mk("Frame", {
		Name = "FOVCircle",
		Size = UDim2.new(0, 300, 0, 300),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 60,
	}, G.ScreenGui)
	corner(fovGui, 9999)
	local fovStroke = stroke(fovGui, accentColor(), 1.4, 0.35)
	G.visParams = RaycastParams.new()
	G.visParams.FilterType = Enum.RaycastFilterType.Exclude
	G.visFilter = {}
	G.visFilterChar = nil
	function isVisible(part)
		if States.Wall then return true end
		local cam = getCamera()
		if not cam or not part then return true end
		local origin = cam.CFrame.Position
		local myChar = LocalPlayer.Character
		local targetChar = getCharacterFromTarget(part) or part.Parent
		if not targetChar then return true end
		if G.visFilterChar ~= myChar then
			G.visFilterChar = myChar
			G.visFilter[1] = myChar
			G.visParams.FilterDescendantsInstances = G.visFilter
		end
		local dir = part.Position - origin
		if dir.Magnitude <= 0 then return true end
		local res = nil
		local ok = pcall(function()
			res = Workspace:Raycast(origin, dir, G.visParams)
		end)
		if not ok or not res or not res.Instance then
			return true
		end
		return res.Instance:IsDescendantOf(targetChar) == true
	end
	G.visCache, G.visCacheAt = {}, {}
	G.visSweepAt = 0
	function visibleCached(part)
		if States.Wall then return true end
		local t = os.clock()
		local at = G.visCacheAt[part]
		if at and t - at < 0.12 then return G.visCache[part] == true end
		if t - G.visSweepAt > 5 then
			G.visSweepAt = t
			for k in next, G.visCacheAt do
				if t - G.visCacheAt[k] > 1 then
					G.visCacheAt[k] = nil
					G.visCache[k] = nil
				end
			end
		end
		local ok, v = pcall(isVisible, part)
		v = (not ok) or v == true
		G.visCache[part] = v
		G.visCacheAt[part] = t
		return v
	end
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local mousePos = UserInputService:GetMouseLocation()
		-- align mouse (screen space) with WorldToViewportPoint (viewport space, no inset)
		local guiInset = game:GetService("GuiService"):GetGuiInset()
		local aimCenter = Vector2.new(mousePos.X, math.max(mousePos.Y - guiInset.Y, 0))
		local radius = math.max(tonumber(G.AimFOV) or 150, 40)
		if fovGui then
			fovGui.Size = UDim2.new(0, radius * 2, 0, radius * 2)
			fovGui.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
			fovGui.Visible = States.Aim and not G.MenuVisible
			if fovStroke then fovStroke.Color = accentColor() end
		end
		if not States.Aim or G.MenuVisible then
			G.aimLock = nil
			return
		end
		if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			G.aimLock = nil
			return
		end
		local cam = getCamera()

		local function evalTarget(target)
			local hum = slHumOf(target)
			if not hum or hum.Health <= 0 then return nil end
			if isTeammate(Players:GetPlayerFromCharacter(target)) then return nil end
			local head = slHeadOf(target)
			if not head then return nil end
			local pos, onScreen = cam:WorldToViewportPoint(head.Position)
			if not onScreen then return nil end
			if not (Config.Wallbang or visibleCached(head)) then return nil end
			local dist = (Vector2.new(pos.X, pos.Y) - aimCenter).Magnitude
			return head, dist
		end

		-- hysteresis: keep the current lock while it stays valid and near the crosshair
		local head
		local lock = G.aimLock
		if lock and lock.char and lock.char.Parent then
			local hum = slHumOf(lock.char)
			if hum and hum.Health > 0 then
				local h2, d2 = evalTarget(lock.char)
				if h2 and d2 and d2 < radius * 1.5 then
					head = h2
					G.aimLock = { char = lock.char, head = h2 }
				end
			end
		end
		if G.aimLock and not head then G.aimLock = nil end
		if not head then
			local best, bestDist = nil, radius
			for _, target in next, getTargets() do
				local h2, d2 = evalTarget(target)
				if h2 and d2 and d2 < bestDist then
					bestDist = d2
					head = h2
					G.aimLock = { char = target, head = h2 }
				end
			end
		end

		if head then
			local smooth = math.clamp(tonumber(Config.AimSmooth) or tonumber(Config.HexSmooth) or 0.18, 0.01, 1)
			-- velocity prediction: lead moving players and NPCs
			local lead = math.clamp(tonumber(Config.AimPrediction) or 0, 0, 0.3)
			local aimPos = head.Position
			if lead > 0 then
				local vel = head.AssemblyLinearVelocity
				if vel and vel.Magnitude > 1 then
					aimPos = aimPos + vel * lead
				end
			end
			if smooth >= 0.99 then
				local okc = pcall(function()
					cam.CFrame = CFrame.new(cam.CFrame.Position, aimPos)
				end)
				if okc then G.lastClickTime = os.clock() end
			else
				-- frame-rate independent smoothing
				local alpha = 1 - ((1 - smooth) ^ math.clamp((dt or 0.016) * 60, 0.5, 4))
				local okc = pcall(function()
					local targetDir = (aimPos - cam.CFrame.Position).Unit
					local look = cam.CFrame.LookVector:Lerp(targetDir, alpha)
					cam.CFrame = CFrame.new(cam.CFrame.Position, cam.CFrame.Position + look)
				end)
				if okc then G.lastClickTime = os.clock() end
			end
		end
	end)
	G.triggerLast = 0
	function triggerAimPoint()
		local cam = getCamera()
		if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
			return Mouse.X, Mouse.Y
		end
		local vp = cam.ViewportSize
		return vp.X / 2, vp.Y / 2
	end
	function isTeammate(plr)
		local ok, res = pcall(function()
			local myTeam = LocalPlayer.Team
			if not myTeam or not plr or not plr.Team then return false end
			return plr.Team == myTeam
		end)
		return ok and res == true
	end
	function triggerIsTeammate(plr)
		if not Config.TriggerTeamCheck then return false end
		return isTeammate(plr)
	end
	function triggerPick()
		local tnow = os.clock()
		if G.trigCacheAt and tnow - G.trigCacheAt < 0.05 then
			return G.trigCacheTarget
		end
		G.trigCacheAt = tnow
		local cam = getCamera()
		local myChar = LocalPlayer.Character
		local ax, ay = triggerAimPoint()
		local fov = tonumber(Config.TriggerFOV) or 90
		local range = tonumber(Config.TriggerRange) or 600
		local checkWalls = Config.TriggerVisibleOnly ~= false and not Config.Wallbang
		local best, bestDist = nil, fov
		for _, char in next, getTargets() do
			if char ~= myChar and not triggerIsTeammate(Players:GetPlayerFromCharacter(char)) then
				local hum = slHumOf(char)
				if hum and hum.Health > 0 then
					local part = slHeadOf(char)
					if part then
						local sp, onScreen = cam:WorldToViewportPoint(part.Position)
						if onScreen then
							local dx, dy = sp.X - ax, sp.Y - ay
							local d = math.sqrt(dx * dx + dy * dy)
							if d < bestDist then
								local delta = part.Position - cam.CFrame.Position
								if delta.Magnitude <= range then
									local visible = (not checkWalls) or visibleCached(part)
									if visible then
										best, bestDist = char, d
									end
								end
							end
						end
					end
				end
			end
		end
		G.trigCacheTarget = best
		return best
	end
	function triggerDebug(target)
		if G.triggerDbg then return end
		G.triggerDbg = true
		print("[FILL] trigger bot: target " .. tostring(target and target.Name or "Unknown")
			.. " via " .. tostring(G.triggerFireMethod or "none")
			.. " (mode=" .. (Config.TriggerHold and "hold" or "click")
			.. ", delay=" .. tostring(Config.TriggerDelay) .. ")")
	end
	function triggerFire()
		local myChar = LocalPlayer.Character
		local ax, ay = triggerAimPoint()
		local px, py = math.floor(ax), math.floor(ay)
		local cam = getCamera()
		if type(mouse1click) == "function" then
			if pcall(mouse1click) then
				G.triggerFireMethod = "mouse1click"
				return true
			end
		end
		local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
		if okVim and vim then
			local okClick = pcall(function()
				vim:SendMouseButtonEvent(px, py, 0, true, game, 1)
				vim:SendMouseButtonEvent(px, py, 0, false, game, 1)
			end)
			if okClick then
				G.triggerFireMethod = "VirtualInputManager"
				return true
			end
		end
		local okVu, vu = pcall(function() return game:GetService("VirtualUser") end)
		if okVu and vu then
			local okClick = pcall(function()
				vu:ClickButton1(Vector2.new(px, py), cam.CFrame)
			end)
			if okClick then
				G.triggerFireMethod = "VirtualUser"
				return true
			end
		end
		if myChar then
			local tool = myChar:FindFirstChildOfClass("Tool")
			if tool then
				local ok = pcall(function() tool:Activate() end)
				if ok then
					G.triggerFireMethod = "Tool:Activate"
					return true
				end
			end
		end
		G.triggerFireMethod = "none"
		return false
	end
	G.triggerHolding = false
	function triggerPress()
		if G.triggerHolding then return true end
		if type(mouse1press) == "function" and type(mouse1release) == "function" then
			local ok = pcall(mouse1press)
			if ok then
				G.triggerHolding = true
				G.triggerFireMethod = "mouse1press"
				return true
			end
		end
		local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
		if okVim and vim then
			local ax, ay = triggerAimPoint()
			local px, py = math.floor(ax), math.floor(ay)
			local ok = pcall(function()
				vim:SendMouseButtonEvent(px, py, 0, true, game, 1)
			end)
			if ok then
				G.triggerHolding = true
				G.triggerVimX, G.triggerVimY = px, py
				G.triggerFireMethod = "VirtualInputManager(hold)"
				return true
			end
		end
		return false
	end
	function triggerRelease()
		if not G.triggerHolding then return end
		G.triggerHolding = false
		local method = G.triggerFireMethod
		if method == "mouse1press" then
			pcall(function()
				if type(mouse1release) == "function" then mouse1release() end
			end)
		elseif method == "VirtualInputManager(hold)" then
			local px, py = G.triggerVimX or 0, G.triggerVimY or 0
			pcall(function()
				local vim = game:GetService("VirtualInputManager")
				vim:SendMouseButtonEvent(px, py, 0, false, game, 1)
			end)
		end
		G.triggerVimX, G.triggerVimY = nil, nil
	end
	Fill_ON(RunService.RenderStepped):Connect(function()
		if not States.TriggerBot or G.MenuVisible then
			triggerRelease()
			G.triggerHoldStart = nil
			return
		end
		local now = os.clock()
		local myChar = LocalPlayer.Character
		local hum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if not myChar or not hum or hum.Health <= 0 then
			triggerRelease()
			G.triggerHoldStart = nil
			return
		end
		local target = triggerPick()
		if not target then
			local hitPart = Mouse.Target
			local fallback = getCharacterFromTarget(hitPart)
			if fallback and fallback ~= myChar then
				local fhum = slHumOf(fallback)
				local fhrp = slPartOf(fallback)
				local myHrp = myChar:FindFirstChild("HumanoidRootPart")
				local range = tonumber(Config.TriggerRange) or 600
				local okDist = fhrp and myHrp
					and (fhrp.Position - myHrp.Position).Magnitude <= range
				local okTeam = not triggerIsTeammate(Players:GetPlayerFromCharacter(fallback))
				local okVis = true
				if Config.TriggerVisibleOnly and not Config.Wallbang and hitPart then
					local okv, vis = pcall(isVisible, hitPart)
					okVis = (not okv) or vis == true
				end
				if fhum and fhum.Health > 0 and okDist and okTeam and okVis then
					target = fallback
				end
			end
		end
		if not target then
			triggerRelease()
			G.triggerHoldStart = nil
			return
		end
		local delay = tonumber(Config.TriggerDelay) or 0.03
		if Config.TriggerHold then
			if not G.triggerHolding then
				G.triggerHoldStart = G.triggerHoldStart or now
				if now - G.triggerHoldStart >= delay then
					if triggerPress() then
						G.lastClickTime = now
						triggerDebug(target)
					elseif now - (G.triggerLast or 0) >= delay then
						G.triggerLast = now
						G.lastClickTime = now
						triggerFire()
						triggerDebug(target)
					end
				end
			end
		else
			G.triggerHoldStart = nil
			if now - (G.triggerLast or 0) >= delay then
				G.triggerLast = now
				G.lastClickTime = now
				triggerFire()
				triggerDebug(target)
			end
		end
	end)
	function aimAssistTarget()
		local tnow = os.clock()
		if G.aaAt and tnow - G.aaAt < 0.03 then return G.aaTarget end
		G.aaAt = tnow
		local cam = getCamera()
		local radius = tonumber(Config.AimAssistFOV) or 180
		local mousePos = UserInputService:GetMouseLocation()
		local checkWalls = Config.AimVisibleOnly ~= false and not Config.Wallbang
		local best, bestDist = nil, radius
		for _, char in next, getTargets() do
			local hum = slHumOf(char)
			if hum and hum.Health > 0
				and not isTeammate(Players:GetPlayerFromCharacter(char)) then
				local part = slHeadOf(char)
				if part then
					local pos, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen then
						local d = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
						if d < bestDist then
							local visible = (not checkWalls) or visibleCached(part)
							if visible then
								best, bestDist = part, d
							end
						end
					end
				end
			end
		end
		G.aaTarget = best
		return best
	end
	Fill_ON(RunService.RenderStepped):Connect(function()
		if not States.AimAssist or G.MenuVisible then return end
		if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return end
		local part = aimAssistTarget()
		if not part then return end
		local cam = getCamera()
		local strength = math.clamp(tonumber(Config.AimAssistStrength) or 0.35, 0.02, 1)
		local ok = pcall(function()
			local targetDir = (part.Position - cam.CFrame.Position).Unit
			local look = cam.CFrame.LookVector:Lerp(targetDir, strength)
			cam.CFrame = CFrame.new(cam.CFrame.Position, cam.CFrame.Position + look)
		end)
		if ok then G.lastClickTime = os.clock() end
	end)
	G.autoClickLast = 0
	Fill_ON(RunService.RenderStepped):Connect(function()
		if not States.AutoClicker or G.MenuVisible then return end
		local cps = math.clamp(tonumber(Config.AutoClickerCPS) or 15, 1, 60)
		local interval = 1 / cps
		local now = os.clock()
		if now - (G.autoClickLast or 0) < interval then return end
		G.autoClickLast = now
		local ok = pcall(triggerFire)
		if ok then G.lastClickTime = now end
	end)
	G.SilentTarget = nil
	G.SilentTargetPart = nil
	G.SilentHookInstalled = G.SilentHookInstalled or false
	G.silentBusy = false
	local silPartList = {
		Head  = {"HeadHitbox", "Head", "Head1"},
		Torso = {"UpperTorso", "Torso", "Chest", "Trunk", "HumanoidRootPart"},
		Root  = {"HumanoidRootPart", "UpperTorso", "Torso", "Head"},
	}
	function silPartOf(char, mode)
		if not char then return nil end
		local head = char:FindFirstChild("Head")
		if not (head and head:IsA("BasePart")) then
			head = char:FindFirstChild("HeadHitbox")
			if head and not head:IsA("BasePart") then head = nil end
		end
		if mode == "Head" or silPartList[mode] == nil then
			local hb = char:FindFirstChild("HeadHitbox")
				or char:FindFirstChild("HeadHitbox", true)
			if hb and hb:IsA("BasePart") then
				if not head or (hb.Position - head.Position).Magnitude <= 5 then
					return hb
				end
			end
			if head then return head end
		end
		local list = silPartList[mode] or silPartList.Head
		for _, nm in next, list do
			local p = char:FindFirstChild(nm)
			if p and p:IsA("BasePart") then return p end
		end
		for _, nm in next, list do
			local p = char:FindFirstChild(nm, true)
			if p and p:IsA("BasePart") then return p end
		end
		return slHeadOf(char)
	end
	local SIL_HITBOX_SIZE = 15
	local silHbxState = {}
	function silExpandHitbox(char)
		if not char or char == LocalPlayer.Character then return end
		if Config.SilentAimExpand == false then return end
		if not Players:GetPlayerFromCharacter(char) then return end
		local hb = char:FindFirstChild("HeadHitbox", true)
		if not (hb and hb:IsA("BasePart")) then return end
		local st = silHbxState[hb]
		if not st then
			st = { n = 0 }
			silHbxState[hb] = st
		end
		local want = Vector3.new(SIL_HITBOX_SIZE, SIL_HITBOX_SIZE, SIL_HITBOX_SIZE)
		if hb.Size == want and hb.CanQuery and not hb.CanCollide then return end
		if st.n >= 6 then return end
		st.n = st.n + 1
		pcall(function()
			hb.Size = want
			hb.Transparency = 1
			hb.CanCollide = false
			hb.CanQuery = true
		end)
	end
	function silLog(txt)
		if Config.SilentAimDebug then
			print("[FILL] " .. tostring(txt))
		end
	end
	function silPick()
		local cam = getCamera()
		if not cam then return nil, nil end
		local myChar = LocalPlayer.Character
		local fov     = tonumber(Config.SilentAimFOV) or 150
		local maxDist = tonumber(Config.SilentAimMaxDist) or 500
		local mouse   = UserInputService:GetMouseLocation()
		local camPos  = cam.CFrame.Position
		local best, bestPart, bestScore = nil, nil, math.huge
		for _, char in next, getTargets() do
			if char ~= myChar then
				local hum = slHumOf(char)
				if hum and hum.Health > 0 then
					local plr   = Players:GetPlayerFromCharacter(char)
					local okTgt = true
					if plr then
						if Config.SilentAimTeamCheck and isTeammate(plr) then okTgt = false end
					else
						okTgt = Config.SilentAimNPC ~= false
					end
					if okTgt then
						local part = silPartOf(char, Config.SilentAimPart)
						if part then
							local d3 = (part.Position - camPos).Magnitude
							if d3 <= maxDist then
								local sp, onScreen = cam:WorldToViewportPoint(part.Position)
								if onScreen then
									local dx, dy = sp.X - mouse.X, sp.Y - mouse.Y
									local d2 = math.sqrt(dx * dx + dy * dy)
									if d2 <= fov and d2 < bestScore then
										local visOk = true
										if Config.SilentAimVisibleOnly then
											visOk = visibleCached(part)
										end
										if visOk then
											bestScore = d2
											best, bestPart = char, part
										end
									end
								end
							end
						end
					end
				end
			end
		end
		if best then
			G.lastAimChar = best
			G.lastAimAt = os.clock()
		end
		return best, bestPart
	end
	local silMarker, silRing = nil, nil
	function silInitDrawings()
		if silMarker then return end
		pcall(function()
			if not Drawing or not Drawing.new then return end
			if _G.__Fill_SILENT_DRAW_MARK then
				pcall(function() _G.__Fill_SILENT_DRAW_MARK:Remove() end)
				_G.__Fill_SILENT_DRAW_MARK = nil
			end
			if _G.__Fill_SILENT_DRAW_RING then
				pcall(function() _G.__Fill_SILENT_DRAW_RING:Remove() end)
				_G.__Fill_SILENT_DRAW_RING = nil
			end
			silRing = Drawing.new("Circle")
			silRing.Thickness = 1
			silRing.Filled    = false
			silRing.Transparency = 1
			silRing.Color     = accentColor()
			silRing.Visible   = false
			silMarker = Drawing.new("Circle")
			silMarker.Thickness = 1.5
			silMarker.Filled    = false
			silMarker.Transparency = 0.85
			silMarker.Radius    = 26
			silMarker.Color     = accentColor()
			silMarker.Visible   = false
			_G.__Fill_SILENT_DRAW_RING = silRing
			_G.__Fill_SILENT_DRAW_MARK = silMarker
		end)
	end
	task.spawn(function()
		while slAlive() do
			task.wait(0.03)
			if States.SilentAim then
				local t, p = silPick()
				G.SilentTarget, G.SilentTargetPart = t, p
				if p then
					if Config.SilentAimIgnoreWalls and not Config.SilentAimVisibleOnly then
						G.SilentTargetVisible = visibleCached(p)
					else
						G.SilentTargetVisible = true
					end
				else
					G.SilentTargetVisible = nil
				end
				if Config.SilentAimExpand ~= false then
					local now = os.clock()
					if now - (G.silExpandAt or 0) >= 0.25 then
						G.silExpandAt = now
						pcall(function()
							for _, ch in next, getTargets() do
								silExpandHitbox(ch)
							end
						end)
					end
				end
			else
				G.SilentTarget, G.SilentTargetPart = nil, nil
				G.SilentTargetVisible = nil
			end
			if Config.SilentAimShowTarget and States.SilentAim then
				silInitDrawings()
				local cam = getCamera()
				if silRing and cam then
					local mouse = UserInputService:GetMouseLocation()
					silRing.Position = Vector2.new(mouse.X, mouse.Y)
					silRing.Radius   = tonumber(Config.SilentAimFOV) or 150
					silRing.Color    = accentColor()
					silRing.Visible  = true
				end
				if silMarker and cam and G.SilentTargetPart then
					local sp, onScreen = cam:WorldToViewportPoint(G.SilentTargetPart.Position)
					silMarker.Position = Vector2.new(sp.X, sp.Y)
					silMarker.Color    = accentColor()
					silMarker.Visible  = onScreen
				elseif silMarker then
					silMarker.Visible = false
				end
			else
				if silMarker then silMarker.Visible = false end
				if silRing then silRing.Visible = false end
			end
		end
	end)
	local silKeywords = {
		"fire", "shoot", "shot", "gun", "weapon", "attack", "hit", "damage", "dmg",
		"bullet", "aim", "projectile", "proj", "combat", "ray", "trace", "melee",
		"swing", "slash", "stab", "trigger", "click", "cast", "mouse", "deal",
		"strike", "punch", "blast", "arrow", "tracer", "penetrat",
	}
	local silBlocked = {
		"chat", "message", "move", "movement", "walk", "sprint", "jump", "crouch",
		"inventory", "buy", "purchase", "shop", "trade", "equip", "unequip",
		"sound", "music", "volume", "setting", "admin", "kick", "ban", "teleport",
		"vote", "report", "friend", "party", "emote", "animation", "ride", "seat",
		"place", "build", "deploy", "spawn", "camera",
	}
	local silRS = game:GetService("ReplicatedStorage")
	function silMatchList(s, list)
		if not s or s == "" then return false end
		s = s:lower()
		for _, k in next, list do
			if s:find(k, 1, true) then return true end
		end
		return false
	end
	function silHasKeyword(s) return silMatchList(s, silKeywords) end
	function silIsBlocked(s) return silMatchList(s, silBlocked) end
	function silLooksLikeShot(args, n)
		local far, unit, inst = 0, 0, 0
		local function countValue(v)
			local t = typeof(v)
			if t == "Vector3" then
				if v.Magnitude <= 2.5 then unit = unit + 1 else far = far + 1 end
			elseif t == "Ray" or t == "CFrame" then
				far = far + 1
			elseif t == "Instance" then
				if v:IsA("BasePart") or v:IsA("Model") or v:IsA("Humanoid") then
					inst = inst + 1
				end
			end
		end
		for i = 1, n do
			local v = args[i]
			countValue(v)
			if typeof(v) == "table" then
				for _, vv in next, v do countValue(vv) end
			end
		end
		return (unit >= 1 and far >= 1) or unit >= 2 or (inst >= 1 and far >= 1)
	end
	function silIsWeaponRemote(inst, args, n)
		if typeof(inst) ~= "Instance" then return false end
		if not (inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction")
			or inst:IsA("UnreliableRemoteEvent")) then
			return false
		end
		if silIsBlocked(inst.Name) then return false end
		if silHasKeyword(inst.Name) then return true end
		local node = inst.Parent
		for _ = 1, 4 do
			if not node or node == game then break end
			if node:IsA("Tool") then return true end
			if node == LocalPlayer.Character then return true end
			if silIsBlocked(node.Name) then return false end
			if silHasKeyword(node.Name) then return true end
			node = node.Parent
		end
		if inst:IsDescendantOf(silRS) and silLooksLikeShot(args, n) then
			local pnode = inst.Parent
			for _ = 1, 5 do
				if not pnode or pnode == game then break end
				if silIsBlocked(pnode.Name) then return false end
				pnode = pnode.Parent
			end
			return true
		end
		return false
	end
	function silRayOriginDir(origin, dir, targetPos)
		local ignoreWalls = Config.SilentAimIgnoreWalls ~= false
		local newOrigin = origin
		local mag = dir and dir.Magnitude or 0
		if mag < 1 then mag = 1000 end
		local newDir = (targetPos - origin)
		if newDir.Magnitude < 0.001 then
			return origin, dir
		end
		newDir = newDir.Unit * mag
		if ignoreWalls and G.SilentTargetVisible == false then
			newOrigin = targetPos - newDir.Unit * 4
			newDir = targetPos - newOrigin
		end
		return newOrigin, newDir
	end
	function silTargetChar()
		local ch = G.SilentTarget
		if ch and ch.Parent then return ch end
		local p = G.SilentTargetPart
		return p and getCharacterFromTarget(p) or nil
	end
	function silRewriteValue(v, origin, targetPos, targetPart, hasDir)
		local t = typeof(v)
		if t == "Vector3" then
			local mag = v.Magnitude
			if mag <= 0.001 then return v end
			local d = targetPos - origin
			if mag <= 2.5 then
				if d.Magnitude > 0.001 then
					return d.Unit * math.max(mag, 1)
				end
			elseif hasDir then
				return targetPos
			elseif d.Magnitude > 0.001 then
				return d.Unit * math.max(mag, d.Magnitude)
			end
		elseif t == "CFrame" then
			if (v.Position - targetPos).Magnitude > 0.1 then
				local cam = workspace.CurrentCamera
				local my = LocalPlayer.Character
				local root = my and my:FindFirstChild("HumanoidRootPart")
				local nearCam  = cam and (v.Position - cam.CFrame.Position).Magnitude <= 25
				local nearRoot = root and (v.Position - root.Position).Magnitude <= 20
				if nearCam or nearRoot then
					return CFrame.lookAt(v.Position, targetPos)
				end
				return CFrame.new(targetPos) * (v - v.Position)
			end
		elseif t == "Ray" then
			local no, nd = silRayOriginDir(v.Origin, v.Direction, targetPos)
			if no ~= v.Origin or nd ~= v.Direction then
				return Ray.new(no, nd)
			end
		elseif t == "Instance" then
			local ch = silTargetChar()
			local my = LocalPlayer.Character
			if v:IsA("Humanoid") then
				if my and v:IsDescendantOf(my) then return v end
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hum then return hum end
			elseif v:IsA("Model") then
				local isChar = v:FindFirstChildOfClass("Humanoid") ~= nil
					or v:FindFirstChild("HumanoidRootPart") ~= nil
				if ch and isChar and v ~= my then return ch end
			elseif v:IsA("BasePart") then
				if my and v:IsDescendantOf(my) then return v end
				local cam = workspace.CurrentCamera
				if cam and v:IsDescendantOf(cam) then return v end
				if ch and v:IsDescendantOf(ch) then return targetPart or v end
				if targetPart and not v:IsDescendantOf(LocalPlayer) then
					return targetPart
				end
			end
		elseif t == "table" then
			for k, vv in next, v do
				if type(k) == "number" then
					v[k] = silRewriteValue(vv, origin, targetPos, targetPart, hasDir)
				end
			end
			return v
		end
		return v
	end
	function silRewriteArgs(args, n, targetPos, targetPart)
		local cam = workspace.CurrentCamera
		local origin = cam and cam.CFrame.Position or Vector3.new(0, 0, 0)
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local originIndex = nil
		for i = 1, n do
			local v = args[i]
			if typeof(v) == "Vector3" and v.Magnitude > 2.5 then
				local nearCam  = (v - origin).Magnitude <= 30
				local nearRoot = myRoot ~= nil and (v - myRoot.Position).Magnitude <= 20
				if nearCam or nearRoot then
					originIndex = i
					origin = v
					break
				end
			end
		end
		local hasDir = false
		for i = 1, n do
			local v = args[i]
			if typeof(v) == "Vector3" and v.Magnitude > 0.001 and v.Magnitude <= 2.5 then
				hasDir = true
				break
			elseif typeof(v) == "table" then
				for _, vv in next, v do
					if typeof(vv) == "Vector3" and vv.Magnitude > 0.001 and vv.Magnitude <= 2.5 then
						hasDir = true
						break
					end
				end
				if hasDir then break end
			end
		end
		for i = 1, n do
			if i ~= originIndex then
				args[i] = silRewriteValue(args[i], origin, targetPos, targetPart, hasDir)
			end
		end
		return args
	end
	G.silSeenRemotes = G.silSeenRemotes or {}
	function silTypeName(v)
		local t = typeof(v)
		if t == "Instance" then
			return "Instance(" .. v.ClassName .. ":" .. v.Name .. ")"
		elseif t == "Vector3" then
			return string.format("Vector3(%.1f)", v.Magnitude)
		elseif t == "CFrame" then
			return "CFrame"
		end
		return t
	end
	function silLogRemote(method, inst, ...)
		local ok, path = pcall(function() return inst:GetFullName() end)
		path = ok and path or tostring(inst and inst.Name or "Unknown")
		local key = method .. ":" .. path
		if G.silSeenRemotes[key] then return end
		G.silSeenRemotes[key] = true
		local c = 0
		for _ in next, G.silSeenRemotes do c = c + 1 end
		if c > 60 then return end
		local n = select("#", ...)
		local parts = {}
		for i = 1, math.min(n, 8) do
			parts[i] = silTypeName((select(i, ...)))
		end
		print("[FILL] " .. method .. " " .. path .. " (" .. table.concat(parts, ", ") .. ")")
	end
	function silRayIsShot(origin, dir)
		local cam = workspace.CurrentCamera
		if not cam or not origin or not dir or dir.Magnitude < 0.5 then return false end
		if dir.Unit:Dot(cam.CFrame.LookVector) < 0.3 then return false end
		local camPos = cam.CFrame.Position
		if (origin - camPos).Magnitude <= 25 then return true end
		local myChar = LocalPlayer.Character
		local root = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if root and (origin - root.Position).Magnitude <= 15 then return true end
		return false
	end
	function silRoll()
		local chance = tonumber(Config.SilentAimHitChance) or 100
		if chance >= 100 then return true end
		local now = os.clock()
		if G.silRollAt and now - G.silRollAt < 0.08 then
			return G.silRollPass == true
		end
		G.silRollAt = now
		G.silRollPass = math.random(1, 100) <= chance
		return G.silRollPass
	end
	function silInstallHook()
		if G.SilentHookInstalled then return end
		local ok = pcall(function()
			if type(_G.__Fill_SILENT_OLD) == "function" then
				pcall(function() hookmetamethod(game, "__namecall", _G.__Fill_SILENT_OLD) end)
				_G.__Fill_SILENT_OLD = nil
			end
			local old
			old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
				local method = getnamecallmethod()
				if checkcaller() or not States.SilentAim or G.silentBusy then
					return old(self, ...)
				end
				local n = select("#", ...)
				if n == 0 then return old(self, ...) end
				local mode = Config.SilentAimMode or "Both"
				local part = G.SilentTargetPart
				if (method == "Raycast" or method == "FindPartOnRay"
					or method == "FindPartOnRayWithIgnoreList"
					or method == "FindPartOnRayWithWhitelist")
					and self == Workspace and mode ~= "Remote" and part then
					if not silRoll() then return old(self, ...) end
					local args = table.pack(...)
					if method == "Raycast" then
						local origin, dir = args[1], args[2]
						if typeof(origin) == "Vector3" and typeof(dir) == "Vector3"
							and silRayIsShot(origin, dir) then
							local no, nd = silRayOriginDir(origin, dir, part.Position)
							args[1], args[2] = no, nd
							silLog("raycast -> " .. tostring(G.SilentTarget and G.SilentTarget.Name))
						end
					else
						local ray = args[1]
						if typeof(ray) == "Ray" and silRayIsShot(ray.Origin, ray.Direction) then
							local no, nd = silRayOriginDir(ray.Origin, ray.Direction, part.Position)
							args[1] = Ray.new(no, nd)
							silLog(method .. " -> " .. tostring(G.SilentTarget and G.SilentTarget.Name))
						end
					end
					return old(self, table.unpack(args, 1, args.n))
				end
				if (method == "Spherecast" or method == "Blockcast" or method == "Shapecast")
					and self == Workspace and mode ~= "Remote" and part then
					if not silRoll() then return old(self, ...) end
					local args = table.pack(...)
					local origin, dir = args[1], args[3]
					local originPos = typeof(origin) == "CFrame" and origin.Position or origin
					if typeof(originPos) == "Vector3" and typeof(dir) == "Vector3"
						and silRayIsShot(originPos, dir) then
						local no, nd = silRayOriginDir(originPos, dir, part.Position)
						if typeof(origin) == "CFrame" then
							args[1] = CFrame.new(no) * (origin - origin.Position)
						else
							args[1] = no
						end
						args[3] = nd
						silLog(method .. " -> " .. tostring(G.SilentTarget and G.SilentTarget.Name))
					end
					return old(self, table.unpack(args, 1, args.n))
				end
				if (method == "FireServer" or method == "InvokeServer") and mode ~= "Raycast" then
					local args = table.pack(...)
					if Config.SilentAimDebug then
						pcall(silLogRemote, method, self, table.unpack(args, 1, args.n))
					end
					if part and silIsWeaponRemote(self, args, args.n) then
						if not silRoll() then return old(self, ...) end
						local okr = pcall(silRewriteArgs, args, args.n, part.Position, part)
						if not okr then return old(self, ...) end
						silLog(method .. " " .. tostring(self.Name) .. " -> "
							.. tostring(G.SilentTarget and G.SilentTarget.Name))
						return old(self, table.unpack(args, 1, args.n))
					end
				end
				return old(self, ...)
			end))
			if old then G.SilentHookInstalled = true end
		end)
		if not ok then
			warn("[FILL] namecall hook failed - Raycast interception disabled")
		end
	end
	silInstallHook()
	print("[FILL] silent aim " .. (G.SilentHookInstalled and "hook installed" or "hook UNAVAILABLE (executor)"))
	task.spawn(function()
		while task.wait(0.5) do
			if not slAlive() then break end
			local ok = pcall(function()
				if not States.AutoEquip then return end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not char or not hum or hum.Health <= 0 then return end
				if char:FindFirstChildOfClass("Tool") then return end
				local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
				if not backpack then return end
				local tool = backpack:FindFirstChildOfClass("Tool")
				if tool then
					hum:EquipTool(tool)
				end
			end)
			if not ok then
			end
		end
	end)
	G.dodgeParts, G.dodgeIndex, G.dodgeCount = {}, {}, 0
	function dodgeTrack(obj)
		if G.dodgeIndex[obj] then return end
		if obj:IsA("BasePart") and not obj.Anchored then
			G.dodgeCount = G.dodgeCount + 1
			G.dodgeParts[G.dodgeCount] = obj
			G.dodgeIndex[obj] = G.dodgeCount
		end
	end
	function dodgeUntrack(obj)
		local i = G.dodgeIndex[obj]
		if not i then return end
		G.dodgeIndex[obj] = nil
		local last = G.dodgeCount
		local moved = G.dodgeParts[last]
		G.dodgeParts[i] = moved
		G.dodgeParts[last] = nil
		G.dodgeCount = last - 1
		if moved and moved ~= obj then G.dodgeIndex[moved] = i end
	end
	for _, obj in next, Workspace:GetDescendants() do
		if obj:IsA("BasePart") and not obj.Anchored then
			dodgeTrack(obj)
		end
	end
	Fill_ON(Workspace.DescendantAdded):Connect(function(obj)
		if obj:IsA("BasePart") then dodgeTrack(obj) end
	end)
	Fill_ON(Workspace.DescendantRemoving):Connect(function(obj)
		if obj:IsA("BasePart") then dodgeUntrack(obj) end
	end)
	function dodgeProjectiles()
		if not States.AntiAim then return end
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		for i = 1, G.dodgeCount do
			local obj = G.dodgeParts[i]
			if obj and obj.Parent and obj.Size.Magnitude < 6 then
				local vel = obj.AssemblyLinearVelocity
				if vel.Magnitude > 60 then
					local offset = hrp.Position - obj.Position
					if offset.Magnitude < 40 and vel.Unit:Dot(offset.Unit) > 0.7 then
						local side = hrp.CFrame.RightVector * ((obj.Position.X > hrp.Position.X) and -1 or 1)
						hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + side * 45
						return
					end
				end
			end
		end
	end
	task.spawn(function()
		while task.wait(0.15) do
			if not slAlive() then break end
			pcall(dodgeProjectiles)
		end
	end)
	local hitboxSaved = {}
	function setHitbox(target, on)
		local hrp = target:FindFirstChild("HumanoidRootPart") or slPartOf(target)
		if not hrp then return end
		if on then
			if not hitboxSaved[hrp] then
				hitboxSaved[hrp] = {
					Size = hrp.Size,
					Transparency = hrp.Transparency,
					Color = hrp.Color,
					Material = hrp.Material,
					CanCollide = hrp.CanCollide,
				}
			end
			hrp.Size = Vector3.new(11, 11, 11)
			hrp.Transparency = 0.55
			hrp.Color = accentColor()
			hrp.Material = Enum.Material.Neon
			hrp.CanCollide = false
		else
			local saved = hitboxSaved[hrp]
			if saved then
				hrp.Size = saved.Size
				hrp.Transparency = saved.Transparency
				hrp.Color = saved.Color
				hrp.Material = saved.Material
				hrp.CanCollide = saved.CanCollide
				hitboxSaved[hrp] = nil
			end
		end
	end
	task.spawn(function()
		while task.wait(0.5) do
			if not slAlive() then break end
			if States.Hitbox then
				for _, target in next, getTargets() do
					pcall(setHitbox, target, true)
				end
			elseif next(hitboxSaved) then
				for hrp in next, hitboxSaved do
					if hrp and hrp.Parent then
						local saved = hitboxSaved[hrp]
						pcall(function()
							hrp.Size = saved.Size
							hrp.Transparency = saved.Transparency
							hrp.Color = saved.Color
							hrp.Material = saved.Material
							hrp.CanCollide = saved.CanCollide
						end)
					end
				end
				hitboxSaved = {}
			end
		end
	end)
	local customAimImage = mk("ImageLabel", {
		Name = "CustomAim",
		Size = UDim2.new(0, 90, 0, 90),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://15255895059",
		ImageColor3 = accentColor(),
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		ZIndex = 62,
	}, G.ScreenGui)
	Fill_ON(UserInputService.InputChanged):Connect(function(input)
		if States.CustomAim and input.UserInputType == Enum.UserInputType.MouseMovement then
			local mp = UserInputService:GetMouseLocation()
			customAimImage.Position = UDim2.new(0, mp.X, 0, mp.Y)
		end
	end)
	function hexLineColor()
		local c = Config.HexLineColor
		if type(c) == "table" and #c == 3 then
			return Color3.fromRGB(c[1], c[2], c[3])
		end
		return accentColor()
	end
	function hexBgColor()
		local c = Config.HexBgColor
		if type(c) == "table" and #c == 3 then
			return Color3.fromRGB(c[1], c[2], c[3])
		end
		return Color3.fromRGB(0, 0, 0)
	end
	G.hexFrame = nil
	G.hexLines = nil
	G.hexBg = nil
	G.hexRot = 0
	function buildHexagon()
		if G.hexFrame then
			G.hexFrame:Destroy()
			G.hexFrame = nil
		end
		local size = Config.HexSize or 120
		local thickness = Config.HexLineThickness or 2
		local color = hexLineColor()
		G.hexFrame = mk("Frame", {
			Name = "Fill_HexReticle",
			Size = UDim2.new(0, size, 0, size),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 55,
		}, G.ScreenGui)
		G.hexBg = mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = hexBgColor(),
			BackgroundTransparency = Config.HexBgTransparency or 0.8,
			BorderSizePixel = 0,
			ZIndex = 54,
		}, G.hexFrame)
		corner(G.hexBg, 9999)
		G.hexLines = mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 56,
		}, G.hexFrame)
		local radius = size / 2
		for i = 0, 5 do
			local a1 = math.rad(i * 60 - 90)
			local a2 = math.rad((i + 1) * 60 - 90)
			local x1, y1 = radius + radius * math.cos(a1), radius + radius * math.sin(a1)
			local x2, y2 = radius + radius * math.cos(a2), radius + radius * math.sin(a2)
			local dx, dy = x2 - x1, y2 - y1
			local length = math.sqrt(dx * dx + dy * dy)
			local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
			local line = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(0, length, 0, thickness),
				Position = UDim2.new(0, mx, 0, my),
				Rotation = math.deg(math.atan2(dy, dx)),
				BackgroundColor3 = color,
				BackgroundTransparency = Config.HexTransparency or 0,
				BorderSizePixel = 0,
				ZIndex = 56,
			}, G.hexLines)
			stroke(line, color, 1, Config.HexTransparency or 0)
		end
	end
	function updateHexagon()
		if G.hexLines then
			local color = hexLineColor()
			for _, child in next, G.hexLines:GetChildren() do
				if child:IsA("Frame") then
					child.BackgroundColor3 = color
					child.BackgroundTransparency = Config.HexTransparency or 0
					local st = child:FindFirstChildOfClass("UIStroke")
					if st then
						st.Color = color
						st.Transparency = Config.HexTransparency or 0
					end
				end
			end
		end
		if G.hexBg then
			G.hexBg.BackgroundColor3 = hexBgColor()
			G.hexBg.BackgroundTransparency = Config.HexBgTransparency or 0.8
		end
		if G.hexFrame then
			G.hexFrame.Size = UDim2.new(0, Config.HexSize or 120, 0, Config.HexSize or 120)
		end
	end
	buildHexagon()
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		if not G.hexFrame then return end
		if not States.Hexagon then
			if G.hexFrame.Visible then G.hexFrame.Visible = false end
			return
		end
		G.hexFrame.Visible = true
		G.hexRot = (G.hexRot + (Config.HexSpeed or 60) * dt) % 360
		G.hexFrame.Rotation = G.hexRot
		local mp = UserInputService:GetMouseLocation()
		G.hexFrame.Position = UDim2.new(0, mp.X, 0, mp.Y)
	end)
	onAccent(function()
		if not Config.HexLineColor then updateHexagon() end
	end)
	G.flySpeed = 50
	G.flyConnection = nil
	G.flyNoClip = nil
	G.flyBV = nil
	G.flyBG = nil
	function disableFly()
		if G.flyConnection then G.flyConnection:Disconnect() G.flyConnection = nil end
		if G.flyNoClip then G.flyNoClip:Disconnect() G.flyNoClip = nil end
		if G.flyBV then G.flyBV:Destroy() G.flyBV = nil end
		if G.flyBG then G.flyBG:Destroy() G.flyBG = nil end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = false
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
	end
	function enableFly()
		disableFly()
		local char = LocalPlayer.Character
		if not char then return end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		hum.PlatformStand = true
		G.flyBV = mk("BodyVelocity", {
			Name = "Fill_FlyBV",
			MaxForce = Vector3.new(math.huge, math.huge, math.huge),
			Velocity = Vector3.zero,
			P = 10000,
		}, hrp)
		G.flyBG = mk("BodyGyro", {
			Name = "Fill_FlyBG",
			MaxTorque = Vector3.new(math.huge, math.huge, math.huge),
			CFrame = hrp.CFrame,
			P = 20000,
			D = 500,
		}, hrp)
		G.flyNoClip = Fill_ON(RunService.Stepped):Connect(function()
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end)
		G.flyConnection = Fill_ON(RunService.RenderStepped):Connect(function(dt)
			if not hrp.Parent or not hum.Parent or hum.Health <= 0 then return end
			if not G.flyBV or not G.flyBG then return end
			local cam = getCamera()
			local look = cam.CFrame.LookVector
			local right = cam.CFrame.RightVector
			local typing = UserInputService:GetFocusedTextBox() ~= nil
			local f, r = 0, 0
			if not typing then
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then f = f + 1 end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then f = f - 1 end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then r = r + 1 end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then r = r - 1 end
			end
			local dir = look * f + right * r
			if not typing then
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
			end
			if dir.Magnitude > 1 then dir = dir.Unit end
			local targetVelocity = dir * G.flySpeed
			if f == 0 and r == 0 and dir.Magnitude < 0.01 then
				targetVelocity = Vector3.zero
			end
			G.flyBV.Velocity = G.flyBV.Velocity:Lerp(targetVelocity, math.clamp(dt * 12, 0, 1))
			G.flyBG.MaxTorque = States.Spin and Vector3.zero or Vector3.new(math.huge, math.huge, math.huge)
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.01 then
				G.flyBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
			end
		end)
	end
	function SetFly(on)
		States.Fly = on
		if on then enableFly() else disableFly() end
		pcall(function() applyFlyCamera() end)
	end
	G.SavedJumpPower = 50
	G.SavedWalkSpeed = 16
	G.SpeedValue = 16
	function applySpeed(v)
		G.SpeedValue = v
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = v end
	end
	function applyJump(v)
		G.SavedJumpPower = v
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = v
		end
	end
	function applyGravity(on)
		States.Gravity = on
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = on and 110 or G.SavedJumpPower
		end
		pcall(function() Workspace.Gravity = on and 90 or 196.2 end)
	end
	Fill_ON(LocalPlayer.CharacterAdded):Connect(function(char)
		task.wait(0.4)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = States.Gravity and 110 or G.SavedJumpPower
			hum.WalkSpeed = G.SpeedValue
		end
		if States.Gravity then pcall(function() Workspace.Gravity = 90 end) end
		if States.Fly then
			task.wait(0.4)
			enableFly()
		end
		if States.ChinaHat then
			task.wait(0.4)
			equipChinaHat(char)
		end
		if Config.WingsEquipped then
			task.wait(0.4)
			pcall(function()
				char:SetAttribute("FillWings", true)
				buildWings(char)
			end)
			if G.BroadcastWings then pcall(G.BroadcastWings, true) end
		end
		if Config.HaloEquipped then
			task.wait(0.4)
			pcall(function()
				char:SetAttribute("FillHalo", true)
				buildHalo(char)
			end)
		end
		if Config.BootsEquipped then
			task.wait(0.4)
			pcall(function()
				char:SetAttribute("FillBoots", true)
				buildBoots(char)
			end)
			pcall(applyBootsSpeed, true)
		end
		if Config.OrbEquipped then
			task.wait(0.4)
			pcall(function()
				char:SetAttribute("FillOrb", true)
				buildOrb(char)
			end)
		end
		if Config.CapeEquipped then
			task.wait(0.4)
			pcall(function()
				char:SetAttribute("FillCape", true)
				buildCape(char)
			end)
		end
		if States.TrailEffect then
			task.wait(0.4)
			applyTrail(true)
		end
		if States.DeathScreen then hideDeathScreen() end
		task.wait(0.4)
		updateWeather()
	end)
	function createJumpCircle(position)
		local circle = mk("Part", {
			Name = "Fill_JumpCircle",
			Size = Vector3.new(0.4, 0.1, 0.4),
			Shape = Enum.PartType.Cylinder,
			CanCollide = false,
			Anchored = true,
			Massless = true,
			Transparency = 0.15,
			Color = accentColor(),
			Material = Enum.Material.Neon,
			CFrame = CFrame.new(position.X, position.Y + 0.2, position.Z) * CFrame.Angles(0, 0, math.rad(90)),
		}, Workspace)
		mk("CylinderMesh", {Parent = circle}, nil)
		coroutine.wrap(function()
			for t = 0, 1, 0.05 do
				local size = 0.6 + 8 * t
				circle.Size = Vector3.new(size, 0.1, size)
				circle.Transparency = 0.15 + t * 0.85
				circle.CFrame = CFrame.new(position.X, position.Y + 0.2, position.Z) * CFrame.Angles(0, 0, math.rad(90))
				task.wait(0.04)
			end
			circle:Destroy()
		end)()
	end
	function bindJumpCircle(char)
		local hum = char:WaitForChild("Humanoid", 8)
		if not hum then return end
		Fill_ON(hum.StateChanged):Connect(function(_, newState)
			if States.JumpCircle and newState == Enum.HumanoidStateType.Jumping then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then createJumpCircle(hrp.Position) end
			end
		end)
	end
	if LocalPlayer.Character then bindJumpCircle(LocalPlayer.Character) end
	Fill_ON(LocalPlayer.CharacterAdded):Connect(bindJumpCircle)
	function applyFullBright(on)
		pcall(function()
			if on then
				Lighting.Brightness = 5
				Lighting.Ambient = Color3.fromRGB(255, 255, 255)
				Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
				Lighting.ClockTime = 12
				Lighting.FogEnd = 100000
			else
				Lighting.Brightness = Config.Brightness or 2
				Lighting.Ambient = Color3.fromRGB(70, 70, 70)
				Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
				Lighting.ClockTime = Config.ClockTime or 14
				Lighting.FogEnd = Config.FogEnd or 1000
			end
		end)
	end
	G.savedFog = {End = 1000, Start = 0, Color = Color3.fromRGB(192, 192, 192)}
	function applyNoFog(on)
		pcall(function()
			if on then
				G.savedFog.End = Lighting.FogEnd
				G.savedFog.Start = Lighting.FogStart
				G.savedFog.Color = Lighting.FogColor
				Lighting.FogEnd = 1e6
				Lighting.FogStart = 1e6
			else
				Lighting.FogEnd = G.savedFog.End
				Lighting.FogStart = G.savedFog.Start
				Lighting.FogColor = G.savedFog.Color
			end
		end)
	end
	function applySky(on)
		pcall(function()
			local sky = Lighting:FindFirstChild("Fill_Sky")
			if sky then sky:Destroy() end
			if on then
				local s = Instance.new("Sky")
				s.Name = "Fill_Sky"
				s.SkyboxBk = "rbxassetid://159454299"
				s.SkyboxDn = "rbxassetid://159454296"
				s.SkyboxFt = "rbxassetid://159454293"
				s.SkyboxLf = "rbxassetid://159454286"
				s.SkyboxRt = "rbxassetid://159454300"
				s.SkyboxUp = "rbxassetid://159454288"
				s.SunAngularSize = 20
				s.MoonAngularSize = 15
				s.Parent = Lighting
			end
		end)
	end
	function applyPostEffect(name, on, class, props)
		pcall(function()
			local existing = Lighting:FindFirstChild(name)
			if existing then existing:Destroy() end
			if on then
				local fx = Instance.new(class)
				fx.Name = name
				for k, v in next, props do fx[k] = v end
				fx.Parent = Lighting
			end
		end)
	end
	local vignetteFrame = nil
	function applyVignette(on)
		if on and not vignetteFrame then
			vignetteFrame = mk("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 5,
			}, G.ScreenGui)
			mk("ImageLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = "rbxassetid://5554236805",
				ImageColor3 = accentColor(),
				ImageTransparency = 0.35,
				ScaleType = Enum.ScaleType.Stretch,
			}, vignetteFrame)
		elseif not on and vignetteFrame then
			vignetteFrame:Destroy()
			vignetteFrame = nil
		end
	end
	local motionConn = nil
	function applyMotionBlur(on)
		if on and not motionConn then
			motionConn = Fill_ON(RunService.RenderStepped):Connect(function()
				pcall(function()
					local blur = Lighting:FindFirstChild("Fill_MotionBlur")
					if not blur then
						blur = mk("BlurEffect", {Name = "Fill_MotionBlur", Size = 0}, Lighting)
					end
					local cam = getCamera()
					blur.Size = math.clamp((cam.CFrame.Position - cam.CFrame.Position).Magnitude, 0, 0)
					blur.Size = 3
				end)
			end)
		elseif not on and motionConn then
			motionConn:Disconnect()
			motionConn = nil
			pcall(function()
				local blur = Lighting:FindFirstChild("Fill_MotionBlur")
				if blur then blur:Destroy() end
			end)
		end
	end
	local trailPart = nil
	function applyTrail(on)
		if trailPart and trailPart.Parent then
			trailPart:Destroy()
			trailPart = nil
		end
		if not on then return end
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		trailPart = mk("Part", {
			Name = "Fill_Trail",
			Size = Vector3.new(1, 2, 1),
			Transparency = 1,
			CanCollide = false,
			Massless = true,
			Anchored = false,
			CFrame = hrp.CFrame,
		}, char)
		mk("Attachment", {Position = Vector3.new(0, 0.9, 0)}, trailPart)
		mk("Attachment", {Position = Vector3.new(0, -0.9, 0)}, trailPart)
		local a0 = trailPart:FindFirstChildOfClass("Attachment")
		local attachments = trailPart:GetChildren()
		local attachmentsList = {}
		for _, a in next, attachments do
			if a:IsA("Attachment") then table.insert(attachmentsList, a) end
		end
		local trail = mk("Trail", {
			Attachment0 = attachmentsList[1],
			Attachment1 = attachmentsList[2],
			Lifetime = 1.1,
			MinLength = 0,
			Color = ColorSequence.new(accentColor()),
			LightEmission = 1,
			FaceCamera = true,
		}, trailPart)
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		mk("WeldConstraint", {Part0 = hrp, Part1 = trailPart}, trailPart)
	end
	local rainbowConn = nil
	local rainbowHue = 0
	function startRainbow()
		if rainbowConn then return end
		rainbowConn = Fill_ON(RunService.RenderStepped):Connect(function(dt)
			if not States.RainbowAccent then return end
			rainbowHue = (rainbowHue + dt * 0.18) % 1
			local c = Color3.fromHSV(rainbowHue, 0.85, 1)
			G.RainbowColor = {math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)}
			fireAccent()
		end)
	end
	function stopRainbow()
		if rainbowConn then
			rainbowConn:Disconnect()
			rainbowConn = nil
		end
		G.RainbowColor = nil
		pcall(fireAccent)
	end
	task.spawn(function()
		while true do
			if not slAlive() then break end
			task.wait(0.08)
			if States.GlowPulse then
				local pulse = (math.sin(os.clock() * 3) + 1) / 2
				windowStroke.Transparency = 0.1 + pulse * 0.45
			else
				windowStroke.Transparency = 0.35
			end
		end
	end)
	local savedMaterials = {}
	function saveMaterials()
		if next(savedMaterials) then return end
		local char = LocalPlayer.Character
		for _, obj in next, Workspace:GetDescendants() do
			if obj:IsA("BasePart") and not (char and obj:IsDescendantOf(char)) then
				savedMaterials[obj] = {
					Material = obj.Material,
					Color = obj.Color,
					Transparency = obj.Transparency,
					Reflectance = obj.Reflectance,
				}
			end
		end
	end
	function restoreMaterials()
		for obj, data in next, savedMaterials do
			if obj and obj.Parent then
				pcall(function()
					obj.Material = data.Material
					obj.Color = data.Color
					obj.Transparency = data.Transparency
					obj.Reflectance = data.Reflectance
				end)
			end
		end
		savedMaterials = {}
	end
	function updateWorldMaterials()
		local any = States.NeonWorld or States.GlassWorld or States.MetallicWorld or States.GhostWorld or States.RainbowWorld
		if not any then
			restoreMaterials()
			return
		end
		saveMaterials()
		for obj in next, savedMaterials do
			if obj and obj.Parent then
				pcall(function()
					if States.NeonWorld then
						obj.Material = Enum.Material.Neon
					elseif States.GlassWorld then
						obj.Material = Enum.Material.Glass
						obj.Transparency = math.max(obj.Transparency, 0.35)
						obj.Reflectance = 0.2
					elseif States.MetallicWorld then
						obj.Material = Enum.Material.Metal
						obj.Reflectance = 0.3
					elseif States.GhostWorld then
						obj.Transparency = math.max(obj.Transparency, 0.7)
					end
				end)
			end
		end
	end
	task.spawn(function()
		while true do
			if not slAlive() then break end
			task.wait(0.12)
			if States.RainbowWorld and next(savedMaterials) then
				local t = os.clock()
				pcall(function()
					for obj in next, savedMaterials do
						if obj and obj.Parent then
							obj.Color = Color3.fromHSV((t * 0.12) % 1, 0.9, 1)
						end
					end
				end)
			end
		end
	end)
	function updateWeather()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local rain = hrp:FindFirstChild("Fill_Rain")
		if States.RainEffect and not rain then
			rain = mk("ParticleEmitter", {
				Name = "Fill_Rain",
				Texture = "rbxassetid://241876428",
				Color = ColorSequence.new(Color3.fromRGB(170, 205, 255)),
				Size = NumberSequence.new(0.25),
				Transparency = NumberSequence.new(0.45),
				Lifetime = NumberRange.new(0.8, 1.2),
				Rate = 380,
				Speed = NumberRange.new(90, 130),
				SpreadAngle = Vector2.new(4, 4),
				Acceleration = Vector3.new(0, -220, 0),
				EmissionDirection = Enum.NormalId.Bottom,
				LightEmission = 0.5,
				Position = Vector3.new(0, 40, 0),
			}, hrp)
		elseif not States.RainEffect and rain then
			rain:Destroy()
		end
		local snow = hrp:FindFirstChild("Fill_Snow")
		if States.SnowEffect and not snow then
			snow = mk("ParticleEmitter", {
				Name = "Fill_Snow",
				Texture = "rbxassetid://241876428",
				Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.5),
					NumberSequenceKeypoint.new(1, 0.25),
				}),
				Transparency = NumberSequence.new(0.15),
				Lifetime = NumberRange.new(3, 5),
				Rate = 160,
				Speed = NumberRange.new(4, 10),
				SpreadAngle = Vector2.new(40, 40),
				Acceleration = Vector3.new(0, -12, 0),
				EmissionDirection = Enum.NormalId.Bottom,
				LightEmission = 0.6,
				Position = Vector3.new(0, 25, 0),
			}, hrp)
		elseif not States.SnowEffect and snow then
			snow:Destroy()
		end
		local fire = hrp:FindFirstChild("Fill_FireAura")
		if States.FireAura and not fire then
			fire = mk("ParticleEmitter", {
				Name = "Fill_FireAura",
				Texture = "rbxassetid://243098098",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 220, 60)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 110, 30)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 15, 0)),
				}),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 2.2),
					NumberSequenceKeypoint.new(1, 0.4),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.15),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Lifetime = NumberRange.new(0.7, 1.3),
				Rate = 70,
				Speed = NumberRange.new(3, 8),
				SpreadAngle = Vector2.new(180, 180),
				Acceleration = Vector3.new(0, 18, 0),
				LightEmission = 1,
			}, hrp)
		elseif not States.FireAura and fire then
			fire:Destroy()
		end
	end
	function updateWorldParticles()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local old = hrp:FindFirstChild("Fill_WorldParticles")
		if old then old:Destroy() end
		if not States.WorldParticles then return end
		local mode = tostring(Config.WorldParticlesMode or "Fireflies")
		local props
		if mode == "Snow" then
			props = {
				Name = "Fill_WorldParticles",
				Texture = "rbxassetid://241876428",
				Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.14),
					NumberSequenceKeypoint.new(1, 0.07),
				}),
				Transparency = NumberSequence.new(0.2),
				Lifetime = NumberRange.new(3, 5),
				Rate = 200,
				Speed = NumberRange.new(4, 9),
				SpreadAngle = Vector2.new(25, 25),
				Acceleration = Vector3.new(0, -14, 0),
				EmissionDirection = Enum.NormalId.Bottom,
				LightEmission = 0.45,
				Position = Vector3.new(0, 26, 0),
				RotSpeed = NumberRange.new(-40, 40),
			}
		elseif mode == "Rain" then
			props = {
				Name = "Fill_WorldParticles",
				Texture = "rbxassetid://241876428",
				Color = ColorSequence.new(Color3.fromRGB(170, 205, 255)),
				Size = NumberSequence.new(0.09),
				Transparency = NumberSequence.new(0.35),
				Lifetime = NumberRange.new(0.8, 1.2),
				Rate = 340,
				Speed = NumberRange.new(60, 90),
				SpreadAngle = Vector2.new(3, 3),
				Acceleration = Vector3.new(0, -180, 0),
				EmissionDirection = Enum.NormalId.Bottom,
				LightEmission = 0.5,
				Position = Vector3.new(0, 34, 0),
			}
		else
			props = {
				Name = "Fill_WorldParticles",
				Texture = "rbxassetid://241876428",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 255, 110)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 230, 90)),
				}),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.28),
					NumberSequenceKeypoint.new(0.5, 0.16),
					NumberSequenceKeypoint.new(1, 0.24),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.15),
					NumberSequenceKeypoint.new(0.8, 0.2),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Lifetime = NumberRange.new(4, 7),
				Rate = 28,
				Speed = NumberRange.new(0.5, 2.5),
				SpreadAngle = Vector2.new(180, 180),
				Acceleration = Vector3.new(0, 0.8, 0),
				LightEmission = 1,
				Position = Vector3.new(0, 7, 0),
				RotSpeed = NumberRange.new(-60, 60),
			}
		end
		mk("ParticleEmitter", props, hrp)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			if States.WorldParticles then
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if hrp and not hrp:FindFirstChild("Fill_WorldParticles") then
					pcall(updateWorldParticles)
				end
			end
		end
	end)
	local wetSaved = {}
	local function isFloorLike(obj)
		if not obj:IsA("BasePart") then return false end
		if not obj.Anchored then return false end
		local s = obj.Size
		if s.X < 8 or s.Z < 8 then return false end
		if s.Y > s.X or s.Y > s.Z then return false end
		if obj.Transparency >= 0.5 then return false end
		if obj.Material == Enum.Material.Neon then return false end
		return true
	end
	function updateWetFloor()
		if States.WetFloor then
			local char = LocalPlayer.Character
			for _, obj in next, Workspace:GetDescendants() do
				if not wetSaved[obj] and isFloorLike(obj) and not (char and obj:IsDescendantOf(char)) then
					wetSaved[obj] = {
						Material = obj.Material,
						Reflectance = obj.Reflectance,
						Transparency = obj.Transparency,
						Color = obj.Color,
					}
					pcall(function()
						obj.Material = Enum.Material.Glass
						obj.Reflectance = 0.55
						obj.Transparency = math.min(obj.Transparency + 0.04, 0.35)
					end)
				end
			end
			if not Lighting:FindFirstChild("Fill_WetFloor") then
				mk("ColorCorrectionEffect", {
					Name = "Fill_WetFloor",
					Contrast = 0.08,
					Saturation = 0.1,
					TintColor = Color3.fromRGB(225, 240, 255),
				}, Lighting)
			end
		else
			for obj, data in next, wetSaved do
				if obj and obj.Parent then
					pcall(function()
						obj.Material = data.Material
						obj.Reflectance = data.Reflectance
						obj.Transparency = data.Transparency
						obj.Color = data.Color
					end)
				end
			end
			wetSaved = {}
			local fx = Lighting:FindFirstChild("Fill_WetFloor")
			if fx then fx:Destroy() end
		end
	end
	task.spawn(function()
		while true do
			task.wait(3)
			if States.WetFloor then pcall(updateWetFloor) end
		end
	end)
	local scanFrame = nil
	function screenEffects()
		if States.Scanlines or States.CRT then
			if not scanFrame then
				scanFrame = mk("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					ZIndex = 4,
				}, G.ScreenGui)
				for i = 0, 160 do
					mk("Frame", {
						Size = UDim2.new(1, 0, 0, 1),
						Position = UDim2.new(0, 0, 0, i * 7),
						BackgroundColor3 = Color3.fromRGB(0, 0, 0),
						BackgroundTransparency = 0.88,
						BorderSizePixel = 0,
					}, scanFrame)
				end
			end
			scanFrame.Visible = true
		elseif scanFrame then
			scanFrame.Visible = false
		end
		local fx = {
			{name = "Fill_CRT", on = States.CRT, class = "ColorCorrectionEffect", props = {
				TintColor = Color3.fromRGB(220, 240, 255), Contrast = 0.12, Saturation = 0.35,
			}},
			{name = "Fill_NightVision", on = States.NightVision, class = "ColorCorrectionEffect", props = {
				TintColor = Color3.fromRGB(90, 255, 110), Contrast = 0.25, Saturation = 1, Brightness = 0.1,
			}},
			{name = "Fill_Thermal", on = States.ThermalVision, class = "ColorCorrectionEffect", props = {
				TintColor = Color3.fromRGB(255, 150, 60), Contrast = 0.5, Saturation = 1,
			}},
			{name = "Fill_Negative", on = States.Negative, class = "ColorCorrectionEffect", props = {
				Brightness = -1, Contrast = 1, Saturation = -1,
			}},
			{name = "Fill_Sepia", on = States.Sepia, class = "ColorCorrectionEffect", props = {
				TintColor = Color3.fromRGB(205, 175, 125), Saturation = -0.8, Contrast = 0.08, Brightness = 0.04,
			}},
			{name = "Fill_Grading", on = true, class = "ColorCorrectionEffect", props = {
				Contrast = Config.ColorContrast or 0,
				Saturation = Config.ColorSaturation or 0,
				TintColor = Color3.fromHSV(Config.ColorHue or 0, Config.ColorTint or 0, 1),
			}},
		}
		for _, item in ipairs(fx) do
			local existing = Lighting:FindFirstChild(item.name)
			if item.on then
				if not existing then
					local inst = Instance.new(item.class)
					inst.Name = item.name
					for k, v in next, item.props do inst[k] = v end
					inst.Parent = Lighting
				elseif item.name == "Fill_Grading" then
					existing.Contrast = Config.ColorContrast or 0
					existing.Saturation = Config.ColorSaturation or 0
					existing.TintColor = Color3.fromHSV(Config.ColorHue or 0, Config.ColorTint or 0, 1)
				end
			elseif existing then
				existing:Destroy()
			end
		end
	end
	local wireSelections = {}
	function updateWireframe()
		local char = LocalPlayer.Character
		if not States.Wireframe then
			if next(wireSelections) then
				for _, sel in next, wireSelections do
					if sel and sel.Parent then sel:Destroy() end
				end
				wireSelections = {}
			end
			return
		end
		for _, obj in next, Workspace:GetDescendants() do
			if obj:IsA("BasePart") and not (char and obj:IsDescendantOf(char)) then
				if not wireSelections[obj] then
					wireSelections[obj] = mk("SelectionBox", {
						Adornee = obj,
						Color3 = accentColor(),
						LineThickness = 0.02,
						SurfaceTransparency = 1,
					}, obj)
				end
			end
		end
	end
	task.spawn(function()
		while task.wait(1) do
			if not slAlive() then break end
			if States.Wireframe then updateWireframe() end
		end
	end)
	local shakeAmount = 0
	local shakeConn = nil
	function shakeCamera(amount)
		shakeAmount = math.max(shakeAmount, amount or 1)
		if shakeConn then return end
		shakeConn = Fill_ON(RunService.RenderStepped):Connect(function()
			if shakeAmount <= 0.02 then
				shakeConn:Disconnect()
				shakeConn = nil
				return
			end
			local cam = getCamera()
			local offset = Vector3.new(
				(math.random() - 0.5) * shakeAmount,
				(math.random() - 0.5) * shakeAmount,
				0
			)
			cam.CFrame = cam.CFrame * CFrame.new(offset)
			shakeAmount = shakeAmount * 0.86
		end)
	end
	local HitSounds = {
		{name = "Default",   id = "rbxassetid://5801257793"},
		{name = "Ding",      id = "rbxassetid://137874566525685"},
		{name = "Ping",      id = "rbxasset://sounds/electronicpingshort.wav"},
		{name = "Snap",      id = "rbxasset://sounds/snap.wav"},
		{name = "Click",     id = "rbxasset://sounds/clickfast.wav"},
		{name = "Bass",      id = "rbxasset://sounds/bass.mp3"},
		{name = "Classic",   id = "rbxassetid://12221967"},
		{name = "Success",   id = "rbxassetid://12222225"},
		{name = "Skeet",     id = "rbxassetid://4817809188"},
		{name = "Neverlose", id = "rbxassetid://8726881116"},
		{name = "Metal",     id = "rbxassetid://12221967"},
		{name = "Sword",     id = "rbxassetid://12222225"},
	}
	local DeathSounds = {
		{name = "None",      id = ""},
		{name = "Default",   id = "rbxassetid://5801257793"},
		{name = "Skeet",     id = "rbxassetid://4817809188"},
		{name = "Neverlose", id = "rbxassetid://8726881116"},
		{name = "Hitmarker", id = "rbxassetid://5801257793"},
		{name = "Bass",      id = "rbxasset://sounds/bass.mp3"},
		{name = "Snap",      id = "rbxasset://sounds/snap.wav"},
		{name = "Ping",      id = "rbxasset://sounds/electronicpingshort.wav"},
		{name = "Switch",    id = "rbxasset://sounds/switch.wav"},
		{name = "Classic",   id = "rbxassetid://12221967"},
		{name = "Bell",      id = "rbxassetid://3120927406"},
		{name = "Dark",      id = "rbxassetid://1837815545"},
		{name = "Boom",      id = "rbxassetid://12222007"},
		{name = "Sword",     id = "rbxassetid://12222225"},
		{name = "Deep",      id = "rbxassetid://5153734603"},
	}
	local HitSoundNames = {}
	for _, s in ipairs(HitSounds) do table.insert(HitSoundNames, s.name) end
	local DeathSoundNames = {"Custom ID"}
	for _, s in ipairs(DeathSounds) do table.insert(DeathSoundNames, s.name) end
	do
		local ids = {}
		for _, s in ipairs(HitSounds) do
			if s.id:match("^rbxassetid://") then table.insert(ids, s.id) end
		end
		for _, s in ipairs(DeathSounds) do
			if s.id:match("^rbxassetid://") then table.insert(ids, s.id) end
		end
		validateSounds(ids)
	end
	function soundIdByName(list, name, fallback)
		for _, s in ipairs(list) do
			if s.name == name then
				if s.id == "" then return nil end
				return s.id
			end
		end
		return fallback
	end
	function playHitSound(name)
		if not Config.SoundEnabled then return end
		local id = soundIdByName(HitSounds, name or Config.HitSound, "rbxassetid://5801257793")
		if not id then return end
		if BadSounds[id] then id = "rbxasset://sounds/electronicpingshort.wav" end
		pcall(function()
			local snd = mk("Sound", {
				SoundId = id,
				Volume = math.clamp((Config.SoundVolume or 3) * 0.8, 0, 10),
				PlaybackSpeed = 1.15,
			}, G.ScreenGui)
			snd:Play()
			Debris:AddItem(snd, 2)
		end)
	end
	function playDeathSound()
		if not Config.SoundEnabled then return end
		local id
		if (Config.DeathSound or "") == "Custom ID" then
			id = normalizeAsset(Config.DeathCustomSound or "")
		else
			id = soundIdByName(DeathSounds, Config.DeathSound or "Default", nil)
		end
		if not id or id == "" then return end
		if BadSounds[id] then id = "rbxasset://sounds/snap.wav" end
		pcall(function()
			local snd = mk("Sound", {
				SoundId = id,
				Volume = math.clamp((Config.SoundVolume or 3) * 0.8 * (Config.DeathSoundVolume or 1), 0, 10),
				PlaybackSpeed = 0.95,
			}, G.ScreenGui)
			snd:Play()
			Debris:AddItem(snd, 3)
		end)
	end
	local lastMarker = 0
	function drawHitMarker(x, y)
		if os.clock() - lastMarker < 0.05 then return end
		lastMarker = os.clock()
		local marker = mk("Frame", {
			Size = UDim2.new(0, 26, 0, 26),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, x, 0, y),
			BackgroundTransparency = 1,
			ZIndex = 300,
		}, G.ScreenGui)
		for i = 1, 4 do
			local angle = i * 90
			local line = mk("Frame", {
				Size = UDim2.new(0, 2, 0, 9),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 0.5, -4),
				Rotation = angle,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				ZIndex = 301,
			}, marker)
			stroke(line, accentColor(), 1, 0.1)
			tw(line, 0.35, {Position = UDim2.new(0.5, 0, 0.5, -10), BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
		end
		tw(marker, 0.4, {Size = UDim2.new(0, 44, 0, 44)}, Enum.EasingStyle.Quad)
		Debris:AddItem(marker, 0.5)
	end
	function isHitFromLocalPlayer(targetChar)
		if targetChar == LocalPlayer.Character then return false end
		if os.clock() - (G.lastClickTime or 0) > 0.8 then return false end
		local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local theirHrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
		if not myHrp or not theirHrp then return false end
		return (myHrp.Position - theirHrp.Position).Magnitude < 300
	end
	Fill_ON(UserInputService.InputBegan):Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			G.lastClickTime = os.clock()
			G.mouseDown = true
		end
	end)
	Fill_ON(UserInputService.InputEnded):Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			G.mouseDown = false
		end
	end)
	local trackedHumans = setmetatable({}, {__mode = "k"})
	function hookHumanoid(hum)
		if trackedHumans[hum] then return end
		trackedHumans[hum] = true
		local last = hum.Health
		Fill_ON(hum.HealthChanged):Connect(function(now)
			if now < last and States.HitMarker then
				local char = hum.Parent
				if char and isHitFromLocalPlayer(char) then
					local mp = UserInputService:GetMouseLocation()
					drawHitMarker(mp.X, mp.Y)
					playHitSound()
				end
			end
			last = now
		end)
	end
	function groundPosition(char, pos)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = {char}
		params.FilterType = Enum.RaycastFilterType.Exclude
		local result = Workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -200, 0), params)
		return result and result.Position or (pos - Vector3.new(0, 3, 0))
	end
	function spawnBlood(pos)
		local part = mk("Part", {
			Size = Vector3.new(2, 2, 2),
			Transparency = 1,
			CanCollide = false,
			Anchored = true,
			CFrame = CFrame.new(pos),
		}, Workspace)
		local blood = mk("ParticleEmitter", {
			Texture = "rbxassetid://243098098",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 12, 12)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 0, 0)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.6),
				NumberSequenceKeypoint.new(1, 0.3),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rate = 260,
			Lifetime = NumberRange.new(0.7, 1.8),
			Speed = NumberRange.new(14, 32),
			SpreadAngle = Vector2.new(180, 180),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-90, 90),
			Acceleration = Vector3.new(0, -60, 0),
			LightEmission = 0.25,
		}, part)
		task.delay(0.35, function() if blood and blood.Parent then blood.Enabled = false end end)
		Debris:AddItem(part, 2.5)
	end
	function spawnGrave(pos, name)
		local grave = mk("Part", {
			Name = "Fill_Gravestone",
			Size = Vector3.new(4, 5, 0.5),
			Color = Color3.fromRGB(78, 78, 86),
			Material = Enum.Material.Slate,
			Anchored = true,
			CanCollide = false,
			CFrame = CFrame.new(pos + Vector3.new(0, 2.5, 0)),
		}, Workspace)
		local gui = mk("SurfaceGui", {Face = Enum.NormalId.Front}, grave)
		local label = mk("TextLabel", {
			Size = UDim2.new(1, -10, 0.7, 0),
			Position = UDim2.new(0, 5, 0.15, 0),
			BackgroundTransparency = 1,
			Text = "R.I.P\n" .. tostring(name or "Unknown"),
			TextColor3 = Color3.fromRGB(235, 235, 240),
			Font = Enum.Font.GothamBold,
			TextScaled = true,
			TextWrapped = true,
		}, gui)
		label.TextScaled = true
		mk("PointLight", {
			Color = Color3.fromRGB(255, 70, 70),
			Brightness = 1.2,
			Range = 8,
		}, grave)
		local base = mk("Part", {
			Size = Vector3.new(4.5, 0.4, 1.5),
			Color = Color3.fromRGB(58, 58, 64),
			Material = Enum.Material.Slate,
			Anchored = true,
			CanCollide = false,
			CFrame = CFrame.new(pos + Vector3.new(0, 0.2, 0)),
		}, Workspace)
		Debris:AddItem(grave, 25)
		Debris:AddItem(base, 25)
	end
	function ragdoll(char, hum)
		pcall(function()
			hum.PlatformStand = true
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		end)
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local bv = mk("BodyVelocity", {
				MaxForce = Vector3.new(0, 10000, 0),
				Velocity = Vector3.new(math.random(-20, 20) / 5, 12, math.random(-20, 20) / 5),
			}, hrp)
			Debris:AddItem(bv, 0.3)
		end
	end
	function ascend(char)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				tw(d, 2.2, {CFrame = d.CFrame + Vector3.new(0, 40, 0), Transparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			elseif d:IsA("Decal") then
				tw(d, 2, {Transparency = 1})
			end
		end
	end
	function disintegrate(char)
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.Material = Enum.Material.Neon
				d.Color = accentColor()
				tw(d, 1.1, {Transparency = 1, Size = d.Size * 0.25}, Enum.EasingStyle.Quad)
			elseif d:IsA("Decal") then
				tw(d, 0.6, {Transparency = 1})
			end
		end
	end
	function hexDeath(pos)
		local size = Config.HexSize or 120
		local thickness = Config.HexLineThickness or 2
		local color = hexLineColor()
		local part = mk("Part", {
			Name = "Fill_HexDeath",
			Anchored = true,
			CanCollide = false,
			Transparency = 1,
			Size = Vector3.new(1, 1, 1),
			CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)),
		}, Workspace)
		local gui = mk("BillboardGui", {
			Size = UDim2.new(0, size, 0, size),
			AlwaysOnTop = true,
			Adornee = part,
		}, part)
		local holder = mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, gui)
		local scale = mk("UIScale", {Scale = 1}, holder)
		local radius = size / 2
		local lines = {}
		for i = 0, 5 do
			local a1 = math.rad(i * 60 - 90)
			local a2 = math.rad((i + 1) * 60 - 90)
			local x1, y1 = radius + radius * math.cos(a1), radius + radius * math.sin(a1)
			local x2, y2 = radius + radius * math.cos(a2), radius + radius * math.sin(a2)
			local dx, dy = x2 - x1, y2 - y1
			local length = math.sqrt(dx * dx + dy * dy)
			local line = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(0, length, 0, thickness),
				Position = UDim2.new(0, (x1 + x2) / 2, 0, (y1 + y2) / 2),
				Rotation = math.deg(math.atan2(dy, dx)),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
			}, holder)
			table.insert(lines, line)
		end
		local info = TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(scale, info, {Scale = 4}):Play()
		TweenService:Create(holder, info, {Rotation = 720}):Play()
		for _, line in ipairs(lines) do
			TweenService:Create(line, info, {BackgroundTransparency = 1}):Play()
		end
		Debris:AddItem(part, 2.5)
	end
	function playDeathEffect(char, hum, pos)
		local mode = Config.DeathEffect or "Blood + Grave"
		local ground = groundPosition(char, pos)
		if mode == "Gravestone" or mode == "Blood + Grave" then
			spawnGrave(ground, char.Name)
		end
		if mode == "Blood" or mode == "Blood + Grave" then
			spawnBlood(pos + Vector3.new(0, 1, 0))
		end
		if mode == "Hexagon" then
			hexDeath(pos)
		end
		pcall(function()
			if mode == "Blood" or mode == "Gravestone" or mode == "Blood + Grave" or mode == "Hexagon" then
				ragdoll(char, hum)
			elseif mode == "Ascend" then
				ascend(char)
			elseif mode == "Disintegrate" then
				disintegrate(char)
				visualBurst(pos, accentColor())
			end
		end)
		playDeathSound()
	end
	local deathHook = setmetatable({}, {__mode = "k"})
	function hookDeath(char)
		if not char or deathHook[char] then return end
		deathHook[char] = true
		task.spawn(function()
			local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 8)
			if not hum then return end
			local lastPos
			local lastMyHit = 0
			local function track()
				local part = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
				if part then lastPos = part.Position end
			end
			track()
			Fill_ON(hum.HealthChanged):Connect(function(h)
				if h > 0 then track() end
				if h < hum.MaxHealth and char ~= LocalPlayer.Character then
					local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
					local theirHrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
					local dist = 0
					if myHrp and theirHrp then
						dist = (myHrp.Position - theirHrp.Position).Magnitude
					end
					-- generous distance so hits register reliably
					local near = dist <= 2000
					-- wider attack window: click, held button, or active aura
					local shooting = G.mouseDown
						or (os.clock() - (G.lastClickTime or 0) <= 3)
						or (States.Aura and dist <= (tonumber(Config.AuraRange) or 16) * 4)
					if near and (shooting or isHitFromLocalPlayer(char) or (G.lastAimChar == char and os.clock() - (G.lastAimAt or 0) <= 6)) then
						lastMyHit = os.clock()
						G.lastHitChar = char
						G.lastHitAt = lastMyHit
					end
				end
			end)
			local credited = false
			Fill_ON(hum.Died):Connect(function()
				if char == LocalPlayer.Character then return end
				local creator = hum:FindFirstChild("creator")
				local cv = creator and creator.Value
				local byCreator = false
				if typeof(cv) == "Instance" then
					pcall(function()
						byCreator = (cv == LocalPlayer)
							or (cv == LocalPlayer.Character)
							or (LocalPlayer.Character ~= nil and cv:IsDescendantOf(LocalPlayer.Character))
					end)
				end
				local byMe = byCreator
					or (lastMyHit > 0 and os.clock() - lastMyHit <= 12)
					or (G.lastHitChar == char and G.lastHitAt ~= nil and os.clock() - G.lastHitAt <= 12)
					or (G.lastAimChar == char and os.clock() - (G.lastAimAt or 0) <= 15)
					or (States.Aura and (function()
						local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
						local theirHrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
						if myHrp and theirHrp then
							return (myHrp.Position - theirHrp.Position).Magnitude <= (tonumber(Config.AuraRange) or 16) * 4
						end
						return true
					end)())
				if byMe and not credited then
					credited = true
					pcall(creditKill, char)
				end
				if not States.DeathAnimation then return end
				if not byMe then return end
				local hrp = char:FindFirstChild("HumanoidRootPart")
				local head = char:FindFirstChild("Head")
				local pos = (hrp and hrp.Position) or (head and head.Position) or lastPos
				if pos then pcall(playDeathEffect, char, hum, pos) end
			end)
		end)
	end
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("Humanoid") then
			hookHumanoid(d)
			hookDeath(d.Parent)
		end
	end
	Fill_ON(Workspace.DescendantAdded):Connect(function(d)
		if d:IsA("Humanoid") then
			task.defer(function()
				hookHumanoid(d)
				hookDeath(d.Parent)
			end)
		end
	end)
	for _, plr in next, Players:GetPlayers() do
		if plr.Character then hookDeath(plr.Character) end
		Fill_ON(plr.CharacterAdded):Connect(function(c)
			task.wait(0.5)
			hookDeath(c)
			local hum = c:FindFirstChildOfClass("Humanoid")
			if hum then hookHumanoid(hum) end
		end)
	end
	Fill_ON(Players.PlayerAdded):Connect(function(plr)
		Fill_ON(plr.CharacterAdded):Connect(function(c)
			task.wait(0.5)
			hookDeath(c)
			local hum = c:FindFirstChildOfClass("Humanoid")
			if hum then hookHumanoid(hum) end
		end)
	end)
	function equipChinaHat(char)
		local head = char and char:FindFirstChild("Head")
		if not head then return end
		local old = char:FindFirstChild("Fill_ChinaHat")
		if old then old:Destroy() end
		local hat = mk("Part", {
			Name = "Fill_ChinaHat",
			Size = Vector3.new(0.6, 0.6, 0.6),
			CanCollide = false,
			Massless = true,
			Transparency = 0.25,
			Color = accentColor(),
			CFrame = head.CFrame * CFrame.new(0, 1.1, 0),
		}, char)
		local mesh = mk("SpecialMesh", {
			MeshType = Enum.MeshType.FileMesh,
			MeshId = "rbxassetid://16452263999",
			Scale = Vector3.new(3.2, 1, 2.4),
		}, hat)
		mk("PointLight", {Color = accentColor(), Brightness = 1.5, Range = 6}, hat)
		local stars = mk("ParticleEmitter", {
			Texture = "rbxassetid://4321867290",
			Color = ColorSequence.new(accentColor()),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(1, 0.05),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rate = 28,
			Lifetime = NumberRange.new(0.8, 2),
			Speed = NumberRange.new(2, 6),
			VelocitySpread = 35,
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-60, 60),
		}, hat)
		mk("WeldConstraint", {Part0 = head, Part1 = hat}, hat)
	end
	function removeChinaHat(char)
		local hat = char and char:FindFirstChild("Fill_ChinaHat")
		if hat then hat:Destroy() end
	end
	local billboards = {}
	function createBillboard(char)
		if not char or char == LocalPlayer.Character or billboards[char] then return end
		local head = slHeadOf(char)
		if not head then return end
		local gui = mk("BillboardGui", {
			Name = "Fill_Billboard",
			Size = UDim2.new(0, 110, 0, 110),
			AlwaysOnTop = true,
			StudsOffset = Vector3.new(0, 2.6, 0),
			MaxDistance = 800,
		}, head)
		local img = mk("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Image = "rbxassetid://16664856199",
			ImageColor3 = accentColor(),
			ScaleType = Enum.ScaleType.Fit,
		}, gui)
		billboards[char] = {Gui = gui, Image = img}
	end
	function removeBillboard(char)
		local data = billboards[char]
		if data and data.Gui then data.Gui:Destroy() end
		billboards[char] = nil
	end
	function clearBillboards()
		for _, data in next, billboards do
			if data.Gui then data.Gui:Destroy() end
		end
		billboards = {}
	end
	function syncBillboards()
		if not States.BillboardEffect then
			if next(billboards) then clearBillboards() end
			return
		end
		local seen = {}
		for _, char in next, getTargets() do
			if not seen[char] then
				seen[char] = true
				createBillboard(char)
			end
		end
		for char in next, billboards do
			local data = billboards[char]
			if not seen[char] or not char.Parent or not (data.Gui and data.Gui.Parent) then
				removeBillboard(char)
			end
		end
	end
	task.spawn(function()
		local nextSync = 0
		while slAlive() do
			task.wait(0.08)
			if States.BillboardEffect then
				local now = os.clock()
				if now >= nextSync then
					nextSync = now + 0.5
					pcall(syncBillboards)
				end
				for _, data in next, billboards do
					if data.Image then
						data.Image.Rotation = (data.Image.Rotation + 5) % 360
					end
				end
			end
		end
	end)
	Fill_ON(LocalPlayer.CharacterAdded):Connect(function()
		task.wait(1)
		pcall(syncBillboards)
	end)
	local xraySaved = {}
	function applyXRay()
		if not States.XRay then
			for obj, props in next, xraySaved do
				if obj and obj.Parent then
					pcall(function()
						obj.Transparency = props.Transparency
						obj.Color = props.Color
						obj.Material = props.Material
						obj.Reflectance = props.Reflectance
					end)
				end
			end
			xraySaved = {}
			pcall(function()
				Lighting.Brightness = Config.Brightness or 2
				Lighting.Ambient = Color3.fromRGB(70, 70, 70)
				Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
			end)
			return
		end
		local char = LocalPlayer.Character
		for _, obj in next, Workspace:GetDescendants() do
			if obj:IsA("BasePart") and not (char and obj:IsDescendantOf(char)) then
				if not xraySaved[obj] then
					xraySaved[obj] = {
						Transparency = obj.Transparency,
						Color = obj.Color,
						Material = obj.Material,
						Reflectance = obj.Reflectance,
					}
				end
				pcall(function()
					obj.Material = Enum.Material.Glass
					obj.Transparency = 0.35
					obj.Color = Color3.fromRGB(90, 190, 255)
					obj.Reflectance = 0.1
				end)
			end
		end
		pcall(function()
			Lighting.Brightness = 3
			Lighting.Ambient = Color3.fromRGB(255, 255, 255)
			Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		end)
	end
	task.spawn(function()
		while task.wait(0.6) do
			if not slAlive() then break end
			if States.XRay then pcall(applyXRay) end
		end
	end)
	local deathScreen = mk("Frame", {
		Name = "DeathScreen",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(90, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Active = true,
		ZIndex = 400,
	}, G.ScreenGui)
	local deathTitle = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 80),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.4, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBlack,
		TextSize = 58,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		ZIndex = 401,
	}, deathScreen)
	local deathSub = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 36),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.4, 64),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = Color3.fromRGB(255, 232, 232),
		Font = Enum.Font.GothamBold,
		TextSize = 22,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		ZIndex = 401,
	}, deathScreen)
	local deathButton = mk("TextButton", {
		Size = UDim2.new(0, 220, 0, 44),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.4, 140),
		BackgroundColor3 = Color3.fromRGB(70, 70, 78),
		BackgroundTransparency = 1,
		Text = L("Continue"),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		AutoButtonColor = false,
		ZIndex = 401,
	}, deathScreen)
	corner(deathButton, 10)
	local deathButtonStroke = stroke(deathButton, Color3.fromRGB(235, 235, 235), 1.5, 1)
	function showDeathScreen(killer)
		deathTitle.Text = L("YouDied")
		if killer and killer ~= "" then
			deathSub.Text = L("KilledBy") .. ": " .. killer
		else
			deathSub.Text = L("DiedGeneric")
		end
		deathButton.Text = L("Continue")
		deathScreen.Visible = true
		local info = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(deathScreen, info, {BackgroundTransparency = 0.45}):Play()
		TweenService:Create(deathTitle, info, {TextTransparency = 0, TextStrokeTransparency = 0.3}):Play()
		TweenService:Create(deathSub, info, {TextTransparency = 0, TextStrokeTransparency = 0.4}):Play()
		TweenService:Create(deathButton, info, {TextTransparency = 0, BackgroundTransparency = 0.25}):Play()
		TweenService:Create(deathButtonStroke, info, {Transparency = 0.2}):Play()
	end
	function hideDeathScreen()
		if not deathScreen.Visible then return end
		local info = TweenInfo.new(0.25)
		TweenService:Create(deathScreen, info, {BackgroundTransparency = 1}):Play()
		TweenService:Create(deathTitle, info, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		TweenService:Create(deathSub, info, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		TweenService:Create(deathButton, info, {TextTransparency = 1, BackgroundTransparency = 1}):Play()
		TweenService:Create(deathButtonStroke, info, {Transparency = 1}):Play()
		task.delay(0.26, function() deathScreen.Visible = false end)
	end
	Fill_ON(deathButton.MouseButton1Click):Connect(function()
		playSound("Close", 1, 0.4)
		hideDeathScreen()
	end)
	function findAttacker(char, hum)
		local creator = hum:FindFirstChild("creator")
		if creator and typeof(creator.Value) == "Instance" and creator.Value ~= LocalPlayer then
			return creator.Value.Name
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then return nil end
		local best, bestDist = nil, 70
		for _, other in next, getTargets() do
			local ohrp = slPartOf(other)
			if ohrp then
				local d = (ohrp.Position - hrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					best = other
				end
			end
		end
		if not best then return nil end
		local plr = Players:GetPlayerFromCharacter(best)
		return plr and plr.Name or best.Name
	end
	local localDeathHooked = setmetatable({}, {__mode = "k"})
	local lastAttacker = {name = nil, time = 0}
	function hookLocalDeath(char)
		if not char or localDeathHooked[char] then return end
		localDeathHooked[char] = true
		task.spawn(function()
			local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 8)
			if not hum then return end
			local last = hum.Health
			Fill_ON(hum.HealthChanged):Connect(function(h)
				if h < last then
					local name = findAttacker(char, hum)
					if name then lastAttacker = {name = name, time = os.clock()} end
				end
				last = h
			end)
			Fill_ON(hum.Died):Connect(function()
				if not States.DeathScreen then return end
				local name = findAttacker(char, hum)
				if not name and os.clock() - lastAttacker.time < 10 then name = lastAttacker.name end
				showDeathScreen(name)
			end)
		end)
	end
	if LocalPlayer.Character then hookLocalDeath(LocalPlayer.Character) end
	Fill_ON(LocalPlayer.CharacterAdded):Connect(hookLocalDeath)
	local screenshotService = nil
	pcall(function() screenshotService = game:GetService("CaptureService") end)
	function callExecutorScreenshot()
		local names = {"screenshot", "screenshotCapture", "takeScreenshot", "saveScreenshot", "captureScreenshot"}
		for _, name in ipairs(names) do
			local fn
			pcall(function()
				local env = getfenv()
				fn = env[name]
			end)
			if type(fn) == "function" then
				local ok, result = pcall(fn)
				if ok then return result end
			end
		end
		return nil
	end
	function captureViewport()
		if not screenshotService then return nil end
		local contentId = nil
		local ok = pcall(function()
			screenshotService:CaptureScreenshot(function(id)
				contentId = id
			end)
		end)
		if not ok then return nil end
		local start = os.clock()
		while not contentId and os.clock() - start < 3 do
			task.wait(0.05)
		end
		return contentId
	end
	local previewLayer = nil
	function closeScreenshotPreview()
		if previewLayer then
			previewLayer:Destroy()
			previewLayer = nil
		end
	end
	function showScreenshotPreview(contentId)
		closeScreenshotPreview()
		previewLayer = mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 600,
		}, G.ScreenGui)
		local modal = mk("Frame", {
			Size = UDim2.new(0, 620, 0, 400),
			Position = UDim2.new(0.5, -310, 0.5, -200),
			BackgroundColor3 = Color3.fromRGB(18, 19, 26),
			BackgroundTransparency = 0.02,
			BorderSizePixel = 0,
			ZIndex = 601,
		}, previewLayer)
		corner(modal, 16)
		stroke(modal, accentColor(), 1.3, 0.35)
		mk("TextLabel", {
			Size = UDim2.new(1, -60, 0, 40),
			Position = UDim2.new(0, 18, 0, 6),
			BackgroundTransparency = 1,
			Text = L("Screenshot"),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBlack,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 602,
		}, modal)
		local close = mk("TextButton", {
			Size = UDim2.new(0, 30, 0, 30),
			Position = UDim2.new(1, -40, 0, 10),
			BackgroundColor3 = Color3.fromRGB(50, 54, 70),
			Text = "✕",
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			AutoButtonColor = false,
			ZIndex = 602,
		}, modal)
		corner(close, 15)
		Fill_ON(close.MouseButton1Click):Connect(function()
			playSound("Close", 1, 0.35)
			closeScreenshotPreview()
		end)
		local picture = mk("ImageLabel", {
			Size = UDim2.new(1, -36, 1, -110),
			Position = UDim2.new(0, 18, 0, 50),
			BackgroundColor3 = Color3.fromRGB(10, 11, 16),
			BackgroundTransparency = 0,
			Image = contentId or "",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 602,
		}, modal)
		corner(picture, 10)
		if not contentId or contentId == "" then
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "⚠  " .. L("ScreenshotFail"),
				TextColor3 = Theme.Amber,
				Font = Enum.Font.GothamBold,
				TextSize = 14,
				ZIndex = 603,
			}, picture)
		end
		local copy = mk("TextButton", {
			Size = UDim2.new(0, 180, 0, 38),
			Position = UDim2.new(1, -198, 1, -50),
			BackgroundColor3 = accentColor(),
			Text = L("Copy"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			AutoButtonColor = false,
			ZIndex = 602,
		}, modal)
		corner(copy, 9)
		Fill_ON(copy.MouseButton1Click):Connect(function()
			if contentId then
				pcall(function() setclipboard(contentId) end)
				toastSuccess(L("Copy"), L("ToastCopied"))
			end
		end)
	end
	function takeScreenshot()
		if G.takingScreenshot then return end
		G.takingScreenshot = true
		local wasVisible = Window.Visible
		local orbWasVisible = G.Orb and G.Orb.Visible
		Window.Visible = false
		if G.Orb then G.Orb.Visible = false end
		G.ToastContainer.Visible = false
		if previewLayer then previewLayer.Visible = false end
		task.wait(0.3)
		local result = callExecutorScreenshot()
		local contentId = nil
		if type(result) == "string" and result ~= "" then
			contentId = nil
			toastSuccess(L("Screenshot"), tostring(result))
		else
			contentId = captureViewport()
		end
		G.ToastContainer.Visible = true
		Window.Visible = wasVisible
		if G.Orb and orbWasVisible then G.Orb.Visible = true end
		if previewLayer then previewLayer.Visible = true end
		G.takingScreenshot = false
		if contentId then
			playSound("Success", 1.1, 0.6)
			showScreenshotPreview(contentId)
			toastSuccess(L("Screenshot"), L("ScreenshotSaved"))
		elseif not (type(result) == "string" and result ~= "") then
			playSound("Error", 0.9, 0.6)
			showScreenshotPreview(nil)
			toastWarn(L("Screenshot"), L("ScreenshotFail"))
		end
	end
	local MusicState = {Sound = nil, Tracks = {}, Current = nil, Playing = false}
	function loadTracks()
		if not HAS_FS then return end
		pcall(function()
			if isfile(MUSIC_FILE) then
				local raw = readfile(MUSIC_FILE)
				if raw and raw ~= "" then
					MusicState.Tracks = HttpService:JSONDecode(raw) or {}
				end
			end
		end)
	end
	function saveTracks()
		if not HAS_FS then return end
		pcall(function()
			writefile(MUSIC_FILE, HttpService:JSONEncode(MusicState.Tracks))
		end)
	end
	loadTracks()
	function normalizeMusicId(text)
		text = tostring(text or ""):gsub("%s+", "")
		text = text:gsub("^rbxassetid://", "")
		text = text:match("%d+") or ""
		return text
	end
	function playTrack(id, name)
		if MusicState.Sound then
			MusicState.Sound:Destroy()
			MusicState.Sound = nil
		end
		MusicState.Sound = mk("Sound", {
			SoundId = "rbxassetid://" .. tostring(id),
			Volume = Config.MusicVolume or 1,
			Looped = true,
			Name = "Fill_Music",
		}, G.ScreenGui)
		MusicState.Sound:Play()
		MusicState.Playing = true
		MusicState.Current = name or tostring(id)
	end
	function stopTrack()
		if MusicState.Sound then
			MusicState.Sound:Destroy()
			MusicState.Sound = nil
		end
		MusicState.Playing = false
		MusicState.Current = nil
	end
	function togglePause()
		if not MusicState.Sound then return end
		if MusicState.Playing then
			MusicState.Sound:Pause()
			MusicState.Playing = false
		else
			MusicState.Sound:Resume()
			MusicState.Playing = true
		end
	end
	local SavedConfigs = {}
	function loadConfigs()
		if not HAS_FS then return end
		pcall(function()
			if isfile(CONFIGS_FILE) then
				local raw = readfile(CONFIGS_FILE)
				if raw and raw ~= "" then
					SavedConfigs = HttpService:JSONDecode(raw) or {}
				end
			end
		end)
	end
	function saveConfigs()
		if not HAS_FS then return end
		pcall(function()
			writefile(CONFIGS_FILE, HttpService:JSONEncode(SavedConfigs))
		end)
	end
	loadConfigs()
	function captureConfig()
		local states = {}
		for k, v in next, States do states[k] = v end
		local settings = {}
		for k, v in next, Config do settings[k] = deepCopy(v) end
		return {states = states, settings = settings, created = os.time()}
	end
	local StateDisplayKeys = {
		Aura = "KillAura", Aim = "Aimbot", Hitbox = "Hitbox", TriggerBot = "TriggerBot",
		SilentAim = "SilentAim",
		AntiAim = "AntiAim", CustomAim = "CustomAim", Hexagon = "Hexagon",
		Fly = "Fly", Spin = "Spin", JumpCircle = "JumpCircle", Gravity = "Gravity",
		WH = "WallHack", BoxESP = "BoxESP", NameESP = "NameESP", HealthBar = "HealthBar",
		Tracers = "Tracers", XRay = "XRay", Wall = "WallRemover",
		RedWorld = "RedWorld", Textures = "Textures", BillboardEffect = "Billboard",
		ChinaHat = "ChinaHat", FullBright = "FullBright", NoFog = "NoFog", SkyEffect = "SkyEffect",
		Bloom = "Bloom", DOF = "DOF", SunRays = "SunRays", Chromatic = "Chromatic",
		Vignette = "Vignette", MotionBlur = "MotionBlur", TrailEffect = "TrailEffect",
		GlowPulse = "GlowPulse", RainbowAccent = "RainbowAccent",
		NeonWorld = "NeonWorld", GlassWorld = "GlassWorld", MetallicWorld = "MetallicWorld",
		GhostWorld = "GhostWorld", RainbowWorld = "RainbowWorld",
		RainEffect = "RainEffect", SnowEffect = "SnowEffect", FireAura = "FireAura",
		Scanlines = "Scanlines", CRT = "CRT", NightVision = "NightVision",
		ThermalVision = "ThermalVision", Negative = "Negative", Sepia = "Sepia",
		Wireframe = "Wireframe", ScreenShake = "ScreenShake",
		HitMarker = "HitMarker", DeathAnimation = "DeathAnimation", DeathScreen = "DeathScreen",
	}
	local previewFrame = nil
	function hideConfigPreview()
		if previewFrame then
			previewFrame:Destroy()
			previewFrame = nil
		end
	end
	function showConfigPreview(name, data, x, y)
		hideConfigPreview()
		local enabled = {}
		if data and type(data.states) == "table" then
			for state, value in next, data.states do
				if value == true and StateDisplayKeys[state] then
					table.insert(enabled, L(StateDisplayKeys[state]))
				end
			end
		end
		table.sort(enabled)
		local rows = math.max(1, math.min(#enabled, 14))
		previewFrame = mk("Frame", {
			Size = UDim2.new(0, 240, 0, 42 + rows * 16),
			Position = UDim2.new(0, x + 18, 0, y + 18),
			BackgroundColor3 = Color3.fromRGB(16, 17, 24),
			BackgroundTransparency = 0.03,
			BorderSizePixel = 0,
			ZIndex = 500,
		}, G.ScreenGui)
		corner(previewFrame, 10)
		stroke(previewFrame, accentColor(), 1.2, 0.35)
		mk("TextLabel", {
			Size = UDim2.new(1, -20, 0, 20),
			Position = UDim2.new(0, 10, 0, 6),
			BackgroundTransparency = 1,
			Text = "▤  " .. tostring(name),
			TextColor3 = accentColor(),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 501,
		}, previewFrame)
		mk("Frame", {
			Size = UDim2.new(1, -20, 0, 1),
			Position = UDim2.new(0, 10, 0, 30),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			ZIndex = 501,
		}, previewFrame)
		if #enabled == 0 then
			mk("TextLabel", {
				Size = UDim2.new(1, -20, 0, 16),
				Position = UDim2.new(0, 10, 0, 36),
				BackgroundTransparency = 1,
				Text = L("NothingEnabled"),
				TextColor3 = Theme.Dim,
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 501,
			}, previewFrame)
		else
			for i = 1, math.min(#enabled, 14) do
				mk("TextLabel", {
					Size = UDim2.new(1, -20, 0, 15),
					Position = UDim2.new(0, 10, 0, 34 + (i - 1) * 16),
					BackgroundTransparency = 1,
					Text = "✓  " .. enabled[i],
					TextColor3 = Color3.fromRGB(190, 225, 195),
					Font = Enum.Font.GothamMedium,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 501,
				}, previewFrame)
			end
		end
		local viewport = getCamera().ViewportSize
		if x + previewFrame.AbsoluteSize.X > viewport.X then
			previewFrame.Position = UDim2.new(0, math.max(x - previewFrame.AbsoluteSize.X - 12, 6), 0, y + 18)
		end
		if y + previewFrame.AbsoluteSize.Y > viewport.Y then
			previewFrame.Position = UDim2.new(0, previewFrame.Position.X.Offset, 0, math.max(viewport.Y - previewFrame.AbsoluteSize.Y - 10, 6))
		end
	end
	print("[FILL] boot 3/6 window shell ok")
	pcall(function()
		G.ScreenGui.Enabled = true
		-- Window visibility controlled by mode selector
	end)
	G.bootStep("boot 3/6 building pages...")
	local CombatPage = Pages["Combat"]
	local order = 0
	function nextOrder()
		order = order + 1
		return order
	end
	function SetFreeCam(on)
		if on then
			if G.FreeCamActive then return end
			local cam = getCamera()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			G.FreeCamActive = true
			G.FreeCamSavedType = cam.CameraType
			G.FreeCamPos = cam.CFrame.Position

			local y, x, z = cam.CFrame:ToEulerAnglesYXZ()
			G.FreeCamYaw = y
			G.FreeCamPitch = x

			G.FreeCamSavedAnchors = {}
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						G.FreeCamSavedAnchors[part] = part.Anchored
						part.Anchored = true
					end
				end
			end

			if hum then 
				G.FreeCamSavedSpeed = hum.WalkSpeed
				hum.WalkSpeed = 0 
			end

			cam.CameraType = Enum.CameraType.Scriptable
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

			G.FreeCamRender = RunService.RenderStepped:Connect(function(dt)
				local c = workspace.CurrentCamera
				if not c or not G.FreeCamActive then return end

				local speed = (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 100 or 50) * dt
				local move = Vector3.zero

				local forward = CFrame.Angles(0, G.FreeCamYaw, 0).LookVector
				local right = CFrame.Angles(0, G.FreeCamYaw, 0).RightVector

				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += forward end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= forward end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
				if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
				if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

				if move.Magnitude > 0 then
					G.FreeCamPos = G.FreeCamPos + move.Unit * speed
				end

				c.CFrame = CFrame.new(G.FreeCamPos) * CFrame.Angles(0, G.FreeCamYaw, 0) * CFrame.Angles(G.FreeCamPitch, 0, 0)
			end)

			G.FreeCamInput = UserInputService.InputChanged:Connect(function(input)
				if not G.FreeCamActive then return end
				if input.UserInputType == Enum.UserInputType.MouseMovement then
					local sens = 0.002
					G.FreeCamYaw = G.FreeCamYaw - input.Delta.X * sens
					G.FreeCamPitch = math.clamp(G.FreeCamPitch - input.Delta.Y * sens, -math.rad(89.5), math.rad(89.5))
				end
			end)
		else
			if not G.FreeCamActive then return end
			G.FreeCamActive = false

			local cam = getCamera()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			if G.FreeCamRender then G.FreeCamRender:Disconnect() G.FreeCamRender = nil end
			if G.FreeCamInput then G.FreeCamInput:Disconnect() G.FreeCamInput = nil end

			if G.FreeCamSavedAnchors then
				for part, wasAnchored in next, G.FreeCamSavedAnchors do
					if part and part.Parent then
						part.Anchored = wasAnchored
					end
				end
				G.FreeCamSavedAnchors = nil
			end

			if hum then hum.WalkSpeed = G.FreeCamSavedSpeed or 16 end

			pcall(function()
				cam.CameraType = G.FreeCamSavedType or Enum.CameraType.Custom
				UserInputService.MouseBehavior = G.SavedMouseBehavior or Enum.MouseBehavior.Default
			end)
		end
	end
	ToggleCard(CombatPage, {
		id = "Aura", page = "Combat", title = "KillAura", icon = "⚔", order = nextOrder(),
		onChanged = function(on)
			States.Aura = on
		end,
	})
	ToggleCard(CombatPage, {
		id = "Aim", page = "Combat", title = "Aimbot", icon = "⌖", order = nextOrder(),
		onChanged = function(on)
			States.Aim = on
			if not on then fovGui.Visible = false end
		end,
	})
	ToggleCard(CombatPage, {
		id = "SilentAim", page = "Combat", title = "SilentAim", icon = "⊙", order = nextOrder(),
		onChanged = function(on)
			States.SilentAim = on
			if not on then
				G.SilentTarget, G.SilentTargetPart = nil, nil
				G.SilentTargetVisible = nil
			else
				print("[FILL] silent aim ON — fov=" .. tostring(Config.SilentAimFOV)
					.. " part=" .. tostring(Config.SilentAimPart)
					.. " mode=" .. tostring(Config.SilentAimMode))
			end
		end,
	})
	ToggleCard(CombatPage, {
		id = "FreeCam", page = "Combat", title = "FreeCam", icon = "◎", order = nextOrder(),
		onChanged = function(on)
			States.FreeCam = on
			SetFreeCam(on)
		end,
	})
	ActionCard(CombatPage, {
		page = "Combat", title = "AimFOV", icon = "◎", order = nextOrder(),
		values = {80, 120, 150, 200, 260, 340, 450, 600},
		initial = 150,
		onChanged = function(v) G.AimFOV = tonumber(v) or 150 end,
	})
	ActionCard(CombatPage, {
		page = "Combat", title = "AimSmooth", icon = "⌖", order = nextOrder(),
		values = {0.1, 0.2, 0.35, 0.5, 0.75, 1},
		initial = Config.AimSmooth or 0.35,
		onChanged = function(v) Config.AimSmooth = tonumber(v) or 0.35 end,
	})
	ActionCard(CombatPage, {
		page = "Combat", title = "AimPrediction", icon = "➤", order = nextOrder(),
		values = {0, 0.03, 0.06, 0.1, 0.15, 0.2},
		initial = Config.AimPrediction or 0.05,
		onChanged = function(v) Config.AimPrediction = tonumber(v) or 0 end,
	})
	ToggleCard(CombatPage, {
		id = "Hitbox", page = "Combat", title = "Hitbox", icon = "▣", order = nextOrder(),
		onChanged = function(on)
			States.Hitbox = on
			if not on then
				for hrp, saved in next, hitboxSaved do
					if hrp and hrp.Parent then
						pcall(function()
							hrp.Size = saved.Size
							hrp.Transparency = saved.Transparency
							hrp.Color = saved.Color
							hrp.Material = saved.Material
							hrp.CanCollide = saved.CanCollide
						end)
					end
				end
				hitboxSaved = {}
			end
		end,
	})
	ToggleCard(CombatPage, {
		id = "TriggerBot", page = "Combat", title = "TriggerBot", icon = "⚡", order = nextOrder(),
		onChanged = function(on)
			States.TriggerBot = on
			G.triggerDbg = false
			G.triggerHoldStart = nil
			if not on then triggerRelease() end
			if on then
				print("[FILL] trigger bot ON — fov=" .. tostring(Config.TriggerFOV)
					.. " range=" .. tostring(Config.TriggerRange)
					.. " delay=" .. tostring(Config.TriggerDelay)
					.. " mode=" .. (Config.TriggerHold and "hold" or "click"))
			end
		end,
	})
	ToggleCard(CombatPage, {
		id = "NpcDebug", page = "Combat", title = "NpcDebug", icon = "◉", order = nextOrder(),
		onChanged = function(on)
			States.NpcDebug = on
			print("[FILL] target debug " .. (on and "ON" or "OFF"))
			if on then
				print("[FILL] targets now: " .. tostring(#getTargets())
					.. " | npc registry: " .. tostring(npcDebugCount()))
			end
		end,
	})
	ToggleCard(CombatPage, {
		id = "Wallbang", page = "Combat", title = "Wallbang", icon = "▥", order = nextOrder(),
		onChanged = function(on)
			Config.Wallbang = on and true or false
			local row = SettingRowSync and SettingRowSync.Wallbang
			if row and row.Set then pcall(row.Set, on, true) end
			saveConfig()
		end,
	})
	ToggleCard(CombatPage, {
		id = "AimAssist", page = "Combat", title = "AimAssist", icon = "◈", order = nextOrder(),
		onChanged = function(on) States.AimAssist = on end,
	})
	ToggleCard(CombatPage, {
		id = "AutoClicker", page = "Combat", title = "AutoClicker", icon = "☝", order = nextOrder(),
		onChanged = function(on)
			States.AutoClicker = on
			G.autoClickLast = 0
		end,
	})
	ToggleCard(CombatPage, {
		id = "AutoEquip", page = "Combat", title = "AutoEquip", icon = "⚔", order = nextOrder(),
		onChanged = function(on) States.AutoEquip = on end,
	})
	ToggleCard(CombatPage, {
		id = "AntiAim", page = "Combat", title = "AntiAim", icon = "✦", order = nextOrder(),
		onChanged = function(on) States.AntiAim = on end,
	})
	ToggleCard(CombatPage, {
		id = "CustomAim", page = "Combat", title = "CustomAim", icon = "◎", order = nextOrder(),
		onChanged = function(on)
			States.CustomAim = on
			customAimImage.Visible = on
		end,
	})
	ToggleCard(CombatPage, {
		id = "Hexagon", page = "Combat", title = "Hexagon", icon = "⬢", order = nextOrder(),
		onChanged = function(on)
			States.Hexagon = on
			if on then updateHexagon() end
		end,
	})
	ToggleCard(CombatPage, {
		id = "HitMarker", page = "Combat", title = "HitMarker", icon = "✚", order = nextOrder(),
		onChanged = function(on) States.HitMarker = on end,
		options = {
			Values = HitSoundNames,
			Get = function() return Config.HitSound end,
			Set = function(v)
				Config.HitSound = v
				playHitSound(v)
				saveConfig()
			end,
		},
	})
	ToggleCard(CombatPage, {
		id = "DeathAnimation", page = "Combat", title = "DeathAnimation", icon = "☠", order = nextOrder(),
		onChanged = function(on) States.DeathAnimation = on end,
		options = {
			Values = {"Blood", "Gravestone", "Blood + Grave", "Ascend", "Disintegrate", "Hexagon"},
			Get = function() return Config.DeathEffect end,
			Set = function(v)
				Config.DeathEffect = v
				saveConfig()
			end,
		},
	})
	ToggleCard(CombatPage, {
		id = "DeathScreen", page = "Combat", title = "DeathScreen", icon = "▭", order = nextOrder(),
		onChanged = function(on)
			States.DeathScreen = on
			if not on then hideDeathScreen() end
		end,
	})
	local MovementPage = Pages["Movement"]
	order = 0
	ToggleCard(MovementPage, {
		id = "Fly", page = "Movement", title = "Fly", icon = "✈", order = nextOrder(),
		onChanged = function(on) SetFly(on) end,
	})
	ActionCard(MovementPage, {
		page = "Movement", title = "FlySpeed", icon = "➤", order = nextOrder(),
		values = {25, 50, 75, 100, 150, 200, 300},
		initial = 50,
		onChanged = function(v) G.flySpeed = tonumber(v) or 50 end,
	})
	ActionCard(MovementPage, {
		page = "Movement", title = "Speed", icon = "≡", order = nextOrder(),
		values = {16, 20, 25, 30, 40, 50, 75, 100, 150},
		initial = 16,
		onChanged = function(v) applySpeed(tonumber(v) or 16) end,
	})
	ActionCard(MovementPage, {
		page = "Movement", title = "JumpPower", icon = "⇧", order = nextOrder(),
		values = {50, 75, 100, 125, 150, 200, 250, 300},
		initial = 50,
		onChanged = function(v) applyJump(tonumber(v) or 50) end,
	})
	ToggleCard(MovementPage, {
		id = "Gravity", page = "Movement", title = "Gravity", icon = "◍", order = nextOrder(),
		onChanged = function(on) applyGravity(on) end,
	})
	ToggleCard(MovementPage, {
		id = "Spin", page = "Movement", title = "Spin", icon = "⟳", order = nextOrder(),
		onChanged = function(on) States.Spin = on end,
	})
	ToggleCard(MovementPage, {
		id = "JumpCircle", page = "Movement", title = "JumpCircle", icon = "◯", order = nextOrder(),
		onChanged = function(on) States.JumpCircle = on end,
	})
	StatsCard(MovementPage, {title = "Stats", order = nextOrder()})
	Fill_ON(RunService.RenderStepped):Connect(function()
		if not States.Spin then return end
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(30), 0)
		end
	end)
	local VisualsPage = Pages["Visuals"]
	order = 0
	local wallStorage = nil
	local deletedWalls = {}
	local wallKeywords = {
		"wall", "walls", "floor", "ground", "ceiling", "roof", "column", "pillar",
		"beam", "support", "barrier", "fence", "railing", "gate", "door", "window",
		"glass", "panel", "sheet", "platform", "step", "stair", "ramp", "bridge",
		"tunnel", "cave", "rock", "stone", "brick", "wood", "metal", "concrete",
		"steel", "iron", "barricade", "wallpart", "wallpiece",
	}
	function isWallPart(obj)
		if not obj:IsA("BasePart") then return false end
		local char = LocalPlayer.Character
		if char and obj:IsDescendantOf(char) then return false end
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack and obj:IsDescendantOf(backpack) then return false end
		if obj:IsDescendantOf(ReplicatedStorage) then return false end
		local name = obj.Name:lower()
		for _, kw in ipairs(wallKeywords) do
			if name:find(kw, 1, true) then return true end
		end
		local size = obj.Size
		if size.X > 6 and size.Z > 6 and size.Y < 8 then return true end
		if size.X > 6 and size.Y > 4 and size.Z < 8 then return true end
		if size.Z > 6 and size.Y > 4 and size.X < 8 then return true end
		return false
	end
	function scanWalls()
		if not States.Wall then
			for part, data in next, deletedWalls do
				if part and part.Parent then
					pcall(function()
						part.Parent = data.Parent or Workspace
						part.CFrame = data.CFrame
						part.Size = data.Size
						part.Transparency = data.Transparency
						part.Color = data.Color
						part.Material = data.Material
						part.CanCollide = data.CanCollide
						part.Anchored = data.Anchored
					end)
				end
			end
			deletedWalls = {}
			if wallStorage then
				wallStorage:Destroy()
				wallStorage = nil
			end
			return
		end
		if not wallStorage or not wallStorage.Parent then
			wallStorage = mk("Folder", {Name = "Fill_WallStorage"}, Workspace)
		end
		for _, obj in next, Workspace:GetDescendants() do
			if isWallPart(obj) and not deletedWalls[obj] and obj.Parent ~= wallStorage then
				deletedWalls[obj] = {
					Parent = obj.Parent,
					CFrame = obj.CFrame,
					Size = obj.Size,
					Transparency = obj.Transparency,
					Color = obj.Color,
					Material = obj.Material,
					CanCollide = obj.CanCollide,
					Anchored = obj.Anchored,
				}
				pcall(function()
					obj.CanCollide = false
					obj.Transparency = 1
					obj.Parent = wallStorage
				end)
			end
		end
	end
	task.spawn(function()
		while task.wait(0.5) do
			if not slAlive() then break end
			if States.Wall then pcall(scanWalls) end
		end
	end)
	local redWorldCC = nil
	function applyRedWorld(on)
		if redWorldCC then
			redWorldCC:Destroy()
			redWorldCC = nil
		end
		if on then
			redWorldCC = mk("ColorCorrectionEffect", {
				Name = "Fill_RedWorld",
				TintColor = accentColor(),
				TintIntensity = 0.85,
				Saturation = 0.35,
				Contrast = 0.15,
			}, Lighting)
		end
	end
	function applyTextures(on)
		for _, obj in next, Workspace:GetDescendants() do
			if obj:IsA("Decal") or obj:IsA("Texture") then
				pcall(function() obj.Transparency = on and 1 or 0 end)
			end
		end
	end
	function bindShake(char)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local last = hum.Health
		Fill_ON(hum.HealthChanged):Connect(function(h)
			if h < last and States.ScreenShake then shakeCamera(1.6) end
			last = h
		end)
	end
	if LocalPlayer.Character then bindShake(LocalPlayer.Character) end
	Fill_ON(LocalPlayer.CharacterAdded):Connect(bindShake)
	local VisualHandlers = {}
	VisualHandlers.XRay = function(on)
		if on then pcall(applyXRay) end
	end
	VisualHandlers.Wall = function() pcall(scanWalls) end
	VisualHandlers.RedWorld = applyRedWorld
	VisualHandlers.Textures = applyTextures
	VisualHandlers.BillboardEffect = function(on)
		if on then
			pcall(syncBillboards)
		else
			clearBillboards()
		end
	end
	VisualHandlers.ChinaHat = function(on)
		local char = LocalPlayer.Character
		if not char then return end
		if on then equipChinaHat(char) else removeChinaHat(char) end
	end
	VisualHandlers.FullBright = applyFullBright
	VisualHandlers.NoFog = applyNoFog
	VisualHandlers.SkyEffect = applySky
	VisualHandlers.Bloom = function(on)
		applyPostEffect("Fill_Bloom", on, "BloomEffect", {Intensity = 1.4, Size = 32, Threshold = 0.85})
	end
	VisualHandlers.DOF = function(on)
		applyPostEffect("Fill_DOF", on, "DepthOfFieldEffect", {
			FarIntensity = 0.35, FocusDistance = 24, InFocusRadius = 18, NearIntensity = 0.4,
		})
	end
	VisualHandlers.SunRays = function(on)
		applyPostEffect("Fill_SunRays", on, "SunRaysEffect", {Intensity = 0.14, Spread = 1})
	end
	VisualHandlers.Chromatic = function(on)
		applyPostEffect("Fill_Chromatic", on, "ColorCorrectionEffect", {
			TintColor = accentColor(), Contrast = 0.12, Saturation = 0.2,
		})
	end
	VisualHandlers.Vignette = applyVignette
	VisualHandlers.MotionBlur = applyMotionBlur
	VisualHandlers.TrailEffect = applyTrail
	VisualHandlers.RainbowAccent = function(on)
		if on then startRainbow() else stopRainbow() end
	end
	VisualHandlers.GlowPulse = function(on)
		if not on then windowStroke.Transparency = 0.35 end
	end
	VisualHandlers.NeonWorld = updateWorldMaterials
	VisualHandlers.GlassWorld = updateWorldMaterials
	VisualHandlers.MetallicWorld = updateWorldMaterials
	VisualHandlers.GhostWorld = updateWorldMaterials
	VisualHandlers.RainbowWorld = updateWorldMaterials
	VisualHandlers.RainEffect = updateWeather
	VisualHandlers.SnowEffect = updateWeather
	VisualHandlers.FireAura = updateWeather
	VisualHandlers.WorldParticles = updateWorldParticles
	VisualHandlers.WetFloor = updateWetFloor
	VisualHandlers.Scanlines = screenEffects
	VisualHandlers.CRT = screenEffects
	VisualHandlers.NightVision = screenEffects
	VisualHandlers.ThermalVision = screenEffects
	VisualHandlers.Negative = screenEffects
	VisualHandlers.Sepia = screenEffects
	VisualHandlers.Wireframe = updateWireframe
	function espToggle(id, title, icon)
		ToggleCard(VisualsPage, {
			id = id, page = "Visuals", title = title, icon = icon, order = nextOrder(),
			onChanged = function(on)
				States[id] = on
				local handler = VisualHandlers[id]
				if handler then pcall(handler, on) end
				local row = SettingRowSync and SettingRowSync[id]
				if row and row.Set then pcall(row.Set, on, true) end
			end,
		})
	end
	espToggle("WH", "WallHack", "◉")
	espToggle("BoxESP", "BoxESP", "▢")
	espToggle("NameESP", "NameESP", "☰")
	espToggle("HealthBar", "HealthBar", "❤")
	espToggle("Tracers", "Tracers", "／")
	espToggle("TargetESP", "TargetESP", "◎")
	if Config.TargetESP then Setters.TargetESP(true, true) end
	espToggle("XRay", "XRay", "◇")
	espToggle("Wall", "WallRemover", "▤")
	espToggle("RedWorld", "RedWorld", "◍")
	espToggle("Textures", "Textures", "▩")
	espToggle("BillboardEffect", "Billboard", "❖")
	espToggle("ChinaHat", "ChinaHat", "♛")
	espToggle("FullBright", "FullBright", "☀")
	espToggle("NoFog", "NoFog", "≈")
	espToggle("SkyEffect", "SkyEffect", "☁")
	espToggle("Bloom", "Bloom", "✧")
	espToggle("DOF", "DOF", "◌")
	espToggle("SunRays", "SunRays", "✺")
	espToggle("Chromatic", "Chromatic", "◑")
	espToggle("Vignette", "Vignette", "▣")
	espToggle("MotionBlur", "MotionBlur", "≋")
	espToggle("TrailEffect", "TrailEffect", "〰")
	espToggle("GlowPulse", "GlowPulse", "◍")
	espToggle("RainbowAccent", "RainbowAccent", "✺")
	espToggle("NeonWorld", "NeonWorld", "✦")
	espToggle("GlassWorld", "GlassWorld", "◈")
	espToggle("MetallicWorld", "MetallicWorld", "◍")
	espToggle("GhostWorld", "GhostWorld", "☁")
	espToggle("RainbowWorld", "RainbowWorld", "✺")
	espToggle("RainEffect", "RainEffect", "☂")
	espToggle("SnowEffect", "SnowEffect", "❄")
	espToggle("FireAura", "FireAura", "✹")
	espToggle("WorldParticles", "WorldParticles", "◌")
	espToggle("WetFloor", "WetFloor", "◈")
	ActionCard(VisualsPage, {
		page = "Visuals", title = "ParticlesMode", icon = "✺", order = nextOrder(),
		values = {"Fireflies", "Snow", "Rain"},
		initial = Config.WorldParticlesMode or "Fireflies",
		onChanged = function(v)
			Config.WorldParticlesMode = v
			pcall(updateWorldParticles)
		end,
	})
	espToggle("Scanlines", "Scanlines", "▤")
	espToggle("CRT", "CRT", "▣")
	espToggle("NightVision", "NightVision", "◉")
	espToggle("ThermalVision", "ThermalVision", "◍")
	espToggle("Negative", "Negative", "◐")
	espToggle("Sepia", "Sepia", "◑")
	espToggle("Wireframe", "Wireframe", "◇")
	espToggle("ScreenShake", "ScreenShake", "≋")
	ActionCard(VisualsPage, {
		page = "Visuals", title = "FOV", icon = "◎", order = nextOrder(),
		values = {70, 80, 90, 100, 110, 120, 140, 160, 180},
		onChanged = function(v) getCamera().FieldOfView = tonumber(v) or 70 end,
	})
	ActionCard(VisualsPage, {
		page = "Visuals", title = "Aspect", icon = "▭", order = nextOrder(),
		values = {"Default", "3:4", "4:3", "16:9", "21:9", "Stretch", "Ultra Wide"},
		onChanged = function(v)
			local cam = getCamera()
			local fov = 70
			if v == "3:4" then fov = 93
			elseif v == "4:3" then fov = 52
			elseif v == "16:9" then fov = 70
			elseif v == "21:9" then fov = 66
			elseif v == "Stretch" then fov = 100
			elseif v == "Ultra Wide" then fov = 140 end
			cam.FieldOfView = fov
		end,
	})
	local MiscPage = Pages["Misc"]
	order = 0
	ActionCard(MiscPage, {
		page = "Misc", title = "TakeScreenshot", icon = "📷", order = nextOrder(),
		values = {L("TakeScreenshot")},
		onChanged = function() takeScreenshot() end,
	})
	ActionCard(MiscPage, {
		page = "Misc", title = "CamPos", icon = "⌖", order = nextOrder(),
		values = {"Move"},
		onChanged = function()
			local cam = getCamera()
			local target = Vector3.new(51.668, 8, -12.647)
			local start = cam.CFrame.Position
			task.spawn(function()
				for t = 0, 1, 0.03 do
					cam.CFrame = CFrame.new(start:Lerp(target, t), cam.CFrame.LookVector)
					task.wait(0.02)
				end
			end)
		end,
	})
	ActionCard(MiscPage, {
		page = "Misc", title = "Teleport", icon = "➤", order = nextOrder(),
		values = {"Move"},
		onChanged = function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			local target = Vector3.new(51.668, 3, -12.647)
			local start = hrp.Position
			task.spawn(function()
				for t = 0, 1, 0.05 do
					hrp.CFrame = CFrame.new(start:Lerp(target, t), hrp.CFrame.LookVector)
					task.wait(0.02)
				end
			end)
		end,
	})
	ActionCard(MiscPage, {
		page = "Misc", title = "FPSBoost", icon = "⚡", order = nextOrder(),
		values = {"Enable"},
		onChanged = function()
			pcall(function() setfpscap(360) end)
			pcall(function()
				Lighting.GlobalShadows = false
				Lighting.ShadowSoftness = 0
			end)
			toastSuccess(L("FPSBoost"), L("Enabled"))
		end,
	})

	-- ===================== Optimization page =====================
	local OptPage = Pages["Optimization"]
	order = 0

	-- 1) Texture compression: checks for textures every 1 second and compresses them
	local TexSaved = {}
	local function compressOne(inst)
		if inst:IsA("Texture") and TexSaved[inst] == nil then
			TexSaved[inst] = {inst.StudsPerTileU, inst.StudsPerTileV}
			inst.StudsPerTileU = math.max(inst.StudsPerTileU, 8)
			inst.StudsPerTileV = math.max(inst.StudsPerTileV, 8)
		end
	end
	local function restoreTextures()
		for inst, saved in next, TexSaved do
			if inst.Parent then
				pcall(function()
					inst.StudsPerTileU = saved[1]
					inst.StudsPerTileV = saved[2]
				end)
			end
		end
		TexSaved = {}
	end
	task.spawn(function()
		while slAlive() do
			if States.TexCompress then
				pcall(function()
					for _, d in next, Workspace:GetDescendants() do
						if d:IsA("Texture") then compressOne(d) end
					end
				end)
			end
			task.wait(1)
		end
	end)

	-- 2) Distant culling: far blocks, other players and particles are not rendered
	local CULL_DIST = 350
	local CulledParts = {}
	local CulledFX = {}
	local function distCullPass()
		local cam = getCamera()
		local origin = cam.CFrame.Position
		local myChar = LocalPlayer.Character
		for _, d in next, Workspace:GetDescendants() do
			local isPart = d:IsA("BasePart")
			local isFX = d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
			if isPart or isFX then
				local skip = myChar and (d == myChar or d:IsDescendantOf(myChar))
				if not skip then
					local pos
					if isPart then
						pos = d.Position
					elseif d.Parent and d.Parent:IsA("BasePart") then
						pos = d.Parent.Position
					end
					if pos then
						local far = (pos - origin).Magnitude > CULL_DIST
						if isPart then
							if far then
								if not CulledParts[d] then
									CulledParts[d] = true
									d.LocalTransparencyModifier = 1
								end
							elseif CulledParts[d] then
								CulledParts[d] = nil
								d.LocalTransparencyModifier = 0
							end
						else
							if far then
								if CulledFX[d] == nil then
									CulledFX[d] = d.Enabled
									d.Enabled = false
								end
							elseif CulledFX[d] ~= nil then
								d.Enabled = CulledFX[d]
								CulledFX[d] = nil
							end
						end
					end
				end
			end
		end
	end
	local function restoreCulling()
		for p in next, CulledParts do
			pcall(function() p.LocalTransparencyModifier = 0 end)
		end
		CulledParts = {}
		for fx, was in next, CulledFX do
			pcall(function() fx.Enabled = was end)
		end
		CulledFX = {}
	end
	task.spawn(function()
		while slAlive() do
			if States.DistCull then pcall(distCullPass) end
			task.wait(0.4)
		end
	end)

	-- 3) Custom FPS: 100 fps cap + smooth picture + always-on FPS counter HUD
	local FpsHud = nil
	local FpsLabel = nil
	local frameCount = 0
	local SmoothSaved = {}
	FpsHud = mk("ScreenGui", {
		Name = "Fill_FpsHud",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
	})
	pcall(function() FpsHud.Parent = PlayerGui end)
	FpsLabel = mk("TextLabel", {
		Size = UDim2.new(0, 170, 0, 30),
		Position = UDim2.new(0, 10, 0, 10),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.35,
		Text = "0 FPS",
		TextColor3 = Theme.Green,
		Font = Enum.Font.Code,
		TextSize = 14,
		ZIndex = 1000,
	}, FpsHud)
	corner(FpsLabel, 8)
	padding(FpsLabel, 0, 10, 0, 10)
	stroke(FpsLabel, accentColor(), 1, 0.45)
	RunService.RenderStepped:Connect(function()
		frameCount += 1
	end)
	task.spawn(function()
		while slAlive() do
			local start = frameCount
			task.wait(1)
			local fps = frameCount - start
			if FpsLabel.Parent then
				if States.Fps100 then
					FpsLabel.Text = fps .. " / 100 FPS"
				else
					FpsLabel.Text = fps .. " FPS"
				end
				FpsLabel.TextColor3 = (fps >= 85 and Theme.Green) or (fps >= 50 and Theme.Amber) or Theme.Red
			end
		end
	end)
	local function startFps100()
		pcall(function() setfpscap(100) end)
		-- smooth picture: disable heavy post effects
		for _, e in next, Lighting:GetChildren() do
			if e:IsA("DepthOfFieldEffect") or e:IsA("MotionBlurEffect") or e:IsA("SunRaysEffect") or e:IsA("BlurEffect") then
				SmoothSaved[e] = e.Enabled
				e.Enabled = false
			end
		end
	end
	local function stopFps100()
		pcall(function() setfpscap(0) end)
		for e, was in next, SmoothSaved do
			if e.Parent then pcall(function() e.Enabled = was end) end
		end
		SmoothSaved = {}
	end
	ToggleCard(OptPage, {
		id = "TexCompress", page = "Optimization", title = "TexCompress", icon = "▩", order = nextOrder(),
		onChanged = function(on)
			States.TexCompress = on
			if not on then restoreTextures() end
		end,
	})
	ToggleCard(OptPage, {
		id = "DistCull", page = "Optimization", title = "DistCull", icon = "◌", order = nextOrder(),
		onChanged = function(on)
			States.DistCull = on
			if not on then restoreCulling() end
		end,
	})
	ToggleCard(OptPage, {
		id = "Fps100", page = "Optimization", title = "Fps100", icon = "⚡", order = nextOrder(),
		onChanged = function(on)
			States.Fps100 = on
			if on then startFps100() else stopFps100() end
		end,
	})
	-- ============ 10 more optimization features ============
	local OptTerrain = Workspace:FindFirstChildOfClass("Terrain")

	-- 1) No shadows
	local savedShadows = nil
	local function applyNoShadows(on)
		if on then
			savedShadows = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
		elseif savedShadows ~= nil then
			Lighting.GlobalShadows = savedShadows
			savedShadows = nil
		end
	end

	-- 2) No fog (optimization)
	local savedFogEnd = nil
	local function applyOptNoFog(on)
		if on then
			savedFogEnd = Lighting.FogEnd
			Lighting.FogEnd = 100000
		elseif savedFogEnd ~= nil then
			Lighting.FogEnd = savedFogEnd
			savedFogEnd = nil
		end
	end

	-- 3) No post effects
	local savedPostFX = {}
	local function applyNoPostFX(on)
		if on then
			for _, e in next, Lighting:GetChildren() do
				if e:IsA("PostEffect") and savedPostFX[e] == nil then
					savedPostFX[e] = e.Enabled
					e.Enabled = false
				end
			end
		else
			for e, was in next, savedPostFX do
				if e.Parent then pcall(function() e.Enabled = was end) end
			end
			savedPostFX = {}
		end
	end

	-- 4) Simple water
	local savedWater = nil
	local function applyWaterLow(on)
		if not OptTerrain then return end
		if on then
			if savedWater == nil then
				savedWater = {
					OptTerrain.WaterWaveSize, OptTerrain.WaterWaveSpeed,
					OptTerrain.WaterReflectance, OptTerrain.WaterTransparency,
				}
			end
			OptTerrain.WaterWaveSize = 0
			OptTerrain.WaterWaveSpeed = 0
			OptTerrain.WaterReflectance = 0
			OptTerrain.WaterTransparency = 1
		elseif savedWater ~= nil then
			OptTerrain.WaterWaveSize = savedWater[1]
			OptTerrain.WaterWaveSpeed = savedWater[2]
			OptTerrain.WaterReflectance = savedWater[3]
			OptTerrain.WaterTransparency = savedWater[4]
			savedWater = nil
		end
	end

	-- 5) No terrain decorations
	local savedDecor = nil
	local function applyNoDecor(on)
		if not OptTerrain then return end
		if on then
			savedDecor = OptTerrain.Decoration
			OptTerrain.Decoration = false
		elseif savedDecor ~= nil then
			OptTerrain.Decoration = savedDecor
			savedDecor = nil
		end
	end

	-- periodic passes for textures/decals, particles, trails/beams, accessories
	local OptTransSaved = {}
	local OptEnabledSaved = {}
	local function optPassTextures(on)
		for _, d in next, Workspace:GetDescendants() do
			if d:IsA("Texture") or d:IsA("Decal") then
				if on then
					if OptTransSaved[d] == nil then
						OptTransSaved[d] = d.Transparency
						d.Transparency = 1
					end
				elseif OptTransSaved[d] ~= nil and d.Parent then
					pcall(function() d.Transparency = OptTransSaved[d] end)
					OptTransSaved[d] = nil
				end
			end
		end
	end
	local function optPassEnabled(on, classList)
		for _, d in next, Workspace:GetDescendants() do
			local match = false
			for _, c in next, classList do
				if d:IsA(c) then match = true break end
			end
			if match then
				if on then
					if OptEnabledSaved[d] == nil then
						OptEnabledSaved[d] = d.Enabled
						d.Enabled = false
					end
				elseif OptEnabledSaved[d] ~= nil and d.Parent then
					pcall(function() d.Enabled = OptEnabledSaved[d] end)
					OptEnabledSaved[d] = nil
				end
			end
		end
	end
	local function optPassAccessories(on)
		for _, plr in next, Players:GetPlayers() do
			if plr ~= LocalPlayer and plr.Character then
				for _, acc in next, plr.Character:GetDescendants() do
					if acc:IsA("Accessory") then
						for _, p in next, acc:GetDescendants() do
							if p:IsA("BasePart") then
								p.LocalTransparencyModifier = on and 1 or 0
							end
						end
					end
				end
			end
		end
	end
	task.spawn(function()
		while slAlive() do
			if States.NoTextures then pcall(optPassTextures, true) end
			if States.NoParticles then pcall(optPassEnabled, true, {"ParticleEmitter"}) end
			if States.NoTrailsBeams then pcall(optPassEnabled, true, {"Trail", "Beam"}) end
			if States.NoAccessories then pcall(optPassAccessories, true) end
			-- re-apply each pass: the game can reset Terrain.Decoration after our config load
			if States.NoDecor and OptTerrain then pcall(function() OptTerrain.Decoration = false end) end
			task.wait(1)
		end
	end)

	ToggleCard(OptPage, {
		id = "NoShadows", page = "Optimization", title = "NoShadows", icon = "☄", order = nextOrder(),
		onChanged = function(on)
			States.NoShadows = on
			applyNoShadows(on)
		end,
	})
	ToggleCard(OptPage, {
		id = "OptNoFog", page = "Optimization", title = "NoFog", icon = "≈", order = nextOrder(),
		onChanged = function(on)
			States.OptNoFog = on
			applyOptNoFog(on)
		end,
	})
	ToggleCard(OptPage, {
		id = "NoPostFX", page = "Optimization", title = "NoPostFX", icon = "◑", order = nextOrder(),
		onChanged = function(on)
			States.NoPostFX = on
			applyNoPostFX(on)
		end,
	})
	ToggleCard(OptPage, {
		id = "WaterLow", page = "Optimization", title = "WaterLow", icon = "◉", order = nextOrder(),
		onChanged = function(on)
			States.WaterLow = on
			applyWaterLow(on)
		end,
	})
	ToggleCard(OptPage, {
		id = "NoDecor", page = "Optimization", title = "NoDecor", icon = "❀", order = nextOrder(),
		onChanged = function(on)
			States.NoDecor = on
			applyNoDecor(on)
		end,
	})
	ToggleCard(OptPage, {
		id = "NoTextures", page = "Optimization", title = "NoTextures", icon = "▩", order = nextOrder(),
		onChanged = function(on)
			States.NoTextures = on
			if not on then pcall(optPassTextures, false) end
		end,
	})
	ToggleCard(OptPage, {
		id = "NoParticles", page = "Optimization", title = "NoParticles", icon = "✹", order = nextOrder(),
		onChanged = function(on)
			States.NoParticles = on
			if not on then pcall(optPassEnabled, false, {"ParticleEmitter"}) end
		end,
	})
	ToggleCard(OptPage, {
		id = "NoTrailsBeams", page = "Optimization", title = "NoTrailsBeams", icon = "〰", order = nextOrder(),
		onChanged = function(on)
			States.NoTrailsBeams = on
			if not on then pcall(optPassEnabled, false, {"Trail", "Beam"}) end
		end,
	})
	ToggleCard(OptPage, {
		id = "NoAccessories", page = "Optimization", title = "NoAccessories", icon = "♛", order = nextOrder(),
		onChanged = function(on)
			States.NoAccessories = on
			if not on then pcall(optPassAccessories, false) end
		end,
	})
	ActionCard(OptPage, {
		page = "Optimization", title = "CullDist", icon = "⌖", order = nextOrder(),
		values = {150, 250, 350, 500, 750},
		initial = 350,
		onChanged = function(v)
			CULL_DIST = tonumber(v) or 350
		end,
	})
	-- ============ end 10 more optimization features ============

	-- =================== end Optimization page ===================

	function buildStatsPage()
		local StatsPage = Pages["Stats"]
		order = 0
		local function statColor(ratio)
			if ratio >= 0.66 then return Theme.Green end
			if ratio >= 0.33 then return Theme.Amber end
			return Theme.Red
		end
		local function statTile(cfg)
			local card = mk("Frame", {
				Name = "Stat_" .. cfg.key,
				Size = UDim2.new(0, 218, 0, 100),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0.06,
				BorderSizePixel = 0,
				LayoutOrder = cfg.order,
				ZIndex = 7,
			}, StatsPage)
			corner(card, 12)
			stroke(card, Theme.Line, 1, 0.6)
			local chip = mk("Frame", {
				Size = UDim2.new(0, 28, 0, 28),
				Position = UDim2.new(0, 12, 0, 12),
				BackgroundColor3 = accentColor(),
				BackgroundTransparency = 0.84,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, card)
			corner(chip, 9)
			local chipStroke = stroke(chip, accentColor(), 1, 0.5)
			local glyph = mk("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = cfg.icon,
				TextColor3 = accentColor(),
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				ZIndex = 9,
			}, chip)
			local title = mk("TextLabel", {
				Size = UDim2.new(1, -60, 0, 16),
				Position = UDim2.new(0, 48, 0, 13),
				BackgroundTransparency = 1,
				Text = L(cfg.title),
				TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 9,
			}, card)
			local valueLbl
			if cfg.value ~= false then
				valueLbl = mk("TextLabel", {
					Size = UDim2.new(1, -24, 0, cfg.valueHeight or 24),
					Position = UDim2.new(0, 12, 0, cfg.valueY or 42),
					BackgroundTransparency = 1,
					Text = cfg.valueText or "--",
					TextColor3 = Theme.Text,
					Font = Enum.Font.GothamBlack,
					TextSize = cfg.valueSize or 20,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ZIndex = 9,
				}, card)
			end
			local bar
			if cfg.bar ~= false then
				local barH = cfg.barHeight or 8
				local barBg = mk("Frame", {
					Size = UDim2.new(1, -24, 0, barH),
					Position = UDim2.new(0, 12, 0, cfg.barY or 76),
					BackgroundColor3 = Color3.fromRGB(40, 42, 58),
					BorderSizePixel = 0,
					ClipsDescendants = true,
					ZIndex = 8,
				}, card)
				corner(barBg, math.floor(barH / 2))
				bar = mk("Frame", {
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundColor3 = accentColor(),
					BorderSizePixel = 0,
					ZIndex = 9,
				}, barBg)
				corner(bar, math.floor(barH / 2))
			end
			onAccent(function()
				chip.BackgroundColor3 = accentColor()
				chipStroke.Color = accentColor()
				glyph.TextColor3 = accentColor()
			end)
			onLanguage(function() title.Text = L(cfg.title) end)
			registerFeature({key = cfg.title, page = "Stats", card = card, kind = "stat"})
			return {
				Card = card,
				Value = valueLbl,
				Bar = bar,
				setText = function(text)
					if valueLbl then valueLbl.Text = tostring(text) end
				end,
				setBar = function(ratio, color)
					if not bar then return end
					ratio = math.clamp(ratio or 0, 0, 1)
					bar.BackgroundColor3 = color or accentColor()
					tw(bar, 0.18, {Size = UDim2.new(ratio, 0, 1, 0)}, Enum.EasingStyle.Quad)
				end,
			}
		end
		local fpsTile = statTile({
			key = "FPS", title = "FPS", icon = "⚡", order = nextOrder(),
		})
		local pingTile = statTile({
			key = "Ping", title = "Ping", icon = "≈", order = nextOrder(),
		})
		local hpTile = statTile({
			key = "Health", title = "Health", icon = "♥", order = nextOrder(),
			value = false, barHeight = 24, barY = 54,
		})
		local posTile = statTile({
			key = "Position", title = "Position", icon = "⌖", order = nextOrder(),
			bar = false, valueSize = 14, valueY = 44, valueHeight = 46,
			valueText = "X --   Y --\nZ --",
		})
		local plTile = statTile({
			key = "PlayersOnline", title = "PlayersOnline", icon = "❖", order = nextOrder(),
		})
		local fpsFrames, fpsClock = 0, 0
		Fill_ON(RunService.RenderStepped):Connect(function(dt)
			fpsFrames = fpsFrames + 1
			fpsClock = fpsClock + dt
		end)
		local StatsService
		pcall(function() StatsService = game:GetService("Stats") end)
		task.spawn(function()
			while slAlive() and G.ScreenGui and G.ScreenGui.Parent do
				local fps = 0
				if fpsClock > 0.2 then
					fps = math.floor(fpsFrames / fpsClock + 0.5)
					fpsFrames, fpsClock = 0, 0
				end
				if StatsPage.Visible then
					fpsTile.setText(fps)
					fpsTile.setBar(fps / 120, statColor(math.clamp(fps / 120, 0, 1)))
					local ping = 0
					pcall(function()
						local p = LocalPlayer:GetNetworkPing()
						if type(p) == "number" then ping = math.floor(p * 1000 + 0.5) end
					end)
					if ping <= 0 then
						pcall(function()
							ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
						end)
					end
					pingTile.setText(ping .. " ms")
					local pingRatio = math.clamp(1 - ping / 300, 0, 1)
					pingTile.setBar(pingRatio, statColor(pingRatio))
					local char = LocalPlayer.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if hum and hum.MaxHealth > 0 then
						local ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
						hpTile.setBar(ratio, mix(Theme.Red, Theme.Green, ratio))
					else
						hpTile.setBar(0, Theme.Red)
					end
					local pos
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					if hrp then
						pos = hrp.Position
					else
						pos = getCamera().CFrame.Position
					end
					posTile.setText(string.format("X %d   Y %d\nZ %d",
						math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z)))
					local online = #Players:GetPlayers()
					local maxPlayers = Players.MaxPlayers
					plTile.setText(online .. " / " .. maxPlayers)
					plTile.setBar(maxPlayers > 0 and online / maxPlayers or 0, accentColor())
				end
				task.wait(0.4)
			end
		end)
		local HUD = mk("Frame", {
			Name = "FillHud",
			Size = UDim2.fromOffset(252, 36),
			Position = UDim2.fromOffset(tonumber(Config.HudPos[1]) or 24, tonumber(Config.HudPos[2]) or 140),
			BackgroundColor3 = Color3.fromRGB(14, 15, 22),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			Visible = Config.HudEnabled and true or false,
			ClipsDescendants = true,
			ZIndex = 0,
		}, G.ScreenGui)
		corner(HUD, 18)
		local hudStroke = stroke(HUD, accentColor(), 1, 0.55)
		local hudLogo = mk("Frame", {
			Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 5, 0.5, -13),
			BackgroundColor3 = Color3.fromRGB(255, 146, 40), BorderSizePixel = 0, ZIndex = 41,
		}, HUD)
		corner(hudLogo, 8)
		mk("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "F",
			TextColor3 = Color3.fromRGB(12, 12, 18), Font = Enum.Font.GothamBlack, TextSize = 15, ZIndex = 42,
		}, hudLogo)
		local hudBrand = mk("TextLabel", {
			Size = UDim2.new(0, 40, 0, 14), Position = UDim2.new(0, 37, 0.5, -7),
			BackgroundTransparency = 1, Text = "FILL", TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41,
		}, HUD)
		mk("Frame", {
			Size = UDim2.new(0, 3, 0, 3), Position = UDim2.new(0, 79, 0.5, -1),
			BackgroundColor3 = Theme.Dim, BorderSizePixel = 0, ZIndex = 41,
		}, HUD)
		local hudMain = mk("TextLabel", {
			Size = UDim2.new(0, 82, 0, 14), Position = UDim2.new(0, 86, 0.5, -7),
			BackgroundTransparency = 1, Text = "-- FPS", TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41,
		}, HUD)
		mk("Frame", {
			Size = UDim2.new(0, 3, 0, 3), Position = UDim2.new(0, 170, 0.5, -1),
			BackgroundColor3 = Theme.Dim, BorderSizePixel = 0, ZIndex = 41,
		}, HUD)
		local hudPing = mk("TextLabel", {
			Size = UDim2.new(0, 68, 0, 14), Position = UDim2.new(0, 177, 0.5, -7),
			BackgroundTransparency = 1, Text = "-- ms", TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 41,
		}, HUD)
		local hudBarBg = mk("Frame", {
			Size = UDim2.new(1, -12, 0, 2), Position = UDim2.new(0, 6, 1, -4),
			BackgroundColor3 = Color3.fromRGB(45, 47, 62), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 41,
		}, HUD)
		corner(hudBarBg, 1)
		local hudBar = mk("Frame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Theme.Green, BorderSizePixel = 0, ZIndex = 42,
		}, hudBarBg)
		corner(hudBar, 1)
		local hudDrag = mk("TextButton", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, Active = false, ZIndex = 45,
		}, HUD)
		local hudDragging, hudOffset = false, nil
		Fill_ON(hudDrag.InputBegan):Connect(function(input)
			if not (Config.HudEnabled and G.MenuVisible) then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				hudDragging = true
				hudOffset = Vector2.new(input.Position.X, input.Position.Y) - Vector2.new(HUD.AbsolutePosition.X, HUD.AbsolutePosition.Y)
			end
		end)
		Fill_ON(UserInputService.InputChanged):Connect(function(input)
			if not hudDragging then return end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local cam = getCamera()
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local p = Vector2.new(input.Position.X, input.Position.Y) - hudOffset
			p = Vector2.new(math.clamp(p.X, 0, vp.X - HUD.AbsoluteSize.X), math.clamp(p.Y, 0, vp.Y - HUD.AbsoluteSize.Y))
			HUD.Position = UDim2.fromOffset(math.floor(p.X), math.floor(p.Y))
		end)
		Fill_ON(UserInputService.InputEnded):Connect(function(input)
			if not hudDragging then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				hudDragging = false
				Config.HudPos = {math.floor(HUD.Position.X.Offset), math.floor(HUD.Position.Y.Offset)}
				saveConfig()
			end
		end)
		onAccent(function(c) hudStroke.Color = c end)
		ToggleCard(StatsPage, {
			id = "HudEnabled", page = "Stats", title = "HudEnabled", icon = "▣", order = nextOrder(),
			onChanged = function(on)
				Config.HudEnabled = on
				HUD.Visible = on
				saveConfig()
			end,
		})
		if Config.HudEnabled then Setters.HudEnabled(true, true) end
		task.spawn(function()
			while slAlive() and G.ScreenGui and G.ScreenGui.Parent do
				if Config.HudEnabled then
					local fps = math.floor(fpsFrames / math.max(fpsClock, 0.01) + 0.5)
					local ping = 0
					pcall(function()
						local p = LocalPlayer:GetNetworkPing()
						if type(p) == "number" then ping = math.floor(p * 1000 + 0.5) end
					end)
					hudMain.Text = fps .. " FPS"
					hudPing.Text = ping .. " ms"
					local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					local ratio = 0
					if hum and hum.MaxHealth > 0 then ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1) end
					hudBar.Size = UDim2.new(ratio, 0, 1, 0)
					hudBar.BackgroundColor3 = mix(Theme.Red, Theme.Green, ratio)
				end
				hudDrag.Active = Config.HudEnabled and G.MenuVisible or false
				task.wait(0.25)
			end
		end)
	end -- buildStatsPage
	buildStatsPage()
	function targetMarkPick()
		local cam = getCamera()
		if not cam then return nil end
		local mp = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		local best, bestD = nil, 120
		for _, char in next, getTargets() do
			local head = slHeadOf(char)
			local hum = slHumOf(char)
			if head and hum and hum.Health > 0 then
				local sp, on = cam:WorldToViewportPoint(head.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - mp).Magnitude
					if d < bestD then best, bestD = char, d end
				end
			end
		end
		return best
	end
	function buildTargetEsp()
		local bg = mk("BillboardGui", {
			Name = "FillTargetMark", Size = UDim2.fromOffset(56, 56),
			StudsOffset = Vector3.new(0, 3, 0), AlwaysOnTop = true, Enabled = false, MaxDistance = 2000,
		}, G.ESP_Container)
		local box = mk("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(15, 16, 24),
			BackgroundTransparency = 0.2, BorderSizePixel = 0,
		}, bg)
		corner(box, 12)
		local bst = stroke(box, accentColor(), 2, 0.1)
		local lbl = mk("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tostring(Config.TargetMark or "F"),
			TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBlack, TextSize = 30,
		}, box)
		G.TargetMarkGui, G.TargetMarkLabel, G.TargetMarkBox = bg, lbl, box
		onAccent(function(c)
			bst.Color = c
			box.BackgroundColor3 = mix(Color3.fromRGB(15, 16, 24), c, 0.3)
		end)
		VisualHandlers.TargetESP = function(on)
			Config.TargetESP = on
			saveConfig()
			bg.Enabled = on and bg.Adornee ~= nil or false
		end
		task.spawn(function()
			while slAlive() do
				if States.TargetESP then
					local head = slHeadOf(targetMarkPick())
					if head and head.Parent then
						bg.Adornee = head
						bg.Enabled = true
					else
						bg.Enabled = false
					end
				else
					bg.Enabled = false
				end
				task.wait(0.08)
			end
		end)
	end
	buildTargetEsp()
	function makeWings()
		local model = Instance.new("Model")
		model.Name = "FillWings"
		local pivots = {}
		-- Feather layout replicated from the reference wing model (offsets relative to each wing pivot)
		local LONG  = Vector3.new(0.181647, 0.352662, 2.188997)
		local LONG2 = Vector3.new(0.181647, 0.401599, 2)
		local SMALL = Vector3.new(0.181647, 0.255779, 0.317033)
		local TINY  = Vector3.new(0.181647, 0.434866, 0.130684)
		local feathers = {
			{LONG,  -0.63, 1.68}, {LONG2, -1.01, 1.29}, {LONG, -0.33, 1.93},
			{LONG,   0.01, 2.25}, {LONG,   0.35, 2.67}, {LONG,  0.64, 2.83},
			{SMALL,  0.94, 2.12}, {SMALL,  0.84, 2.82},
			{TINY,   0.77, 3.28}, {TINY,   0.77, 2.51}, {TINY,  1.00, 3.57},
		}
		for side = -1, 1, 2 do
			local pivot = Instance.new("Part")
			pivot.Name = side > 0 and "WingR" or "WingL"
			pivot.Size = Vector3.new(0.2, 0.2, 0.2)
			pivot.Transparency = 1
			pivot.CanCollide = false
			pivot.CanQuery = false
			pivot.CanTouch = false
			pivot.Massless = true
			pivot.CFrame = CFrame.new(side * 0.3, 0.45, 0.5)
			pivot.Parent = model
			local function addFeather(size, dy, spread)
				local p = Instance.new("Part")
				p.Name = "Feather"
				p.Size = size
				p.Color = Color3.fromRGB(248, 248, 248)
				p.Material = Enum.Material.Neon
				p.Transparency = 0.02
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.CastShadow = false
				p.Massless = true
				local off = CFrame.new(side * spread, dy, 0) * CFrame.Angles(0, math.rad(90), 0)
				p.CFrame = pivot.CFrame * off
				p.Parent = model
				local w2 = Instance.new("Weld")
				w2.Part0 = pivot
				w2.Part1 = p
				w2.C0 = off
				w2.C1 = CFrame.identity
				w2.Parent = p
			end
			for _, f in ipairs(feathers) do
				addFeather(f[1], f[2], f[3])
			end
			-- center feather shared between the wings
			addFeather(LONG, -0.63, 0.12)
			local gem = Instance.new("Part")
			gem.Name = "WingGem"
			gem.Shape = Enum.PartType.Ball
			gem.Size = Vector3.new(0.24, 0.24, 0.24)
			gem.Color = Color3.fromRGB(160, 140, 255)
			gem.Material = Enum.Material.Neon
			gem.CanCollide = false
			gem.CanQuery = false
			gem.CanTouch = false
			gem.CastShadow = false
			gem.Massless = true
			gem.CFrame = pivot.CFrame
			gem.Parent = model
			local gw = Instance.new("Weld")
			gw.Part0 = pivot
			gw.Part1 = gem
			gw.C0 = CFrame.identity
			gw.C1 = CFrame.identity
			gw.Parent = gem
			pivots[#pivots + 1] = {part = pivot, side = side, base = pivot.CFrame}
		end
		return model, pivots
	end
	function destroyWings(char)
		char = char or LocalPlayer.Character
		local m = char and char:FindFirstChild("FillWings")
		if m then
			if G.wingSets then G.wingSets[m] = nil end
			m:Destroy()
		end
	end
	function buildWings(char)
		char = char or LocalPlayer.Character
		if not char then return end
		local old = char:FindFirstChild("FillWings")
		if old then
			if G.wingSets then G.wingSets[old] = nil end
			old:Destroy()
		end
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		if not torso or not torso:IsA("BasePart") then return end
		local model, pivots = makeWings()
		model.Parent = char
		local list = {}
		for _, e in next, pivots do
			local w = Instance.new("Weld")
			w.Part0 = torso
			w.Part1 = e.part
			w.C0 = e.base
			w.C1 = CFrame.identity
			w.Parent = e.part
			list[#list + 1] = {w = w, base = e.base, side = e.side}
		end
		G.wingSets = G.wingSets or {}
		G.wingSets[model] = {welds = list}
	end
	function makeHalo()
		local model = Instance.new("Model")
		model.Name = "FillHalo"
		local pivot = Instance.new("Part")
		pivot.Name = "HaloPivot"
		pivot.Size = Vector3.new(0.2, 0.2, 0.2)
		pivot.Transparency = 1
		pivot.CanCollide = false
		pivot.CanQuery = false
		pivot.CanTouch = false
		pivot.Massless = true
		pivot.CFrame = CFrame.identity
		pivot.Parent = model
		local SEGS, RADIUS = 16, 0.75
		for i = 1, SEGS do
			local ang = (i / SEGS) * math.pi * 2
			local seg = Instance.new("Part")
			seg.Name = "HaloSeg"
			seg.Size = Vector3.new(0.36, 0.1, 0.14)
			seg.Color = Color3.fromRGB(255, 216, 120)
			seg.Material = Enum.Material.Neon
			seg.Transparency = 0.05
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.Massless = true
			local off = CFrame.new(math.cos(ang) * RADIUS, 0, math.sin(ang) * RADIUS)
				* CFrame.Angles(0, -ang, 0)
			seg.CFrame = pivot.CFrame * off
			seg.Parent = model
			local w = Instance.new("Weld")
			w.Part0 = pivot
			w.Part1 = seg
			w.C0 = off
			w.C1 = CFrame.identity
			w.Parent = seg
		end
		return model, pivot
	end
	function destroyHalo(char)
		char = char or LocalPlayer.Character
		local m = char and char:FindFirstChild("FillHalo")
		if m then
			if G.haloSets then G.haloSets[m] = nil end
			m:Destroy()
		end
	end
	function buildHalo(char)
		char = char or LocalPlayer.Character
		if not char then return end
		local old = char:FindFirstChild("FillHalo")
		if old then
			if G.haloSets then G.haloSets[old] = nil end
			old:Destroy()
		end
		local head = char:FindFirstChild("Head")
		if not head or not head:IsA("BasePart") then return end
		local model, pivot = makeHalo()
		model.Parent = char
		local base = CFrame.new(0, head.Size.Y / 2 + 0.6, 0)
		local w = Instance.new("Weld")
		w.Part0 = head
		w.Part1 = pivot
		w.C0 = base
		w.C1 = CFrame.identity
		w.Parent = pivot
		G.haloSets = G.haloSets or {}
		G.haloSets[model] = {w = w, base = base}
	end
	-- Світні черевики: неонові ботинки + бонус швидкості (+4)
	function makeBoots()
		local model = Instance.new("Model")
		model.Name = "FillBoots"
		local function addBoot(name, x)
			local b = Instance.new("Part")
			b.Name = name
			b.Size = Vector3.new(0.55, 0.34, 0.9)
			b.Color = Color3.fromRGB(80, 220, 255)
			b.Material = Enum.Material.Neon
			b.Transparency = 0.2
			b.CanCollide = false
			b.CanQuery = false
			b.CanTouch = false
			b.CastShadow = false
			b.Massless = true
			b.CFrame = CFrame.new(x, 0, 0)
			b.Parent = model
			return b
		end
		local lb = addBoot("LeftGlowBoot", -0.4)
		local rb = addBoot("RightGlowBoot", 0.4)
		return model, lb, rb
	end
	function destroyBoots(char)
		char = char or LocalPlayer.Character
		local m = char and char:FindFirstChild("FillBoots")
		if m then
			if G.bootSets then G.bootSets[m] = nil end
			m:Destroy()
		end
	end
	function buildBoots(char)
		char = char or LocalPlayer.Character
		if not char then return end
		local old = char:FindFirstChild("FillBoots")
		if old then
			if G.bootSets then G.bootSets[old] = nil end
			old:Destroy()
		end
		local lFoot = char:FindFirstChild("LeftFoot") or char:FindFirstChild("Left Leg")
		local rFoot = char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Leg")
		if not lFoot or not rFoot or not lFoot:IsA("BasePart") or not rFoot:IsA("BasePart") then return end
		local model, lb, rb = makeBoots()
		model.Parent = char
		local function attach(boot, foot)
			local w = Instance.new("Weld")
			w.Part0 = foot
			w.Part1 = boot
			w.C0 = CFrame.new(0, -foot.Size.Y / 2 - 0.06, 0)
			w.C1 = CFrame.identity
			w.Parent = boot
		end
		attach(lb, lFoot)
		attach(rb, rFoot)
		G.bootSets = G.bootSets or {}
		G.bootSets[model] = {lb = lb, rb = rb}
	end
	function applyBootsSpeed(on)
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local base = G.SpeedValue or 16
		hum.WalkSpeed = on and (base + 4) or base
	end
	-- Сфера-компаньйон: світна куля з кільцем, що обертається навколо гравця
	function makeOrb()
		local model = Instance.new("Model")
		model.Name = "FillOrb"
		local pivot = Instance.new("Part")
		pivot.Name = "OrbPivot"
		pivot.Size = Vector3.new(0.2, 0.2, 0.2)
		pivot.Transparency = 1
		pivot.CanCollide = false
		pivot.CanQuery = false
		pivot.CanTouch = false
		pivot.Massless = true
		pivot.CFrame = CFrame.identity
		pivot.Parent = model
		local orb = Instance.new("Part")
		orb.Name = "OrbCore"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(0.5, 0.5, 0.5)
		orb.Color = Color3.fromRGB(170, 120, 255)
		orb.Material = Enum.Material.Neon
		orb.Transparency = 0.05
		orb.CanCollide = false
		orb.CanQuery = false
		orb.CanTouch = false
		orb.CastShadow = false
		orb.Massless = true
		orb.CFrame = pivot.CFrame
		orb.Parent = model
		local ow = Instance.new("Weld")
		ow.Part0 = pivot
		ow.Part1 = orb
		ow.C0 = CFrame.identity
		ow.C1 = CFrame.identity
		ow.Parent = orb
		local SEGS, RADIUS = 10, 0.45
		for i = 1, SEGS do
			local ang = (i / SEGS) * math.pi * 2
			local seg = Instance.new("Part")
			seg.Name = "OrbRingSeg"
			seg.Size = Vector3.new(0.18, 0.06, 0.07)
			seg.Color = Color3.fromRGB(210, 180, 255)
			seg.Material = Enum.Material.Neon
			seg.Transparency = 0.15
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.Massless = true
			local off = CFrame.new(math.cos(ang) * RADIUS, 0, math.sin(ang) * RADIUS)
				* CFrame.Angles(0, -ang, 0) * CFrame.Angles(math.rad(22), 0, 0)
			seg.CFrame = pivot.CFrame * off
			seg.Parent = model
			local w = Instance.new("Weld")
			w.Part0 = pivot
			w.Part1 = seg
			w.C0 = off
			w.C1 = CFrame.identity
			w.Parent = seg
		end
		return model, pivot
	end
	function destroyOrb(char)
		char = char or LocalPlayer.Character
		local m = char and char:FindFirstChild("FillOrb")
		if m then
			if G.orbSets then G.orbSets[m] = nil end
			m:Destroy()
		end
	end
	function buildOrb(char)
		char = char or LocalPlayer.Character
		if not char then return end
		local old = char:FindFirstChild("FillOrb")
		if old then
			if G.orbSets then G.orbSets[old] = nil end
			old:Destroy()
		end
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		if not torso or not torso:IsA("BasePart") then return end
		local model, pivot = makeOrb()
		model.Parent = char
		local base = CFrame.new(0, 0.4, 0)
		local w = Instance.new("Weld")
		w.Part0 = torso
		w.Part1 = pivot
		w.C0 = base
		w.C1 = CFrame.identity
		w.Parent = pivot
		G.orbSets = G.orbSets or {}
		G.orbSets[model] = {w = w, base = base}
	end
	-- Плащ: сегментований плащ, що хвилясто розвівається
	function makeCape()
		local model = Instance.new("Model")
		model.Name = "FillCape"
		local pivot = Instance.new("Part")
		pivot.Name = "CapePivot"
		pivot.Size = Vector3.new(0.2, 0.2, 0.2)
		pivot.Transparency = 1
		pivot.CanCollide = false
		pivot.CanQuery = false
		pivot.CanTouch = false
		pivot.Massless = true
		pivot.CFrame = CFrame.identity
		pivot.Parent = model
		local ROWS, ROW_H = 5, 0.42
		local prev = pivot
		local links = {}
		for i = 1, ROWS do
			local seg = Instance.new("Part")
			seg.Name = "CapeSeg" .. i
			seg.Size = Vector3.new(1.7 - i * 0.14, ROW_H, 0.1)
			seg.Color = Color3.fromRGB(158, 27, 62)
			seg.Material = Enum.Material.Fabric
			seg.Transparency = 0.04
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.Massless = true
			local off = CFrame.new(0, -ROW_H, 0)
			seg.CFrame = prev.CFrame * off
			seg.Parent = model
			local w = Instance.new("Weld")
			w.Part0 = prev
			w.Part1 = seg
			w.C0 = off
			w.C1 = CFrame.identity
			w.Parent = seg
			links[#links + 1] = {w = w, base = off, i = i}
			prev = seg
		end
		return model, pivot, links
	end
	function destroyCape(char)
		char = char or LocalPlayer.Character
		local m = char and char:FindFirstChild("FillCape")
		if m then
			if G.capeSets then G.capeSets[m] = nil end
			m:Destroy()
		end
	end
	function buildCape(char)
		char = char or LocalPlayer.Character
		if not char then return end
		local old = char:FindFirstChild("FillCape")
		if old then
			if G.capeSets then G.capeSets[old] = nil end
			old:Destroy()
		end
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		if not torso or not torso:IsA("BasePart") then return end
		local model, pivot, links = makeCape()
		model.Parent = char
		local base = CFrame.new(0, -torso.Size.Y / 2 + 0.25, torso.Size.Z / 2 + 0.08)
		local w = Instance.new("Weld")
		w.Part0 = torso
		w.Part1 = pivot
		w.C0 = base
		w.C1 = CFrame.identity
		w.Parent = pivot
		G.capeSets = G.capeSets or {}
		G.capeSets[model] = {links = links}
	end
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local sets = G.wingSets
		if not sets then return end
		G.wingPhase = (G.wingPhase or 0) + dt * (States.Fly and 7 or 1.6)
		local flap = math.sin(G.wingPhase) * (States.Fly and 0.3 or 0.055)
		for model, set in next, sets do
			if not model.Parent then
				sets[model] = nil
			else
				for _, e in next, set.welds do
					e.w.C0 = e.base * CFrame.Angles(0, 0, -e.side * flap)
				end
			end
		end
	end)
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local sets = G.haloSets
		if not sets then return end
		G.haloPhase = (G.haloPhase or 0) + dt * 1.4
		for model, e in next, sets do
			if not model.Parent then
				sets[model] = nil
			else
				e.w.C0 = e.base * CFrame.Angles(0, G.haloPhase, 0)
			end
		end
	end)
	-- Анімації нових косметик: орбіта сфери, хвиля плаща, пульс черевиків
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local sets = G.orbSets
		if not sets then return end
		G.orbPhase = (G.orbPhase or 0) + dt * 2.2
		for model, e in next, sets do
			if not model.Parent then
				sets[model] = nil
			else
				e.w.C0 = e.base * CFrame.new(
					math.cos(G.orbPhase) * 1.5,
					math.sin(G.orbPhase * 1.7) * 0.45,
					math.sin(G.orbPhase) * 1.5
				)
			end
		end
	end)
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local sets = G.capeSets
		if not sets then return end
		G.capePhase = (G.capePhase or 0) + dt * 3
		for model, e in next, sets do
			if not model.Parent then
				sets[model] = nil
			else
				for _, l in next, e.links do
					local sway = math.sin(G.capePhase - l.i * 0.55) * (0.05 + l.i * 0.022)
					l.w.C0 = l.base * CFrame.Angles(sway, 0, 0)
				end
			end
		end
	end)
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local sets = G.bootSets
		if not sets then return end
		G.bootPhase = (G.bootPhase or 0) + dt * 4
		local pulse = 0.18 + math.abs(math.sin(G.bootPhase)) * 0.22
		for model, e in next, sets do
			if not model.Parent then
				sets[model] = nil
			else
				e.lb.Transparency = pulse
				e.rb.Transparency = pulse
			end
		end
	end)
	G.previewSpin = 0
	Fill_ON(RunService.RenderStepped):Connect(function(dt)
		local model = G.WingsPreviewModel
		if not model or not model.Parent then return end
		G.previewSpin = G.previewSpin + dt * 0.7
		model:PivotTo(CFrame.new(0, -1.1, 0) * CFrame.Angles(0, G.previewSpin, 0))
		local hm2 = G.HaloPreviewModel
		if hm2 and hm2.Parent then
			hm2:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, G.previewSpin * 0.8, 0))
		end
		if G.ExtraPreviewSpins then
			for _, e in next, G.ExtraPreviewSpins do
				local m = e.model
				if m and m.Parent then
					m:PivotTo(CFrame.new(0, e.y or 0, 0) * CFrame.Angles(0, G.previewSpin * (e.speed or 0.8), 0))
				end
			end
		end
	end)
	function applyFlyCamera()
		local cam = getCamera()
		if not cam then return end
		cam.CameraMode = Enum.CameraMode.Classic
		if States.Fly then
			LocalPlayer.CameraMinZoomDistance = 10
			LocalPlayer.CameraMaxZoomDistance = 60
		else
			LocalPlayer.CameraMinZoomDistance = 0.5
			LocalPlayer.CameraMaxZoomDistance = 400
		end
	end
	G.lastSpaceAt = 0
	Fill_ON(UserInputService.InputBegan):Connect(function(input, processed)
		if processed or input.KeyCode ~= Enum.KeyCode.Space then return end
		if not Config.WingsEquipped then return end
		if UserInputService:GetFocusedTextBox() then return end
		local now = os.clock()
		if now - (G.lastSpaceAt or 0) <= 0.35 then
			G.lastSpaceAt = 0
			SetFly(not States.Fly)
			if States.Fly then toastInfo(L("Wings"), L("FlyHint")) end
		else
			G.lastSpaceAt = now
		end
	end)
	function creditKill(char)
		if char == LocalPlayer.Character then return end
		Config.Kills = (Config.Kills or 0) + 1
		Config.Coins = (Config.Coins or 0) + 1
		saveConfig()
		if G.RefreshCosmetics then pcall(G.RefreshCosmetics) end
		toastSuccess("+1 " .. L("Coins"), tostring(Config.Coins))
	end
	task.spawn(function()
		while slAlive() do
			for _, plr in next, Players:GetPlayers() do
				if plr ~= LocalPlayer then
					local ch = plr.Character
					if ch then
						local want = ch:GetAttribute("FillWings")
						local has = ch:FindFirstChild("FillWings")
						if want and not has then
							pcall(buildWings, ch)
						elseif not want and has then
							if G.wingSets then G.wingSets[has] = nil end
							has:Destroy()
						end
						local wantHalo = ch:GetAttribute("FillHalo")
						local hasHalo = ch:FindFirstChild("FillHalo")
						if wantHalo and not hasHalo then
							pcall(buildHalo, ch)
						elseif not wantHalo and hasHalo then
							if G.haloSets then G.haloSets[hasHalo] = nil end
							hasHalo:Destroy()
						end
						local wantBoots = ch:GetAttribute("FillBoots")
						local hasBoots = ch:FindFirstChild("FillBoots")
						if wantBoots and not hasBoots then
							pcall(buildBoots, ch)
						elseif not wantBoots and hasBoots then
							if G.bootSets then G.bootSets[hasBoots] = nil end
							hasBoots:Destroy()
						end
						local wantOrb = ch:GetAttribute("FillOrb")
						local hasOrb = ch:FindFirstChild("FillOrb")
						if wantOrb and not hasOrb then
							pcall(buildOrb, ch)
						elseif not wantOrb and hasOrb then
							if G.orbSets then G.orbSets[hasOrb] = nil end
							hasOrb:Destroy()
						end
						local wantCape = ch:GetAttribute("FillCape")
						local hasCape = ch:FindFirstChild("FillCape")
						if wantCape and not hasCape then
							pcall(buildCape, ch)
						elseif not wantCape and hasCape then
							if G.capeSets then G.capeSets[hasCape] = nil end
							hasCape:Destroy()
						end
					end
				end
			end
			task.wait(1)
		end
	end)
	function buildCosmeticsPage()
		local CosPage = Pages["Cosmetics"]
		order = 0
		local sec = Section(CosPage, "Wings")
		local statsRow = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 8,
		}, sec)
		mk("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
		}, statsRow)
		local function statCard(order, icon, color, labelKey)
			local card = mk("Frame", {
				Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0.06, BorderSizePixel = 0,
				LayoutOrder = order, ZIndex = 9,
			}, statsRow)
			corner(card, 12)
			stroke(card, Theme.Line, 1, 0.55)
			local chip = mk("Frame", {
				Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(0, 11, 0.5, -15),
				BackgroundColor3 = color, BackgroundTransparency = 0.82,
				BorderSizePixel = 0, ZIndex = 10,
			}, card)
			corner(chip, 9)
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = icon,
				TextColor3 = color, Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 11,
			}, chip)
			local val = mk("TextLabel", {
				Size = UDim2.new(1, -58, 0, 18), Position = UDim2.new(0, 50, 0.5, -14),
				BackgroundTransparency = 1, Text = "0", TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBlack, TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10,
			}, card)
			local lbl = mk("TextLabel", {
				Size = UDim2.new(1, -58, 0, 12), Position = UDim2.new(0, 50, 0.5, 4),
				BackgroundTransparency = 1, Text = L(labelKey), TextColor3 = Theme.Muted,
				Font = Enum.Font.GothamMedium, TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10,
			}, card)
			onLanguage(function() lbl.Text = L(labelKey) end)
			return val
		end
		local coinLbl = statCard(1, "◉", Theme.Amber, "Coins")
		local killLbl = statCard(2, "✦", Theme.Red, "Kills")
		local vpHolder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 210), BackgroundColor3 = Color3.fromRGB(10, 11, 17),
			BackgroundTransparency = 0.04, BorderSizePixel = 0, ZIndex = 8, ClipsDescendants = true,
		}, sec)
		corner(vpHolder, 14)
		local vpStroke = stroke(vpHolder, accentColor(), 1.2, 0.5)
		local vp = mk("ViewportFrame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(190, 192, 205), LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -2, -1), ZIndex = 9,
		}, vpHolder)
		local cam = Instance.new("Camera")
		cam.FieldOfView = 35
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 0.1, 11), Vector3.new(0, 0.1, 0))
		cam.Parent = vp
		vp.CurrentCamera = cam
		local wm = makeWings()
		wm.Parent = vp
		G.WingsPreview = vp
		G.WingsPreviewModel = wm
		local statusChip = mk("TextLabel", {
			Size = UDim2.new(0, 118, 0, 24), Position = UDim2.new(1, -10, 0, 10),
			AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Color3.fromRGB(16, 17, 24),
			BackgroundTransparency = 0.25, Text = "", TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 12,
		}, vpHolder)
		corner(statusChip, 8)
		local statusStroke = stroke(statusChip, Theme.Line, 1, 0.5)
		mk("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -26),
			BackgroundTransparency = 1, Text = L("FlyHint"), TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamMedium, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 12,
		}, vpHolder)
		local btnRow = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 8,
		}, sec)
		mk("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
		}, btnRow)
		local function bigButton(order, color)
			local b = mk("TextButton", {
				Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = color,
				BackgroundTransparency = 0.08, BorderSizePixel = 0, Text = "",
				AutoButtonColor = false, LayoutOrder = order, ZIndex = 9,
			}, btnRow)
			corner(b, 10)
			local bst = stroke(b, color, 1, 0.35)
			local l = mk("TextLabel", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
				TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 10,
			}, b)
			Fill_ON(b.MouseEnter):Connect(function()
				tw(b, 0.15, {BackgroundTransparency = 0.02})
				tw(bst, 0.15, {Transparency = 0.1})
			end)
			Fill_ON(b.MouseLeave):Connect(function()
				tw(b, 0.15, {BackgroundTransparency = 0.08})
				tw(bst, 0.15, {Transparency = 0.35})
			end)
			return b, l, bst
		end
		local buyBtn, buyLbl = bigButton(1, Color3.fromRGB(46, 160, 90))
		local equipBtn, equipLbl, equipStroke = bigButton(2, accentColor())
		local function refresh()
			coinLbl.Text = tostring(Config.Coins or 0)
			killLbl.Text = tostring(Config.Kills or 0)
			if Config.WingsOwned then
				buyLbl.Text = L("Owned") .. "  ✓"
				buyBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 62)
			else
				buyLbl.Text = L("BuyWings") .. "  ·  10 ◉"
				buyBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 90)
			end
			equipLbl.Text = Config.WingsEquipped and L("Unequip") or L("Equip")
			local ec = Config.WingsEquipped and Color3.fromRGB(175, 70, 70) or accentColor()
			equipBtn.BackgroundColor3 = ec
			equipStroke.Color = ec
			statusChip.Text = L("Wings") .. ": " .. (Config.WingsEquipped and L("On") or L("Off"))
			statusChip.TextColor3 = Config.WingsEquipped and Theme.Green or Theme.Muted
			statusStroke.Color = Config.WingsEquipped and Theme.Green or Theme.Line
			vpStroke.Color = Config.WingsEquipped and accentColor() or Theme.Line
		end
		G.RefreshCosmetics = refresh
		onAccent(refresh)
		onLanguage(refresh)
		refresh()
		Fill_ON(buyBtn.MouseButton1Click):Connect(function()
			if Config.WingsOwned then toastInfo(L("Wings"), L("Owned")) return end
			if (Config.Coins or 0) < 10 then toastError(L("Coins"), L("NotEnoughCoins")) return end
			Config.Coins = (Config.Coins or 0) - 10
			Config.WingsOwned = true
			saveConfig()
			refresh()
			playSound("ToggleOn", 1.2, 0.5)
			toastSuccess(L("Wings"), L("Owned"))
		end)
		-- Оголошуємо стан крил рівно один раз на перемикання (без дублювання)
		local function announceWings(equipped)
			if G.WingsAnnounced == equipped then return end
			G.WingsAnnounced = equipped
			if equipped then
				toastSuccess(L("Wings"), L("ToastWingsOn"))
			else
				toastError(L("Wings"), L("ToastWingsOff"))
			end
		end
		G.AnnounceWings = announceWings
		Fill_ON(equipBtn.MouseButton1Click):Connect(function()
			if not Config.WingsOwned then toastError(L("Wings"), L("BuyFirst")) return end
			Config.WingsEquipped = not Config.WingsEquipped
			States.Wings = Config.WingsEquipped
			-- Повідомлення показуємо одразу, щоб помилки далі його не зривали
			announceWings(Config.WingsEquipped)
			pcall(saveConfig)
			pcall(refresh)
			local ch = LocalPlayer.Character
			if ch then pcall(function() ch:SetAttribute("FillWings", Config.WingsEquipped and true or nil) end) end
			if G.BroadcastWings then pcall(G.BroadcastWings, Config.WingsEquipped) end
			if Config.WingsEquipped then
				pcall(buildWings, ch)
				pcall(playSound, "ToggleOn", 1.1, 0.5)
			else
				pcall(destroyWings, ch)
				pcall(playSound, "ToggleOff", 0.9, 0.4)
			end
		end)
		if Config.WingsEquipped then
			States.Wings = true
			task.delay(1, function() pcall(buildWings) end)
		end
		-- Ореол (ангельський кружок над головою — суто декоративна косметика)
		local haloVpStroke
		local haloSec = Section(CosPage, "Halo")
		local haloVpHolder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = Color3.fromRGB(10, 11, 17),
			BackgroundTransparency = 0.04, BorderSizePixel = 0, ZIndex = 8, ClipsDescendants = true,
		}, haloSec)
		corner(haloVpHolder, 14)
		haloVpStroke = stroke(haloVpHolder, accentColor(), 1.2, 0.5)
		local haloVp = mk("ViewportFrame", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(190, 192, 205), LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -2, -1), ZIndex = 9,
		}, haloVpHolder)
		local hcam = Instance.new("Camera")
		hcam.FieldOfView = 40
		hcam.CFrame = CFrame.lookAt(Vector3.new(0, 2.4, 7), Vector3.new(0, 0, 0))
		hcam.Parent = haloVp
		haloVp.CurrentCamera = hcam
		local hm = makeHalo()
		hm.Parent = haloVp
		G.HaloPreviewModel = hm
		local haloRow = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 8,
		}, haloSec)
		mk("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
		}, haloRow)
		local function haloButton(order, color)
			local b = mk("TextButton", {
				Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = color,
				BackgroundTransparency = 0.08, BorderSizePixel = 0, Text = "",
				AutoButtonColor = false, LayoutOrder = order, ZIndex = 9,
			}, haloRow)
			corner(b, 10)
			local bst = stroke(b, color, 1, 0.35)
			local l = mk("TextLabel", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
				TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 10,
			}, b)
			Fill_ON(b.MouseEnter):Connect(function()
				tw(b, 0.15, {BackgroundTransparency = 0.02})
				tw(bst, 0.15, {Transparency = 0.1})
			end)
			Fill_ON(b.MouseLeave):Connect(function()
				tw(b, 0.15, {BackgroundTransparency = 0.08})
				tw(bst, 0.15, {Transparency = 0.35})
			end)
			return b, l, bst
		end
		local haloBuyBtn, haloBuyLbl = haloButton(1, Color3.fromRGB(46, 160, 90))
		local haloEquipBtn, haloEquipLbl, haloEquipStroke = haloButton(2, accentColor())
		local function refreshHalo()
			if Config.HaloOwned then
				haloBuyLbl.Text = L("Owned") .. "  ✓"
				haloBuyBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 62)
			else
				haloBuyLbl.Text = L("BuyHalo") .. "  ·  5 ◉"
				haloBuyBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 90)
			end
			haloEquipLbl.Text = Config.HaloEquipped and L("Unequip") or L("Equip")
			local hc = Config.HaloEquipped and Color3.fromRGB(175, 70, 70) or accentColor()
			haloEquipBtn.BackgroundColor3 = hc
			haloVpStroke.Color = Config.HaloEquipped and accentColor() or Theme.Line
			haloEquipStroke.Color = hc
		end
		local baseRefresh = G.RefreshCosmetics
		local function refreshAll()
			if baseRefresh then pcall(baseRefresh) end
			refreshHalo()
		end
		G.RefreshCosmetics = refreshAll
		onAccent(refreshAll)
		onLanguage(refreshAll)
		refreshAll()
		Fill_ON(haloBuyBtn.MouseButton1Click):Connect(function()
			if Config.HaloOwned then toastInfo(L("Halo"), L("Owned")) return end
			if (Config.Coins or 0) < 5 then toastError(L("Coins"), L("NotEnoughCoins")) return end
			Config.Coins = (Config.Coins or 0) - 5
			Config.HaloOwned = true
			saveConfig()
			refreshAll()
			playSound("ToggleOn", 1.2, 0.5)
			toastSuccess(L("Halo"), L("Owned"))
		end)
		Fill_ON(haloEquipBtn.MouseButton1Click):Connect(function()
			if not Config.HaloOwned then toastError(L("Halo"), L("BuyHaloFirst")) return end
			Config.HaloEquipped = not Config.HaloEquipped
			States.Halo = Config.HaloEquipped
			if Config.HaloEquipped then
				toastSuccess(L("Halo"), L("ToastHaloOn"))
			else
				toastError(L("Halo"), L("ToastHaloOff"))
			end
			pcall(saveConfig)
			pcall(refreshAll)
			local ch = LocalPlayer.Character
			if ch then pcall(function() ch:SetAttribute("FillHalo", Config.HaloEquipped and true or nil) end) end
			if Config.HaloEquipped then
				pcall(buildHalo, ch)
				pcall(playSound, "ToggleOn", 1.1, 0.5)
			else
				pcall(destroyHalo, ch)
				pcall(playSound, "ToggleOff", 0.9, 0.4)
			end
		end)
		if Config.HaloEquipped then
			States.Halo = true
			task.delay(1, function() pcall(buildHalo) end)
		end
		-- Додаткові функціональні косметики: черевики, сфера-компаньйон, плащ
		local function cosmeticSection(opts)
			local sec = Section(CosPage, opts.titleKey)
			local vph = mk("Frame", {
				Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = Color3.fromRGB(10, 11, 17),
				BackgroundTransparency = 0.04, BorderSizePixel = 0, ZIndex = 8, ClipsDescendants = true,
			}, sec)
			corner(vph, 14)
			local vst = stroke(vph, accentColor(), 1.2, 0.5)
			local vp = mk("ViewportFrame", {
				Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
				Ambient = Color3.fromRGB(190, 192, 205), LightColor = Color3.fromRGB(255, 255, 255),
				LightDirection = Vector3.new(-1, -2, -1), ZIndex = 9,
			}, vph)
			local cam = Instance.new("Camera")
			cam.FieldOfView = 40
			cam.CFrame = CFrame.lookAt(Vector3.new(0, opts.camY or 0, 7), Vector3.new(0, opts.camY or 0, 0))
			cam.Parent = vp
			vp.CurrentCamera = cam
			local pm = opts.makePreview()
			pm.Parent = vp
			G.ExtraPreviewSpins = G.ExtraPreviewSpins or {}
			table.insert(G.ExtraPreviewSpins, {model = pm, speed = opts.spinSpeed or 0.8, y = opts.camY or 0})
			local row = mk("Frame", {
				Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 8,
			}, sec)
			mk("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
			}, row)
			local function mkBtn(order, color)
				local b = mk("TextButton", {
					Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = color,
					BackgroundTransparency = 0.08, BorderSizePixel = 0, Text = "",
					AutoButtonColor = false, LayoutOrder = order, ZIndex = 9,
				}, row)
				corner(b, 10)
				local bst = stroke(b, color, 1, 0.35)
				local l = mk("TextLabel", {
					Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
					TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 10,
				}, b)
				Fill_ON(b.MouseEnter):Connect(function()
					tw(b, 0.15, {BackgroundTransparency = 0.02})
					tw(bst, 0.15, {Transparency = 0.1})
				end)
				Fill_ON(b.MouseLeave):Connect(function()
					tw(b, 0.15, {BackgroundTransparency = 0.08})
					tw(bst, 0.15, {Transparency = 0.35})
				end)
				return b, l, bst
			end
			local buyBtn, buyLbl = mkBtn(1, Color3.fromRGB(46, 160, 90))
			local eqBtn, eqLbl, eqStroke = mkBtn(2, accentColor())
			local function refresh()
				if Config[opts.ownedKey] then
					buyLbl.Text = L("Owned") .. "  ✓"
					buyBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 62)
				else
					buyLbl.Text = L(opts.buyKey) .. "  ·  " .. opts.price .. " ◉"
					buyBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 90)
				end
				eqLbl.Text = Config[opts.equippedKey] and L("Unequip") or L("Equip")
				local c = Config[opts.equippedKey] and Color3.fromRGB(175, 70, 70) or accentColor()
				eqBtn.BackgroundColor3 = c
				vst.Color = Config[opts.equippedKey] and accentColor() or Theme.Line
				eqStroke.Color = c
			end
			local baseRefresh = G.RefreshCosmetics
			local function refreshAll()
				if baseRefresh then pcall(baseRefresh) end
				refresh()
			end
			G.RefreshCosmetics = refreshAll
			onAccent(refreshAll)
			onLanguage(refreshAll)
			refresh()
			Fill_ON(buyBtn.MouseButton1Click):Connect(function()
				if Config[opts.ownedKey] then toastInfo(L(opts.titleKey), L("Owned")) return end
				if (Config.Coins or 0) < opts.price then toastError(L(opts.titleKey), L("NotEnoughCoins")) return end
				Config.Coins = (Config.Coins or 0) - opts.price
				Config[opts.ownedKey] = true
				saveConfig()
				refreshAll()
				playSound("ToggleOn", 1.2, 0.5)
				toastSuccess(L(opts.titleKey), L("Owned"))
			end)
			Fill_ON(eqBtn.MouseButton1Click):Connect(function()
				if not Config[opts.ownedKey] then toastError(L(opts.titleKey), L(opts.buyFirstKey)) return end
				Config[opts.equippedKey] = not Config[opts.equippedKey]
				pcall(saveConfig)
				pcall(refreshAll)
				local ch = LocalPlayer.Character
				if ch then pcall(function() ch:SetAttribute(opts.attr, Config[opts.equippedKey] and true or nil) end) end
				if Config[opts.equippedKey] then
					toastSuccess(L(opts.titleKey), L(opts.toastOn))
					if opts.build then pcall(opts.build, ch) end
					if opts.onEquip then pcall(opts.onEquip, true) end
					playSound("ToggleOn", 1.1, 0.5)
				else
					toastError(L(opts.titleKey), L(opts.toastOff))
					if opts.destroy then pcall(opts.destroy, ch) end
					if opts.onEquip then pcall(opts.onEquip, false) end
					playSound("ToggleOff", 0.9, 0.4)
				end
			end)
			if Config[opts.equippedKey] then
				task.delay(1, function()
					if opts.build then pcall(opts.build) end
					if opts.onEquip then pcall(opts.onEquip, true) end
				end)
			end
		end
		cosmeticSection({
			titleKey = "Boots", buyKey = "BuyBoots", buyFirstKey = "BuyBootsFirst",
			toastOn = "ToastBootsOn", toastOff = "ToastBootsOff",
			ownedKey = "BootsOwned", equippedKey = "BootsEquipped", attr = "FillBoots",
			price = 12, makePreview = function() return makeBoots() end,
			build = buildBoots, destroy = destroyBoots, onEquip = applyBootsSpeed,
			camY = 0,
		})
		cosmeticSection({
			titleKey = "Orb", buyKey = "BuyOrb", buyFirstKey = "BuyOrbFirst",
			toastOn = "ToastOrbOn", toastOff = "ToastOrbOff",
			ownedKey = "OrbOwned", equippedKey = "OrbEquipped", attr = "FillOrb",
			price = 8, makePreview = function() return makeOrb() end,
			build = buildOrb, destroy = destroyOrb,
			camY = 0,
		})
		cosmeticSection({
			titleKey = "Cape", buyKey = "BuyCape", buyFirstKey = "BuyCapeFirst",
			toastOn = "ToastCapeOn", toastOff = "ToastCapeOff",
			ownedKey = "CapeOwned", equippedKey = "CapeEquipped", attr = "FillCape",
			price = 10, makePreview = function() return makeCape() end,
			build = buildCape, destroy = destroyCape,
			camY = -1, spinSpeed = 0.55,
		})
	end
	buildCosmeticsPage()
	do
		-- Wing sync via chat: works from executors and normal LocalScripts, no RemoteEvents or server scripts needed
		local MSG_ON, MSG_OFF = "[FILL_WINGS_ON]", "[FILL_WINGS_OFF]"
		local TextChatService = game:GetService("TextChatService")

		local function sendChat(msg)
			local ok = pcall(function()
				local channels = TextChatService:FindFirstChild("TextChannels")
				local general = channels and channels:FindFirstChild("RBXGeneral")
				if general then general:SendAsync(msg) end
			end)
			if not ok then
				pcall(function()
					local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
					local req = ev and ev:FindFirstChild("SayMessageRequest")
					if req then req:FireServer(msg, "All") end
				end)
			end
		end

		G.BroadcastWings = function(equipped)
			-- Only executor users need the chat fallback;
			-- in Studio / real game the server sets the attribute for everyone
			if HAS_FS then
				-- Оголошуємо кожен стан рівно один раз (без повторів у чаті)
				if G.WingsChatState == equipped then return end
				G.WingsChatState = equipped
				sendChat(equipped and MSG_ON or MSG_OFF)
			end
		end

		local function applyWingState(userId, equipped)
			if userId == LocalPlayer.UserId then return end
			local plr = Players:GetPlayerByUserId(userId)
			if not plr then return end
			local ch = plr.Character
			if not ch then return end
			if equipped then
				ch:SetAttribute("FillWings", true)
			else
				ch:SetAttribute("FillWings", nil)
			end
		end

		local function parseMessage(text, userId)
			if type(text) ~= "string" then return end
			local t = text:gsub("%s", "")
			if t:find((MSG_ON):gsub("%s", ""), 1, true) then
				applyWingState(userId, true)
			elseif t:find((MSG_OFF):gsub("%s", ""), 1, true) then
				applyWingState(userId, false)
			end
		end

		pcall(function()
			Fill_ON(TextChatService.MessageReceived):Connect(function(msg)
				local src = msg.TextSource
				if src then parseMessage(msg.Text, src.UserId) end
			end)
		end)

		local function hookPlayer(plr)
			if plr == LocalPlayer then return end
			Fill_ON(plr.Chatted):Connect(function(msg)
				parseMessage(msg, plr.UserId)
			end)
			-- Announce our wing state to the newcomer once
			if Config.WingsEquipped then
				task.delay(5, function()
					if Config.WingsEquipped and G.BroadcastWings then
						pcall(G.BroadcastWings, true)
					end
				end)
			end
		end
		for _, plr in next, Players:GetPlayers() do hookPlayer(plr) end
		Fill_ON(Players.PlayerAdded):Connect(hookPlayer)

		-- Load saved data from the server (Studio / real game only; executors use writefile)
		if not HAS_FS then
			local RS2 = game:GetService("ReplicatedStorage")
			local remotes2 = RS2:FindFirstChild("FillRemotes")
			local remote2 = remotes2 and remotes2:FindFirstChild("CosmeticsSync")
			if remote2 and remote2:IsA("RemoteEvent") then
				FillCosmeticsRemote = remote2
				Fill_ON(remote2.OnClientEvent):Connect(function(data)
					if type(data) ~= "table" then return end
					local prevEquipped = Config.WingsEquipped
					local prevHalo = Config.HaloEquipped
					local prevBoots = Config.BootsEquipped
					local prevOrb = Config.OrbEquipped
					local prevCape = Config.CapeEquipped
					if type(data.Coins) == "number" then Config.Coins = math.floor(data.Coins) end
					if type(data.Kills) == "number" then Config.Kills = math.floor(data.Kills) end
					if type(data.WingsOwned) == "boolean" then Config.WingsOwned = data.WingsOwned end
					if type(data.WingsEquipped) == "boolean" then Config.WingsEquipped = data.WingsEquipped end
					if type(data.HaloOwned) == "boolean" then Config.HaloOwned = data.HaloOwned end
					if type(data.HaloEquipped) == "boolean" then Config.HaloEquipped = data.HaloEquipped end
					if type(data.BootsOwned) == "boolean" then Config.BootsOwned = data.BootsOwned end
					if type(data.BootsEquipped) == "boolean" then Config.BootsEquipped = data.BootsEquipped end
					if type(data.OrbOwned) == "boolean" then Config.OrbOwned = data.OrbOwned end
					if type(data.OrbEquipped) == "boolean" then Config.OrbEquipped = data.OrbEquipped end
					if type(data.CapeOwned) == "boolean" then Config.CapeOwned = data.CapeOwned end
					if type(data.CapeEquipped) == "boolean" then Config.CapeEquipped = data.CapeEquipped end
					if type(data.CustomSwordOwned) == "boolean" then Config.CustomSwordOwned = data.CustomSwordOwned end
					if type(data.CustomSwordEquipped) == "boolean" then Config.CustomSwordEquipped = data.CustomSwordEquipped end
					States.Wings = Config.WingsEquipped
					States.Halo = Config.HaloEquipped
					if G.RefreshCosmetics then pcall(G.RefreshCosmetics) end
					if Config.WingsEquipped ~= prevEquipped then
						if G.AnnounceWings then pcall(G.AnnounceWings, Config.WingsEquipped) end
						local ch = LocalPlayer.Character
						if Config.WingsEquipped then
							if ch then
								pcall(function() ch:SetAttribute("FillWings", true) end)
								pcall(buildWings, ch)
							end
						else
							if ch then pcall(function() ch:SetAttribute("FillWings", nil) end) end
							pcall(destroyWings, ch)
						end
					end
					if Config.HaloEquipped ~= prevHalo then
						local ch = LocalPlayer.Character
						if Config.HaloEquipped then
							if ch then
								pcall(function() ch:SetAttribute("FillHalo", true) end)
								pcall(buildHalo, ch)
							end
						else
							if ch then pcall(function() ch:SetAttribute("FillHalo", nil) end) end
							pcall(destroyHalo, ch)
						end
					end
					if Config.BootsEquipped ~= prevBoots then
						local ch = LocalPlayer.Character
						if Config.BootsEquipped then
							if ch then
								pcall(function() ch:SetAttribute("FillBoots", true) end)
								pcall(buildBoots, ch)
							end
							pcall(applyBootsSpeed, true)
						else
							if ch then pcall(function() ch:SetAttribute("FillBoots", nil) end) end
							pcall(destroyBoots, ch)
							pcall(applyBootsSpeed, false)
						end
					end
					if Config.OrbEquipped ~= prevOrb then
						local ch = LocalPlayer.Character
						if Config.OrbEquipped then
							if ch then
								pcall(function() ch:SetAttribute("FillOrb", true) end)
								pcall(buildOrb, ch)
							end
						else
							if ch then pcall(function() ch:SetAttribute("FillOrb", nil) end) end
							pcall(destroyOrb, ch)
						end
					end
					if Config.CapeEquipped ~= prevCape then
						local ch = LocalPlayer.Character
						if Config.CapeEquipped then
							if ch then
								pcall(function() ch:SetAttribute("FillCape", true) end)
								pcall(buildCape, ch)
							end
						else
							if ch then pcall(function() ch:SetAttribute("FillCape", nil) end) end
							pcall(destroyCape, ch)
						end
					end
				end)
			end
		end
	end
	local MusicPage = Pages["Music"]
	local nowPlayingLabel
	local musicSection = Section(MusicPage, "MusicPlayer")
	local idInput = TextInput(musicSection, {
		placeholder = "MusicID",
		onSubmit = function(text)
			local id = normalizeMusicId(text)
			if id == "" then
				playSound("Error")
				toastError(L("MusicPlayer"), L("EnterMusicID"))
				return
			end
			playTrack(id, "ID " .. id)
			if nowPlayingLabel then nowPlayingLabel.Text = L("NowPlaying") .. ": ID " .. id end
			toastSuccess(L("MusicPlayer"), L("MusicPlaying") .. " • " .. id)
		end,
	})
	function buttonRow(parent, left, right)
		local row = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
		}, parent)
		local a = Button(row, {
			title = left.title, primary = left.primary, sound = left.sound,
			onClick = left.onClick,
		})
		a.Size = UDim2.new(0.485, -4, 1, 0)
		a.Position = UDim2.new(0, 0, 0, 0)
		local b = Button(row, {
			title = right.title, primary = right.primary, sound = right.sound,
			onClick = right.onClick,
		})
		b.Size = UDim2.new(0.485, -4, 1, 0)
		b.Position = UDim2.new(0.515, 4, 0, 0)
		return row
	end
	buttonRow(musicSection,
		{title = "PlayMusic", primary = true, onClick = function()
			local id = normalizeMusicId(idInput.Text)
			if id == "" then
				toastError(L("MusicPlayer"), L("EnterMusicID"))
				return
			end
			playTrack(id, "ID " .. id)
			if nowPlayingLabel then nowPlayingLabel.Text = L("NowPlaying") .. ": ID " .. id end
			toastSuccess(L("MusicPlayer"), L("MusicPlaying"))
		end},
		{title = "SaveMusic", onClick = function()
			local id = normalizeMusicId(idInput.Text)
			if id == "" then
				toastError(L("MusicPlayer"), L("EnterMusicID"))
				return
			end
			MusicState.Tracks["Track " .. id] = id
			saveTracks()
			rebuildTracks()
			toastSuccess(L("SaveMusic"), L("MusicSaved"))
			idInput.Text = ""
		end}
	)
	buttonRow(musicSection,
		{title = "PauseMusic", onClick = function()
			togglePause()
			if nowPlayingLabel then
				nowPlayingLabel.Text = L("NowPlaying") .. ": " .. (MusicState.Current or "—") ..
					(MusicState.Playing and ("  •  " .. L("MusicPlaying")) or ("  •  " .. L("MusicPaused")))
			end
		end},
		{title = "StopMusic", sound = "Close", onClick = function()
			stopTrack()
			if nowPlayingLabel then nowPlayingLabel.Text = L("NowPlaying") .. ": —" end
		end}
	)
	Slider(musicSection, {
		title = "Volume", min = 0, max = 5, value = Config.MusicVolume or 1, step = 0.05,
		onChanged = function(v)
			Config.MusicVolume = v
			if MusicState.Sound then MusicState.Sound.Volume = v end
		end,
	})
	nowPlayingLabel = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = L("NowPlaying") .. ": —",
		TextColor3 = Theme.Muted,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, musicSection)
	local savedSection = Section(MusicPage, "SavedMusic")
	local savedList = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, savedSection)
	listLayout(savedList, 8)
	function rebuildTracks()
		for _, child in next, savedList:GetChildren() do
			if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
		end
		local names = {}
		for name in next, MusicState.Tracks do table.insert(names, name) end
		table.sort(names)
		if #names == 0 then
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				Text = L("NoMusic"),
				TextColor3 = Theme.Dim,
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, savedList)
			return
		end
		for _, trackName in ipairs(names) do
			local trackId = MusicState.Tracks[trackName]
			local row = mk("Frame", {
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundColor3 = Color3.fromRGB(36, 39, 53),
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
			}, savedList)
			corner(row, 9)
			mk("TextLabel", {
				Size = UDim2.new(1, -170, 1, 0),
				Position = UDim2.new(0, 12, 0, 0),
				BackgroundTransparency = 1,
				Text = "♪  " .. tostring(trackName),
				TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
			local playBtn = mk("TextButton", {
				Size = UDim2.new(0, 62, 0, 26),
				Position = UDim2.new(1, -132, 0.5, -13),
				BackgroundColor3 = accentColor(),
				Text = L("PlayMusic"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				AutoButtonColor = false,
			}, row)
			corner(playBtn, 7)
			local delBtn = mk("TextButton", {
				Size = UDim2.new(0, 56, 0, 26),
				Position = UDim2.new(1, -64, 0.5, -13),
				BackgroundColor3 = Color3.fromRGB(150, 40, 46),
				Text = L("Delete"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				AutoButtonColor = false,
			}, row)
			corner(delBtn, 7)
			Fill_ON(playBtn.MouseButton1Click):Connect(function()
				playSound("Click", 1.2, 0.4)
				playTrack(trackId, trackName)
				if nowPlayingLabel then nowPlayingLabel.Text = L("NowPlaying") .. ": " .. trackName end
				toastSuccess(L("MusicPlayer"), trackName)
			end)
			Fill_ON(delBtn.MouseButton1Click):Connect(function()
				playSound("Error", 0.9, 0.4)
				MusicState.Tracks[trackName] = nil
				saveTracks()
				rebuildTracks()
				toastWarn(L("Delete"), L("MusicDeleted"))
			end)
		end
	end
	rebuildTracks()
	local SettingControls = {}
	local SettingApply = {}
	function bind(name, title, ctrl)
		SettingControls[name] = {ctrl = ctrl, apply = SettingApply[name]}
		local holder = nil
		if type(ctrl) == "table" then holder = ctrl.Holder or ctrl.Card end
		registerFeature({key = title, page = "Settings", card = holder, kind = "setting"})
		return ctrl
	end

	-- ===================== Video page =====================
	local VideoPage = Pages["Video"]
	local vSec = Section(VideoPage, "Video")
	vSec.LayoutOrder = 1
	local cinemaTop, cinemaBottom
	function applyCinemaBars(on)
		if on then
			if not cinemaTop then
				cinemaTop = mk("Frame", {
					Size = UDim2.new(1, 0, 0, 64),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BorderSizePixel = 0, ZIndex = 40,
				}, G.ScreenGui)
				cinemaBottom = mk("Frame", {
					Size = UDim2.new(1, 0, 0, 64),
					Position = UDim2.new(0, 0, 1, -64),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BorderSizePixel = 0, ZIndex = 40,
				}, G.ScreenGui)
			end
			cinemaTop.Visible = true
			cinemaBottom.Visible = true
		else
			if cinemaTop then cinemaTop.Visible = false end
			if cinemaBottom then cinemaBottom.Visible = false end
		end
	end
	bind("CinemaBars", "CinemaBars", ToggleRow(vSec, {
		title = "CinemaBars", value = Config.CinemaBars == true, onChanged = function(on)
			Config.CinemaBars = on
			applyCinemaBars(on)
		end,
	}))
	Slider(vSec, {
		title = "VideoFOV", min = 30, max = 120, step = 1, value = Config.VideoFOV or 70,
		onChanged = function(v)
			Config.VideoFOV = v
			getCamera().FieldOfView = v
		end,
	})

	-- ===================== Agent page =====================
	local AgentPage = Pages["Agent"]
	local aSec = Section(AgentPage, "Agent")
	aSec.LayoutOrder = 1
	local agentHudLabel, agentHudConn
	function applyAgentHUD(on)
		if on then
			if not agentHudLabel then
				agentHudLabel = mk("TextLabel", {
					Size = UDim2.new(0, 190, 0, 22), Position = UDim2.new(0, 12, 0, 12),
					BackgroundColor3 = Color3.fromRGB(14, 15, 21), BackgroundTransparency = 0.35,
					TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 40,
				}, G.ScreenGui)
				corner(agentHudLabel, 8)
				padding(agentHudLabel, 0, 8, 0, 8)
			end
			agentHudLabel.Visible = true
			if not agentHudConn then
				local acc, frames = 0, 0
				agentHudConn = Fill_ON(RunService.Heartbeat):Connect(function(dt)
					if not agentHudLabel or not agentHudLabel.Visible then return end
					acc = acc + dt
					frames = frames + 1
					if acc >= 0.5 then
						local fps = math.floor(frames / acc)
						local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
						agentHudLabel.Text = string.format("FPS %d  •  %d ms", fps, ping)
						acc, frames = 0, 0
					end
				end)
			end
		else
			if agentHudLabel then agentHudLabel.Visible = false end
		end
	end
	bind("AgentHUD", "AgentHUD", ToggleRow(aSec, {
		title = "AgentHUD", value = Config.AgentHUD == true, onChanged = function(on)
			Config.AgentHUD = on
			applyAgentHUD(on)
		end,
	}))
	bind("AgentGreetings", "AgentGreetings", ToggleRow(aSec, {
		title = "AgentGreetings", value = Config.AgentGreetings == true, onChanged = function(on)
			Config.AgentGreetings = on
		end,
	}))
	TextInput(aSec, {
		placeholder = "AgentGreetingText", text = Config.GreetingText or "",
		onSubmit = function(t)
			Config.GreetingText = t
		end,
	})
	if Config.AgentGreetings and Config.GreetingText ~= "" then
		task.delay(1.5, function()
			if slAlive() then toastInfo(Config.GreetingText, L("Agent")) end
		end)
	end

	-- ===================== Individuality page =====================
	local IndPage = Pages["Individuality"]
	local iSec = Section(IndPage, "Individuality")
	iSec.LayoutOrder = 1
	bind("CustomNick", "CustomNick", ToggleRow(iSec, {
		title = "CustomNick", value = Config.CustomNick == true, onChanged = function(on)
			Config.CustomNick = on
		end,
	}))
	TextInput(iSec, {
		placeholder = "CustomNickText", text = Config.CustomNickText or "",
		onSubmit = function(t)
			Config.CustomNickText = t
		end,
	})
	local nameTagGui = nil
	function applyNameTag(on)
		if nameTagGui then
			pcall(function() nameTagGui:Destroy() end)
			nameTagGui = nil
		end
		if not on then return end
		local char = LocalPlayer.Character
		local head = char and (char:FindFirstChild("Head") or char.PrimaryPart)
		if not head then return end
		nameTagGui = Instance.new("BillboardGui")
		nameTagGui.Name = "FillNameTag"
		nameTagGui.Size = UDim2.new(0, 200, 0, 40)
		nameTagGui.StudsOffsetWorldSpace = Vector3.new(0, 2.4, 0)
		nameTagGui.AlwaysOnTop = true
		nameTagGui.Adornee = head
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = (Config.CustomNick and Config.CustomNickText ~= "") and Config.CustomNickText or LocalPlayer.Name
		lbl.TextColor3 = accentColor()
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 14
		lbl.TextStrokeTransparency = 0.4
		lbl.Parent = nameTagGui
		nameTagGui.Parent = head
	end
	bind("NameTag", "NameTag", ToggleRow(iSec, {
		title = "NameTag", value = Config.NameTag == true, onChanged = function(on)
			Config.NameTag = on
			applyNameTag(on)
		end,
	}))
	Fill_ON(LocalPlayer.CharacterAdded):Connect(function()
		if Config.NameTag then
			task.delay(0.5, function()
				if slAlive() then applyNameTag(true) end
				end)
		end
		end)

	local ConfigsPage = Pages["Configs"]
	local createSection = Section(ConfigsPage, "CreateConfig")
	local configNameInput = TextInput(createSection, {
		placeholder = "ConfigName",
		onSubmit = function() end,
	})
	function createConfigFromInput()
		local name = tostring(configNameInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" then
			playSound("Error")
			toastError(L("Create"), L("ToastEmptyName"))
			return
		end
		if SavedConfigs[name] then
			playSound("Error")
			toastError(L("Create"), L("ToastConfigExists"))
			return
		end
		if #name > 40 then name = name:sub(1, 40) end
		SavedConfigs[name] = captureConfig()
		saveConfigs()
		playSound("Success")
		toastSuccess(L("Create"), L("ToastConfigCreated") .. ": " .. name)
		configNameInput.Text = ""
		rebuildConfigs()
	end
	Button(createSection, {
		title = "Create", primary = true, onClick = createConfigFromInput,
	})
	-- ===== Config sharing by ID (with author attribution) =====
	local B64C = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local B64MAP = {}
	for i = 1, #B64C do B64MAP[B64C:sub(i, i)] = i - 1 end
	local function b64encode(s)
		local out, n, i = {}, #s, 1
		while i <= n do
			local b1 = s:byte(i)
			local b2 = (i + 1 <= n) and s:byte(i + 1) or nil
			local b3 = (i + 2 <= n) and s:byte(i + 2) or nil
			local c1 = b1 // 4
			local c2 = ((b1 % 4) * 16) + (b2 and (b2 // 16) or 0)
			table.insert(out, B64C:sub(c1 + 1, c1 + 1))
			table.insert(out, B64C:sub(c2 + 1, c2 + 1))
			if b2 then
				local c3 = ((b2 % 16) * 4) + (b3 and (b3 // 64) or 0)
				table.insert(out, B64C:sub(c3 + 1, c3 + 1))
				if b3 then
					local c4 = b3 % 64
					table.insert(out, B64C:sub(c4 + 1, c4 + 1))
				else
					table.insert(out, "=")
				end
			else
				table.insert(out, "=")
				table.insert(out, "=")
			end
			i = i + 3
		end
		return table.concat(out)
	end
	local function b64decode(s)
		s = s:gsub("%s", ""):gsub("=+", "")
		local out, n, i = {}, #s, 1
		while i <= n do
			local a = B64MAP[s:sub(i, i)]
			local b = B64MAP[s:sub(i + 1, i + 1)]
			local c = B64MAP[s:sub(i + 2, i + 2)]
			local d = B64MAP[s:sub(i + 3, i + 3)]
			if not a or not b then return nil end
			table.insert(out, string.char((a * 4) + (b // 16)))
			if c then
					table.insert(out, string.char(((b % 16) * 16) + (c // 4)))
					if d then
						table.insert(out, string.char(((c % 4) * 64) + d))
					end
			end
			i = i + 4
		end
		return table.concat(out)
	end
	local function makeShareId(name)
		local cfgData = SavedConfigs[name]
		if type(cfgData) ~= "table" then return nil end
		local payload = {author = LocalPlayer.Name, name = name, cfg = cfgData}
		local ok, json = pcall(function() return HttpService:JSONEncode(payload) end)
		if not ok or type(json) ~= "string" then return nil end
		return "FILL-" .. b64encode(json)
	end
	local shareDialog
	local function destroyShareDialog()
		if shareDialog then shareDialog:Destroy() shareDialog = nil end
	end
	local function copyShareId(id)
		if type(setclipboard) == "function" then
			pcall(setclipboard, id)
			playSound("Success")
			toastSuccess(L("Share"), L("ConfigShared"))
			return
		end
		destroyShareDialog()
		shareDialog = mk("Frame", {
			Size = UDim2.new(0, 480, 0, 170),
			Position = UDim2.new(0.5, -240, 0.5, -85),
			BackgroundColor3 = Color3.fromRGB(22, 23, 32),
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			ZIndex = 600,
			Visible = true,
		}, G.ScreenGui)
		corner(shareDialog, 12)
		stroke(shareDialog, accentColor(), 1, 0.4)
		mk("TextLabel", {
			Size = UDim2.new(1, -76, 0, 26),
			Position = UDim2.new(0, 16, 0, 10),
			BackgroundTransparency = 1,
			Text = L("ShareIdManual"),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 601,
		}, shareDialog)
		local closeBtn = mk("TextButton", {
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(1, -38, 0, 10),
			BackgroundColor3 = Color3.fromRGB(150, 40, 46),
			Text = "✕",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			AutoButtonColor = false,
			ZIndex = 601,
		}, shareDialog)
		corner(closeBtn, 7)
		local idBox = mk("TextBox", {
			Size = UDim2.new(1, -32, 1, -84),
			Position = UDim2.new(0, 16, 0, 46),
			BackgroundColor3 = Color3.fromRGB(14, 15, 21),
			BackgroundTransparency = 0.2,
			TextColor3 = Theme.Text,
			Font = Enum.Font.Gotham,
			TextSize = 10,
			Text = id,
			TextWrapped = true,
			MultiLine = true,
			ClearTextOnFocus = false,
			TextEditable = true,
			ZIndex = 601,
		}, shareDialog)
		corner(idBox, 8)
		Fill_ON(closeBtn.MouseButton1Click):Connect(destroyShareDialog)
	end
	local importSection = Section(ConfigsPage, "ImportConfig")
	importSection.LayoutOrder = 1.5
	local importInput = TextInput(importSection, {
		placeholder = "ImportConfigHint",
		onSubmit = function() end,
	})
	local function doImportConfig()
		local id = tostring(importInput.Text or ""):gsub("%s", "")
		if id == "" then
				playSound("Error")
				toastError(L("Import"), L("InvalidConfigId"))
				return
			end
		id = id:gsub("^FILL%-", "")
		local json = b64decode(id)
		local ok, payload = pcall(function()
			if type(json) ~= "string" then error("bad id") end
			return HttpService:JSONDecode(json)
		end)
		if not ok or type(payload) ~= "table" or type(payload.cfg) ~= "table" then
				playSound("Error")
				toastError(L("Import"), L("InvalidConfigId"))
				return
		end
		local author = tostring(payload.author or "Unknown")
		local cname = tostring(payload.name or "Imported")
		if cname == "" then cname = "Imported" end
		if SavedConfigs[cname] then cname = cname .. " (" .. author .. ")" end
		if #cname > 40 then cname = cname:sub(1, 40) end
		payload.cfg.author = author
		SavedConfigs[cname] = payload.cfg
		saveConfigs()
		rebuildConfigs()
		applyFullConfig(payload.cfg)
		importInput.Text = ""
		playSound("Success")
		toastSuccess(L("Import"), L("ConfigImported"):format(author))
	end
	Button(importSection, {
		title = "Import", primary = true, onClick = doImportConfig,
	})
	local listSection = Section(ConfigsPage, "SavedConfigs")
	local configsList = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, listSection)
	listLayout(configsList, 8)
	function rebuildConfigs()
		for _, child in next, configsList:GetChildren() do
			if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
		end
		local names = {}
		for name in next, SavedConfigs do table.insert(names, name) end
		table.sort(names)
		if #names == 0 then
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				Text = L("NoConfigs"),
				TextColor3 = Theme.Dim,
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, configsList)
			return
		end
		for _, name in ipairs(names) do
			local row = mk("Frame", {
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundColor3 = Color3.fromRGB(36, 39, 53),
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
			}, configsList)
			corner(row, 9)
			mk("TextLabel", {
				Size = UDim2.new(1, -240, 1, 0),
				Position = UDim2.new(0, 12, 0, 0),
				BackgroundTransparency = 1,
				Text = "▤  " .. name,
				TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
			local loadBtn = mk("TextButton", {
				Size = UDim2.new(0, 62, 0, 28),
				Position = UDim2.new(1, -206, 0.5, -14),
				BackgroundColor3 = accentColor(),
				Text = L("Load"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				AutoButtonColor = false,
			}, row)
			corner(loadBtn, 7)
			local saveBtn = mk("TextButton", {
				Size = UDim2.new(0, 72, 0, 28),
				Position = UDim2.new(1, -138, 0.5, -14),
				BackgroundColor3 = Color3.fromRGB(52, 56, 74),
				Text = L("Overwrite"),
				TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				AutoButtonColor = false,
			}, row)
			corner(saveBtn, 7)
			local shareBtn = mk("TextButton", {
				Size = UDim2.new(0, 28, 0, 28),
				Position = UDim2.new(1, -102, 0.5, -14),
				BackgroundColor3 = Color3.fromRGB(52, 56, 74),
				Text = "⇪",
				TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				AutoButtonColor = false,
			}, row)
			corner(shareBtn, 7)
			local delBtn = mk("TextButton", {
				Size = UDim2.new(0, 28, 0, 28),
				Position = UDim2.new(1, -30, 0.5, -14),
				BackgroundColor3 = Color3.fromRGB(150, 40, 46),
				Text = "✕",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				AutoButtonColor = false,
			}, row)
			corner(delBtn, 7)
			local function hover(on)
				local st = row:FindFirstChildOfClass("UIStroke")
				if not st then
					if on then stroke(row, accentColor(), 1, 0.3) end
				elseif on then
					st.Color = accentColor()
					st.Transparency = 0.3
				end
			end
			Fill_ON(row.MouseEnter):Connect(function()
				hover(true)
				local mp = UserInputService:GetMouseLocation()
				showConfigPreview(name, SavedConfigs[name], mp.X, mp.Y)
			end)
			Fill_ON(row.MouseLeave):Connect(function()
				hover(false)
				hideConfigPreview()
			end)
			Fill_ON(loadBtn.MouseButton1Click):Connect(function()
				playSound("Success")
				applyFullConfig(SavedConfigs[name])
				toastSuccess(L("Load"), L("ToastConfigLoaded") .. ": " .. name)
			end)
			Fill_ON(saveBtn.MouseButton1Click):Connect(function()
				playSound("Click")
				SavedConfigs[name] = captureConfig()
				saveConfigs()
				hideConfigPreview()
				toastInfo(L("Overwrite"), L("ToastConfigSaved") .. ": " .. name)
			end)
			Fill_ON(shareBtn.MouseButton1Click):Connect(function()
				playSound("Click")
				local id = makeShareId(name)
				if id then
					copyShareId(id)
				else
					playSound("Error")
					toastError(L("Share"), L("InvalidConfigId"))
				end
			end)
			Fill_ON(delBtn.MouseButton1Click):Connect(function()
				playSound("Error")
				SavedConfigs[name] = nil
				saveConfigs()
				hideConfigPreview()
				rebuildConfigs()
				toastWarn(L("Delete"), L("ToastConfigDeleted") .. ": " .. name)
			end)
		end
	end
	rebuildConfigs()
	--[[ old locale block location — keys moved up right after L() ]]
	--[[
	Locale.Palette        = {"Палітра", "Palette", "Палитра"}
	Locale.ThemeCustom    = {"Своя тема (RGB)", "Custom theme (RGB)", "Своя тема (RGB)"}
	Locale.ThemeAccentR   = {"Акцент • червоний", "Accent • red", "Акцент • красный"}
	Locale.ThemeAccentG   = {"Акцент • зелений", "Accent • green", "Акцент • зелёный"}
	Locale.ThemeAccentB   = {"Акцент • синій", "Accent • blue", "Акцент • синий"}
	Locale.ThemeBgR       = {"Фон • червоний", "Background • red", "Фон • красный"}
	Locale.ThemeBgG       = {"Фон • зелений", "Background • green", "Фон • зелёный"}
	Locale.ThemeBgB       = {"Фон • синій", "Background • blue", "Фон • синий"}
	Locale.ThemeAccentHex = {"Акцент HEX (#RRGGBB)", "Accent HEX (#RRGGBB)", "Акцент HEX (#RRGGBB)"}
	Locale.ThemeBgHex     = {"Фон HEX (#RRGGBB)", "Background HEX (#RRGGBB)", "Фон HEX (#RRGGBB)"}
	Locale.ThemeHexBad    = {"Невірний HEX-код", "Invalid HEX code", "Неверный HEX-код"}
	Locale.SaveSettings   = {"Зберегти налаштування", "Save settings", "Сохранить настройки"}
	Locale.ResetSettings  = {"Скинути налаштування", "Reset settings", "Сбросить настройки"}
	Locale.SoundTest      = {"Перевірити звук", "Test sound", "Проверить звук"}
	Locale.DeathCustom    = {"Свій ID звуку", "Custom sound ID", "Свой ID звука"}
	Locale.BgCustom       = {"Свій ID зображення", "Custom image ID", "Свой ID изображения"}
	Locale.EspCustomHint  = {"Вставте ID або посилання", "Paste an ID or link", "Вставьте ID или ссылку"}
	Locale.Video            = {"Відео", "Video", "Видео"}
	Locale.Agent           = {"Агент", "Agent", "Агент"}
	Locale.Individuality   = {"Індивідуальність", "Individuality", "Индивидуальность"}
	Locale.VideoDesc       = {"Кінорежим і камера", "Cinema mode and camera", "Кинорежим и камера"}
	Locale.AgentDesc       = {"HUD-помічник і привітання", "Assistant HUD and greetings", "HUD-помощник и приветствия"}
	Locale.IndividualityDesc = {"Свій нік і табличка над головою", "Custom nick and name tag", "Свой ник и табличка над головой"}
	Locale.CinemaBars      = {"Кінобалки (letterbox)", "Cinema bars (letterbox)", "Кинобалки (letterbox)"}
	Locale.VideoFOV        = {"Кут огляду (FOV)", "Field of view (FOV)", "Угол обзора (FOV)"}
	Locale.AgentHUD        = {"HUD агента (FPS/пінг)", "Agent HUD (FPS/ping)", "HUD агента (FPS/пинг)"}
	Locale.AgentGreetings  = {"Привітання при запуску", "Greeting on start", "Приветствие при запуске"}
	Locale.AgentGreetingText = {"Текст привітання", "Greeting text", "Текст приветствия"}
	Locale.CustomNick      = {"Свій нік", "Custom nick", "Свой ник"}
	Locale.CustomNickText  = {"Введіть нік…", "Enter a nick…", "Введите ник…"}
	Locale.NameTag         = {"Табличка над головою", "Name tag overhead", "Табличка над головой"}
	Locale.License         = {"Ліцензія", "License", "Лицензия"}
	Locale.LicenseKeyHint  = {"Введіть ключ…", "Enter your key…", "Введите ключ…"}
	Locale.Activate        = {"Активувати", "Activate", "Активировать"}
	Locale.LicenseActive   = {"Ключ активовано — повний доступ відкрито", "Key activated — full access unlocked", "Ключ активирован — полный доступ открыт"}
	Locale.LicenseTrial    = {"Тріал: залишилось %s дн.", "Trial: %s days left", "Триал: осталось %s дн."}
	Locale.LicenseExpired  = {"Тріал завершився — введіть ключ, щоб відкрити функції", "Trial ended — enter a key to unlock features", "Триал закончился — введите ключ, чтобы открыть функции"}
	Locale.LicenseActivated = {"Доступ відкрито!", "Access unlocked!", "Доступ открыт!"}
	Locale.LicenseInvalid  = {"Невірний ключ", "Invalid key", "Неверный ключ"}
	Locale.LicenseLocked   = {"Функція заблокована — потрібен ключ", "Feature locked — key required", "Функція заблокирована — нужен ключ"}
	Locale.Share          = {"Поділитися конфігом", "Share config", "Поделиться конфигом"}
	Locale.ImportConfig   = {"Імпорт конфігу за ID", "Import config by ID", "Импорт конфига по ID"}
	Locale.ImportConfigHint = {"Вставте ID конфігу…", "Paste a config ID…", "Вставьте ID конфига…"}
	Locale.Import         = {"Імпорт", "Import", "Импорт"}
	Locale.ConfigImported = {"Конфіг імпортовано від %s", "Config imported from %s", "Конфиг импортирован от %s"}
	Locale.ConfigShared   = {"ID конфігу скопійовано в буфер", "Config ID copied to clipboard", "ID конфига скопирован в буфер обмена"}
	Locale.ShareIdManual  = {"Скопіюйте ID вручну:", "Copy the ID manually:", "Скопируйте ID вручную:"}
	Locale.InvalidConfigId = {"Невірний ID конфігу", "Invalid config ID", "Неверный ID конфига"}
	]]
	local SettingsPage = Pages["Settings"]
	local BackgroundModes = {"None", "Aurora", "Gradient", "Custom"}
	function refreshPalettes()
		local accent = Config.AccentColor or {138, 92, 255}
		for _, item in ipairs(G.AccentButtons or {}) do
			local on = item.rgb[1] == accent[1] and item.rgb[2] == accent[2] and item.rgb[3] == accent[3]
			item.stroke.Transparency = on and 0 or 0.82
			item.stroke.Thickness = on and 2 or 1
		end
		local bg = Config.BackgroundColor or {14, 15, 21}
		for _, item in ipairs(G.BgButtons or {}) do
			local on = item.rgb[1] == bg[1] and item.rgb[2] == bg[2] and item.rgb[3] == bg[3]
			item.stroke.Transparency = on and 0 or 0.82
			item.stroke.Thickness = on and 2 or 1
		end
	end
	function refreshTheme()
		local c = accentColor()
		Window.BackgroundColor3 = bgColor()
		Window.BackgroundTransparency = Config.Transparency or 0.04
		local radius = UDim.new(0, Config.CornerRadius or 14)
		for _, obj in next, {Window, backdrop, bgImage, bgDark} do
			local cc = obj:FindFirstChildOfClass("UICorner")
			if cc then cc.CornerRadius = radius end
		end
		if G.Glass then
			local gc = G.Glass:FindFirstChildOfClass("UICorner")
			if gc then gc.CornerRadius = radius end
		end
		if G.GlassTint then
			local gc = G.GlassTint:FindFirstChildOfClass("UICorner")
			if gc then gc.CornerRadius = radius end
		end
		if G.GlassNoise then
			local gc = G.GlassNoise:FindFirstChildOfClass("UICorner")
			if gc then gc.CornerRadius = radius end
		end
		if G.GlassInner then
			local gc = G.GlassInner:FindFirstChildOfClass("UICorner")
			if gc then gc.CornerRadius = UDim.new(0, math.max((Config.CornerRadius or 14) - 1, 0)) end
		end
		windowScale.Scale = Config.UIScale or 1
		backdrop.BackgroundColor3 = bgColor()
		backdrop.BackgroundTransparency = Config.Transparency or 0.04
		backdropGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, mix(bgColor(), Color3.fromRGB(255, 255, 255), 0.07)),
			ColorSequenceKeypoint.new(0.45, bgColor()),
			ColorSequenceKeypoint.new(1, mix(bgColor(), Color3.fromRGB(0, 0, 0), 0.5)),
		})
		windowStroke.Color = c
		windowStroke.Transparency = Config.GlowEnabled and 0.3 or 0.9
		if G.applyLiquidGlass then
			G.applyLiquidGlass()
		end
		for _, page in next, Pages do
			page.ScrollBarImageColor3 = c
		end
		if G.NavScroll then G.NavScroll.ScrollBarImageColor3 = c end
		for _, glow in ipairs(aurora) do glow.ImageColor3 = c end
		G.PageBadge.BackgroundColor3 = c
		G.PageBadge.TextColor3 = c
		local badgeStroke = G.PageBadge:FindFirstChildOfClass("UIStroke")
		if badgeStroke then badgeStroke.Color = c end
		fireAccent()
		refreshPalettes()
	end
	function applyBackgroundImage()
		if G.BgGradientConn then
			G.BgGradientConn:Disconnect()
			G.BgGradientConn = nil
		end
		local mode = Config.BackgroundImage or "None"
		bgImage.Image = ""
		bgImage.ImageTransparency = 1
		for i, glow in ipairs(aurora) do
			local cfg = auroraCfg and auroraCfg[i]
			tw(glow, 0.35, {ImageTransparency = cfg and cfg.tr or 0.9})
		end
		if mode == "Aurora" then
			for i, glow in ipairs(aurora) do
				local cfg = auroraCfg and auroraCfg[i]
				tw(glow, 0.5, {ImageTransparency = cfg and math.max((cfg.tr or 0.9) - 0.28, 0.3) or 0.6})
			end
		elseif mode == "Gradient" then
			G.BgGradientConn = Fill_ON(RunService.RenderStepped):Connect(function(dt)
				if not backdropGradient.Parent then return end
				backdropGradient.Rotation = (backdropGradient.Rotation + dt * 14) % 360
			end)
		elseif mode == "Custom" then
			local id = normalizeAsset(Config.BackgroundCustomImage or "")
			if id ~= "" then
				bgImage.Image = id
				bgImage.ImageTransparency = math.clamp(Config.BackgroundImageTransparency or 0.72, 0, 1)
			end
		end
	end
	function startWindowPulse()
		if G.PulseConn then return end
		G.PulseConn = Fill_ON(RunService.Heartbeat):Connect(function()
			if not G.PulseConn then return end
			windowStroke.Transparency = 0.22 + math.abs(math.sin(os.clock() * 1.5)) * 0.32
		end)
	end
	function stopWindowPulse()
		if G.PulseConn then
			G.PulseConn:Disconnect()
			G.PulseConn = nil
		end
		windowStroke.Transparency = Config.GlowEnabled and 0.3 or 0.9
	end
	function applyUiBlur(on)
		local existing = Lighting:FindFirstChild("Fill_UIBlur")
		if existing then existing:Destroy() end
		-- Liquid Glass uses layered in-UI materials (gradients/noise/specular) for
		-- executor compatibility; this BlurSize hook remains for future Lighting blur.
		if G and G.GlassBlur then
			G.GlassBlur.Enabled = on and true or false
			G.GlassBlur.Size = on and math.floor(6 + (Config.LiquidGlassBlur or 0.28) * 18) or 0
		end
		if G and G.applyLiquidGlass then
			pcall(G.applyLiquidGlass)
		end
	end
	function applyGrading()
		local fx = Lighting:FindFirstChild("Fill_Grading")
		if not fx then
			fx = mk("ColorCorrectionEffect", {Name = "Fill_Grading"}, Lighting)
		end
		fx.Contrast = Config.ColorContrast or 0
		fx.Saturation = Config.ColorSaturation or 0
		fx.TintColor = Color3.fromHSV(
			math.clamp(Config.ColorHue or 0, 0, 1),
			math.clamp(Config.ColorTint or 0, 0, 1),
			1
		)
	end
	function applyEnvironment()
		pcall(function()
			Lighting.Brightness = Config.Brightness or 2
			Lighting.ClockTime = Config.ClockTime or 14
			Lighting.FogEnd = Config.FogEnd or 1000
		end)
	end
	function syncSettings()
		for name, entry in next, SettingControls do
			local v = Config[name]
			if v ~= nil then
				pcall(entry.ctrl.Set, v, true)
				if entry.apply then pcall(entry.apply, v) end
			end
		end
	end
	function applyFullConfig(data)
		if type(data) ~= "table" then return end
		local settings = data.settings
		if type(settings) == "table" then
			for k, v in next, settings do
				local def = DefaultConfig[k]
				local known = def ~= nil or k == "DeathCustomSound" or k == "BackgroundCustomImage"
				if known and (def == nil or type(v) == type(def)) then
					Config[k] = deepCopy(v)
				end
			end
		end
		if type(Config.DeathCustomSound) ~= "string" then Config.DeathCustomSound = "" end
		if type(Config.BackgroundCustomImage) ~= "string" then Config.BackgroundCustomImage = "" end
		syncSettings()
		if G.DeathInput then G.DeathInput.Text = Config.DeathCustomSound or "" end
		if G.BgInput then G.BgInput.Text = Config.BackgroundCustomImage or "" end
		refreshTheme()
		applyBackgroundImage()
		applyEnvironment()
		applyGrading()
		fireLanguage()
		local states = data.states
		if type(states) == "table" then
			for id, on in next, states do
				if Setters[id] then pcall(Setters[id], on and true or false, true) end
			end
		end
		saveConfig()
	end
	local sInterface = Section(SettingsPage, "Interface")
	sInterface.LayoutOrder = 1
	SettingApply.Transparency = function(v)
		Config.Transparency = v
		Window.BackgroundTransparency = v
		backdrop.BackgroundTransparency = v
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("Transparency", "Transparency", Slider(sInterface, {
		title = "Transparency", min = 0, max = 0.5, step = 0.01, value = Config.Transparency,
		onChanged = SettingApply.Transparency,
	}))
	SettingApply.CornerRadius = function(v)
		Config.CornerRadius = v
		local radius = UDim.new(0, v)
		for _, obj in next, {Window, backdrop, bgImage, bgDark} do
			local cc = obj:FindFirstChildOfClass("UICorner")
			if cc then cc.CornerRadius = radius end
		end
		if G.Glass then local c = G.Glass:FindFirstChildOfClass("UICorner"); if c then c.CornerRadius = radius end end
		if G.GlassTint then local c = G.GlassTint:FindFirstChildOfClass("UICorner"); if c then c.CornerRadius = radius end end
		if G.GlassNoise then local c = G.GlassNoise:FindFirstChildOfClass("UICorner"); if c then c.CornerRadius = radius end end
		if G.GlassInner then local c = G.GlassInner:FindFirstChildOfClass("UICorner"); if c then c.CornerRadius = UDim.new(0, math.max(v - 1, 0)) end end
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("CornerRadius", "CornerRadius", Slider(sInterface, {
		title = "CornerRadius", min = 0, max = 30, step = 1, value = Config.CornerRadius,
		onChanged = SettingApply.CornerRadius,
	}))
	SettingApply.UIScale = function(v)
		Config.UIScale = v
		windowScale.Scale = v
	end
	bind("UIScale", "UIScale", Slider(sInterface, {
		title = "UIScale", min = 0.7, max = 1.4, step = 0.05, value = Config.UIScale,
		onChanged = SettingApply.UIScale,
	}))
	-- ===== License / key system UI =====
	local sLicense = Section(SettingsPage, "License")
	sLicense.LayoutOrder = 0.5
	local licStateLabel = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		TextColor3 = Theme.Muted,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
	}, sLicense)
	local function refreshLicenseLabel()
		if not G.License then licStateLabel.Text = "" return end
		if G.License.state == "licensed" then
			licStateLabel.Text = L("LicenseActive")
		elseif G.License.state == "trial" then
			licStateLabel.Text = L("LicenseTrial"):format(tostring(G.License.remainingDays()))
		else
			licStateLabel.Text = L("LicenseExpired")
		end
	end
	refreshLicenseLabel()
	local licInput
	local function activateLicense(txt)
		if not G.License then return end
		if G.License.validate(txt) then
			Config.LicenseKey = txt:gsub("%s", "")
			G.License.state = "licensed"
			saveConfig()
			refreshLicenseLabel()
			for pname, btn in next, NavButtons do btn.Visible = true end
			toastSuccess(L("License"), L("LicenseActivated"))
		else
			toastError(L("License"), L("LicenseInvalid"))
		end
	end
	licInput = TextInput(sLicense, {
		placeholder = "LicenseKeyHint",
		text = Config.LicenseKey or "",
		onSubmit = activateLicense,
	})
	Button(sLicense, {
		title = "Activate",
		primary = true,
		onClick = function() activateLicense(licInput.Text) end,
	})
	function G.toastLicenseLocked()
		toastWarn(L("License"), L("LicenseLocked"))
	end

	-- ===== Stealth mode settings =====
	local sStealth = Section(SettingsPage, "Stealth")
	sStealth.LayoutOrder = 2.6
	mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = L("StealthHint"),
		TextColor3 = Theme.Muted,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
	}, sStealth)
	local stealthKeyLabel = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
	}, sStealth)
	function G.RefreshStealthKey()
		local k = Config.StealthKey
		stealthKeyLabel.Text = L("StealthKey") .. ": " .. ((k and k ~= "None" and k ~= "") and k or "—")
	end
	G.RefreshStealthKey()
	Button(sStealth, {
		title = "StealthKeyBind", onClick = function()
			G.StealthKeyCapture = true
			toastInfo(L("Stealth"), L("PressKey"))
		end,
	})

	local sEffects = Section(SettingsPage, "Effects")
	sEffects.LayoutOrder = 2
	SettingApply.GlowEnabled = function(on)
		Config.GlowEnabled = on
		if not G.PulseConn then
			if G.applyLiquidGlass then
				G.applyLiquidGlass()
			else
				windowStroke.Transparency = on and 0.3 or 0.9
			end
		end
	end
	bind("GlowEnabled", "Glow", ToggleRow(sEffects, {
		title = "Glow", value = Config.GlowEnabled, onChanged = SettingApply.GlowEnabled,
	}))
	SettingApply.PulseEffect = function(on)
		Config.PulseEffect = on
		if on then startWindowPulse() else stopWindowPulse() end
	end
	bind("PulseEffect", "Pulse", ToggleRow(sEffects, {
		title = "Pulse", value = Config.PulseEffect, onChanged = SettingApply.PulseEffect,
	}))
	SettingApply.CardHoverEffect = function(on)
		Config.CardHoverEffect = on
	end
	bind("CardHoverEffect", "CardHover", ToggleRow(sEffects, {
		title = "CardHover", value = Config.CardHoverEffect, onChanged = SettingApply.CardHoverEffect,
	}))
	SettingApply.ShowToasts = function(on)
		Config.ShowToasts = on
	end
	bind("ShowToasts", "Toasts", ToggleRow(sEffects, {
		title = "Toasts", value = Config.ShowToasts, onChanged = SettingApply.ShowToasts,
	}))
	local garlandToken = 0
	local function applyNewYear()
		garlandToken += 1
		local existing = Window:FindFirstChild("Fill_Garland")
		if existing then existing:Destroy() end
		if not Config.NewYearTheme then return end
		local garland = mk("Frame", {
			Name = "Fill_Garland",
			Size = UDim2.new(1, -16, 0, 16),
			Position = UDim2.new(0, 8, 0, 70),
			BackgroundTransparency = 1,
			ZIndex = 30,
		}, Window)
		local palette = {
			Color3.fromRGB(255, 64, 64),
			Color3.fromRGB(255, 202, 58),
			Color3.fromRGB(66, 214, 96),
			Color3.fromRGB(86, 156, 255),
			Color3.fromRGB(200, 120, 255),
		}
		local count = 26
		local bulbs = {}
		for i = 1, count do
			local bulb = mk("Frame", {
				Size = UDim2.new(0, 8, 0, 8),
				Position = UDim2.new((i - 1) / (count - 1), -4, 0, 4),
				BackgroundColor3 = palette[((i - 1) % #palette) + 1],
				BorderSizePixel = 0,
				ZIndex = 31,
			}, garland)
			corner(bulb, 4)
			bulbs[i] = bulb
		end
		local myToken = garlandToken
		task.spawn(function()
			while garlandToken == myToken and garland.Parent do
				for _, bulb in ipairs(bulbs) do
					if garlandToken ~= myToken then return end
					tw(bulb, 0.25, {BackgroundTransparency = 0})
					task.wait(0.07)
				end
				for _, bulb in ipairs(bulbs) do
					if garlandToken ~= myToken then return end
					tw(bulb, 0.25, {BackgroundTransparency = 0.55})
					task.wait(0.07)
				end
			end
		end)
	end
	SettingApply.NewYearTheme = function(on)
		Config.NewYearTheme = on and true or false
		applyNewYear()
	end
	bind("NewYearTheme", "NewYear", ToggleRow(sEffects, {
		title = "NewYear", value = Config.NewYearTheme, onChanged = SettingApply.NewYearTheme,
	}))
	applyNewYear()

	local sLiquid = Section(SettingsPage, "LiquidGlass")
	sLiquid.LayoutOrder = 2.5
	mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = L("LiquidGlassDesc"),
		TextColor3 = Theme.Muted,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
	}, sLiquid)

	SettingApply.LiquidGlass = function(on)
		Config.LiquidGlass = on and true or false
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlass", "LiquidGlass", ToggleRow(sLiquid, {
		title = "LiquidGlass", value = Config.LiquidGlass, onChanged = SettingApply.LiquidGlass,
	}))

	SettingApply.BlurEnabled = function(on)
		Config.BlurEnabled = on
		applyUiBlur(on)
	end
	bind("BlurEnabled", "Blur", ToggleRow(sLiquid, {
		title = "Blur", value = Config.BlurEnabled, onChanged = SettingApply.BlurEnabled,
	}))

	SettingApply.LiquidGlassStrength = function(v)
		Config.LiquidGlassStrength = tonumber(v) or 0.58
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassStrength", "LiquidGlassStrength", Slider(sLiquid, {
		title = "LiquidGlassStrength", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassStrength,
		onChanged = SettingApply.LiquidGlassStrength,
	}))

	SettingApply.LiquidGlassBlur = function(v)
		Config.LiquidGlassBlur = tonumber(v) or 0.28
		Config.BlurEnabled = (tonumber(v) or 0) > 0
		local blurCtrl = SettingControls.BlurEnabled
		if blurCtrl and blurCtrl.ctrl and blurCtrl.ctrl.Set then pcall(blurCtrl.ctrl.Set, Config.BlurEnabled, true) end
		applyUiBlur(Config.BlurEnabled)
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassBlur", "LiquidGlassBlur", Slider(sLiquid, {
		title = "LiquidGlassBlur", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassBlur,
		onChanged = SettingApply.LiquidGlassBlur,
	}))

	SettingApply.LiquidGlassTint = function(v)
		Config.LiquidGlassTint = tonumber(v) or 0.18
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassTint", "LiquidGlassTint", Slider(sLiquid, {
		title = "LiquidGlassTint", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassTint,
		onChanged = SettingApply.LiquidGlassTint,
	}))

	SettingApply.LiquidGlassSpecular = function(v)
		Config.LiquidGlassSpecular = tonumber(v) or 0.42
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassSpecular", "LiquidGlassSpecular", Slider(sLiquid, {
		title = "LiquidGlassSpecular", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassSpecular,
		onChanged = SettingApply.LiquidGlassSpecular,
	}))

	SettingApply.LiquidGlassNoise = function(v)
		Config.LiquidGlassNoise = tonumber(v) or 0.10
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassNoise", "LiquidGlassNoise", Slider(sLiquid, {
		title = "LiquidGlassNoise", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassNoise,
		onChanged = SettingApply.LiquidGlassNoise,
	}))

	SettingApply.LiquidGlassRefraction = function(v)
		Config.LiquidGlassRefraction = tonumber(v) or 0.24
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassRefraction", "LiquidGlassRefraction", Slider(sLiquid, {
		title = "LiquidGlassRefraction", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassRefraction,
		onChanged = SettingApply.LiquidGlassRefraction,
	}))

	SettingApply.LiquidGlassBorder = function(v)
		Config.LiquidGlassBorder = tonumber(v) or 0.55
		if G.applyLiquidGlass then G.applyLiquidGlass() end
	end
	bind("LiquidGlassBorder", "LiquidGlassBorder", Slider(sLiquid, {
		title = "LiquidGlassBorder", min = 0, max = 1, step = 0.01, value = Config.LiquidGlassBorder,
		onChanged = SettingApply.LiquidGlassBorder,
	}))

	mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = L("LiquidGlassMode"),
		TextColor3 = Theme.Muted,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
	}, sLiquid)

	local function applyGlassPreset(name)
		local presets = {
			Soft    = {true, 0.45, 0.20, 0.12, 0.30, 0.08, 0.16, 0.40},
			Frosted = {true, 0.68, 0.42, 0.20, 0.22, 0.16, 0.10, 0.55},
			Crystal = {true, 0.72, 0.18, 0.10, 0.62, 0.05, 0.32, 0.78},
			Liquid  = {true, 0.58, 0.28, 0.18, 0.42, 0.10, 0.42, 0.60},
		}
		local p = presets[name]
		if not p then return end
		local map = {
			LiquidGlass = p[1],
			LiquidGlassStrength = p[2],
			LiquidGlassBlur = p[3],
			LiquidGlassTint = p[4],
			LiquidGlassSpecular = p[5],
			LiquidGlassNoise = p[6],
			LiquidGlassRefraction = p[7],
			LiquidGlassBorder = p[8],
		}
		for k, v in pairs(map) do
			Config[k] = v
			local e = SettingControls[k]
			if e and e.ctrl and e.ctrl.Set then pcall(e.ctrl.Set, v, true) end
			if e and e.apply then pcall(e.apply, v) end
		end
		if G.applyLiquidGlass then G.applyLiquidGlass() end
		playSound("Success", 1.05, 0.45)
		toastSuccess(L("LiquidGlass"), name)
	end

	local presetRow = mk("Frame", {
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, sLiquid)
	mk("UIGridLayout", {
		CellSize = UDim2.new(0.5, -4, 0, 30),
		CellPadding = UDim2.new(0, 8, 0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirectionMaxCells = 2,
	}, presetRow)

	local function presetBtn(titleKey, name, order)
		local b = mk("TextButton", {
			BackgroundColor3 = Color3.fromRGB(42, 45, 60),
			Text = L(titleKey),
			TextColor3 = Theme.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			AutoButtonColor = false,
			LayoutOrder = order,
			ZIndex = 9,
		}, presetRow)
		corner(b, 8)
		local st = stroke(b, Theme.Line, 1, 0.5)
		Fill_ON(b.MouseEnter):Connect(function() tw(b, 0.12, {BackgroundColor3 = Color3.fromRGB(58, 62, 82)}) end)
		Fill_ON(b.MouseLeave):Connect(function() tw(b, 0.12, {BackgroundColor3 = Color3.fromRGB(42, 45, 60)}) end)
		Fill_ON(b.MouseButton1Click):Connect(function() applyGlassPreset(name) end)
		onLanguage(function() b.Text = L(titleKey) end)
		onAccent(function(c) st.Color = mix(Theme.Line, c, 0.25) end)
		return b
	end
	presetBtn("LiquidGlassPresetSoft", "Soft", 1)
	presetBtn("LiquidGlassPresetFrosted", "Frosted", 2)
	presetBtn("LiquidGlassPresetCrystal", "Crystal", 3)
	presetBtn("LiquidGlassPresetLiquid", "Liquid", 4)
	local sSound = Section(SettingsPage, "Sound")
	sSound.LayoutOrder = 3
	SettingApply.SoundEnabled = function(on)
		Config.SoundEnabled = on
	end
	bind("SoundEnabled", "Sound", ToggleRow(sSound, {
		title = "Sound", value = Config.SoundEnabled, onChanged = SettingApply.SoundEnabled,
	}))
	SettingApply.SoundVolume = function(v)
		Config.SoundVolume = v
	end
	bind("SoundVolume", "SoundVolume", Slider(sSound, {
		title = "SoundVolume", min = 0, max = 10, step = 0.1, value = Config.SoundVolume,
		onChanged = SettingApply.SoundVolume,
	}))
	SettingApply.DeathSound = function(v)
		Config.DeathSound = v
	end
	bind("DeathSound", "DeathSound", Selector(sSound, {
		title = "DeathSound", values = DeathSoundNames, value = Config.DeathSound or "Default",
		onChanged = SettingApply.DeathSound,
	}))
	SettingApply.DeathSoundVolume = function(v)
		Config.DeathSoundVolume = v
	end
	bind("DeathSoundVolume", "Volume", Slider(sSound, {
		title = "Volume", min = 0, max = 5, step = 0.05, value = Config.DeathSoundVolume,
		onChanged = SettingApply.DeathSoundVolume,
	}))
	local deathInput = TextInput(sSound, {
		placeholder = "DeathCustom", height = 34,
		onSubmit = function(text)
			local id = normalizeAsset(text)
			if id == "" then
				playSound("Error")
				toastError(L("DeathSound"), L("EspCustomHint"))
				return
			end
			Config.DeathCustomSound = id
			Config.DeathSound = "Custom ID"
			playDeathSound()
			playSound("Success", 1.1, 0.5)
			toastSuccess(L("DeathSound"), L("Saved"))
			saveConfig()
		end,
	})
	G.DeathInput = deathInput
	Button(sSound, {
		title = "SoundTest",
		onClick = function()
			if (Config.DeathSound or "") == "Custom ID" and deathInput.Text ~= "" then
				local id = normalizeAsset(deathInput.Text)
				if id ~= "" then Config.DeathCustomSound = id end
			end
			playDeathSound()
			if not Config.SoundEnabled then
				toastWarn(L("Sound"), L("ToastNoSound"))
			else
				toastInfo(L("Sound"), L("SoundTest"))
			end
		end,
	})
	G.sTrig = Section(SettingsPage, "TriggerBot")
	G.sTrig.LayoutOrder = 3.5
	SettingApply.TriggerFOV = function(v)
		Config.TriggerFOV = tonumber(v) or 90
	end
	bind("TriggerFOV", "TriggerFOVName", Slider(G.sTrig, {
		title = "TriggerFOVName", min = 10, max = 600, step = 5,
		value = Config.TriggerFOV, onChanged = SettingApply.TriggerFOV,
	}))
	SettingApply.TriggerRange = function(v)
		Config.TriggerRange = tonumber(v) or 600
	end
	bind("TriggerRange", "TriggerRangeName", Slider(G.sTrig, {
		title = "TriggerRangeName", min = 50, max = 3000, step = 25,
		value = Config.TriggerRange, onChanged = SettingApply.TriggerRange,
	}))
	SettingApply.TriggerDelay = function(v)
		Config.TriggerDelay = tonumber(v) or 0.03
	end
	bind("TriggerDelay", "TriggerDelayName", Slider(G.sTrig, {
		title = "TriggerDelayName", min = 0.01, max = 0.5, step = 0.01,
		value = Config.TriggerDelay, onChanged = SettingApply.TriggerDelay,
	}))
	SettingApply.TriggerHold = function(on)
		Config.TriggerHold = on and true or false
		triggerRelease()
		G.triggerHoldStart = nil
	end
	bind("TriggerHold", "TriggerHoldName", ToggleRow(G.sTrig, {
		title = "TriggerHoldName", value = Config.TriggerHold,
		onChanged = SettingApply.TriggerHold,
	}))
	SettingApply.TriggerTeamCheck = function(on)
		Config.TriggerTeamCheck = on and true or false
	end
	bind("TriggerTeamCheck", "TriggerTeamCheckName", ToggleRow(G.sTrig, {
		title = "TriggerTeamCheckName", value = Config.TriggerTeamCheck,
		onChanged = SettingApply.TriggerTeamCheck,
	}))
	SettingApply.TriggerVisibleOnly = function(on)
		Config.TriggerVisibleOnly = on and true or false
	end
	bind("TriggerVisibleOnly", "TriggerVisibleName", ToggleRow(G.sTrig, {
		title = "TriggerVisibleName", value = Config.TriggerVisibleOnly,
		onChanged = SettingApply.TriggerVisibleOnly,
	}))
	SettingApply.Wallbang = function(on)
		Config.Wallbang = on and true or false
	end
	G.WallbangRow = ToggleRow(G.sTrig, {
		title = "Wallbang", value = Config.Wallbang,
		onChanged = SettingApply.Wallbang,
	})
	bind("Wallbang", "Wallbang", G.WallbangRow)
	SettingRowSync = SettingRowSync or {}
	SettingRowSync.Wallbang = G.WallbangRow
	G.sCombat = Section(SettingsPage, "CombatExtra")
	G.sCombat.LayoutOrder = 3.7
	SettingApply.AimAssistStrength = function(v)
		Config.AimAssistStrength = tonumber(v) or 0.35
	end
	bind("AimAssistStrength", "AimAssistStrengthName", Slider(G.sCombat, {
		title = "AimAssistStrengthName", min = 0.05, max = 1, step = 0.05,
		value = Config.AimAssistStrength, onChanged = SettingApply.AimAssistStrength,
	}))
	SettingApply.AimAssistFOV = function(v)
		Config.AimAssistFOV = tonumber(v) or 180
	end
	bind("AimAssistFOV", "AimAssistFOVName", Slider(G.sCombat, {
		title = "AimAssistFOVName", min = 20, max = 800, step = 10,
		value = Config.AimAssistFOV, onChanged = SettingApply.AimAssistFOV,
	}))
	SettingApply.AimVisibleOnly = function(on)
		Config.AimVisibleOnly = on and true or false
	end
	bind("AimVisibleOnly", "AimVisibleName", ToggleRow(G.sCombat, {
		title = "AimVisibleName", value = Config.AimVisibleOnly,
		onChanged = SettingApply.AimVisibleOnly,
	}))
	SettingApply.AutoClickerCPS = function(v)
		Config.AutoClickerCPS = tonumber(v) or 15
	end
	bind("AutoClickerCPS", "AutoClickerCPSName", Slider(G.sCombat, {
		title = "AutoClickerCPSName", min = 1, max = 60, step = 1,
		value = Config.AutoClickerCPS, onChanged = SettingApply.AutoClickerCPS,
	}))
	SettingApply.AuraRange = function(v)
		Config.AuraRange = tonumber(v) or 16
	end
	bind("AuraRange", "AuraRangeName", Slider(G.sCombat, {
		title = "AuraRangeName", min = 5, max = 80, step = 1,
		value = Config.AuraRange, onChanged = SettingApply.AuraRange,
	}))
	SettingApply.AuraTeamCheck = function(on)
		Config.AuraTeamCheck = on and true or false
	end
	bind("AuraTeamCheck", "AuraTeamCheckName", ToggleRow(G.sCombat, {
		title = "AuraTeamCheckName", value = Config.AuraTeamCheck,
		onChanged = SettingApply.AuraTeamCheck,
	}))
	local sSilent = Section(SettingsPage, "SilentAim")
	sSilent.LayoutOrder = 3.8
	SettingApply.SilentAimFOV = function(v)
		Config.SilentAimFOV = tonumber(v) or 150
	end
	bind("SilentAimFOV", "SilentFOVName", Slider(sSilent, {
		title = "SilentFOVName", min = 10, max = 800, step = 5,
		value = Config.SilentAimFOV, onChanged = SettingApply.SilentAimFOV,
	}))
	SettingApply.SilentAimHitChance = function(v)
		Config.SilentAimHitChance = tonumber(v) or 100
	end
	bind("SilentAimHitChance", "SilentHitChanceName", Slider(sSilent, {
		title = "SilentHitChanceName", min = 1, max = 100, step = 1,
		value = Config.SilentAimHitChance, onChanged = SettingApply.SilentAimHitChance,
	}))
	SettingApply.SilentAimMaxDist = function(v)
		Config.SilentAimMaxDist = tonumber(v) or 500
	end
	bind("SilentAimMaxDist", "SilentMaxDistName", Slider(sSilent, {
		title = "SilentMaxDistName", min = 50, max = 3000, step = 25,
		value = Config.SilentAimMaxDist, onChanged = SettingApply.SilentAimMaxDist,
	}))
	SettingApply.SilentAimPart = function(v)
		Config.SilentAimPart = tostring(v)
	end
	bind("SilentAimPart", "SilentPartName", Selector(sSilent, {
		title = "SilentPartName",
		values = {"Head", "Torso", "Root"},
		value = Config.SilentAimPart,
		onChanged = SettingApply.SilentAimPart,
	}))
	SettingApply.SilentAimMode = function(v)
		Config.SilentAimMode = tostring(v)
	end
	bind("SilentAimMode", "SilentModeName", Selector(sSilent, {
		title = "SilentModeName",
		values = {"Both", "Raycast", "Remote"},
		value = Config.SilentAimMode,
		onChanged = SettingApply.SilentAimMode,
	}))
	SettingApply.SilentAimVisibleOnly = function(on)
		Config.SilentAimVisibleOnly = on and true or false
	end
	bind("SilentAimVisibleOnly", "SilentVisibleName", ToggleRow(sSilent, {
		title = "SilentVisibleName", value = Config.SilentAimVisibleOnly,
		onChanged = SettingApply.SilentAimVisibleOnly,
	}))
	SettingApply.SilentAimTeamCheck = function(on)
		Config.SilentAimTeamCheck = on and true or false
	end
	bind("SilentAimTeamCheck", "SilentTeamName", ToggleRow(sSilent, {
		title = "SilentTeamName", value = Config.SilentAimTeamCheck,
		onChanged = SettingApply.SilentAimTeamCheck,
	}))
	SettingApply.SilentAimNPC = function(on)
		Config.SilentAimNPC = on and true or false
	end
	bind("SilentAimNPC", "SilentNPCName", ToggleRow(sSilent, {
		title = "SilentNPCName", value = Config.SilentAimNPC,
		onChanged = SettingApply.SilentAimNPC,
	}))
	SettingApply.SilentAimIgnoreWalls = function(on)
		Config.SilentAimIgnoreWalls = on and true or false
	end
	bind("SilentAimIgnoreWalls", "SilentWallName", ToggleRow(sSilent, {
		title = "SilentWallName", value = Config.SilentAimIgnoreWalls,
		onChanged = SettingApply.SilentAimIgnoreWalls,
	}))
	SettingApply.SilentAimShowTarget = function(on)
		Config.SilentAimShowTarget = on and true or false
	end
	bind("SilentAimShowTarget", "SilentShowName", ToggleRow(sSilent, {
		title = "SilentShowName", value = Config.SilentAimShowTarget,
		onChanged = SettingApply.SilentAimShowTarget,
	}))
	SettingApply.SilentAimExpand = function(on)
		Config.SilentAimExpand = on and true or false
	end
	bind("SilentAimExpand", "SilentExpandName", ToggleRow(sSilent, {
		title = "SilentExpandName", value = Config.SilentAimExpand,
		onChanged = SettingApply.SilentAimExpand,
	}))
	SettingApply.SilentAimDebug = function(on)
		Config.SilentAimDebug = on and true or false
	end
	bind("SilentAimDebug", "SilentDebugName", ToggleRow(sSilent, {
		title = "SilentDebugName", value = Config.SilentAimDebug,
		onChanged = SettingApply.SilentAimDebug,
	}))
	local sEsp = Section(SettingsPage, "WallHack")
	sEsp.LayoutOrder = 4
	SettingApply.EspTeamCheck = function(on)
		Config.EspTeamCheck = on and true or false
	end
	bind("EspTeamCheck", "EspTeamCheckName", ToggleRow(sEsp, {
		title = "EspTeamCheckName", value = Config.EspTeamCheck,
		onChanged = SettingApply.EspTeamCheck,
	}))
	SettingApply.EspTeamColor = function(on)
		Config.EspTeamColor = on and true or false
	end
	bind("EspTeamColor", "EspTeamColorName", ToggleRow(sEsp, {
		title = "EspTeamColorName", value = Config.EspTeamColor,
		onChanged = SettingApply.EspTeamColor,
	}))
	SettingApply.EspMaxDistance = function(v)
		Config.EspMaxDistance = v
	end
	bind("EspMaxDistance", "EspDistance", Slider(sEsp, {
		title = "EspDistance", min = 50, max = 5000, step = 50, value = Config.EspMaxDistance,
		onChanged = SettingApply.EspMaxDistance,
	}))
	local sBackground = Section(SettingsPage, "BackgroundImage")
	sBackground.LayoutOrder = 5
	SettingApply.BackgroundImage = function(v)
		Config.BackgroundImage = v
		applyBackgroundImage()
	end
	bind("BackgroundImage", "BackgroundImage", Selector(sBackground, {
		title = "BackgroundImage", values = BackgroundModes, value = Config.BackgroundImage or "None",
		onChanged = SettingApply.BackgroundImage,
	}))
	SettingApply.BackgroundImageTransparency = function(v)
		Config.BackgroundImageTransparency = v
		if (Config.BackgroundImage or "") == "Custom" then
			bgImage.ImageTransparency = v
		end
	end
	bind("BackgroundImageTransparency", "BgImageTransparency", Slider(sBackground, {
		title = "BgImageTransparency", min = 0, max = 1, step = 0.01,
		value = Config.BackgroundImageTransparency,
		onChanged = SettingApply.BackgroundImageTransparency,
	}))
	local bgInput = TextInput(sBackground, {
		placeholder = "BgCustom", height = 34, text = Config.BackgroundCustomImage or "",
		onSubmit = function(text)
			local id = normalizeAsset(text)
			if id == "" then
				playSound("Error")
				toastError(L("BackgroundImage"), L("EspCustomHint"))
				return
			end
			Config.BackgroundCustomImage = id
			Config.BackgroundImage = "Custom"
			applyBackgroundImage()
			playSound("Success", 1.1, 0.5)
			toastSuccess(L("BackgroundImage"), L("Saved"))
			saveConfig()
		end,
	})
	G.BgInput = bgInput
	local sPalette = Section(SettingsPage, "Palette")
	sPalette.LayoutOrder = 6
	function paletteLabel(text)
		mk("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = Theme.Muted,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 8,
		}, sPalette)
	end
	function paletteGrid(list, buttons, onPick)
		local holder = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, sPalette)
		mk("UIGridLayout", {
			CellSize = UDim2.new(0, 30, 0, 30),
			CellPadding = UDim2.new(0, 8, 0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirectionMaxCells = 0,
		}, holder)
		for i, rgb in ipairs(buttons) do
			local b = mk("TextButton", {
				Size = UDim2.new(0, 30, 0, 30),
				BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3]),
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
				ZIndex = 9,
			}, holder)
			corner(b, 8)
			local st = stroke(b, Color3.fromRGB(255, 255, 255), 1, 0.82)
			table.insert(list, {button = b, rgb = rgb, stroke = st})
			Fill_ON(b.MouseButton1Click):Connect(function()
				playSound("Click", 1.2, 0.4)
				onPick(rgb)
			end)
		end
		return holder
	end

	-- Floating Bottom Dock (Search + Language Switcher + Accent Color Palette)
	local bottomDock = mk("Frame", {
		Name = "BottomDock",
		Size = UDim2.new(0, 440, 0, 30),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -28),
		BackgroundColor3 = Color3.fromRGB(15, 18, 20),
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ZIndex = 40,
	}, Window)
	corner(bottomDock, 6)
	stroke(bottomDock, Color3.fromRGB(255, 255, 255), 1, 0.92)
	mk("ImageLabel", {
		Name = "Shadow",
		Size = UDim2.new(1, 20, 1, 20),
		Position = UDim2.new(0, -10, 0, -8),
		BackgroundTransparency = 1,
		Image = "rbxassetid://1316045217",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 118, 118),
		ZIndex = 39,
	}, bottomDock)

	local dockSearchIcon = drawVectorIcon(bottomDock, "Search", 11)
	dockSearchIcon.Position = UDim2.new(0, 10, 0.5, -5)
	local dockSearchInput = mk("TextBox", {
		Name = "DockSearch",
		Size = UDim2.new(0, 165, 1, -6),
		Position = UDim2.new(0, 26, 0, 3),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = L("Search"),
		PlaceholderColor3 = Color3.fromRGB(140, 148, 156),
		TextColor3 = Color3.fromRGB(240, 244, 248),
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 41,
	}, bottomDock)
	onLanguage(function() dockSearchInput.PlaceholderText = L("Search") end)
	G.DockSearchInput = dockSearchInput

	-- Divider
	mk("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		Position = UDim2.new(0, 198, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 41,
	}, bottomDock)

	-- Language Switcher (UA / EN / RU)
	local dockLangs = mk("Frame", {
		Size = UDim2.new(0, 96, 1, -6),
		Position = UDim2.new(0, 206, 0, 3),
		BackgroundTransparency = 1,
		ZIndex = 41,
	}, bottomDock)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 3),
	}, dockLangs)
	local dockLangBtns = {}
	for _, code in ipairs({"UA", "EN", "RU"}) do
		local lb = mk("TextButton", {
			Size = UDim2.new(0, 28, 0, 18),
			BackgroundColor3 = accentColor(),
			BackgroundTransparency = (Config.Language == code) and 0.78 or 1,
			Text = code,
			TextColor3 = (Config.Language == code) and accentColor() or Color3.fromRGB(160, 168, 176),
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			AutoButtonColor = false,
			ZIndex = 42,
		}, dockLangs)
		corner(lb, 4)
		Fill_ON(lb.MouseButton1Click):Connect(function()
			Config.Language = code
			playSound("TabSwitch", 1.3, 0.5)
			fireLanguage()
			saveConfig()
		end)
		dockLangBtns[code] = lb
	end
	local function refreshDockLang()
		for code, lb in next, dockLangBtns do
			local active = (Config.Language == code)
			lb.BackgroundColor3 = accentColor()
			lb.BackgroundTransparency = active and 0.78 or 1
			lb.TextColor3 = active and accentColor() or Color3.fromRGB(160, 168, 176)
		end
	end
	onLanguage(refreshDockLang)
	onAccent(refreshDockLang)

	-- Divider
	mk("Frame", {
		Size = UDim2.new(0, 1, 0, 16),
		Position = UDim2.new(0, 308, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 41,
	}, bottomDock)

	-- Quick Accent Color Palette Picker
	local dockPalette = mk("Frame", {
		Size = UDim2.new(0, 120, 1, -6),
		Position = UDim2.new(0, 316, 0, 3),
		BackgroundTransparency = 1,
		ZIndex = 41,
	}, bottomDock)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
	}, dockPalette)
	local paletteColors = {
		{16, 185, 129},  -- Emerald (#10B981)
		{13, 148, 136},  -- Teal (#0D9488)
		{6, 182, 212},   -- Cyan
		{99, 102, 241},  -- Indigo
		{244, 63, 94},   -- Rose
		{245, 158, 11},  -- Amber
	}
	for _, rgb in ipairs(paletteColors) do
		local sw = mk("TextButton", {
			Size = UDim2.new(0, 12, 0, 12),
			BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3]),
			Text = "",
			AutoButtonColor = false,
			ZIndex = 42,
		}, dockPalette)
		corner(sw, 6)
		stroke(sw, Color3.fromRGB(255, 255, 255), 1, 0.7)
		Fill_ON(sw.MouseButton1Click):Connect(function()
			Config.AccentColor = {rgb[1], rgb[2], rgb[3]}
			playSound("Click", 1.2, 0.35)
			if refreshTheme then pcall(refreshTheme) end
			saveConfig()
		end)
	end
	G.AccentButtons = {}
	G.BgButtons = {}
	paletteLabel(L("AccentColor"))
	paletteGrid(G.AccentButtons, {{138, 92, 255}, {255, 92, 168}, {92, 200, 255}, {74, 222, 128}, {255, 170, 60},
		{255, 80, 80}, {200, 120, 255}, {60, 225, 225}, {240, 240, 240}}, function(rgb)
		Config.AccentColor = {rgb[1], rgb[2], rgb[3]}
		refreshTheme()
		if G.syncThemeSliders then G.syncThemeSliders() end
		playSound("ToggleOn", 1.2, 0.35)
	end)
	paletteLabel(L("BackgroundColor"))
	paletteGrid(G.BgButtons, {{14, 15, 21}, {18, 16, 28}, {10, 14, 20}, {22, 20, 18}, {16, 22, 20},
		{24, 16, 20}, {12, 12, 16}, {30, 30, 38}, {8, 8, 10}}, function(rgb)
		Config.BackgroundColor = {rgb[1], rgb[2], rgb[3]}
		refreshTheme()
		if G.syncThemeSliders then G.syncThemeSliders() end
		playSound("ToggleOff", 1.1, 0.35)
	end)
	G.themeBlockOk, G.themeBlockErr = pcall(function()
		G.sCustomTheme = Section(SettingsPage, "ThemeCustom")
		G.sCustomTheme.LayoutOrder = 6.5
		G.ThemePreview = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 52),
			BackgroundColor3 = bgColor(),
			BorderSizePixel = 0,
			ZIndex = 8,
		}, G.sCustomTheme)
		corner(G.ThemePreview, 10)
		stroke(G.ThemePreview, Theme.Line, 1, 0.5)
		G.ThemeSwatch = mk("Frame", {
			Size = UDim2.new(0, 132, 0, 28),
			Position = UDim2.new(0, 12, 0.5, -14),
			BackgroundColor3 = accentColor(),
			BorderSizePixel = 0,
			ZIndex = 9,
		}, G.ThemePreview)
		corner(G.ThemeSwatch, 8)
		onAccent(function(c)
			if G.ThemeSwatch then G.ThemeSwatch.BackgroundColor3 = c end
		end)
		function themeSetChannel(which, index, v)
			local key = (which == "accent") and "AccentColor" or "BackgroundColor"
			local d = (which == "accent") and {138, 92, 255} or {14, 15, 21}
			local c = Config[key]
			if type(c) ~= "table" then c = {d[1], d[2], d[3]} end
			c[1] = math.clamp(tonumber(c[1]) or d[1], 0, 255)
			c[2] = math.clamp(tonumber(c[2]) or d[2], 0, 255)
			c[3] = math.clamp(tonumber(c[3]) or d[3], 0, 255)
			c[index] = math.floor((tonumber(v) or 0) + 0.5)
			Config[key] = c
			refreshTheme()
			if which == "bg" and G.ThemePreview then
				G.ThemePreview.BackgroundColor3 = bgColor()
			end
		end
		function G.syncThemeSliders()
			local a = Config.AccentColor or {138, 92, 255}
			local b = Config.BackgroundColor or {14, 15, 21}
			local function put(name, v)
				local e = SettingControls[name]
				if e and e.ctrl and e.ctrl.Set then pcall(e.ctrl.Set, v or 0, true) end
			end
			put("ThemeAccentR", a[1])
			put("ThemeAccentG", a[2])
			put("ThemeAccentB", a[3])
			put("ThemeBgR", b[1])
			put("ThemeBgG", b[2])
			put("ThemeBgB", b[3])
		end
		function parseHexColor(text)
			local s = tostring(text or ""):gsub("%s+", ""):gsub("#", "")
			if #s == 3 then
				s = s:sub(1, 1):rep(2) .. s:sub(2, 2):rep(2) .. s:sub(3, 3):rep(2)
			end
			if #s ~= 6 or not s:match("^%x%x%x%x%x%x$") then return nil end
			return {
				tonumber(s:sub(1, 2), 16),
				tonumber(s:sub(3, 4), 16),
				tonumber(s:sub(5, 6), 16),
			}
		end
		SettingApply.ThemeAccentR = function(v) themeSetChannel("accent", 1, v) end
		bind("ThemeAccentR", "ThemeAccentR", Slider(G.sCustomTheme, {
			title = "ThemeAccentR", min = 0, max = 255, step = 1,
			value = (Config.AccentColor and Config.AccentColor[1]) or 138,
			onChanged = SettingApply.ThemeAccentR,
		}))
		SettingApply.ThemeAccentG = function(v) themeSetChannel("accent", 2, v) end
		bind("ThemeAccentG", "ThemeAccentG", Slider(G.sCustomTheme, {
			title = "ThemeAccentG", min = 0, max = 255, step = 1,
			value = (Config.AccentColor and Config.AccentColor[2]) or 92,
			onChanged = SettingApply.ThemeAccentG,
		}))
		SettingApply.ThemeAccentB = function(v) themeSetChannel("accent", 3, v) end
		bind("ThemeAccentB", "ThemeAccentB", Slider(G.sCustomTheme, {
			title = "ThemeAccentB", min = 0, max = 255, step = 1,
			value = (Config.AccentColor and Config.AccentColor[3]) or 255,
			onChanged = SettingApply.ThemeAccentB,
		}))
		SettingApply.ThemeBgR = function(v) themeSetChannel("bg", 1, v) end
		bind("ThemeBgR", "ThemeBgR", Slider(G.sCustomTheme, {
			title = "ThemeBgR", min = 0, max = 255, step = 1,
			value = (Config.BackgroundColor and Config.BackgroundColor[1]) or 14,
			onChanged = SettingApply.ThemeBgR,
		}))
		SettingApply.ThemeBgG = function(v) themeSetChannel("bg", 2, v) end
		bind("ThemeBgG", "ThemeBgG", Slider(G.sCustomTheme, {
			title = "ThemeBgG", min = 0, max = 255, step = 1,
			value = (Config.BackgroundColor and Config.BackgroundColor[2]) or 15,
			onChanged = SettingApply.ThemeBgG,
		}))
		SettingApply.ThemeBgB = function(v) themeSetChannel("bg", 3, v) end
		bind("ThemeBgB", "ThemeBgB", Slider(G.sCustomTheme, {
			title = "ThemeBgB", min = 0, max = 255, step = 1,
			value = (Config.BackgroundColor and Config.BackgroundColor[3]) or 21,
			onChanged = SettingApply.ThemeBgB,
		}))
		TextInput(G.sCustomTheme, {
			placeholder = "ThemeAccentHex", height = 34, text = "",
			onSubmit = function(text)
				local rgb = parseHexColor(text)
				if not rgb then
					playSound("Error")
					toastError(L("ThemeCustom"), L("ThemeHexBad"))
					return
				end
				Config.AccentColor = rgb
				refreshTheme()
				G.syncThemeSliders()
				playSound("Success", 1.1, 0.5)
				saveConfig()
			end,
		})
		TextInput(G.sCustomTheme, {
			placeholder = "ThemeBgHex", height = 34, text = "",
			onSubmit = function(text)
				local rgb = parseHexColor(text)
				if not rgb then
					playSound("Error")
					toastError(L("ThemeCustom"), L("ThemeHexBad"))
					return
				end
				Config.BackgroundColor = rgb
				refreshTheme()
				G.syncThemeSliders()
				playSound("Success", 1.1, 0.5)
				saveConfig()
			end,
		})
	end)
	if not G.themeBlockOk then
		print("[FILL] custom theme section failed: " .. tostring(G.themeBlockErr))
	end
	local sEnv = Section(SettingsPage, "Environment")
	sEnv.LayoutOrder = 7
	SettingApply.Brightness = function(v)
		Config.Brightness = v
		pcall(function() Lighting.Brightness = v end)
	end
	bind("Brightness", "Brightness", Slider(sEnv, {
		title = "Brightness", min = 0, max = 10, step = 0.1, value = Config.Brightness,
		onChanged = SettingApply.Brightness,
	}))
	SettingApply.ClockTime = function(v)
		Config.ClockTime = v
		pcall(function() Lighting.ClockTime = v end)
	end
	bind("ClockTime", "ClockTime", Slider(sEnv, {
		title = "ClockTime", min = 0, max = 24, step = 0.5, value = Config.ClockTime,
		onChanged = SettingApply.ClockTime,
	}))
	SettingApply.FogEnd = function(v)
		Config.FogEnd = v
		pcall(function() Lighting.FogEnd = v end)
	end
	bind("FogEnd", "FogEnd", Slider(sEnv, {
		title = "FogEnd", min = 0, max = 5000, step = 50, value = Config.FogEnd,
		onChanged = SettingApply.FogEnd,
	}))
	local sGrade = Section(SettingsPage, "ColorGrading")
	sGrade.LayoutOrder = 8
	SettingApply.ColorContrast = function(v)
		Config.ColorContrast = v
		applyGrading()
	end
	bind("ColorContrast", "Contrast", Slider(sGrade, {
		title = "Contrast", min = -1, max = 1, step = 0.01, value = Config.ColorContrast,
		onChanged = SettingApply.ColorContrast,
	}))
	SettingApply.ColorSaturation = function(v)
		Config.ColorSaturation = v
		applyGrading()
	end
	bind("ColorSaturation", "Saturation", Slider(sGrade, {
		title = "Saturation", min = -1, max = 1, step = 0.01, value = Config.ColorSaturation,
		onChanged = SettingApply.ColorSaturation,
	}))
	SettingApply.ColorHue = function(v)
		Config.ColorHue = v
		applyGrading()
	end
	bind("ColorHue", "Hue", Slider(sGrade, {
		title = "Hue", min = 0, max = 1, step = 0.01, value = Config.ColorHue,
		onChanged = SettingApply.ColorHue,
	}))
	SettingApply.ColorTint = function(v)
		Config.ColorTint = v
		applyGrading()
	end
	bind("ColorTint", "Tint", Slider(sGrade, {
		title = "Tint", min = 0, max = 1, step = 0.01, value = Config.ColorTint,
		onChanged = SettingApply.ColorTint,
	}))
	local sHex = Section(SettingsPage, "HexReticle")
	sHex.LayoutOrder = 9
	SettingApply.HexSpeed = function(v)
		Config.HexSpeed = v
		updateHexagon()
	end
	bind("HexSpeed", "HexSpeed", Slider(sHex, {
		title = "HexSpeed", min = 0, max = 720, step = 5, value = Config.HexSpeed,
		onChanged = SettingApply.HexSpeed,
	}))
	SettingApply.HexSmooth = function(v)
		Config.HexSmooth = v
	end
	bind("HexSmooth", "HexSmooth", Slider(sHex, {
		title = "HexSmooth", min = 0.01, max = 1, step = 0.01, value = Config.HexSmooth,
		onChanged = SettingApply.HexSmooth,
	}))
	SettingApply.HexSize = function(v)
		Config.HexSize = v
		updateHexagon()
	end
	bind("HexSize", "HexSize", Slider(sHex, {
		title = "HexSize", min = 40, max = 400, step = 5, value = Config.HexSize,
		onChanged = SettingApply.HexSize,
	}))
	SettingApply.HexLineThickness = function(v)
		Config.HexLineThickness = v
	end
	bind("HexLineThickness", "HexLineThickness", Slider(sHex, {
		title = "HexLineThickness", min = 1, max = 8, step = 1, value = Config.HexLineThickness,
		onChanged = SettingApply.HexLineThickness,
	}))
	SettingApply.HexTransparency = function(v)
		Config.HexTransparency = v
		updateHexagon()
	end
	bind("HexTransparency", "HexTransparency", Slider(sHex, {
		title = "HexTransparency", min = 0, max = 1, step = 0.01, value = Config.HexTransparency,
		onChanged = SettingApply.HexTransparency,
	}))
	SettingApply.HexBgTransparency = function(v)
		Config.HexBgTransparency = v
		updateHexagon()
	end
	bind("HexBgTransparency", "HexBgTransparency", Slider(sHex, {
		title = "HexBgTransparency", min = 0, max = 1, step = 0.01, value = Config.HexBgTransparency,
		onChanged = SettingApply.HexBgTransparency,
	}))
	local sActions = Section(SettingsPage, "Behavior")
	sActions.LayoutOrder = 10
	buttonRow(sActions,
		{title = "SaveSettings", primary = true, sound = "Success", onClick = function()
			saveConfig()
			toastSuccess(L("SaveSettings"), L("ToastSettingsSaved"))
		end},
		{title = "ResetSettings", sound = "Error", onClick = function()
			local lang = Config.Language
			for k, v in next, DefaultConfig do
				Config[k] = deepCopy(v)
			end
			Config.Language = lang
			if type(Config.DeathCustomSound) ~= "string" then Config.DeathCustomSound = "" end
			if type(Config.BackgroundCustomImage) ~= "string" then Config.BackgroundCustomImage = "" end
			syncSettings()
			if G.DeathInput then G.DeathInput.Text = "" end
			if G.BgInput then G.BgInput.Text = "" end
			refreshTheme()
			applyBackgroundImage()
			applyEnvironment()
			applyGrading()
			applyUiBlur(Config.BlurEnabled)
			saveConfig()
			playSound("Success", 1.05, 0.5)
			toastWarn(L("ResetSettings"), L("ToastSettingsReset"))
		end}
	)
	local searchLayer = mk("Frame", {
		Name = "SearchResults",
		Size = UDim2.new(0, 250, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(16, 17, 24),
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 480,
	}, Window)
	corner(searchLayer, 10)
	local searchLayerStroke = stroke(searchLayer, accentColor(), 1.2, 0.35)
	padding(searchLayer, 6, 6, 6, 6)
	listLayout(searchLayer, 2)
	function positionSearchLayer()
		local scale = Config.UIScale or 1
		local base = Window.AbsolutePosition
		local sp = searchBox.AbsolutePosition
		local ss = searchBox.AbsoluteSize
		searchLayer.Position = UDim2.new(0, (sp.X - base.X) / scale,
			0, (sp.Y - base.Y) / scale + ss.Y / scale + 6)
	end
	function hideSearch()
		searchLayer.Visible = false
		G.SearchFirst = nil
	end
	function searchMatches(query)
		query = tostring(query or ""):lower()
		if query == "" then return {} end
		local out = {}
		local seen = {}
		for _, entry in ipairs(Registry) do
			local row = Locale[entry.key]
			local hay
			if row then
				hay = tostring(row[1]) .. "|" .. tostring(row[2]) .. "|" .. tostring(row[3])
			else
				hay = tostring(entry.key)
			end
			hay = hay .. "|" .. tostring(entry.page) .. "|" .. L(entry.page)
			local pos = hay:lower():find(query, 1, true)
			if pos then
				local tag = tostring(entry.key) .. "|" .. tostring(entry.page)
				if not seen[tag] then
					seen[tag] = true
					table.insert(out, {entry = entry, score = pos})
				end
			end
		end
		table.sort(out, function(a, b)
			if a.score == b.score then return tostring(a.entry.key) < tostring(b.entry.key) end
			return a.score < b.score
		end)
		while #out > 8 do table.remove(out) end
		return out
	end
	function renderSearch()
		for _, child in next, searchLayer:GetChildren() do
			if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
		end
		local query = searchInput.Text or ""
		if query:gsub("%s", "") == "" then
			hideSearch()
			return
		end
		positionSearchLayer()
		local results = searchMatches(query)
		if #results == 0 then
			local empty = mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				Text = L("NoResults"),
				TextColor3 = Theme.Dim,
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 481,
			}, searchLayer)
			searchLayer.Visible = true
			G.SearchFirst = nil
			return
		end
		local function pick(entry)
			showPage(entry.page)
			if entry.card then flashCard(entry.card) end
			playSound("TabSwitch", 1.15, 0.45)
			searchInput.Text = ""
			hideSearch()
		end
		for i, item in ipairs(results) do
			local entry = item.entry
			local row = mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = accentColor(),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
				ZIndex = 481,
			}, searchLayer)
			corner(row, 7)
			mk("TextLabel", {
				Size = UDim2.new(1, -86, 1, 0),
				Position = UDim2.new(0, 9, 0, 0),
				BackgroundTransparency = 1,
				Text = L(entry.key),
				TextColor3 = Theme.Text,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 482,
			}, row)
			mk("TextLabel", {
				Size = UDim2.new(0, 70, 1, 0),
				Position = UDim2.new(1, -76, 0, 0),
				BackgroundTransparency = 1,
				Text = L(entry.page),
				TextColor3 = accentColor(),
				Font = Enum.Font.GothamMedium,
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 482,
			}, row)
			Fill_ON(row.MouseEnter):Connect(function()
				tw(row, 0.12, {BackgroundTransparency = 0.82})
			end)
			Fill_ON(row.MouseLeave):Connect(function()
				tw(row, 0.12, {BackgroundTransparency = 1})
			end)
			Fill_ON(row.MouseButton1Click):Connect(function()
				pick(entry)
			end)
			if i == 1 then
				G.SearchFirst = function() pick(entry) end
			end
		end
		searchLayer.Visible = true
	end
	function openSearch()
		setMenuVisible(true)
		positionSearchLayer()
		searchInput:CaptureFocus()
		renderSearch()
		task.delay(0.3, function()
			if searchLayer.Visible then positionSearchLayer() end
		end)
	end
	Fill_ON(searchInput:GetPropertyChangedSignal("Text")):Connect(function()
		renderSearch()
	end)
	Fill_ON(searchInput.Focused):Connect(function()
		positionSearchLayer()
		renderSearch()
	end)
	Fill_ON(searchInput.FocusLost):Connect(function(enter)
		if enter and G.SearchFirst then
			G.SearchFirst()
			return
		end
		task.delay(0.4, function()
			if not searchInput:IsFocused() then hideSearch() end
		end)
	end)
	onLanguage(function()
		searchInput.PlaceholderText = L("Search")
		if ActivePage then
			pageTitle.Text = L(ActivePage)
			local desc = PageDescriptions[ActivePage]
			pageSub.Text = desc and L(desc[1]) or ""
		end
		if searchLayer.Visible then renderSearch() end
	end)
	local orbPos = Config.MiniMenuPos or {90, 90}
	local orb = mk("TextButton", {
		Name = "MiniOrb",
		Size = UDim2.new(0, 54, 0, 54),
		Position = UDim2.new(0, tonumber(orbPos[1]) or 90, 0, tonumber(orbPos[2]) or 90),
		BackgroundColor3 = accentColor(),
		Text = "F",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBlack,
		TextSize = 16,
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 120,
	}, G.ScreenGui)
	corner(orb, 27)
	local orbStroke = stroke(orb, Color3.fromRGB(255, 255, 255), 1.4, 0.55)
	local orbGradient = mk("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accentColor()),
			ColorSequenceKeypoint.new(1, accentDark(0.55)),
		}),
	}, orb)
	G.Orb = orb
	G.MenuVisible = false
	function updateMouseFreedom()
		if not G.MenuVisible then return end
		if G.SavedMouseBehavior == nil then
			G.SavedMouseBehavior = UserInputService.MouseBehavior
			G.SavedMouseIcon = UserInputService.MouseIconEnabled
			G.SavedMouseSensitivity = UserInputService.MouseDeltaSensitivity
		end
		if not G.MouseFreedomChecked then
			G.MouseFreedomChecked = true
			local okMouse = pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				UserInputService.MouseIconEnabled = true
			end)
			print("[FILL] cursor unlock: " .. (okMouse and "ok" or "blocked by executor"))
		end
		pcall(function()
			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end)
		pcall(function()
			if not UserInputService.MouseIconEnabled then
				UserInputService.MouseIconEnabled = true
			end
		end)
		pcall(function()
			if UserInputService.MouseDeltaSensitivity ~= 0 then
				UserInputService.MouseDeltaSensitivity = 0
			end
		end)
	end
	function restoreMouseFreedom()
		pcall(function()
			if G.SavedMouseBehavior ~= nil then
				UserInputService.MouseBehavior = G.SavedMouseBehavior
				G.SavedMouseBehavior = nil
			end
			if G.SavedMouseIcon ~= nil then
				UserInputService.MouseIconEnabled = G.SavedMouseIcon
				G.SavedMouseIcon = nil
			end
			if G.SavedMouseSensitivity ~= nil then
				UserInputService.MouseDeltaSensitivity = G.SavedMouseSensitivity
				G.SavedMouseSensitivity = nil
			end
		end)
	end
	function setMenuVisible(v)
		G.MenuVisible = v and true or false
		if v then
			Window.Visible = true
			orb.Visible = false
			pcall(updateMouseFreedom)
			windowScale.Scale = (Config.UIScale or 1) * 0.94
			tw(windowScale, 0.28, {Scale = Config.UIScale or 1}, Enum.EasingStyle.Back)
			tw(Window, 0.2, {BackgroundColor3 = bgColor()})
			playSound("Open", 1.15, 0.5)
		else
			if G.activePopup then G.activePopup() end
			closeScreenshotPreview()
			hideSearch()
			saveConfig()
			orb.Position = UDim2.new(0, tonumber(Config.MiniMenuPos[1]) or 90, 0, tonumber(Config.MiniMenuPos[2]) or 90)
			orb.Visible = true
			Window.Visible = false
			restoreMouseFreedom()
			playSound("Close", 1, 0.45)
		end
	end
	function toggleMenu()
		if Window.Visible then
			setMenuVisible(false)
		else
			setMenuVisible(true)
			playSound("MenuAppear", 1.1, 0.5)
		end
	end
	function freeMouseTick()
		if G.MenuVisible then pcall(updateMouseFreedom) end
	end
	pcall(function()
		RunService:BindToRenderStep("Fill_FreeMouse", Enum.RenderPriority.Camera.Value + 1, freeMouseTick)
	end)
	Fill_ON(RunService.RenderStepped):Connect(freeMouseTick)
	Fill_ON(RunService.Heartbeat):Connect(freeMouseTick)
	Fill_ON(UserInputService.InputChanged):Connect(freeMouseTick)
	local orbDragging = false
	local orbMoved = 0
	local orbStart = nil
	Fill_ON(orb.InputBegan):Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			orbDragging = true
			orbMoved = 0
			orbStart = {
				x = input.Position.X,
				y = input.Position.Y,
				px = orb.Position.X.Offset,
				py = orb.Position.Y.Offset,
			}
		end
	end)
	Fill_ON(UserInputService.InputChanged):Connect(function(input)
		if not orbDragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local dx = input.Position.X - orbStart.x
		local dy = input.Position.Y - orbStart.y
		orbMoved = math.max(orbMoved, math.sqrt(dx * dx + dy * dy))
		orb.Position = UDim2.new(0, orbStart.px + dx, 0, orbStart.py + dy)
	end)
	Fill_ON(UserInputService.InputEnded):Connect(function(input)
		if not orbDragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then return end
		orbDragging = false
		Config.MiniMenuPos = {math.floor(orb.Position.X.Offset), math.floor(orb.Position.Y.Offset)}
		if orbMoved < 8 then
			setMenuVisible(true)
		else
			saveConfig()
		end
	end)
	Fill_ON(orb.MouseEnter):Connect(function()
		tw(orb, 0.14, {Size = UDim2.new(0, 60, 0, 60)})
		orbStroke.Transparency = 0.15
	end)
	Fill_ON(orb.MouseLeave):Connect(function()
		tw(orb, 0.14, {Size = UDim2.new(0, 54, 0, 54)})
		orbStroke.Transparency = 0.55
	end)
	onAccent(function(c)
		orb.BackgroundColor3 = c
		orbStroke.Color = c
		orbGradient.Color = ColorSequence.new(c, accentDark(0.55))
		searchLayerStroke.Color = c
	end)
	Fill_ON(CloseBtn.MouseButton1Click):Connect(function()
		setMenuVisible(false)
		toastInfo("FILL", L("PressF1"))
	end)
	Fill_ON(MinBtn.MouseButton1Click):Connect(function()
		setMenuVisible(false)
		toastInfo("FILL", L("PressF1"))
	end)
	-- ===== Stealth mode (bindable panic key) =====
	function toggleStealth()
		G.StealthActive = not G.StealthActive
		if G.StealthActive then
			pcall(function() applyCinemaBars(false) end)
			pcall(function() applyAgentHUD(false) end)
			pcall(function() applyNameTag(false) end)
			Window.Visible = false
			orb.Visible = false
			restoreMouseFreedom()
		else
			orb.Visible = true
			if Config.CinemaBars then pcall(function() applyCinemaBars(true) end) end
			if Config.AgentHUD then pcall(function() applyAgentHUD(true) end) end
			if Config.NameTag then pcall(function() applyNameTag(true) end) end
			playSound("Success", 1, 0.4)
			toastInfo(L("Stealth"), L("StealthOff"))
		end
	end
	Fill_ON(UserInputService.InputBegan):Connect(function(input, processed)
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if G.StealthKeyCapture then
				G.StealthKeyCapture = nil
				if input.KeyCode ~= Enum.KeyCode.Unknown then
					Config.StealthKey = input.KeyCode.Name
					pcall(saveConfig)
					if G.RefreshStealthKey then pcall(G.RefreshStealthKey) end
					toastSuccess(L("Stealth"), input.KeyCode.Name)
				end
				return
			end
			if G.FeatureBindCapture then
				local id = G.FeatureBindCapture
				G.FeatureBindCapture = nil
				if input.KeyCode ~= Enum.KeyCode.Unknown then
					G.FeatureBinds[id] = input.KeyCode.Name
					Config.FeatureBinds = G.FeatureBinds
					pcall(saveConfig)
					toastSuccess(L("Keybind"), input.KeyCode.Name)
				end
				return
			end
			for id, boundName in next, G.FeatureBinds do
				if boundName == input.KeyCode.Name then
					if Setters[id] then
						Setters[id](not (States[id] == true))
					elseif G.FeatureActions[id] then
						pcall(G.FeatureActions[id])
					end
				end
			end
		end
		local skey = Config.StealthKey
		if skey and skey ~= "None" and skey ~= "" and input.KeyCode.Name == skey then
			toggleStealth()
		elseif input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.F1 then
			toggleMenu()
		elseif input.KeyCode == Enum.KeyCode.F
			and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			openSearch()
		elseif input.KeyCode == Enum.KeyCode.Escape and searchLayer.Visible then
			searchInput:ReleaseFocus()
			hideSearch()
		end
	end)
	local dragActive = false
	local dragStart = nil
	local dragOrigin = nil
	local dragArea = mk("TextButton", {
		Name = "DragArea",
		Size = UDim2.new(1, -300, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 11,
	}, Header)
	Fill_ON(dragArea.InputBegan):Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragActive = true
			dragStart = {x = input.Position.X, y = input.Position.Y}
			dragOrigin = {x = Window.Position.X.Offset, y = Window.Position.Y.Offset}
		end
	end)
	Fill_ON(UserInputService.InputChanged):Connect(function(input)
		if not dragActive then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local scale = Config.UIScale or 1
		local dx = (input.Position.X - dragStart.x) / scale
		local dy = (input.Position.Y - dragStart.y) / scale
		local viewport = getCamera().ViewportSize
		local nx = math.clamp(dragOrigin.x + dx, -viewport.X / 2 + 30, viewport.X / 2 - WIN_W * scale - 30)
		local ny = math.clamp(dragOrigin.y + dy, -viewport.Y / 2 + 30, viewport.Y / 2 - WIN_H * scale - 30)
		Window.Position = UDim2.new(0.5, nx, 0.5, ny)
	end)
	Fill_ON(UserInputService.InputEnded):Connect(function(input)
		if not dragActive then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragActive = false
		end
	end)

	-- Shooter mode (direct)
	pcall(function() showPage("Combat") end)
	if not G.ScreenGui.Parent then
		pcall(function() G.ScreenGui.Parent = PlayerGui end)
	end
	if not G.ScreenGui.Parent then
		pcall(function() G.ScreenGui.Parent = game:GetService("CoreGui") end)
	end
	G.ScreenGui.Enabled = true
	G.ScreenGui.DisplayOrder = 999
	G.Window.Visible = true
	G.MenuVisible = true
	pcall(updateMouseFreedom)
	pcall(function()
		windowScale.Scale = 0.92
		tw(windowScale, 0.35, {Scale = Config.UIScale}, Enum.EasingStyle.Back)
	end)
	print("[FILL] boot 5/6 ui ready (shooter mode)")
	G.bootStep("boot 5/6 ready")
	pcall(function()
		task.spawn(function()
			while task.wait(math.max(10, tonumber(Config.AutoSaveInterval) or 30)) do
				if not slAlive() then break end
				if Config.AutoSave then
					pcall(saveConfig)
				end
			end
		end)
	end)
	pcall(function()
		Fill_ON(LocalPlayer.CharacterAdded):Connect(function()
			task.wait(1)
			if Config.BackgroundColor then pcall(refreshTheme) end
		end)
	end)
	print("[FILL] v1.0 loaded — Right Shift / F1 toggles the menu")
	print("[FILL] boot 6/6 done")
	G.bootStep("boot 6/6 OK")
	pcall(function()
		task.delay(4, function()
			if G.BootLabel then
				G.BootLabel:Destroy()
				G.BootLabel = nil
			end
		end)
	end)
	return {
		Config = Config,
		Pages = Pages,
		espData = espData,
		SettingControls = SettingControls,
		SettingApply = SettingApply,
	}
end -- __slMain
local __slOk, __slResult = xpcall(__slMain, function(e)
	local tb = ""
	if type(debug) == "table" and type(debug.traceback) == "function" then
		local ok, t = pcall(debug.traceback)
		if ok then tb = "\n" .. tostring(t) end
	end
	return tostring(e) .. tb
end)
if not __slOk then
	print("[FILL] FATAL ERROR:")
	print(tostring(__slResult))
	pcall(function()
		if G and G.bootStep then G.bootStep("ERROR — дивись вікно з текстом") end
		if G and G.ScreenGui then G.ScreenGui.Enabled = true end
		if G and G.Window then G.Window.Visible = true end
		G.MenuVisible = true
	end)
	if type(warn) == "function" then
		pcall(warn, "[FILL] FATAL: " .. tostring(__slResult))
	end
	pcall(function()
		local plr = game:GetService("Players").LocalPlayer
		local pg = plr and plr:FindFirstChild("PlayerGui")
		if not pg then return end
		local gui = Instance.new("ScreenGui")
		gui.Name = "Fill_Error"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 2147483647
		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(0, 420, 0, 260)
		frame.Position = UDim2.new(0.5, -210, 0.5, -130)
		frame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
		frame.BorderSizePixel = 0
		frame.Parent = gui
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = frame
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -24, 0, 30)
		title.Position = UDim2.new(0, 12, 0, 10)
		title.BackgroundTransparency = 1
		title.Text = "FILL — помилка запуску"
		title.TextColor3 = Color3.fromRGB(255, 90, 90)
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Font = Enum.Font.GothamBold
		title.TextSize = 15
		title.Parent = frame
		local body = Instance.new("TextBox")
		body.Size = UDim2.new(1, -24, 1, -56)
		body.Position = UDim2.new(0, 12, 0, 44)
		body.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
		body.BorderSizePixel = 0
		body.TextColor3 = Color3.fromRGB(235, 235, 245)
		body.TextSize = 12
		body.Font = Enum.Font.Code
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextWrapped = true
		body.ClearTextOnFocus = false
		body.Multiline = true
		body.Text = "Надішліть цей текст розробнику:\n\n" .. tostring(__slResult)
		body.Parent = frame
		gui.Parent = pg
	end)
end