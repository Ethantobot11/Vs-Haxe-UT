package backends;

using StringTools;

import openfl.utils.Assets;

/**
 * 3DS asset paths. Uses RomFS only (CIA builds).
 * Follows original repo patterns but adapted for T3X/CEA format.
 * Uses Assets.exists() for asset checking like original repo.
 */
class Paths
{
	public static inline var BASE:String = 'romfs:/assets/';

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
		// Use Assets.exists() like original repo for CIA builds
		return Assets.exists(BASE + key);
	}

	// For sprite sheets with CEA atlas (like SansBody/Sans_Body)
	public static function getSparrowAtlas(key:String):String
	{
		// Returns base path for CEA loading - Citro handles CEA loading internally
		var result = getPath('images/sprites/' + key);
		trace('[Paths] getSparrowAtlas("' + key + '") -> ' + result);
		return result;
	}

	public static function image(key:String):String {
		var result = getPath('images/sprites/' + key + '.t3x');
		trace('[Paths] image("' + key + '") -> ' + result);
		return result;
	}
	
	public static function background(key:String):String {
		var result = getPath('images/backgrounds/' + key + '.t3x');
		trace('[Paths] background("' + key + '") -> ' + result);
		return result;
	}
	
	public static function cea(key:String):String {
		var result = getPath('images/sprites/' + key + '.cea');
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
		var result = getPath('fonts/' + key + '.ttf');
		trace('[Paths] font("' + key + '") -> ' + result);
		return result;
	}
	
	public static function json(key:String):String {
		var result = getPath(key + '.json');
		trace('[Paths] json("' + key + '") -> ' + result);
		return result;
	}
	
	/** For simple sprites (single T3X) */
	public static function sprite(key:String):String {
		var result = getPath('images/sprites/' + key + '.t3x');
		trace('[Paths] sprite("' + key + '") -> ' + result);
		return result;
	}
	
	/** For individual frames in subdirectories (e.g., SansHead/Default/000) */
	public static function spriteFrame(key:String):String {
		var result = getPath('images/sprites/' + key + '.t3x');
		trace('[Paths] spriteFrame("' + key + '") -> ' + result);
		return result;
	}

	/** For simple sprites (single T3X) */
	public static function sprite(key:String):String {
		var result = getPath('images/sprites/' + key + '.t3x');
		trace('[Paths] sprite("' + key + '") -> ' + result);
		return result;
	}

	public static function formatSong(song:String):String {
		return song.toLowerCase().replace(' ', '-');
	}

	static function roots():Array<String> {
		final r:Array<String> = ModManager.activePaths().copy();
		r.push(BASE);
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
	
	public static function getSparrowAtlas(key:String):flixel.graphics.frames.FlxAtlasFrames
	{
		return flixel.graphics.frames.FlxAtlasFrames.fromSparrow(sprite(key), spriteXml(key));
	}
	
	public static function spriteXml(key:String):String {
		var result = getPath('images/sprites/' + key + '.xml');
		trace('[Paths] spriteXml("' + key + '") -> ' + result);
		return result;
	}
}
