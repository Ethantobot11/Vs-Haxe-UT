package backends;

import backends.Paths;
import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.backend.CitroColor;
import haxe.Timer;

class State extends CitroState
{
	var camOverlay:CitroObject;
	public var substate:CitroSubState;
	public static var keepMusic:Bool = false;
	public var currentFPS(default, null):Int;

	var overlayText:CitroText;
	@:noCompletion private var cacheCount:Int;
	@:noCompletion private var currentTime:Float;
	@:noCompletion private var times:Array<Float>;

	#if TOUCH_CONTROLS
	public var mobilePad:MobilePad;

	public function addMobilePad(?DPad:String, ?Action:String) {
		if (mobilePad != null)
			removeMobilePad();

		mobilePad = new MobilePad(DPad, Action);
		add(mobilePad);

		mobilePad.alpha = 0.75;

		#if RESIZE_NORMAL_BUTTONS
		mobilePad.y = 120;
		#end
	}

	public function removeMobilePad() {
		if (mobilePad != null)
			remove(mobilePad);
	}
	#end

	override public function create()
	{
		super.create();

		overlayText = new CitroText(12, 12, "FPS: 0");
		add(overlayText);
		currentFPS = 0;
		cacheCount = 0;
		currentTime = 0;
		times = [];

		if (CitroG.sound.currentMusic != null && !keepMusic)
			CitroG.sound.stopMusic();
		keepMusic = false;
	}

	public function openSubState(substate:CitroSubState):Void
	{
		CitroG.substate = substate;
		substate.create();
	}

	override public function update(delta:Int)
	{
		super.update(delta);

		var now = Timer.stamp();

		times.push(now);

		while (times[0] < now - 1)
			times.shift();

		var currentCount = times.length;
		currentFPS = Math.round((currentCount + cacheCount) / 2);

		overlayText.text = "FPS: " + times.length;
	}
}
