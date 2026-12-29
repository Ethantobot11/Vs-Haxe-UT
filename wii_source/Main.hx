package;

import g2x.G2;
import g2x.G2Game;
import g2x.G2State;
import backend.ClientPrefs;
import backend.CrashHandler;
import states.TitleState;

/**
 * Wii entry point for Vs-Haxe-UT (G2X-Wii).
 * G2X-Wii provides the G2.* API on top of devkitPPC + libogc/SDL2.
 */
class Main {
	public static function main():Void {
		CrashHandler.init();

		if (ClientPrefs.data == null) {
			ClientPrefs.data = new ClientPrefs();
		}

		ClientPrefs.init();

		try {
			G2Game.start(new TitleState());
		} catch (e:Dynamic) {
			CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
		}
	}
}
