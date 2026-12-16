extends RefCounted
## Full-viewport notice, rendered instead of the game when access is denied.
static func explanation(reason: String, days: int) -> String:
	if reason=="expired":
		return "The %d-day evaluation period has ended." % days
	if reason=="metadata" or reason=="storage":
		return "Evaluation data could not be validated."
	return "Check the device date and time, then reopen the game."

static func draw(canvas: CanvasItem, font: Font, size: Vector2, reason: String, days: int) -> void:
	canvas.draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	canvas.draw_rect(Rect2(Vector2.ZERO,size),Color("#101820"))
	var scale := minf(size.y/1080.0,size.x/1440.0)
	var title_size := maxi(14,roundi(58.0*scale))
	var body_size := maxi(12,roundi(32.0*scale))
	var heading := "Evaluation period ended" if reason=="expired" else "Evaluation unavailable"
	var message := explanation(reason,days)
	canvas.draw_string(font,Vector2(0,size.y*0.32),"RIVER RΛID",HORIZONTAL_ALIGNMENT_CENTER,size.x,title_size,Color("#f5c842"))
	canvas.draw_string(font,Vector2(0,size.y*0.45),heading,HORIZONTAL_ALIGNMENT_CENTER,size.x,title_size,Color.WHITE)
	canvas.draw_string(font,Vector2(0,size.y*0.55),message,HORIZONTAL_ALIGNMENT_CENTER,size.x,body_size,Color("#d5dce5"))
	canvas.draw_string(font,Vector2(0,size.y*0.62),"Thank you for testing. Please contact the developer.",HORIZONTAL_ALIGNMENT_CENTER,size.x,body_size,Color("#d5dce5"))
