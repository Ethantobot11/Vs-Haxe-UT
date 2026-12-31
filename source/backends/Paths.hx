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
		for (folder in ModManager.activePaths()) {
			final p:String = folder + key;
			if (sys.FileSystem.exists(p)) return p;
		}
		final b:String = BASE + key;
		if (sys.FileSystem.exists(b)) return b;
		for (base in EXTRA_BASES) {
			final p:String = base + key;
			if (sys.FileSystem.exists(p)) return p;
		}
		for (base in SD_BASES) {
			final p:String = base + key;
			if (sys.FileSystem.exists(p)) return p;
		}
		#end
		return null;
	}

	public static function getPath(key:String):String
	{
		final r:Null<String> = resolve(key);
		return r != null ? r : BASE + key;
	}

	public static function exists(key:String):Bool
	{
		return resolve(key) != null;
	}

	public static function image(key:String):String return getPath('images/' + key + '.t3x');
	public static function background(key:String):String return getPath('images/backgrounds/' + key + '.t3x');
	public static function cea(key:String):String return getPath('images/' + key + '.cea');
	public static function sound(key:String):String return getPath('sounds/' + key + '.cwav');
	public static function music(key:String):String return getPath('music/' + key + '.cwav');
	public static function font(key:String):String return getPath('fonts/' + key);
	public static function json(key:String):String return getPath(key + '.json');
	
	/** Alias for image() - used by game code for sprite loading */
	public static function sprite(key:String):String return image(key);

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
