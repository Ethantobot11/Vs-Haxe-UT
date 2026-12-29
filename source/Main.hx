package;

import citro.CitroGame;
import citro.CitroG;
import backend.ClientPrefs;
import backend.CrashHandler;
import states.TitleState;

#if ACHIEVEMENTS_ALLOWED
import data.backend.Achievements;
#end
@:headerInclude("3ds.h")
class Main
{
	public static final platform:String = "3DS";

	public static function main():Void
	{
		CrashHandler.init();
		ClientPrefs.loadDefaultKeys();
		ClientPrefs.loadPrefs();

		#if ACHIEVEMENTS_ALLOWED
		Achievements.load();
		#end

		CitroGame.start(new TitleState());
	}
}