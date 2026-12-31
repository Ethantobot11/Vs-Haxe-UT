package backends;

import citro.object.CitroGroup;
import citro.object.CitroSprite;
import backends.Paths;

class Attack extends CitroGroup
{
	public var AttackImage:CitroSprite;
	public var AttackHitbox:CitroSprite;
	public function new(sprite:String, x:Float, y:Float, scale:Float, ?customScale:Int)
	{
		super();

		AttackImage = new CitroSprite(x, y);
		AttackImage.loadGraphic(Paths.sprite(sprite));
		AttackImage.scale.set(scale, scale);
		add(AttackImage);

		var customWidth = Std.int(AttackImage.width);
		var customHeight = Std.int(AttackImage.height);

		AttackHitbox = new CitroSprite(x, y);
		AttackHitbox.makeGraphic(customWidth, customHeight, citro.backend.CitroColor.WHITE);
		AttackHitbox.alpha = 0.4;
		add(AttackHitbox);

		AttackImage.scale.y += customScale;
		AttackHitbox.scale.y += customScale;
	}

	public function createAttack(sprite:String, x:Float, y:Float, scale:Float, ?customWidth:Int, ?customHeight:Int) {
		// placeholder
	}
}
