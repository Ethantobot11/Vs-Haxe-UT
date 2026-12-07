package backends;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSubState;
import flixel.text.FlxText;
import haxe.Timer;

class SubState extends FlxSubState
{
	var camOverlay:FlxCamera;

	public var currentFPS(default, null):Int;

	var overlayText:FlxText;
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

	public function addMobilePadCamera() {
		var camcontrol = new flixel.FlxCamera();
		camcontrol.bgColor.alpha = 0;
		FlxG.cameras.add(camcontrol, false);
		mobilePad.cameras = [camcontrol];
	}
	#end

	override public function create()
	{
		super.create();
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);
	}
	
	override public function destroy()
	{
		#if TOUCH_CONTROLS
		removeMobilePad();
		#end
		
		super.destroy();
	}
}
