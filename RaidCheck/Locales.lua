local _, ns = ...

-- English is the default; every other client language overrides what it translates.
local L = {
	EXPORT_RAID = "Export raid",
	COPY_TITLE = "Raid Check",
	EXPORT_HINT = "Press Ctrl+C to copy, then paste into Check PUG on raid-check.com.",
	NOT_IN_GROUP = "You are not in a group.",
	EXPORTED = "%d players exported.",
	SKIPPED = "%d players could not be read (out of range or hidden) and were left out.",
}

local T = {
	frFR = {
		EXPORT_RAID = "Exporter le raid",
		EXPORT_HINT = "Ctrl+C pour copier, puis colle dans Check PUG sur raid-check.com.",
		NOT_IN_GROUP = "Tu n'es pas dans un groupe.",
		EXPORTED = "%d joueurs exportés.",
		SKIPPED = "%d joueurs illisibles (hors de portée ou masqués) ont été ignorés.",
	},
	deDE = {
		EXPORT_RAID = "Schlachtzug exportieren",
		EXPORT_HINT = "Strg+C zum Kopieren, dann in Check PUG auf raid-check.com einfügen.",
		NOT_IN_GROUP = "Du bist in keiner Gruppe.",
		EXPORTED = "%d Spieler exportiert.",
		SKIPPED = "%d Spieler konnten nicht gelesen werden und wurden ausgelassen.",
	},
	esES = {
		EXPORT_RAID = "Exportar banda",
		EXPORT_HINT = "Pulsa Ctrl+C para copiar y pégalo en Check PUG en raid-check.com.",
		NOT_IN_GROUP = "No estás en un grupo.",
		EXPORTED = "%d jugadores exportados.",
		SKIPPED = "%d jugadores no se pudieron leer y se omitieron.",
	},
	itIT = {
		EXPORT_RAID = "Esporta incursione",
		EXPORT_HINT = "Premi Ctrl+C per copiare, poi incolla in Check PUG su raid-check.com.",
		NOT_IN_GROUP = "Non sei in un gruppo.",
		EXPORTED = "%d giocatori esportati.",
		SKIPPED = "%d giocatori non leggibili sono stati esclusi.",
	},
	ptBR = {
		EXPORT_RAID = "Exportar raide",
		EXPORT_HINT = "Pressione Ctrl+C para copiar e cole no Check PUG em raid-check.com.",
		NOT_IN_GROUP = "Você não está em um grupo.",
		EXPORTED = "%d jogadores exportados.",
		SKIPPED = "%d jogadores não puderam ser lidos e foram ignorados.",
	},
	ruRU = {
		EXPORT_RAID = "Экспорт рейда",
		EXPORT_HINT = "Нажмите Ctrl+C и вставьте в Check PUG на raid-check.com.",
		NOT_IN_GROUP = "Вы не в группе.",
		EXPORTED = "Экспортировано игроков: %d.",
		SKIPPED = "Не удалось прочитать игроков: %d, они пропущены.",
	},
	koKR = {
		EXPORT_RAID = "공격대 내보내기",
		EXPORT_HINT = "Ctrl+C로 복사한 뒤 raid-check.com의 Check PUG에 붙여넣으세요.",
		NOT_IN_GROUP = "파티에 속해 있지 않습니다.",
		EXPORTED = "플레이어 %d명을 내보냈습니다.",
		SKIPPED = "플레이어 %d명을 읽을 수 없어 제외했습니다.",
	},
	zhCN = {
		EXPORT_RAID = "导出团队",
		EXPORT_HINT = "按 Ctrl+C 复制，然后粘贴到 raid-check.com 的 Check PUG。",
		NOT_IN_GROUP = "你不在队伍中。",
		EXPORTED = "已导出 %d 名玩家。",
		SKIPPED = "%d 名玩家无法读取，已跳过。",
	},
	zhTW = {
		EXPORT_RAID = "匯出團隊",
		EXPORT_HINT = "按 Ctrl+C 複製，然後貼到 raid-check.com 的 Check PUG。",
		NOT_IN_GROUP = "你不在隊伍中。",
		EXPORTED = "已匯出 %d 名玩家。",
		SKIPPED = "%d 名玩家無法讀取，已略過。",
	},
}
T.esMX = T.esES

for k, v in pairs(T[GetLocale()] or {}) do L[k] = v end
ns.L = L
