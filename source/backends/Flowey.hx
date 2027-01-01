package backends;

import backends.Paths;
import citro.object.CitroSprite;
import citro.backend.CitroColor;
import states.OverworldState;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class Flowey extends CitroSprite
{
	var fFrames:Array<String>;
	var fIdx:Int = 0; var fTimer:Float = 0; var fDelay:Float = 1 / 6;
	var anchorX:Float; var anchorY:Float;

	public function new(x:Float, y:Float)
	{
		super(x, y);
		anchorX = x; anchorY = y;

		fFrames = [];
		if (Paths.exists('images/sprites/flowey_0.t3x')) fFrames.push(Paths.sprite('flowey_0'));
		if (Paths.exists('images/sprites/flowey_1.t3x')) fFrames.push(Paths.sprite('flowey_1'));
		if (fFrames.length == 0) fFrames = [Paths.sprite('flowey_0')];

		loadGraphic(fFrames[0]);
		scale.set(2, 2);
		reposition();
	}

	function reposition():Void
	{
		x = anchorX - width / 2;
		y = anchorY - height;
	}

	public function nearPlayer():Bool
	{
		var p = OverworldState.instance.player;
		if (p == null) return false;
		var dx = (anchorX) - (p.x + p.width / 2);
		var dy = (anchorY - height / 2) - (p.y + p.height / 2);
		return Math.sqrt(dx * dx + dy * dy) < 45;
	}

	var isTalking:Bool = false;
	var talkTimer:Float = 0;

	override public function update():Bool
	{
		super.update();

		// Only animate when talking
		if (isTalking)
		{
			if (fFrames.length > 1)
			{
				talkTimer += 1/60.0;
				if (talkTimer >= fDelay) { talkTimer = 0; fIdx = 1 - fIdx; loadGraphic(fFrames[fIdx]); reposition(); }
			}
		}
		else
		{
			// Stay on frame 0 when not talking
			if (fIdx != 0)
			{
				fIdx = 0;
				loadGraphic(fFrames[0]);
				reposition();
			}
		}

		if (OverworldState.instance.dialogue.active) return true;

		if (HID.keyPressed(HIDKey.A) && nearPlayer())
		{
			isTalking = true;
			fIdx = 0;
			talkTimer = 0;
			loadGraphic(fFrames[0]);
			reposition();

			OverworldState.instance.dialogue.play([
				"* Howdy! I'm FLOWEY.",
				"* FLOWEY the FLOWER!",
				"* You're new to the UNDERGROUND, huh?",
				"* Golly, you must be so confused.",
				"* Someone ought to teach you how things work around here!"
			], null, "floweytalk1", () -> {
				isTalking = false;
			});
		}
		return true;
	}

	public function startTalking():Void
	{
		isTalking = true;
		fIdx = 0;
		talkTimer = 0;
		loadGraphic(fFrames[0]);
		reposition();
	}
}
