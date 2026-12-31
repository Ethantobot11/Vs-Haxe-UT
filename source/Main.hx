package;

import citro.CitroGame;
import citro.CitroG;
import backends.ClientPrefs;
import backends.CrashHandler;
import states.TitleState;
@:headerInclude("3ds.h")
class Main
{
	public static final platform:String = "3DS";

	public static function main():Void
	{
		trace("[Main] Starting...");
		
		trace("[Main] Initializing CrashHandler...");
		CrashHandler.init();
		trace("[Main] CrashHandler initialized");
		
		trace("[Main] Initializing ClientPrefs...");
		ClientPrefs.init();
		trace("[Main] ClientPrefs initialized");

		trace("[Main] Starting CitroGame with TitleState...");
		CitroGame.start(new TitleState());
		trace("[Main] CitroGame.start returned (should not happen)");
	}
}
