package ut;

using StringTools;

/**
 * Unified file class for 3DS.
 */
class UTFile {
	static function cwd(path:String):String {
		if (path.startsWith(Sys.getCwd()))
			return path;
		else
			return Sys.getCwd() + path;
	}

	public static function getContent(path:String):String {
		#if sys
		if (sys.FileSystem.exists(cwd(path)))
			return sys.io.File.getContent(cwd(path));
		#end
		return "";
	}

	public static function getBytes(path:String):haxe.io.Bytes {
		#if sys
		if (sys.FileSystem.exists(cwd(path)))
			return sys.io.File.getBytes(cwd(path));
		#end
		return null;
	}

	public static function saveContent(path:String, content:String):Void {
		#if sys
		sys.io.File.saveContent(cwd(path), content);
		#end
	}

	public static function saveBytes(path:String, bytes:haxe.io.Bytes):Void {
		#if sys
		sys.io.File.saveBytes(cwd(path), bytes);
		#end
	}

	public static function read(path:String, binary:Bool = true):Null<sys.io.FileInput> {
		#if sys
		return sys.io.File.read(cwd(path), binary);
		#else
		return null;
		#end
	}

	public static function write(path:String, binary:Bool = true):Null<sys.io.FileOutput> {
		#if sys
		return sys.io.File.write(cwd(path), binary);
		#else
		return null;
		#end
	}

	public static function append(path:String, binary:Bool = true):Null<sys.io.FileOutput> {
		#if sys
		return sys.io.File.append(cwd(path), binary);
		#else
		return null;
		#end
	}

	public static function update(path:String, binary:Bool = true):Null<sys.io.FileOutput> {
		#if sys
		return sys.io.File.update(cwd(path), binary);
		#else
		return null;
		#end
	}

	public static function copy(srcPath:String, dstPath:String):Void {
		#if sys
		sys.io.File.copy(cwd(srcPath), cwd(dstPath));
		#end
	}

	public static function getBitmapData(path:String):Dynamic {
		#if sys
		if (sys.FileSystem.exists(cwd(path)))
			return null;
		#end
		return null;
	}
}
