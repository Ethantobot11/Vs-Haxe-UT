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
		CrashHandler.init();
		var initialState = new TitleState();
		CitroGame.start(initialState);
	}

	public static function main()
	{
		new Main();
	}
}