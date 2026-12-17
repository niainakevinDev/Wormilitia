extends Control
## Menus : accueil, personnalisation, héberger / rejoindre (Wi-Fi), entraînement.

var screen: Control = null
var game: Game = null
var bg: MenuBG
var cfg := {"map": 0, "frags": 1, "time": 1, "bots": 2, "mode": 0, "diff": 1}
var music_btn: Button = null
var members_label: Label = null
var found_box: VBoxContainer = null
var status_label: Label = null
var preview: SkinPreview = null
var skin_label: Label = null
var ip_edit: LineEdit = null
var notice := ""


func _ready() -> void:
	theme = UI.make_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_tree().set_quit_on_go_back(false)
	bg = MenuBG.new()
	add_child(bg)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	Net.players_changed.connect(_refresh_members)
	Net.games_changed.connect(_refresh_games)
	Net.connected_ok.connect(screen_wait)
	Net.connect_failed.connect(_on_connect_failed)
	Net.server_lost.connect(_on_server_lost)
	Net.begin.connect(_on_begin)
	Net.peer_left.connect(_on_peer_left)
	screen_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if game != null:
			game.toggle_pause()
		elif screen != null:
			screen_menu()


func new_screen(left: bool = false) -> VBoxContainer:
	if screen != null:
		screen.queue_free()
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	if left:
		var mc := MarginContainer.new()
		mc.add_theme_constant_override("margin_left", 90)
		add_child(mc)
		mc.set_anchors_preset(Control.PRESET_FULL_RECT)
		mc.add_child(v)
		screen = mc
	else:
		var cc := CenterContainer.new()
		add_child(cc)
		cc.set_anchors_preset(Control.PRESET_FULL_RECT)
		cc.add_child(v)
		screen = cc
	bg.visible = true
	members_label = null
	found_box = null
	status_label = null
	return v


# ------------------------------------------------------------------ écrans
func screen_menu() -> void:
	Net.leave()
	Sfx.play_music("menu")
	var v := new_screen(true)
	var tl := UI.label(v, "WORMILITIA", 84, Color.WHITE)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	UI.rule(v, 420)
	var sl := UI.label(v, "COMBAT EN LIGNE LOCAL  ·  WI-FI / HOTSPOT", 18, UI.MUTED)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 14)
	v.add_child(sp)
	if notice != "":
		var nl := UI.label(v, notice, 22, Color("#e06a50"))
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		notice = ""
	UI.button(v, "Héberger une partie", func(): screen_lobby(false))
	UI.button(v, "Rejoindre une partie", screen_join)
	UI.button(v, "Entraînement (bots)", func(): screen_lobby(true))
	UI.button(v, "Personnaliser", screen_custom)
	music_btn = UI.button(v, "Musique : " + ("OUI" if Sfx.music_on else "NON"), _toggle_music)
	UI.button(v, "Quitter", func(): get_tree().quit())


func screen_custom() -> void:
	var v := new_screen()
	UI.label(v, "Personnalisation", 52, UI.ACCENT)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 30)
	v.add_child(row)
	UI.button(row, "<", func(): change_skin(-1), 90, 90)
	preview = SkinPreview.new()
	preview.custom_minimum_size = Vector2(300, 290)
	preview.skin = Net.my_skin
	row.add_child(preview)
	UI.button(row, ">", func(): change_skin(1), 90, 90)
	skin_label = UI.label(v, "", 32)
	change_skin(0)
	var ed := LineEdit.new()
	ed.text = Net.my_name
	ed.max_length = 14
	ed.alignment = HORIZONTAL_ALIGNMENT_CENTER
	ed.custom_minimum_size = Vector2(420, 60)
	ed.text_changed.connect(func(tx: String): Net.my_name = tx if tx != "" else "Ver")
	v.add_child(ed)
	UI.button(v, "OK", _custom_ok)


func _toggle_music() -> void:
	Sfx.set_music(not Sfx.music_on)
	if music_btn != null:
		music_btn.text = ("Musique : " + ("OUI" if Sfx.music_on else "NON")).to_upper()


func _custom_ok() -> void:
	Net.save()
	screen_menu()


func change_skin(d: int) -> void:
	var n := Defs.SKINS.size()
	Net.my_skin = (Net.my_skin + d + n) % n
	if preview != null:
		preview.skin = Net.my_skin
	if skin_label != null:
		skin_label.text = "%s  (%d/%d)" % [Defs.SKINS[Net.my_skin]["n"], Net.my_skin + 1, n]


func add_option(parent: Control, text: String, items: Array, sel: int, cb: Callable) -> void:
	UI.label(parent, text, 24)
	var ob := OptionButton.new()
	ob.custom_minimum_size = Vector2(250, 52)
	for it in items:
		ob.add_item(str(it))
	ob.select(sel)
	ob.item_selected.connect(cb)
	parent.add_child(ob)


func screen_lobby(solo: bool) -> void:
	if solo:
		Net.leave()
		Net.players = {1: {"name": Net.my_name, "skin": Net.my_skin}}
	else:
		var err := Net.host()
		if err != OK:
			notice = "Impossible d'héberger (port occupé ?)"
			screen_menu()
			return
	var v := new_screen()
	UI.label(v, "Entraînement" if solo else "Héberger une partie", 52, UI.ACCENT)
	if not solo:
		var ips := Net.local_ips()
		UI.label(v, "Votre IP : " + (", ".join(ips) if ips.size() > 0 else "inconnue (activez le Wi-Fi / partage de connexion)"), 26)
		UI.label(v, "Les amis choisissent « Rejoindre une partie » sur le même réseau", 20)
		members_label = UI.label(v, "", 26)
		_refresh_members()
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 24)
	v.add_child(grid)
	add_option(grid, "Carte", Defs.MAPS, int(cfg["map"]), func(i): cfg["map"] = i)
	add_option(grid, "Mode", ["Match à mort", "Équipes", "Course aux armes"], int(cfg["mode"]), func(i): cfg["mode"] = i)
	add_option(grid, "Frags", ["10", "15", "25", "50"], int(cfg["frags"]), func(i): cfg["frags"] = i)
	add_option(grid, "Durée", ["3 min", "5 min", "10 min", "Illimitée"], int(cfg["time"]), func(i): cfg["time"] = i)
	add_option(grid, "Bots", ["0", "1", "2", "3", "4", "5", "6"], int(cfg["bots"]), func(i): cfg["bots"] = i)
	add_option(grid, "Niveau bots", ["Facile", "Normal", "Difficile"], int(cfg["diff"]), func(i): cfg["diff"] = i)
	UI.button(v, "Lancer la partie", start_match)
	UI.button(v, "Retour", screen_menu)


func screen_join() -> void:
	Net.leave()
	Net.start_listen()
	var v := new_screen()
	UI.label(v, "Rejoindre une partie", 52, UI.ACCENT)
	UI.label(v, "Parties détectées sur le réseau :", 24)
	found_box = VBoxContainer.new()
	found_box.custom_minimum_size = Vector2(520, 130)
	found_box.add_theme_constant_override("separation", 8)
	v.add_child(found_box)
	_refresh_games()
	UI.label(v, "ou saisissez l'IP de l'hôte :", 24)
	ip_edit = LineEdit.new()
	ip_edit.placeholder_text = "192.168.x.x"
	ip_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	ip_edit.custom_minimum_size = Vector2(420, 58)
	v.add_child(ip_edit)
	UI.button(v, "Connecter", func(): connect_to(ip_edit.text.strip_edges()))
	status_label = UI.label(v, "", 22, UI.ACCENT)
	UI.button(v, "Retour", screen_menu)


func connect_to(ip: String) -> void:
	if ip == "":
		return
	if Net.join(ip) != OK:
		if status_label != null:
			status_label.text = "Adresse invalide."
		return
	if status_label != null:
		status_label.text = "Connexion à %s…" % ip


func screen_wait() -> void:
	var v := new_screen()
	UI.label(v, "Connecté !", 52, Color("#7fe08a"))
	UI.label(v, "En attente du lancement par l'hôte…", 28)
	members_label = UI.label(v, "", 26)
	_refresh_members()
	UI.button(v, "Quitter", screen_menu)


func _refresh_members() -> void:
	if members_label == null or not is_instance_valid(members_label):
		return
	var names: Array = []
	for id in Net.players:
		names.append(str(Net.players[id]["name"]))
	members_label.text = "Joueurs (%d) : %s" % [names.size(), ", ".join(names)]


func _refresh_games() -> void:
	if found_box == null or not is_instance_valid(found_box):
		return
	for c in found_box.get_children():
		c.queue_free()
	if Net.found.is_empty():
		UI.label(found_box, "(recherche…)", 22, Color(1, 1, 1, 0.6))
	for ip in Net.found:
		var g: Dictionary = Net.found[ip]
		var ipc: String = str(ip)
		UI.button(found_box, "%s  —  %s  (%d joueur(s))" % [g["name"], ipc, g["n"]], func(): connect_to(ipc), 520, 56)


func _on_connect_failed() -> void:
	if status_label != null and is_instance_valid(status_label):
		status_label.text = "Connexion impossible (partie pleine / déjà lancée / IP erronée)."
	Net.start_listen()


func _on_server_lost() -> void:
	_close_game()
	notice = "Connexion avec l'hôte perdue."
	screen_menu()


func _on_peer_left(id: int) -> void:
	if game != null:
		game.on_peer_left(id)


# ------------------------------------------------------------------ partie
func start_match() -> void:
	var plist: Array = []
	for id in Net.players:
		plist.append({"pid": int(id), "peer": int(id), "name": str(Net.players[id]["name"]), "skin": int(Net.players[id]["skin"]), "bot": false})
	for i in int(cfg["bots"]):
		plist.append({"pid": 1000 + i, "peer": 1, "name": Defs.BOT_NAMES[i % Defs.BOT_NAMES.size()], "skin": randi() % Defs.SKINS.size(), "bot": true})
	var st := {"seed": randi(), "map": int(cfg["map"]), "frags": Defs.FRAGS[int(cfg["frags"])], "time": Defs.TIMES[int(cfg["time"])], "mode": int(cfg["mode"]), "diff": int(cfg["diff"]), "players": plist}
	if Net.online:
		Net.start_match(st)
	else:
		_on_begin(st)


func _on_begin(st: Dictionary) -> void:
	if game != null:
		return
	bg.visible = false
	if screen != null:
		screen.queue_free()
		screen = null
	game = Game.new()
	game.name = "Game"
	add_child(game)
	game.quit_requested.connect(_on_game_quit)
	game.setup(st)


func _close_game() -> void:
	if game != null:
		game.queue_free()
		game = null


func _on_game_quit() -> void:
	_close_game()
	screen_menu()
