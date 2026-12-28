package states;

import g2x.G2State;
import g2x.G2Object;
import g2x.G2Sprite;
import g2x.G2Text;
import g2x.G2;
import g2x.G2Color;
import backend.Paths;
import backend.ClientPrefs;
import backend.GameFps;

/**
 * Wii U title screen for Vs-Haxe-UT.
 * Uses G2X-WiiU directly (no Citro abstraction).
 */
class TitleState extends G2State {
	public function new() {
		super();
	}

	override public function create():Void {
		var bg = new G2Sprite(0, 0);
		bg.makeGraphic(G2.WIDTH, G2.HEIGHT, 0xFF0A0A1E);
		bg.bottom = false;
		G2.state.members.push(bg);

		var title = new G2Text(0, 0, "VS HAXE-UT");
		title.scale.set(1.5, 1.5);
		title.screenCenter();
		title.bottom = false;
		title.color = 0xFFFFFFFF;
		G2.state.members.push(title);

		if (ClientPrefs.data.showFPS) {
			var fpsCounter = new GameFps();
			G2.globalOverlay = fpsCounter;
		}
	}

	override public function update(delta:Int):Void {
		super.update(delta);
	}
}
