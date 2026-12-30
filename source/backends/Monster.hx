package backends;

import backends.Paths;
import citro.object.CitroGroup;
import haxe.Json;

typedef MonsterData =
{
	name:String,
	health:Int,
	maxHealth:Int,
	attack:Float,
	defense:Float,
	xpReward:Int,
	goldReward:Int
};

class Monster extends CitroGroup
{
	public var data(default, null):MonsterData;

	public function new(x:Float = 0, y:Float = 0, name:String):Void
	{
		super(x, y);
		data = {
			name: name,
			health: 200,
			maxHealth: 200,
			attack: 0,
			defense: 0,
			xpReward: 0,
			goldReward: 0
		};
	}
}
