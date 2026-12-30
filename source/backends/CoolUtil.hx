package backends;

import citro.backend.CitroColor;
import citro.CitroG;
using StringTools;

class CoolUtil
{
	inline public static function quantize(f:Float, snap:Float){
		// changed so this actually works lol
		var m:Float = Math.fround(f * snap);
		trace(snap);
		return (m / snap);
	}

	inline public static function boundTo(value:Float, min:Float, max:Float):Float {
		return Math.max(min, Math.min(max, value));
	}

	public static function coolTextFile(path:String):Array<String>
	{
		var daList:String = null;
		// Use Citro asset loading via Paths
		if (sys.FileSystem.exists(path)) daList = sys.io.File.getContent(path);

		return daList != null ? listFromString(daList) : [];
	}

	public static function listFromString(string:String):Array<String>
	{
		var daList:Array<String> = [];
		daList = string.trim().split('\n');

		for (i in 0...daList.length)
		{
			daList[i] = daList[i].trim();
		}

		return daList;
	}

	public static function numberArray(max:Int, ?min = 0):Array<Int>
	{
		var dumbArray:Array<Int> = [];
		for (i in min...max)
		{
			dumbArray.push(i);
		}
		return dumbArray;
	}

	public static function browserLoad(site:String) {
		#if linux
		Sys.command('/usr/bin/xdg-open', [site]);
		#else
		CitroG.openURL(site);
		#end
	}

	public static function getSavePath(folder:String = 'ArkoseLabs'):String {
		// Citro doesn't use FlxG.stage, just return folder
		return folder;
	}

	inline public static function colorFromString(color:String):CitroColor
	{
		var hideChars = ~/[\t\n\r]/;
		var color:String = hideChars.split(color).join('').trim();
		if(color.startsWith('0x')) color = color.substring(color.length - 6);

		// Parse hex color manually
		if (color.length == 6) {
			return Std.parseInt('0xFF' + color);
		}
		return CitroColor.WHITE;
	}
	
	public static function floorDecimal(value:Float, decimals:Int):Float
	{
		if(decimals < 1)
			return Math.floor(value);

		var tempMult:Float = 1;
		for (i in 0...decimals)
			tempMult *= 10;

		var newValue:Float = Math.floor(value * tempMult);
		return newValue / tempMult;
	}
	
	public static function showPopUp(message:String, title:String):Void
	{
		// Show a popup via Citro trace/log for now
		trace('$title: $message');
	}
}
