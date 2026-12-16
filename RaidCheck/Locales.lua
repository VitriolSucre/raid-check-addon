local _, ns = ...

-- English is the default; every other client language overrides what it translates.
local L = {
	EXPORT_RAID = "Export raid",
	COPY_NAME = "Copy name",
	COPY_HINT = "Press Ctrl+C to copy, then Escape to close.",
	COPY_TITLE = "Raid Check",
	EXPORT_HINT = "Press Ctrl+C to copy, then paste into Check PUG on raid-check.com.",
	NOT_IN_GROUP = "You are not in a group.",
	EXPORTED = "%d players exported.",
	SKIPPED = "%d players could not be read (out of range or hidden) and were left out.",
}

local T = {
	frFR = {
		EXPORT_RAID = "Exporter le raid",
		COPY_NAME = "Copier le nom",
		COPY_HINT = "Ctrl+C pour copier, puis Échap pour fermer.",
		EXPORT_HINT = "Ctrl+C pour copier, puis colle dans Check PUG sur raid-check.com.",
		NOT_IN_GROUP = "Tu n'es pas dans un groupe.",
		EXPORTED = "%d joueurs exportés.",
		SKIPPED = "%d joueurs illisibles (hors de portée ou masqués) ont été ignorés.",
	},
	deDE = {
		EXPORT_RAID = "Schlachtzug exportieren",
		COPY_NAME = "Namen kopieren",
		COPY_HINT = "Strg+C zum Kopieren, dann Esc zum Schließen.",
		EXPORT_HINT = "Strg+C zum Kopieren, dann in Check PUG auf raid-check.com einfügen.",
		NOT_IN_GROUP = "Du bist in keiner Gruppe.",
		EXPORTED = "%d Spieler exportiert.",
		SKIPPED = "%d Spieler konnten nicht gelesen werden und wurden ausgelassen.",
	},
	esES = {
		EXPORT_RAID = "Exportar banda",
		COPY_NAME = "Copiar nombre",
		COPY_HINT = "Pulsa Ctrl+C para copiar y Escape para cerrar.",
		EXPORT_HINT = "Pulsa Ctrl+C para copiar y pégalo en Check PUG en raid-check.com.",
		NOT_IN_GROUP = "No estás en un grupo.",
		EXPORTED = "%d jugadores exportados.",
		SKIPPED = "%d jugadores no se pudieron leer y se omitieron.",
	},
	itIT = {
		EXPORT_RAID = "Esporta incursione",
		COPY_NAME = "Copia nome",
		COPY_HINT = "Premi Ctrl+C per copiare, poi Esc per chiudere.",
		EXPORT_HINT = "Premi Ctrl+C per copiare, poi incolla in Check PUG su raid-check.com.",
		NOT_IN_GROUP = "Non sei in un gruppo.",
		EXPORTED = "%d giocatori esportati.",
		SKIPPED = "%d giocatori non leggibili sono stati esclusi.",
	},
	ptBR = {
		EXPORT_RAID = "Exportar raide",
		COPY_NAME = "Copiar nome",
		COPY_HINT = "Pressione Ctrl+C para copiar e Esc para fechar.",
		EXPORT_HINT = "Pressione Ctrl+C para copiar e cole no Check PUG em raid-check.com.",
		NOT_IN_GROUP = "Você não está em um grupo.",
		EXPORTED = "%d jogadores exportados.",
		SKIPPED = "%d jogadores não puderam ser lidos e foram ignorados.",
	},
	ruRU = {
		EXPORT_RAID = "Экспорт рейда",
		COPY_NAME = "Копировать имя",
		COPY_HINT = "Нажмите Ctrl+C, чтобы скопировать, затем Esc, чтобы закрыть.",
		EXPORT_HINT = "Нажмите Ctrl+C и вставьте в Check PUG на raid-check.com.",
		NOT_IN_GROUP = "Вы не в группе.",
		EXPORTED = "Экспортировано игроков: %d.",
		SKIPPED = "Не удалось прочитать игроков: %d, они пропущены.",
	},
	koKR = {
		EXPORT_RAID = "공격대 내보내기",
		COPY_NAME = "이름 복사",
		COPY_HINT = "Ctrl+C로 복사한 뒤 Esc로 닫으세요.",
		EXPORT_HINT = "Ctrl+C로 복사한 뒤 raid-check.com의 Check PUG에 붙여넣으세요.",
		NOT_IN_GROUP = "파티에 속해 있지 않습니다.",
		EXPORTED = "플레이어 %d명을 내보냈습니다.",
		SKIPPED = "플레이어 %d명을 읽을 수 없어 제외했습니다.",
	},
	zhCN = {
		EXPORT_RAID = "导出团队",
		COPY_NAME = "复制名字",
		COPY_HINT = "按 Ctrl+C 复制，然后按 Esc 关闭。",
		EXPORT_HINT = "按 Ctrl+C 复制，然后粘贴到 raid-check.com 的 Check PUG。",
		NOT_IN_GROUP = "你不在队伍中。",
		EXPORTED = "已导出 %d 名玩家。",
		SKIPPED = "%d 名玩家无法读取，已跳过。",
	},
	zhTW = {
		EXPORT_RAID = "匯出團隊",
		COPY_NAME = "複製名字",
		COPY_HINT = "按 Ctrl+C 複製，然後按 Esc 關閉。",
		EXPORT_HINT = "按 Ctrl+C 複製，然後貼到 raid-check.com 的 Check PUG。",
		NOT_IN_GROUP = "你不在隊伍中。",
		EXPORTED = "已匯出 %d 名玩家。",
		SKIPPED = "%d 名玩家無法讀取，已略過。",
	},
}
T.esMX = T.esES

for k, v in pairs(T[GetLocale()] or {}) do L[k] = v end
ns.L = L
