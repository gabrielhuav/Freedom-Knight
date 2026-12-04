extends Node2D

const Story = preload("res://story_flow.gd")
const SIZE = Vector2(1080, 500)
const FIELD = Rect2(175, 110, 715, 325)
const EXIT = Vector2(846, 156)
const JOY = Vector2(92, 405)
const ATTACK = Vector2(922, 345)
const GUARD = Vector2(1002, 423)
const ACTION = Vector2(1002, 243)
const INK = Color("#38223a")
const GOLD = Color("#ffd47c")
const PAPER = Color("#f4dfb3")
const PURPLE = Color("#753e87")
const WHITE = Color("#fff6db")
const MENU_RECT = Rect2(15, 12, 64, 56)
const CONTINUE_RECT = Rect2(375, 380, 335, 112)
const FINISH_RECT = Rect2(377, 382, 326, 92)
const RETRY_RECT = Rect2(303, 390, 221, 57)
const NEXT_RECT = Rect2(555, 390, 221, 57)
const RESUME_RECT = Rect2(380, 210, 320, 55)
const RESTART_RECT = Rect2(380, 280, 320, 55)
const QUIT_RECT = Rect2(380, 350, 320, 55)
enum Phase { MENU, NARRATIVE, PLAY, RESULTS, LOST, END }
var phase = Phase.MENU
var stage_index = 0
var paused = false
var player = Vector2(285, 320)
var enemies: Array[Dictionary] = []
var defeated = 0
var hp = 5
var reached = false
var stars = 0
var attack_cd = 0.0
var attack_flash = 0.0
var hurt_cd = 0.0
var guard_energy = 1.0
var guard_active = false
var guard_pointer = -99
var attack_pointer = -99
var joy_pointer = -99
var joy_vector = Vector2.ZERO
var facing = 1
var moving = false
var clock = 0.0
var font: Font
var images: Dictionary = {}
var scenery: Array[Dictionary] = []
var grass: Array[Vector2] = []

func _ready() -> void:
    font = ThemeDB.fallback_font
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    for n in range(1, 5):
        load_art("narrative" + str(n), "Etapa%dDelModoHistoria_Parrafo.jpeg" % n)
    load_art("ending", "FinDeLasEtapas.jpeg")
    for name in ["hero_idle","hero_run","hero_attack","hero_guard","enemy_idle","enemy_run","enemy_attack","tree","bush","rock","tower","barracks","boss"]:
        load_art(name, "game/" + name + ".png")
    queue_redraw()

func load_art(key: String, file: String) -> void:
    var path = "res://assets/" + file
    if ResourceLoader.exists(path):
        images[key] = load(path)

func data() -> Dictionary:
    return Story.STAGES[stage_index]

func start_stage() -> void:
    player = Vector2(275, 325)
    enemies.clear()
    scenery.clear()
    grass.clear()
    defeated = 0
    reached = false
    stars = 0
    hp = 5
    attack_cd = 0.0
    attack_flash = 0.0
    hurt_cd = 0.0
    guard_energy = 1.0
    moving = false
    facing = 1
    paused = false
    clear_pointers()
    var positions = [Vector2(420, 240),Vector2(625, 180),Vector2(705, 330),Vector2(510, 365),Vector2(790, 245),Vector2(570, 265),Vector2(820, 365)]
    var count = [3,5,5,7][stage_index]
    for i in range(count):
        var boss = stage_index == 2 and i == count - 1
        var health = 6 if boss else (3 if stage_index == 3 and i >= 4 else 2)
        enemies.append({"p":positions[i], "hp":health,"max":health,"boss":boss,"cool":0.3 + float(i)*0.16,"flash":0.0,"face":-1})
    var rng = RandomNumberGenerator.new()
    rng.seed = 741 + stage_index * 17
    for i in range(230):
        grass.append(Vector2(rng.randf_range(6,1074),rng.randf_range(95,494)))
    for i in range(9):
        var x = 195.0 + float(i)*80.0
        scenery.append({"p":Vector2(x,103),"kind":"tree","size":Vector2(92,100)})
    for i in range(7):
        scenery.append({"p":Vector2(180.0+i*104.0,469),"kind":"tree" if stage_index > 0 else "bush","size":Vector2(83,80)})
    for i in range(5):
        scenery.append({"p":Vector2(rng.randf_range(200,870),rng.randf_range(135,410)),"kind":"rock","size":Vector2(24,21)})
    phase = Phase.PLAY

func clear_pointers() -> void:
    joy_pointer = -99
    attack_pointer = -99
    guard_pointer = -99
    joy_vector = Vector2.ZERO
    guard_active = false

func open_narrative() -> void:
    clear_pointers()
    paused = false
    phase = Phase.NARRATIVE

func toggle_pause() -> void:
    if phase in [Phase.NARRATIVE, Phase.PLAY, Phase.RESULTS]:
        paused = not paused
        clear_pointers()

func to_menu() -> void:
    clear_pointers()
    paused = false
    phase = Phase.MENU

func advance() -> void:
    clear_pointers()
    if stage_index == 3:
        phase = Phase.END
    else:
        stage_index += 1
        open_narrative()

func _process(delta: float) -> void:
    clock += delta
    if phase == Phase.PLAY and not paused:
        update_battle(delta)
    queue_redraw()

func update_battle(delta: float) -> void:
    attack_cd = maxf(0.0, attack_cd - delta)
    attack_flash = maxf(0.0, attack_flash - delta)
    hurt_cd = maxf(0.0, hurt_cd - delta)
    var direction = Vector2(
        float(Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")),
        float(Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")))
    if joy_pointer != -99:
        direction = joy_vector
    direction = direction.limit_length(1.0)
    moving = direction.length() > 0.08
    if absf(direction.x) > 0.1:
        facing = 1 if direction.x > 0 else -1
    guard_active = (guard_pointer != -99 or Input.is_physical_key_pressed(KEY_SHIFT)) and guard_energy > 0.05
    if guard_active:
        guard_energy = maxf(0.0, guard_energy - delta * 0.18)
    else:
        guard_energy = minf(1.0, guard_energy + delta * 0.30)
    var speed = 115.0 if guard_active else 215.0
    player += direction * speed * delta
    player.x = clampf(player.x, FIELD.position.x, FIELD.end.x)
    player.y = clampf(player.y, FIELD.position.y, FIELD.end.y)
    if attack_pointer != -99 or Input.is_physical_key_pressed(KEY_SPACE):
        strike()
    for i in range(enemies.size()):
        var e = enemies[i]
        if e["hp"] <= 0:
            continue
        e["cool"] = maxf(0.0, float(e["cool"]) - delta)
        e["flash"] = maxf(0.0, float(e["flash"]) - delta)
        var pos: Vector2 = e["p"]
        var diff = player - pos
        var distance = diff.length()
        e["face"] = 1 if diff.x >= 0 else -1
        var reach = 57.0 if e["boss"] else 38.0
        if distance > reach:
            var speed_enemy = 66.0 if e["boss"] else 53.0 + stage_index*8.0
            var step = diff.normalized()*speed_enemy
            for other in enemies:
                if other == e or other["hp"] <= 0:
                    continue
                var away: Vector2 = pos - Vector2(other["p"])
                if away.length() > 0.01 and away.length() < 36.0:
                    step += away.normalized()*55.0
            pos += step*delta
            e["p"] = Vector2(clampf(pos.x,FIELD.position.x,FIELD.end.x),clampf(pos.y,FIELD.position.y,FIELD.end.y))
        elif e["cool"] <= 0.0:
            e["cool"] = 1.1 if e["boss"] else 1.5
            if hurt_cd <= 0.0:
                if guard_active:
                    guard_energy = maxf(0.0, guard_energy - 0.18)
                else:
                    hp -= 1
                    hurt_cd = 0.85
                    player += diff.normalized()*24.0
                    if hp <= 0:
                        hp = 0
                        phase = Phase.LOST
                        clear_pointers()
                        return
        enemies[i] = e

func strike() -> void:
    if phase != Phase.PLAY or paused or attack_cd > 0.0 or guard_active:
        return
    attack_cd = 0.42
    attack_flash = 0.24
    for i in range(enemies.size()):
        var e = enemies[i]
        if e["hp"] <= 0:
            continue
        var pos: Vector2 = e["p"]
        if player.distance_to(pos) <= (111.0 if e["boss"] else 94.0):
            e["hp"] -= 1
            e["flash"] = 0.18
            e["p"] = pos + (pos-player).normalized()*24.0
            if e["hp"] <= 0 and (stage_index != 2 or e["boss"]):
                defeated += 1
            enemies[i] = e

func interact() -> void:
    if phase != Phase.PLAY or paused:
        return
    if player.distance_to(EXIT) <= 86.0:
        reached = true
    elif defeated < int(data()["target"]):
        return
    stars = Story.score(defeated, int(data()["target"]), reached)
    if stars > 0:
        phase = Phase.RESULTS
        clear_pointers()

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            if phase == Phase.LOST or phase == Phase.END:
                to_menu()
            else:
                toggle_pause()
        elif event.keycode == KEY_E and phase == Phase.PLAY and not paused:
            interact()
        elif event.keycode == KEY_ENTER and not paused:
            if phase == Phase.MENU:
                stage_index = 0
                open_narrative()
            elif phase == Phase.NARRATIVE:
                start_stage()
            elif phase == Phase.RESULTS:
                advance()
            elif phase == Phase.LOST:
                start_stage()
            elif phase == Phase.END:
                to_menu()
    elif event is InputEventScreenTouch:
        if event.pressed:
            press(event.position,event.index)
        else:
            release_pointer(event.index)
    elif event is InputEventScreenDrag:
        if event.index == joy_pointer:
            move_joy(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            press(event.position,-1)
        else:
            release_pointer(-1)
    elif event is InputEventMouseMotion and joy_pointer == -1:
        move_joy(event.position)

func move_joy(pos: Vector2) -> void:
    joy_vector = ((pos - JOY) / 51.0).limit_length(1.0)

func release_pointer(id: int) -> void:
    if id == joy_pointer:
        joy_pointer = -99
        joy_vector = Vector2.ZERO
    if id == guard_pointer:
        guard_pointer = -99
    if id == attack_pointer:
        attack_pointer = -99

func press(pos: Vector2, id: int) -> void:
    if paused:
        if RESUME_RECT.has_point(pos):
            toggle_pause()
        elif RESTART_RECT.has_point(pos):
            if phase == Phase.NARRATIVE:
                open_narrative()
            else:
                start_stage()
        elif QUIT_RECT.has_point(pos):
            to_menu()
        return
    if MENU_RECT.has_point(pos) and phase in [Phase.NARRATIVE,Phase.PLAY,Phase.RESULTS]:
        toggle_pause()
        return
    match phase:
        Phase.MENU:
            if Rect2(365,302,350,70).has_point(pos):
                stage_index = 0
                open_narrative()
        Phase.NARRATIVE:
            if CONTINUE_RECT.has_point(pos):
                start_stage()
        Phase.PLAY:
            if pos.distance_to(JOY) <= 87.0 and joy_pointer == -99:
                joy_pointer = id
                move_joy(pos)
            elif pos.distance_to(ATTACK) <= 47.0:
                attack_pointer = id
                strike()
            elif pos.distance_to(GUARD) <= 43.0:
                guard_pointer = id
                guard_active = guard_energy > 0.05
            elif pos.distance_to(ACTION) <= 44.0:
                interact()
        Phase.RESULTS:
            if RETRY_RECT.has_point(pos):
                start_stage()
            elif NEXT_RECT.has_point(pos):
                advance()
        Phase.LOST:
            if RETRY_RECT.has_point(pos):
                start_stage()
            elif NEXT_RECT.has_point(pos):
                to_menu()
        Phase.END:
            if FINISH_RECT.has_point(pos):
                to_menu()

func panel(rect: Rect2, fill: Color, border: Color, radius: int = 12) -> void:
    var style = StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(3)
    style.set_corner_radius_all(radius)
    style.shadow_color = Color(0.12,0.06,0.16,0.42)
    style.shadow_size = 4
    style.shadow_offset = Vector2(0,3)
    draw_style_box(style,rect)

func text_at(value: String, pos: Vector2, size: int = 20, color: Color = INK) -> void:
    draw_string(font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func centered(value: String, center: Vector2, size: int = 24, color: Color = INK) -> void:
    var width = font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
    text_at(value,center-Vector2(width/2.0,-size*0.33),size,color)

func button(rect: Rect2, value: String, primary: bool = true) -> void:
    panel(rect,PURPLE if primary else Color("#84522d"),GOLD,15)
    centered(value,rect.get_center(),23,WHITE)

func image_full(key: String) -> bool:
    if not images.has(key):
        return false
    draw_texture_rect(images[key],Rect2(Vector2.ZERO,SIZE),false)
    return true

func decoration(key: String, pos: Vector2, dims: Vector2) -> void:
    if images.has(key):
        draw_texture_rect(images[key],Rect2(pos-dims/2.0,dims),false)

func _draw() -> void:
    if font == null:
        return
    match phase:
        Phase.MENU:
            draw_rect(Rect2(Vector2.ZERO,SIZE),Color("#34264c"))
            for i in range(10):
                decoration("tree",Vector2(i*125.0,435),Vector2(150,170))
            panel(Rect2(290,72,500,310),PAPER,INK,25)
            panel(Rect2(310,87,460,65),PURPLE,GOLD)
            centered("FREEDOM KNIGHT",Vector2(540,120),33,WHITE)
            centered("Modo Historia",Vector2(540,193),38)
            centered("Capítulo I · El inicio del conflicto",Vector2(540,245),22)
            button(Rect2(365,302,350,70),"Comenzar aventura")
            centered("WASD / flechas · Espacio · Shift · E",Vector2(540,474),18,WHITE)
        Phase.NARRATIVE:
            if not image_full("narrative"+str(stage_index+1)):
                draw_rect(Rect2(Vector2.ZERO,SIZE),PAPER)
                centered("Etapa 1-%d · %s" % [stage_index+1,data()["title"]],Vector2(540,175),34)
                button(CONTINUE_RECT,"Continuar")
            menu_button()
        Phase.PLAY, Phase.RESULTS, Phase.LOST:
            draw_world()
            draw_hud()
            if phase == Phase.RESULTS:
                draw_results(false)
            elif phase == Phase.LOST:
                draw_results(true)
        Phase.END:
            if not image_full("ending"):
                draw_rect(Rect2(Vector2.ZERO,SIZE),PAPER)
                centered("¡Más etapas próximamente!",Vector2(540,220),42)
                button(FINISH_RECT,"Continuar")
    if paused:
        draw_rect(Rect2(Vector2.ZERO,SIZE),Color(0.04,0.02,0.08,0.76))
        panel(Rect2(325,112,430,320),PAPER,INK,22)
        centered("Juego en pausa",Vector2(540,163),34)
        button(RESUME_RECT,"Reanudar")
        button(RESTART_RECT,"Reiniciar etapa",false)
        button(QUIT_RECT,"Salir al menú",false)

func menu_button() -> void:
    panel(MENU_RECT,Color("#71462e"),GOLD,14)
    for i in range(3):
        draw_line(Vector2(33,29+i*10),Vector2(61,29+i*10),WHITE,4.0,true)

func draw_world() -> void:
    var colors = [Color("#6f9b58"),Color("#699255"),Color("#9c7a58"),Color("#667951")]
    draw_rect(Rect2(Vector2.ZERO,SIZE),colors[stage_index])
    for p in grass:
        var tint = Color(0.19,0.32,0.15,0.25) if stage_index != 2 else Color(0.38,0.22,0.12,0.22)
        draw_line(p,p+Vector2(3,-5),tint,2.0)
    if stage_index > 0:
        var trail = PackedVector2Array([Vector2(190,470),Vector2(345,365),Vector2(490,300),Vector2(670,255),Vector2(860,145)])
        draw_polyline(trail,Color("#b79469"),88.0,true)
        draw_polyline(trail,Color("#c9a67b"),70.0,true)
    if stage_index == 2:
        decoration("tower",Vector2(275,138),Vector2(95,114))
        decoration("barracks",Vector2(710,137),Vector2(134,120))
        draw_circle(Vector2(640,315),22,Color("#6e4935"))
        draw_circle(Vector2(640,310),12+sin(clock*8)*3,Color("#f6b64c"))
    elif stage_index == 1:
        decoration("barracks",Vector2(748,118),Vector2(140,120))
    elif stage_index == 3:
        draw_rect(Rect2(945,0,135,500),Color("#426b8b"))
        for i in range(10):
            draw_line(Vector2(958,20+i*49),Vector2(1055,20+i*49),Color("#7bb5ce"),3.0)
        for i in range(9):
            draw_rect(Rect2(876+i*12,125,11,65),Color("#a47a49"))
    for item in scenery:
        decoration(item["kind"],item["p"],item["size"])
    draw_circle(EXIT,38,Color(0.95,0.75,0.32,0.25))
    draw_arc(EXIT,39,0,TAU,48,GOLD,3.0,true)
    draw_line(EXIT+Vector2(0,18),EXIT+Vector2(0,-46),Color("#4d3426"),5.0,true)
    draw_colored_polygon(PackedVector2Array([EXIT+Vector2(3,-46),EXIT+Vector2(45,-42),EXIT+Vector2(45,-13),EXIT+Vector2(3,-18)]),PURPLE)
    centered("SALIDA",EXIT+Vector2(0,52),15,WHITE)
    var actors: Array[Dictionary] = []
    for e in enemies:
        if e["hp"] > 0:
            actors.append({"p":e["p"],"enemy":e})
    actors.append({"p":player,"hero":true})
    actors.sort_custom(func(a,b): return a["p"].y < b["p"].y)
    for actor in actors:
        if actor.has("hero"):
            draw_player()
        else:
            draw_enemy(actor["enemy"])

func sprite(key: String, pos: Vector2, face: int, frame: int, tint: Color = Color.WHITE, scale_factor: float = 1.12) -> void:
    if not images.has(key):
        draw_circle(pos,23,Color("#526f9e") if key.begins_with("hero") else PURPLE)
        draw_circle(pos+Vector2(0,-13),12,PAPER)
        return
    var tex: Texture2D = images[key]
    var frames = maxi(1,int(tex.get_width()/192))
    var region = Rect2((frame%frames)*192,0,192,192)
    var dim = 192.0*scale_factor
    draw_set_transform(pos,0,Vector2(face,1))
    draw_texture_rect_region(tex,Rect2(-dim/2,-dim/2,dim,dim),region,tint)
    draw_set_transform(Vector2.ZERO)

func draw_player() -> void:
    draw_circle(player+Vector2(0,23),24,Color(0.12,0.18,0.1,0.28))
    if guard_active:
        draw_arc(player,42,0,TAU,48,Color("#9de8f8"),3.0,true)
    if attack_flash > 0:
        draw_arc(player,77,0,TAU,48,Color(1,0.86,0.45,attack_flash*3.0),6.0,true)
    var key = "hero_guard" if guard_active else ("hero_attack" if attack_flash > 0 else ("hero_run" if moving else "hero_idle"))
    var frame = int(clock*10.0)
    if attack_flash > 0:
        frame = mini(3,int((0.24-attack_flash)*16))
    sprite(key,player,facing,frame,Color("#ff9a9a") if hurt_cd > 0.5 else Color.WHITE)
    centered("Lv.1",player+Vector2(0,-45),14,GOLD)
    health_bar(player+Vector2(-25,-33),50,float(hp)/5.0,Color("#66ce62"))

func draw_enemy(e: Dictionary) -> void:
    var pos: Vector2 = e["p"]
    draw_circle(pos+Vector2(0,24),24,Color(0.1,0.1,0.12,0.25))
    var tint = Color("#ff9b9b") if e["flash"] > 0 else Color.WHITE
    if e["boss"] and images.has("boss"):
        var tex: Texture2D = images["boss"]
        var dim = Vector2(100.0,100.0)
        draw_texture_rect(tex,Rect2(pos-dim/2,dim),false,tint)
        centered("COMANDANTE",pos+Vector2(0,-65),14,GOLD)
    else:
        var key = "enemy_attack" if e["cool"] > 1.05 else "enemy_run"
        sprite(key,pos,int(e["face"]),int(clock*9.0),tint)
    health_bar(pos+Vector2(-26,-44),52,float(e["hp"])/float(e["max"]),Color("#d94a43"))

func health_bar(pos: Vector2, width: float, ratio: float, tint: Color) -> void:
    draw_rect(Rect2(pos,Vector2(width,8)),INK)
    draw_rect(Rect2(pos+Vector2(2,2),Vector2((width-4)*clampf(ratio,0.0,1.0),4)),tint)

func draw_hud() -> void:
    menu_button()
    panel(Rect2(325,10,430,72),PAPER,INK)
    panel(Rect2(430,5,220,30),PURPLE,GOLD,8)
    centered("Etapa 1-%d" % (stage_index+1),Vector2(540,20),18,WHITE)
    centered(data()["title"],Vector2(540,56),28)
    for i in range(5):
        heart(Vector2(873+i*38,30),13,Color("#d94047") if i < hp else Color("#392b3a"))
    panel(Rect2(13,92,250,137),PAPER,INK)
    panel(Rect2(19,88,192,32),PURPLE,GOLD,9)
    centered("Objetivos",Vector2(113,104),20,WHITE)
    checkbox_at(Vector2(28,140),defeated >= int(data()["target"]))
    text_at(data()["combat"],Vector2(51,150),16)
    text_at("(%d/%d)" % [defeated,data()["target"]],Vector2(52,170),16)
    checkbox_at(Vector2(28,184),reached)
    text_at(data()["goal"],Vector2(51,194),15)
    draw_circle(JOY,72,Color(0.1,0.12,0.13,0.23))
    draw_arc(JOY,72,0,TAU,64,Color(1,1,1,0.78),3.0,true)
    draw_circle(JOY+joy_vector*48.0,25,Color(1,1,1,0.82))
    circular_button(ATTACK,"ATACAR","sword",attack_cd<=0.0)
    circular_button(GUARD,"DEFENSA","shield",guard_energy>0.05)
    var ready = player.distance_to(EXIT) <= 86 or defeated >= int(data()["target"])
    circular_button(ACTION,"SALIR" if ready else "ACCIÓN","hand",ready)
    health_bar(GUARD+Vector2(-33,52),66,guard_energy,Color("#79c8e1"))
    if player.distance_to(EXIT) <= 86:
        panel(Rect2(390,442,300,39),PAPER,INK,7)
        centered("E / SALIR para completar la etapa",Vector2(540,460),16)
    elif defeated >= int(data()["target"]):
        panel(Rect2(340,442,400,39),PAPER,INK,7)
        centered("Objetivo logrado. Ve a la salida para 3 estrellas.",Vector2(540,460),16)

func checkbox_at(p: Vector2, done: bool) -> void:
    draw_rect(Rect2(p,Vector2(15,15)),INK,false,2.0)
    if done:
        draw_polyline(PackedVector2Array([p+Vector2(2,7),p+Vector2(6,12),p+Vector2(14,2)]),Color("#33834b"),3.0,true)

func heart(p: Vector2, r: float, fill: Color) -> void:
    var pts = PackedVector2Array([p+Vector2(-r,-r/3),p+Vector2(-r*0.7,-r*0.9),p+Vector2(-r*0.2,-r*0.9),p+Vector2(0,-r*0.5),p+Vector2(r*0.2,-r*0.9),p+Vector2(r*0.7,-r*0.9),p+Vector2(r,-r/3),p+Vector2(0,r),p+Vector2(-r,-r/3)])
    draw_colored_polygon(pts,fill)
    draw_polyline(pts,INK,2.0,true)

func circular_button(p: Vector2, label: String, kind: String, active: bool) -> void:
    draw_circle(p,42,INK)
    draw_circle(p,38,Color("#8d5e3e") if active else Color("#544a45"))
    draw_arc(p,38,0,TAU,48,GOLD if active else Color("#a69c82"),2.0,true)
    if kind == "sword":
        draw_line(p+Vector2(-13,8),p+Vector2(16,-21),WHITE,7.0,true)
        draw_line(p+Vector2(-18,-2),p+Vector2(-1,15),GOLD,5.0,true)
    elif kind == "shield":
        var pts=PackedVector2Array([p+Vector2(-17,-21),p+Vector2(17,-21),p+Vector2(14,5),p+Vector2(0,19),p+Vector2(-14,5),p+Vector2(-17,-21)])
        draw_colored_polygon(pts,Color("#b79b74"))
        draw_polyline(pts,WHITE,2.0,true)
    else:
        draw_polyline(PackedVector2Array([p+Vector2(-17,0),p+Vector2(16,0),p+Vector2(6,-10)]),WHITE,5.0,true)
        draw_line(p+Vector2(16,0),p+Vector2(6,10),WHITE,5.0,true)
    centered(label,p+Vector2(0,25),12,WHITE)

func star(p: Vector2, filled: bool) -> void:
    var points = PackedVector2Array()
    for i in range(10):
        var a = -PI/2 + i*PI/5
        var r = 30.0 if i%2==0 else 13.0
        points.append(p+Vector2(cos(a),sin(a))*r)
    draw_colored_polygon(points,GOLD if filled else Color("#a89485"))
    points.append(points[0])
    draw_polyline(points,INK,3.0,true)

func draw_results(lost: bool) -> void:
    draw_rect(Rect2(Vector2.ZERO,SIZE),Color(0.04,0.02,0.08,0.66))
    panel(Rect2(270,46,540,424),PAPER,INK,22)
    panel(Rect2(330,30,420,46),PURPLE,GOLD)
    centered("Etapa 1-%d" % (stage_index+1),Vector2(540,52),25,WHITE)
    centered("¡Derrota!" if lost else "¡Etapa completada!",Vector2(540,112),35)
    for i in range(3):
        star(Vector2(454+i*86,172),not lost and i < stars)
    centered("%d / 2 objetivos completados" % (int(defeated>=int(data()["target"]))+int(reached)),Vector2(540,232),19)
    if lost:
        centered("El caballero ha caído. Inténtalo de nuevo.",Vector2(540,286),21)
    else:
        centered("Recompensas de esta etapa",Vector2(540,270),21)
        var coins = int(round(float(data()["coins"])*stars/3.0))
        var gems = int(floor(float(data()["gems"])*stars/3.0))
        panel(Rect2(373,290,334,43),Color("#ead2a0"),Color("#ba9365"),8)
        centered("%d monedas    ·    %d gemas" % [coins,gems],Vector2(540,310),21)
        centered("Siguiente: "+str(data()["next"]),Vector2(540,356),19)
    button(RETRY_RECT,"Reintentar",false)
    button(NEXT_RECT,"Menú" if lost else "Continuar")
