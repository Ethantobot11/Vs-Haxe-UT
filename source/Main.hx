package;

import citro.CitroGame;
import citro.CitroG;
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

		trace("[Main] Creating TitleState instance...");
		var titleState = new TitleState();
		trace("[Main] TitleState created, calling CitroGame.start...");
		CitroGame.start(titleState);
		trace("[Main] CitroGame.start returned (should not happen)");
	}
}