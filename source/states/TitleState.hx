package states;

import citro.state.CitroState;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.CitroG;
import citro.backend.CitroColor;
import backend.Paths;
import backend.ClientPrefs;

/**
 * 3DS title screen for Vs-Haxe-UT.
 * Uses citro/C2D (PNG+T3X/CEA, CWAV audio).
 */
class TitleState extends CitroState {
	public function new() {
		super();
	}

	override public function create():Void {
		var bg = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF0A0A1E);
		bg.bottom = false;
		CitroG.state.members.push(bg);

		var title = new CitroText(0, 0, "VS HAXE-UT");
		title.scale.set(1.5, 1.5);
		title.screenCenter();
		title.bottom = false;
		title.color = 0xFFFFFFFF;
		CitroG.state.members.push(title);
	}

	override public function update(delta:Int):Void {
		super.update(delta);
	}
}
