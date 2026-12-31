package mobile.objects;

import citro.object.CitroSprite;
import citro.object.CitroText;

class MobilePad extends CitroSprite
{
	public var buttonUp:CitroSprite;
	public var buttonDown:CitroSprite;
	public var buttonLeft:CitroSprite;
	public var buttonRight:CitroSprite;
	public var buttonA:CitroSprite;
	public var buttonB:CitroSprite;

	public function new(?DPad:String = 'FULL', ?Action:String = 'A_B')
	{
		super(0, 0);
		scale.set(1, 1);
	}

	override public function update():Bool
	{
		super.update();
		return true;
	}
}
