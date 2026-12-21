extends Node

const ANDROID_BANNER_LEFT_ID := "ca-app-pub-3940256099942544/6300978111"
const ANDROID_BANNER_RIGHT_ID := "ca-app-pub-3940256099942544/6300978111"
const ANDROID_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"

const IOS_BANNER_LEFT_ID := "ca-app-pub-3940256099942544/2934735716"
const IOS_BANNER_RIGHT_ID := "ca-app-pub-3940256099942544/2934735716"
const IOS_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/4411468910"

var _banner_left: AdView
var _banner_right: AdView
var _interstitial_ad: InterstitialAd
var _is_mobile: bool = false

func _ready() -> void:
	_is_mobile = OS.get_name() in ["Android", "iOS"]
	if not _is_mobile:
		print("AdManager: Modalità PC (simulazione banner laterali)")
		return
	
	MobileAds.initialize()
	load_interstitial()

func show_side_banners(left_rect: Rect2, right_rect: Rect2) -> void:
	if not _is_mobile:
		return
	
	var is_android := OS.get_name() == "Android"
	var left_id := ANDROID_BANNER_LEFT_ID if is_android else IOS_BANNER_LEFT_ID
	var right_id := ANDROID_BANNER_RIGHT_ID if is_android else IOS_BANNER_RIGHT_ID
	
	# Dimensione verticale/rettangolare adattata alla colonna laterale
	var left_size := AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(int(left_rect.size.x))
	var right_size := AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(int(right_rect.size.x))
	
	if _banner_left == null:
		_banner_left = AdView.new(left_id, left_size, AdPosition.TOP_LEFT)
		_banner_left.load_ad(AdRequest.new())
	else:
		_banner_left.show()
		
	if _banner_right == null:
		_banner_right = AdView.new(right_id, right_size, AdPosition.TOP_RIGHT)
		_banner_right.load_ad(AdRequest.new())
	else:
		_banner_right.show()

func hide_side_banners() -> void:
	if _banner_left != null:
		_banner_left.hide()
	if _banner_right != null:
		_banner_right.hide()

func load_interstitial() -> void:
	if not _is_mobile:
		return
		
	var unit_id := ANDROID_INTERSTITIAL_ID if OS.get_name() == "Android" else IOS_INTERSTITIAL_ID
	var load_callback := InterstitialAdLoadCallback.new()
	load_callback.on_ad_loaded = func(ad: InterstitialAd):
		_interstitial_ad = ad
	load_callback.on_ad_failed_to_load = func(_error):
		_interstitial_ad = null
		
	InterstitialAdLoader.new().load(unit_id, AdRequest.new(), load_callback)

func show_interstitial(on_finished: Callable) -> void:
	if not _is_mobile or _interstitial_ad == null:
		on_finished.call()
		return
	
	var content_callback := FullScreenContentCallback.new()
	content_callback.on_ad_dismissed_full_screen_content = func():
		_interstitial_ad = null
		load_interstitial()
		on_finished.call()
	content_callback.on_ad_failed_to_show_full_screen_content = func(_error):
		_interstitial_ad = null
		load_interstitial()
		on_finished.call()
		
	_interstitial_ad.full_screen_content_callback = content_callback
	_interstitial_ad.show()
