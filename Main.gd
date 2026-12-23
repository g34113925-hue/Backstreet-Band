extends Control

enum Screen { INTRO, MENU, STAGE, SETTINGS, ABOUT }
const PINK = Color("#ff1688")
const CYAN = Color("#55efff")
const DARK = Color("#0b061e")
const FILES = ["menu.webp", "stage.webp", "0.mp3", "1.mp3", "2.mp3", "3.mp3", "4.mp3", "5.mp3"]
var screen := Screen.INTRO
var progress := 0.0
var assets := {}
var score := 320
var start_point := Vector2.INF
var switching := false
var volume := 0.48
var failed := false
var riff_font := SystemFont.new()
@onready var overlay: Control = $Overlay
@onready var artwork: TextureRect = $Artwork
@onready var splash := artwork.texture

func _ready():
 riff_font.font_names = PackedStringArray(["Impact", "Arial Black", "DejaVu Sans"])
 riff_font.font_weight = 800
 riff_font.font_italic = true
 overlay.draw.connect(paint)
 for file in FILES:
  if ResourceLoader.load_threaded_request("res://band/" + file) != OK:
   failed = true
 display(Screen.INTRO)

func display(next: int):
 screen = next
 start_point = Vector2.INF
 for child in get_children():
  if child is BaseButton or child is Slider:
   child.hide()
   child.queue_free()
 artwork.texture = assets.get("menu.webp",splash)
 match screen:
  Screen.INTRO:
   artwork.texture = splash
   progress = 0.0
   set_process(true)
  Screen.MENU:
   hit("Play",Rect2(56,713,428,110),display.bind(Screen.STAGE))
   hit("Settings",Rect2(60,825,420,78),display.bind(Screen.SETTINGS))
   hit("About",Rect2(140,904,260,56),display.bind(Screen.ABOUT))
  Screen.STAGE:
   artwork.texture = assets["stage.webp"]
   hit("Pause",Rect2(450,0,90,95),display.bind(Screen.MENU))
   hit("Tap",Rect2(0,100,540,760),tap)
   hit("Menu",Rect2(0,860,540,100),display.bind(Screen.MENU))
  Screen.SETTINGS, Screen.ABOUT:
   if screen == Screen.SETTINGS:
    var slider := HSlider.new()
    slider.name = "Volume"
    slider.position = Vector2(95,406)
    slider.size = Vector2(350,60)
    slider.value = volume*100
    slider.value_changed.connect(func(v): volume = v/100.0)
    add_child(slider)
    hit("Replay",Rect2(70,490,400,72),display.bind(Screen.INTRO))
   hit("Back",Rect2(70,584,400,72),display.bind(Screen.MENU))
 overlay.queue_redraw()

func hit(id: String, area: Rect2, action: Callable):
 var button := Button.new()
 button.name = id
 button.position = area.position
 button.size = area.size
 button.flat = true
 button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 button.pressed.connect(action)
 add_child(button)

func tap():
 score += 12
 overlay.queue_redraw()

func _process(delta):
 for file in FILES:
  if assets.has(file): continue
  var path: String = "res://band/" + file
  match ResourceLoader.load_threaded_get_status(path):
   ResourceLoader.THREAD_LOAD_LOADED:
    assets[file] = ResourceLoader.load_threaded_get(path)
   ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
    failed = true
 progress = minf(float(assets.size())/FILES.size(),progress+delta/2.2)
 overlay.queue_redraw()
 if progress >= 1 or failed: set_process(false)

# Godot maps the primary touchscreen contact to mouse events.
func _input(event):
 if event.is_action_pressed("ui_cancel"):
  go_back()
 if screen != Screen.INTRO or progress < 1 or switching: return
 if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
  if event.pressed:
   start_point = event.position
  elif start_point.is_finite():
   var motion: Vector2 = event.position-start_point
   start_point = Vector2.INF
   if motion.x >= 108 and motion.x > absf(motion.y)*1.4:
    enter_menu()

func go_back():
 if screen != Screen.INTRO and screen != Screen.MENU:
  display(Screen.MENU)

func _notification(what):
 if what == NOTIFICATION_WM_GO_BACK_REQUEST:
  if screen == Screen.MENU: get_tree().quit()
  else: go_back()

func enter_menu():
 switching = true
 overlay.queue_redraw()
 var voices: Array[AudioStreamPlayer] = []
 for i in range(6):
  var voice := AudioStreamPlayer.new()
  voice.stream = assets[str(i)+".mp3"]
  voice.volume_db = linear_to_db(maxf(volume,0.00001))
  add_child(voice)
  voices.append(voice)
  if volume > 0: voice.play()
  await get_tree().create_timer(0.046).timeout
 await get_tree().create_timer(0.23).timeout
 var fade := create_tween().set_parallel()
 for voice in voices:
  fade.tween_property(voice,"volume_db",-90.0,0.29)
 await fade.finished
 for voice in voices: voice.queue_free()
 display(Screen.MENU)
 switching = false

func line_text(text: String,y: int,px: int,ink := Color.WHITE):
 overlay.draw_string(ThemeDB.fallback_font,Vector2(0,y),text,HORIZONTAL_ALIGNMENT_CENTER,540,px,ink)

func draw_intro_caption(caption: String):
 var baseline := Vector2(0,790)
 overlay.draw_string(riff_font,baseline+Vector2(2,3),caption,HORIZONTAL_ALIGNMENT_CENTER,540,25,Color("#ff1688"))
 overlay.draw_string_outline(riff_font,baseline,caption,HORIZONTAL_ALIGNMENT_CENTER,540,25,4,DARK)
 overlay.draw_string(riff_font,baseline,caption,HORIZONTAL_ALIGNMENT_CENTER,540,25,Color("#fff1fa"))

func paint():
 match screen:
  Screen.INTRO:
   for y in range(707,960):
    overlay.draw_line(Vector2(0,y),Vector2(540,y),Color(DARK,clampf((y-707)/50.0,0,1)),1.1)
   var caption := "ЗАВАНТАЖЕННЯ  %d%%" % int(progress*100)
   if progress >= 1: caption = "100%   ·   ПРОВЕДИ ВПРАВО"
   if switching: caption = "ГОТОВО!"
   if failed: caption = "Помилка завантаження"
   draw_intro_caption(caption)
   var x := 50+440*progress
   overlay.draw_rect(Rect2(47,813,446,54),Color("#572537"))
   overlay.draw_rect(Rect2(50,816,440*progress,48),Color("#a70455"))
   for i in range(11):
    overlay.draw_rect(Rect2(50+i*44,815,2,50),Color("#e19d63"))
   for i in range(6):
    var y := 820+8*i
    overlay.draw_line(Vector2(50,y),Vector2(490,y),Color("#c49fa6"),1.5)
    overlay.draw_line(Vector2(50,y),Vector2(x,y),PINK,5)
    overlay.draw_line(Vector2(50,y),Vector2(x,y),Color.WHITE,1.6)
   var pick := PackedVector2Array([Vector2(x-17,825),Vector2(x,819),Vector2(x+17,825),Vector2(x+15,841),Vector2(x,862),Vector2(x-15,841),Vector2(x-17,825)])
   overlay.draw_colored_polygon(pick,PINK)
   overlay.draw_polyline(pick,Color.WHITE,3,true)
   if progress >= 1 and not switching: line_text(">>>",920,36,CYAN)
  Screen.STAGE:
   overlay.draw_rect(Rect2(56,17,104,44),DARK)
   overlay.draw_string(ThemeDB.fallback_font,Vector2(60,51),str(score),HORIZONTAL_ALIGNMENT_LEFT,100,30)
   overlay.draw_rect(Rect2(0,860,540,100),DARK)
   line_text("←   У МЕНЮ",920,26,CYAN)
  Screen.SETTINGS, Screen.ABOUT:
   overlay.draw_rect(Rect2(0,0,540,960),Color(0,0,0,0.74))
   var box := Rect2(42,267,456,421)
   overlay.draw_rect(box,DARK)
   overlay.draw_rect(box,CYAN,false,3)
   if screen == Screen.SETTINGS:
    line_text("НАЛАШТУВАННЯ",337,30,CYAN)
    line_text("Гучність заставки",395,24)
    overlay.draw_rect(Rect2(70,490,400,72),Color("#ac0759"))
    line_text("Повторити заставку",535,24)
   else:
    line_text("BACKSTREET BAND",341,32,PINK)
    line_text("Від гаража до великої сцени",401,24)
    line_text("Гітара • nbrosowsky",466,21)
    line_text("Tone.js Instruments · CC BY 3.0",505,20)
    line_text("Семпли обрізано й транспоновано",540,18)
   overlay.draw_rect(Rect2(70,584,400,72),CYAN,false,2)
   line_text("НАЗАД",630,25)
