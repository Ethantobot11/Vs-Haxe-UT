package backends;

#if (!wiiu || !cafe)
import haxe.CallStack;
import sys.io.File;
import sys.io.FileOutput;
import sys.FileSystem;
import citro.CitroG;
import citro.state.CitroState;
import states.MainMenuState as MenuState;

class CrashHandler
{
	private static var baseDir:String = "sdmc:/Vs-Haxe-UT";
	private static var logsDir:String = "sdmc:/Vs-Haxe-UT/logs";
	private static var crashDir:String = "sdmc:/Vs-Haxe-UT/crash";

	private static var logPath:String = "sdmc:/Vs-Haxe-UT/logs/haxe_session.log";
	private static var crashPath:String = "sdmc:/Vs-Haxe-UT/crash/haxe_exception.log";

	private static var originalTrace:Dynamic;
	private static var logOutput:FileOutput = null;
	private static var fileIOEnabled:Bool = false;

	public static function init()
	{
		// Try to initialize file I/O, but don't crash if it fails
		try
		{
			if (!FileSystem.isDirectory(baseDir))
				FileSystem.createDirectory(baseDir);
			if (!FileSystem.isDirectory(logsDir))
				FileSystem.createDirectory(logsDir);
			if (!FileSystem.isDirectory(crashDir))
				FileSystem.createDirectory(crashDir);

			logOutput = File.append(logPath, false);
			logOutput.writeString("--- Citro Engine 3DS Haxe Session Started ---\n");
			logOutput.flush();
			fileIOEnabled = true;
			trace("[CrashHandler] File logging enabled at: " + logPath);
		}
		catch (e:Dynamic)
		{
			trace("[CrashHandler] File logging DISABLED (fallback to console only): " + e);
			fileIOEnabled = false;
			logOutput = null;
		}

		originalTrace = haxe.Log.trace;
		haxe.Log.trace = function(v:Dynamic, ?infos:haxe.PosInfos)
		{
			// Always call original trace first (console output)
			originalTrace(v, infos);

			// Only try file logging if enabled
			if (fileIOEnabled)
			{
				var fileName = (infos != null && infos.fileName != null) ? infos.fileName : "Unknown";
				var lineNumber = (infos != null) ? infos.lineNumber : 0;
				var msg = '[HAXE LOG] [$fileName:$lineNumber]: $v\n';
				appendGeneralLog(msg);
			}
		};
	}

	public static function appendGeneralLog(text:String)
	{
		if (!fileIOEnabled) return;
		
		try
		{
			if (logOutput != null)
			{
				logOutput.writeString(text);
				logOutput.flush();
			}
			else
			{
				var file = File.append(logPath, false);
				file.writeString(text);
				file.flush();
				file.close();
			}
		}
		catch (e:Dynamic)
		{
			// Disable file logging on failure, don't crash
			fileIOEnabled = false;
			logOutput = null;
			originalTrace("Failed to write to general log, disabling file logging: " + e);
		}
	}

	public static function logException(e:Dynamic, ?customMessage:String = "")
	{
		var stack = CallStack.toString(CallStack.exceptionStack());
		var fullLog = '\n[HAXE CRASH/ERROR] $customMessage\nException: $e\nCallStack:\n$stack\n-------------------\n';

		// Always log to console
		originalTrace(fullLog);

		if (!fileIOEnabled) return;

		try
		{
			var file = File.write(crashPath, false);
			file.writeString(fullLog);
			file.flush();
			file.close();
		}
		catch (err:Dynamic)
		{
			fileIOEnabled = false;
			originalTrace("Failed to write crash file, disabling file logging: " + err);
		}

		appendGeneralLog(fullLog);
	}

	public static function protect(action:Void->Void, ?fallbackState:CitroState)
	{
		try
		{
			action();
		}
		catch (e:Dynamic)
		{
			logException(e, "Runtime Crash Caught!");

			try
			{
				var menuState:CitroState = fallbackState != null ? fallbackState : new MenuState();
				CitroG.switchState(menuState);
			}
			catch (switchErr:Dynamic)
			{
				appendGeneralLog("Critical Error: Failed to switch back to menu state: " + switchErr);
			}
		}
	}
}
#end
