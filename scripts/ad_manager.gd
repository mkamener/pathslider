# script: ad_manager

extends CanvasLayer

#var isReal = true

var show_ads = true #setget set_show_ads, get_show_ads 
#var ads_available = false

#var admob = null
#var retry_init = true
#var isTop = false
#var adBannerId = "ca-app-pub-2295495272871005/8291100360"

var banner_height = 50.0 * (750.0 / 320.0)

signal banner_height_changed
signal show_ads_changed

func _ready():
#	get_tree().connect("screen_resized", self, "onResize")
	get_node("ad_section").set_hidden(true)

func _on_splash_finished():
	get_node("ad_section").show_ad_section(true)
#	if show_ads:
#		init_ads()

#func get_show_ads():
#	return show_ads
	
#func set_show_ads(val):
#	if show_ads != val:
#		show_ads = val
#		emit_signal("show_ads_changed", show_ads)
#		if !show_ads:
#			hide_banner_ad()
#		if show_ads:
#			show_banner_ad()
#	show_ads = val

#func init_ads():
#	if retry_init == false:
#		return
#	retry_init = false
#	if(Globals.has_singleton("AdMob")):
#		if admob == null:
#			admob = Globals.get_singleton("AdMob")
#			admob.init(isReal, get_instance_ID())
#		loadBanner()
#
#func _on_admob_ad_loaded():
#	print("ads loaded")
#	ads_available = true
#	if admob != null:
#		admob.showBanner()
#
#func _on_admob_network_error():
#	print("network error")
#	ads_available = false
#	retry_init = true
#	
#	var timer = get_node("timer")
#	timer.connect("timeout", self, "init_ads")
#	timer.set_wait_time(30)
#	timer.start()
#	
#func loadBanner():
#	if admob != null:
#		admob.loadBanner(adBannerId, isTop)
#		update_ad_height()
#		print("Banner ad loaded")
#
#func update_ad_height():
#	if admob != null:
#		var height = admob.getBannerHeight() * (utils.get_resolution().y / OS.get_window_size().y) * \
#					(OS.get_window_size().x / admob.getBannerWidth())
#		if height != banner_height:
#			banner_height = height
#			emit_signal("banner_height_changed", banner_height)
#
#func show_banner_ad():
#	if !show_ads:
#		return
#	
#	if retry_init:
#		init_ads()	
#	
#	if admob != null and ads_available:
#		admob.showBanner()
#
#func hide_banner_ad():
#	if admob != null:
#		admob.hideBanner()

# Resize
#func onResize():
#	if admob != null:
#		admob.resize()