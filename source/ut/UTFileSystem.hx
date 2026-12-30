package ut;

using StringTools;

/**
 * Unified file system class for 3DS.
 */
class UTFileSystem {
	static function cwd(path:String):String {
		if (path.startsWith(Sys.getCwd()))
			return path;
		else
			return Sys.getCwd() + path;
	}

	public static function exists(path:String):Bool {
		#if sys
		if (sys.FileSystem.exists(cwd(path)))
			return true;
		#end
		return false;
	}

	public static function rename(path:String, newPath:String):Void {
		#if sys
		if (sys.FileSystem.exists(cwd(path)))
			sys.FileSystem.rename(cwd(path), cwd(newPath));
		#end
	}

	public static function stat(path:String):Dynamic {
		#if sys
		return sys.FileSystem.stat(cwd(path));
		#else
		return null;
		#end
	}

	public static function getBitmapData(path:String):Dynamic {
		#if sys
		if (sys.FileSystem.exists(cwd(path)))
			return null; // not needed for 3DS
		#end
		return null;
	}

	public static function fullPath(path:String):String {
		#if sys
		return sys.FileSystem.fullPath(path);
		#else
		return path;
		#end
	}

	public static function absolutePath(path:String):String {
		#if sys
		return sys.FileSystem.absolutePath(path);
		#else
		return path;
		#end
	}

	public static function isDirectory(path:String):Bool {
		#if sys
		if (sys.FileSystem.exists(cwd(path)) && sys.FileSystem.isDirectory(cwd(path)))
			return true;
		#end
		return false;
	}

	public static function createDirectory(path:String):Void {
		#if sys
		if (!sys.FileSystem.exists(cwd(path)))
			sys.FileSystem.createDirectory(cwd(path));
		#end
	}

	public static function deleteFile(path:String):Void {
		#if sys
		if (sys.FileSystem.exists(cwd(path)) && !sys.FileSystem.isDirectory(cwd(path)))
			sys.FileSystem.deleteFile(cwd(path));
		#end
	}

	public static function deleteDirectory(path:String):Void {
		#if sys
		if (sys.FileSystem.exists(cwd(path)) && sys.FileSystem.isDirectory(cwd(path)))
			sys.FileSystem.deleteDirectory(cwd(path));
		#end
	}

	public static function readDirectory(path:String):Array<String> {
		#if sys
		if (sys.FileSystem.exists(path) && sys.FileSystem.isDirectory(path))
			return sys.FileSystem.readDirectory(path);
		#end
		return [];
	}
}
