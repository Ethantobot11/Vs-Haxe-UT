package mobile.objects;

import citro.object.CitroSprite;

class MobileButton extends CitroSprite
{
	public static inline var NORMAL:Int = 0;
	public static inline var HIGHLIGHT:Int = 1;
	public static inline var PRESSED:Int = 2;

	public var tag:String;
	public var status(default, set):Int;

	public function new(X:Float = 0, Y:Float = 0)
	{
		super(X, Y);
		status = NORMAL;
	}

	override public function update():Bool
	{
		super.update();
		return true;
	}

	public function set_label(label:CitroText):CitroText
	{
		return label;
	}
	public function set_status(Value:Int):Int { status = Value; return status; }
}
