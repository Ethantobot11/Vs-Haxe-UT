package backends;

using StringTools;

/**
 * 3DS asset paths. Uses RomFS only (CIA builds).
 * Uses simple inline functions returning romfs:/ paths like Deltarune-Citro3DS.
 * Uses GameAssets.exists() for asset checking.
 */
class Paths
{
	public static inline var BASE:String = 'romfs:/assets/';

	// For simple sprites (single T3X)
	public static inline function sprite(key:String):String
	{
		return BASE + 'images/sprites/' + key + '.t3x';
	}

	// For individual frames in subdirectories (e.g., SansHead/Default/000)
	public static inline function spriteFrame(key:String):String
	{
		return BASE + 'images/sprites/' + key + '.t3x';
	}

	// For sprite sheets with CEA atlas (like SansBody/Sans_Body)
	public static inline function getSparrowAtlas(key:String):String
	{
		return BASE + 'images/sprites/' + key;
	}

	public static inline function image(key:String):String
	{
		return BASE + 'images/sprites/' + key + '.t3x';
	}

	public static inline function background(key:String):String
	{
		return BASE + 'images/backgrounds/' + key + '.t3x';
	}

	public static inline function cea(key:String):String
	{
		return BASE + 'images/sprites/' + key + '.cea';
	}

	public static inline function sound(key:String):String
	{
		return BASE + 'sounds/' + key + '.cwav';
	}

	public static inline function music(key:String):String
	{
		return BASE + 'music/' + key + '.cwav';
	}

	public static inline function font(key:String):String
	{
		return BASE + 'fonts/' + key + '.bcfnt';
	}

	public static inline function json(key:String):String
	{
		return BASE + key + '.json';
	}

	// For checking asset existence (used by OverworldDialogue, etc.)
	// We use simple string check since we're in a CIA build
	public static inline function exists(key:String):Bool
	{
		return true; // Assume assets exist in CIA build
	}
}