package backends;

import citro.object.CitroSprite;
import citro.object.CitroGroup;
import citro.backend.CitroColor;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import states.PlayState;

typedef MonsterData = {
    name: String, health: Int, maxHealth: Int,
    attack: Int, defense: Int, xpReward: Int, goldReward: Int
}

class Sans extends CitroGroup
{
    public var data(default, null):MonsterData;
    public var body:CitroSprite;
    public var head:CitroSprite;
    public var torso:CitroSprite;
    public var legs:CitroSprite;
    public var speech:SpeechBubble;

    var headBaseX:Float;
    var headBaseY:Float;
    var bodyBaseX:Float;
    var bodyBaseY:Float;
    var t:Float = 0;
    var lines:Array<String> = [
        "you look like you're\nhaving a bad time.",
        "heh. you're still\ntrying?",
        "i'm not mad.\ni'm just disappointed.",
        "don't you have\nsomething better\nto do?",
        "this is where\nyou turn back.",
        "you really thought\nyou could beat me?",
        "heh heh heh...",
        "let's pick up\nwhere we left off."
    ];

    public function new(x:Float = 0, y:Float = 0, name:String)
    {
        super();

        body = new CitroSprite(x, y + 25);
        body.loadGraphic(Paths.sprite('SansBody/Sans_Body'));
        body.scale.set(2, 2);
        add(body);

        torso = new CitroSprite(x, y + 45);
        torso.loadGraphic(Paths.sprite('SansTorso/Default/000'));
        torso.scale.set(2, 2);
        add(torso);

        legs = new CitroSprite(x, y + 95);
        legs.loadGraphic(Paths.sprite('SansLegs/Standing/000'));
        legs.scale.set(2, 2);
        add(legs);

        head = new CitroSprite(x, y);
        head.loadGraphic(Paths.sprite('SansHead/Default/000'));
        head.scale.set(2, 2);
        add(head);

        scale.set(2, 2);

        data = {
            name: name, health: 200, maxHealth: 200,
            attack: 0, defense: 0, xpReward: 0, goldReward: 0
        };

        headBaseX = head.x; headBaseY = head.y;
        bodyBaseX = torso.x; bodyBaseY = torso.y;
        speech = new SpeechBubble(this);
    }

    public function setExpression(expr:String):Void
    {
        head.loadGraphic(Paths.sprite('SansHead/' + expr + '/000'));
    }

    public function sayRandom(?callback:Void->Void):Void
    {
        var msg = lines[Std.int(Math.random() * lines.length)];
        speech.say(msg, null, 'txt-sans', callback);
    }

    public function stopTalking():Void
    {
        speech.hide();
    }

    override public function update():Bool
    {
        super.update();
        t += 1/60.0;

        torso.y = bodyBaseY + Math.sin(t * 1.0 * Math.PI * 2) * 2.0;
        head.y = headBaseY + Math.sin((t + 0.1) * 1.0 * Math.PI * 2) * 2.0;
        var jitter = Math.sin(t * 6.0) * 0.4;
        torso.x = bodyBaseX + jitter;
        head.x = headBaseX + jitter * 0.6;
        return true;
    }
}
