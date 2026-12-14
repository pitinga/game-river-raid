extends SceneTree
## Compare the real GL isolated and composited phase previews.
## This does NOT advance or simulate a life loss.
const PANEL_SIZE := Vector2i(1440,1080)
const ISOLATED_REGION := Rect2i(680,430,80,100)
const GAME_REGION := Rect2i(680,841,80,100)
const OUTSIDE_REGIONS := [
	Rect2i(0,0,1440,841),Rect2i(0,941,1440,139),
	Rect2i(0,841,680,100),Rect2i(760,841,680,100)
]
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		print("V02 FAIL: "+label)

func mask(image: Image, region: Rect2i) -> PackedByteArray:
	var data := PackedByteArray()
	for y in range(region.position.y,region.end.y):
		for x in range(region.position.x,region.end.x):
			var c := image.get_pixel(x,y)
			data.append(1 if c.r8==232 and c.g8==232 and c.b8==74 else 0)
	return data

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 and not (args.size()==2 and args[1]=="negative-control"):
		quit(1)
		return
	var images := {}
	for name in ["player","player_fragments","player_absent","composite","composite_fragments","composite_absent"]:
		var image := Image.load_from_file(args[0].path_join(name+".png"))
		if image==null or image.is_empty() or image.get_size()!=PANEL_SIZE:
			push_error("Invalid preview "+name)
			quit(1)
			return
		image.convert(Image.FORMAT_RGBA8)
		images[name]=image
	var flight: Image = images["composite"]
	var fragments: Image = images["composite_fragments"] if args.size()==1 else flight
	var absent: Image = images["composite_absent"]
	for pair in [[images["player"],flight,2430,"flight"],[images["player_fragments"],fragments,648,"fragments"],[images["player_absent"],absent,0,"absent"]]:
		var isolated := mask(pair[0],ISOLATED_REGION)
		var integrated := mask(pair[1],GAME_REGION)
		check(isolated==integrated and integrated.count(1)==int(pair[2]),"integrated "+str(pair[3])+" mask")
	for variant in [fragments,absent]:
		for region in OUTSIDE_REGIONS:
			check(flight.get_region(region).get_data()==variant.get_region(region).get_data(),"unchanged pixels outside player")
	# Every non-player pixel within the region must equal the player-absent scene.
	for variant in [flight,fragments]:
		var matches := true
		for y in range(GAME_REGION.position.y,GAME_REGION.end.y):
			for x in range(GAME_REGION.position.x,GAME_REGION.end.x):
				var c: Color = variant.get_pixel(x,y)
				if c.r8==232 and c.g8==232 and c.b8==74:
					continue
				if c!=absent.get_pixel(x,y):
					matches = false
		check(matches,"unchanged background inside player region")
	print("V02 phase preview: 3 poses, %d failures" % failures)
	quit(0 if failures==0 else 1)
