package mobile.backend;

class MobileData
{
	public static var actionModes:Map<String, Dynamic> = new Map();
	public static var dpadModes:Map<String, Dynamic> = new Map();

	public static var save:CitroSave;

	public static function init()
	{
		save = CitroG.save;
		readDirectory(Paths.mobile('MobileButton/DPadModes'), dpadModes);
		readDirectory(Paths.mobile('MobileButton/ActionModes'), actionModes);
	}

	static function readDirectory(folder:String, map:Dynamic)
	{
		folder = folder.contains(':') ? folder.split(':')[1] : folder;
		for (file in readDirectoryPaths(folder))
		{
			var fileWithNoLib:String = file.contains(':') ? file.split(':')[1] : file;
			if (fileWithNoLib.endsWith('.json'))
			{
				file = Path.join([folder, Path.withoutDirectory(file)]);
				var str = sys.io.File.getContent(file);
				var json:Dynamic = haxe.Json.parse(str);
				var mapKey:String = Path.withoutDirectory(Path.withoutExtension(fileWithNoLib));
				map.set(mapKey, json);
			}
		}
	}

	static function readDirectoryPaths(directory:String):Array<String>
	{
		var dirs:Array<String> = [];
		// simplified for 3DS - just check local assets
		if (sys.FileSystem.exists(directory) && sys.FileSystem.isDirectory(directory))
		{
			for (file in sys.FileSystem.readDirectory(directory))
				dirs.push(file);
		}
		return dirs;
	}
}

typedef MobileButtonsData =
{
	buttons:Array<ButtonsData>
}

typedef ButtonsData =
{
	button:String,
	graphic:String,
	x:Float,
	y:Float,
	color:String,
	bg:String
}
