package backend;

import haxe.Json;

#if !wiiu
import haxe3ds.Env;
import haxe3ds.services.FS;
#end
import sys.FileSystem;
import sys.io.File;

/**
 * 3DS client preferences.
 */
class ClientPrefs {
	public function new() {}

	public static var data:ClientPrefs = null;

	public var downScroll:Bool = false;
	public var middleScroll:Bool = false;
	public var ghostTapping:Bool = true;
	public var flashing:Bool = true;
	public var framerate:Int = 60;
	public var showFPS:Bool = false;

	private static var path:String = "sdmc:/3ds/VsHaxeUT/prefs.json";

	public static function init():Void {
		if (data == null) data = new ClientPrefs();
		try {
			#if !wiiu
			#if IS_CIA
			if (FS.mountSaveData("sdmc", 16, 1).isFail()) {
				trace("Failed to mount save data");
			}
			#end
			#end

			if (FileSystem.exists(path)) {
				var content = File.getContent(path);
				if (content != null && content.length > 0) {
					var saved:Dynamic = Json.parse(content);
					data.downScroll = Reflect.hasField(saved, "downScroll") ? cast saved.downScroll : data.downScroll;
					data.middleScroll = Reflect.hasField(saved, "middleScroll") ? cast saved.middleScroll : data.middleScroll;
					data.ghostTapping = Reflect.hasField(saved, "ghostTapping") ? cast saved.ghostTapping : data.ghostTapping;
					data.flashing = Reflect.hasField(saved, "flashing") ? cast saved.flashing : data.flashing;
					data.framerate = Reflect.hasField(saved, "framerate") ? cast saved.framerate : data.framerate;
					data.showFPS = Reflect.hasField(saved, "showFPS") ? cast saved.showFPS : data.showFPS;
				}
			}
		} catch(e) {
			trace("Failed to load client prefs: " + e);
		}
	}

	public static function save():Void {
		try {
			var saved:Dynamic = {};
			saved.downScroll = data.downScroll;
			saved.middleScroll = data.middleScroll;
			saved.ghostTapping = data.ghostTapping;
			saved.flashing = data.flashing;
			saved.framerate = data.framerate;
			saved.showFPS = data.showFPS;
			File.saveContent(path, Json.stringify(saved));
			#if !wiiu
			#if IS_CIA
			FS.flushAndCommit();
			#end
			#end
		} catch(e) {
			trace("Failed to save client prefs: " + e);
		}
	}

	public static function getGameplaySetting(name:String, defaultValue:Dynamic):Dynamic {
		switch (name) {
			case "downScroll": return data.downScroll;
			case "middleScroll": return data.middleScroll;
			case "ghostTapping": return data.ghostTapping;
			case "flashing": return data.flashing;
			case "framerate": return data.framerate;
			case "showFPS": return data.showFPS;
			default: return defaultValue;
		}
	}
}
