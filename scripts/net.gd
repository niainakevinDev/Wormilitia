extends Node
## Réseau local : ENet (jeu) + diffusion UDP (découverte des parties sur le Wi-Fi).

signal players_changed
signal connected_ok
signal connect_failed
signal server_lost
signal begin(settings: Dictionary)
signal go
signal peer_left(id: int)
signal games_changed

const PORT := 45677
const DISC_PORT := 45678
const MAGIC := "WORMILITIA1"
const SAVE_PATH := "user://wormilitia.cfg"

var online := false
var is_host := false
var in_match := false
var my_name := "Ver"
var my_skin := 0
var players := {}          # peer_id -> {name, skin}
var ready_set := {}
var found := {}            # ip -> {name, port, n, t}
var _tx: PacketPeerUDP = null
var _rx: PacketPeerUDP = null
var _bc_on := false
var _bc_t := 0.0
var _targets: Array = []


func _ready() -> void:
	load_save()
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_failed)
	multiplayer.server_disconnected.connect(_on_server_lost)


func load_save() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK:
		my_name = str(cf.get_value("p", "name", "Ver"))
		my_skin = int(cf.get_value("p", "skin", 0))
	else:
		my_name = "Ver%d" % (randi() % 100)
		my_skin = randi() % Defs.SKINS.size()


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("p", "name", my_name)
	cf.set_value("p", "skin", my_skin)
	cf.save(SAVE_PATH)


func my_id() -> int:
	if online:
		return multiplayer.get_unique_id()
	return 1


func local_ips() -> Array:
	var out: Array = []
	for a in IP.get_local_addresses():
		var s := str(a)
		if s.count(".") == 3 and not s.contains(":") and not s.begins_with("127.") and not s.begins_with("169.254"):
			out.append(s)
	return out


# ---------------------------------------------------------------- hôte / client
func host() -> int:
	leave()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT, 8)
	if err != OK:
		return err
	multiplayer.multiplayer_peer = peer
	online = true
	is_host = true
	in_match = false
	players = {1: {"name": my_name, "skin": my_skin}}
	start_broadcast()
	return OK


func join(ip: String) -> int:
	stop_listen()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, PORT)
	if err != OK:
		return err
	multiplayer.multiplayer_peer = peer
	online = true
	is_host = false
	in_match = false
	return OK


func leave() -> void:
	stop_broadcast()
	stop_listen()
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	online = false
	is_host = false
	in_match = false
	players = {}
	ready_set = {}


func _on_connected() -> void:
	rpc_id(1, "srv_register", my_name, my_skin)
	connected_ok.emit()


func _on_failed() -> void:
	leave()
	connect_failed.emit()


func _on_server_lost() -> void:
	leave()
	server_lost.emit()


func _on_peer_disconnected(id: int) -> void:
	if not is_host:
		return
	players.erase(id)
	ready_set.erase(id)
	rpc("cl_players", players)
	players_changed.emit()
	peer_left.emit(id)
	if in_match:
		_check_ready()


@rpc("any_peer", "call_remote", "reliable")
func srv_register(nm: String, skin: int) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if in_match or players.size() >= 8:
		rpc_id(id, "cl_refuse")
		return
	players[id] = {"name": nm, "skin": skin}
	rpc("cl_players", players)
	players_changed.emit()


@rpc("authority", "call_remote", "reliable")
func cl_players(t: Dictionary) -> void:
	players = t
	players_changed.emit()


@rpc("authority", "call_remote", "reliable")
func cl_refuse() -> void:
	leave()
	connect_failed.emit()


# ---------------------------------------------------------------- démarrage de partie
func start_match(settings: Dictionary) -> void:
	in_match = true
	ready_set = {}
	rpc("cl_begin", settings)
	begin.emit(settings)


@rpc("authority", "call_remote", "reliable")
func cl_begin(settings: Dictionary) -> void:
	in_match = true
	begin.emit(settings)


func report_ready() -> void:
	if is_host:
		ready_set[1] = true
		_check_ready()
	else:
		rpc_id(1, "srv_ready")


@rpc("any_peer", "call_remote", "reliable")
func srv_ready() -> void:
	if not multiplayer.is_server():
		return
	ready_set[multiplayer.get_remote_sender_id()] = true
	_check_ready()


func _check_ready() -> void:
	for id in players:
		if not ready_set.has(id):
			return
	ready_set = {}
	rpc("cl_go")
	go.emit()


@rpc("authority", "call_remote", "reliable")
func cl_go() -> void:
	go.emit()


# ---------------------------------------------------------------- découverte LAN
func start_broadcast() -> void:
	_tx = PacketPeerUDP.new()
	_tx.set_broadcast_enabled(true)
	_targets = ["255.255.255.255"]
	for a in local_ips():
		var pr: PackedStringArray = str(a).split(".")
		var t := "%s.%s.%s.255" % [pr[0], pr[1], pr[2]]
		if not _targets.has(t):
			_targets.append(t)
	_bc_on = true
	_bc_t = 0.0


func stop_broadcast() -> void:
	_bc_on = false
	if _tx != null:
		_tx.close()
		_tx = null


func start_listen() -> void:
	stop_listen()
	found = {}
	_rx = PacketPeerUDP.new()
	_rx.set_broadcast_enabled(true)
	var err := _rx.bind(DISC_PORT)
	if err != OK:
		_rx = null


func stop_listen() -> void:
	if _rx != null:
		_rx.close()
		_rx = null


func _process(delta: float) -> void:
	if _bc_on and _tx != null:
		_bc_t -= delta
		if _bc_t <= 0.0:
			_bc_t = 1.0
			var msg := ("%s|%s|%d|%d" % [MAGIC, my_name, PORT, players.size()]).to_utf8_buffer()
			for ip in _targets:
				_tx.set_dest_address(str(ip), DISC_PORT)
				_tx.put_packet(msg)
	if _rx != null:
		var changed := false
		while _rx.get_available_packet_count() > 0:
			var txt := _rx.get_packet().get_string_from_utf8()
			var ip2 := _rx.get_packet_ip()
			var parts := txt.split("|")
			if parts.size() >= 4 and parts[0] == MAGIC:
				found[ip2] = {"name": parts[1], "port": int(parts[2]), "n": int(parts[3]), "t": Time.get_ticks_msec()}
				changed = true
		var now := Time.get_ticks_msec()
		for k in found.keys():
			if now - int(found[k]["t"]) > 4500:
				found.erase(k)
				changed = true
		if changed:
			games_changed.emit()
