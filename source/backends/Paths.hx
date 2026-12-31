package backends;

using StringTools;

/**
 * 3DS asset paths. Uses RomFS for CIA builds, SD card for 3DSX.
 */
class Paths
{
	public static inline var BASE:String = 'romfs:/assets/';

	public static var SD_BASES:Array<String> = [
		'sdmc:/3ds/VsHaxeUT/romfs/assets/',
		'sdmc:/3ds/VsHaxeUT/assets/',
		'sdmc:/VsHaxeUT/assets/'
	];

	public static var EXTRA_BASES:Array<String> = [
		'romfs:/assets/images/',
		'sdmc:/3ds/VsHaxeUT/romfs/assets/images/',
		'sdmc:/3ds/VsHaxeUT/assets/images/',
		'sdmc:/VsHaxeUT/assets/images/'
	];

	static var AUDIO_EXTS:Array<String> = ['.cwav'];

	public static function resolve(key:String):Null<String>
	{
		#if sys
		trace('[Paths] Resolving: ' + key);
		
		for (folder in ModManager.activePaths()) {
			final p:String = folder + key;
			trace('[Paths] Checking mod path: ' + p);
			if (sys.FileSystem.exists(p)) {
				trace('[Paths] FOUND in mod path: ' + p);
				return p;
			}
		}
		
		final b:String = BASE + key;
		trace('[Paths] Checking BASE: ' + b);
		if (sys.FileSystem.exists(b)) {
			trace('[Paths] FOUND in BASE: ' + b);
			return b;
		}
		
		for (base in EXTRA_BASES) {
			final p:String = base + key;
			trace('[Paths] Checking EXTRA_BASE: ' + p);
			if (sys.FileSystem.exists(p)) {
				trace('[Paths] FOUND in EXTRA_BASE: ' + p);
				return p;
			}
		}
		
		for (base in SD_BASES) {
			final p:String = base + key;
			trace('[Paths] Checking SD_BASE: ' + p);
			if (sys.FileSystem.exists(p)) {
				trace('[Paths] FOUND in SD_BASE: ' + p);
				return p;
			}
		}
		#end
		
		trace('[Paths] NOT FOUND: ' + key + ' (returning default: ' + BASE + key + ')');
		return null;
	}

	public static function getPath(key:String):String
	{
		final r:Null<String> = resolve(key);
		final result = r != null ? r : BASE + key;
		trace('[Paths] getPath("' + key + '") -> ' + result);
		return result;
	}

	public static function exists(key:String):Bool
	{
		return resolve(key) != null;
	}

	public static function image(key:String):String {
		var result = getPath('images/' + key + '.t3x');
		trace('[Paths] image("' + key + '") -> ' + result);
		return result;
	}
	
	public static function background(key:String):String {
		var result = getPath('images/backgrounds/' + key + '.t3x');
		trace('[Paths] background("' + key + '") -> ' + result);
		return result;
	}
	
	public static function cea(key:String):String {
		var result = getPath('images/' + key + '.cea');
		trace('[Paths] cea("' + key + '") -> ' + result);
		return result;
	}
	
	public static function sound(key:String):String {
		var result = getPath('sounds/' + key + '.cwav');
		trace('[Paths] sound("' + key + '") -> ' + result);
		return result;
	}
	
	public static function music(key:String):String {
		var result = getPath('music/' + key + '.cwav');
		trace('[Paths] music("' + key + '") -> ' + result);
		return result;
	}
	
	public static function font(key:String):String {
		var result = getPath('fonts/' + key);
		trace('[Paths] font("' + key + '") -> ' + result);
		return result;
	}
	
	public static function json(key:String):String {
		var result = getPath(key + '.json');
		trace('[Paths] json("' + key + '") -> ' + result);
		return result;
	}
	
	/** Alias for image() - used by game code for sprite loading */
	public static function sprite(key:String):String {
		var result = image(key);
		trace('[Paths] sprite("' + key + '") -> ' + result);
		return result;
	}

	public static function formatSong(song:String):String {
		return song.toLowerCase().replace(' ', '-');
	}

	static function roots():Array<String> {
		final r:Array<String> = ModManager.activePaths().copy();
		r.push(BASE);
		for (base in EXTRA_BASES) r.push(base);
		for (base in SD_BASES) r.push(base);
		return r;
	}

	public static function readDirectory(key:String):Array<String> {
		final out:Array<String> = [];
		#if sys
		for (root in roots()) {
			final d:String = root + key;
			if (sys.FileSystem.exists(d) && sys.FileSystem.isDirectory(d)) {
				for (f in sys.FileSystem.readDirectory(d)) {
					if (out.indexOf(f) == -1) out.push(f);
				}
			}
		}
		#end
		return out;
	}

	public static function listFiles(key:String, ext:String):Array<String> {
		final out:Array<String> = [];
		final seen:Map<String, Bool> = new Map();
		#if sys
		for (root in roots()) {
			final d:String = root + key;
			if (!sys.FileSystem.exists(d) || !sys.FileSystem.isDirectory(d)) continue;
			for (f in sys.FileSystem.readDirectory(d)) {
				if (!f.toLowerCase().endsWith(ext) || seen.exists(f)) continue;
				seen.set(f, true);
				out.push(d + '/' + f);
			}
		}
		#end
		return out;
	}
}
