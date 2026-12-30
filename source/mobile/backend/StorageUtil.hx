package mobile.backend;

import haxe.io.Path;

/**
 * Storage utilities for Wii U / mobile compatibility on 3DS.
 * This is a simplified version for the 3DS port.
 */
class StorageUtil
{
	public static function getStorageDirectory():String
	{
		return Sys.getCwd();
	}

	public static function requestPermissions():Void
	{
		// No permissions needed on 3DS
	}

	public static function createDirectories(directory:String):Void
	{
		if (!sys.FileSystem.exists(directory))
			sys.FileSystem.createDirectory(directory);
	}

	public static function saveContent(fileName:String, fileData:String, ?alert:Bool = true):Void
	{
		var folder:String = Sys.getCwd() + 'saves/';
		try
		{
			if (!sys.FileSystem.exists(folder))
				sys.FileSystem.createDirectory(folder);
			sys.io.File.saveContent('$folder/$fileName', fileData);
		}
		catch (e:Dynamic)
			trace('$fileName couldn\'t be saved. (${e.message})');
	}

	public static function getCustomStorageDirectories(?doNotSeperate:Bool):Array<String>
	{
		return [];
	}
}
