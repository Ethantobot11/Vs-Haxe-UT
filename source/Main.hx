package;

import citro.CitroGame;
import citro.CitroG;
import backends.CrashHandler;
import states.TitleState;

@:headerInclude("3ds.h")
class Main
{
	public static final platform:String = "3DS";

	public function new()
	{
		trace('[Main] Starting...');
		CrashHandler.init();
		trace('[Main] CrashHandler.init() done');
		
		var initialState = new TitleState();
		trace('[Main] TitleState created, calling CitroGame.start...');
		CitroGame.start(initialState);
		trace('[Main] CitroGame.start returned (should not happen)');
	}

	public static function main()
	{
		trace('[Main] main() called');
		new Main();
	}
}