extends Node

# ID DI TEST UFFICIALI DI GOOGLE (Sostituiscili con i tuoi quando pubblichi!)
const ANDROID_BANNER_ID := "ca-app-pub-3940256099942544/6300978111"
const ANDROID_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"

const IOS_BANNER_ID := "ca-app-pub-3940256099942544/2934735716"
const IOS_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/4411468910"

var _ad_view: AdView
var _interstitial_ad: InterstitialAd
var _is_mobile: bool = false

func _ready() -> void:
	_is_mobile = OS.get_name() in ["Android", "iOS"]
	if not _is_mobile:
		print("AdManager: Modalità PC (simulazione pubblicità attiva)")
		return
	
	# Inizializza l'SDK di Mobile Ads
	MobileAds.initialize()
	load_interstitial()

# --- BANNER (Riquadro in basso) ---
func show_banner() -> void:
	if not _is_mobile:
		return
	
	if _ad_view == null:
		var unit_id = ANDROID_BANNER_ID if OS.get_name() == "Android" else IOS_BANNER_ID
		var ad_size = AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(AdSize.FULL_WIDTH)
		_ad_view = AdView.new(unit_id, ad_size, AdPosition.BOTTOM)
		_ad_view.load_ad(AdRequest.new())
	else:
		_ad_view.show()

func hide_banner() -> void:
	if _ad_view != null:
		_ad_view.hide()

# --- INTERSTITIAL (Schermo intero tra un livello e l'altro) ---
func load_interstitial() -> void:
	if not _is_mobile:
		return
		
	var unit_id = ANDROID_INTERSTITIAL_ID if OS.get_name() == "Android" else IOS_INTERSTITIAL_ID
	var load_callback := InterstitialAdLoadCallback.new()
	load_callback.on_ad_loaded = func(ad: InterstitialAd):
		_interstitial_ad = ad
	load_callback.on_ad_failed_to_load = func(_error):
		_interstitial_ad = null
		
	InterstitialAdLoader.new().load(unit_id, AdRequest.new(), load_callback)

func show_interstitial(on_finished: Callable) -> void:
	if not _is_mobile or _interstitial_ad == null:
		print("AdManager: Interstitial non disponibile, procedo subito.")
		on_finished.call()
		return
	
	var content_callback := FullScreenContentCallback.new()
	content_callback.on_ad_dismissed_full_screen_content = func():
		_interstitial_ad = null
		load_interstitial() # Precarica la prossima pubblicità
		on_finished.call()
	content_callback.on_ad_failed_to_show_full_screen_content = func(_error):
		_interstitial_ad = null
		load_interstitial()
		on_finished.call()
		
	_interstitial_ad.full_screen_content_callback = content_callback
	_interstitial_ad.show()
