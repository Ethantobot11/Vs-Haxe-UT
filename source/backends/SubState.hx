package backends;

import citro.state.CitroSubState;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.backend.CitroColor;
import haxe.Timer;

class SubState extends CitroSubState
{
	var camOverlay:CitroObject;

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
	}

	override public function update(delta:Int)
	{
		super.update(delta);
	}
	
	override public function destroy()
	{
		#if TOUCH_CONTROLS
		removeMobilePad();
		#end
		
		super.destroy();
	}
}
