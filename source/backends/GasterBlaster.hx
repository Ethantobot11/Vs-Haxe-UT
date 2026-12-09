package backends;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.util.FlxCollision;
import states.PlayState;

class GasterBlaster extends FlxSpriteGroup
{
    var head:FlxSprite;
    var beam:FlxSprite;
    var target:FlxSprite;
    var fired:Bool = false;

    public function new(x:Float, y:Float, target:FlxSprite)
    {
        super(x, y);
        this.target = target;

        head = new FlxSprite(x, y);
        if (openfl.utils.Assets.exists(Paths.sprite('gasterblaster')))
            head.loadGraphic(Paths.sprite('gasterblaster'));
        else
            head.makeGraphic(48, 48, FlxColor.WHITE);
        head.origin.set(head.width / 2, head.height / 2);
        head.scrollFactor.set();
        add(head);

        var ang = Math.atan2(target.y - y, target.x - x) * 180 / Math.PI;
        head.angle = ang;
        new FlxTimer().start(0.8, function(t) fire(ang), 1);
    }

    function fire(ang:Float):Void
    {
        var rad = ang * Math.PI / 180;
        beam = new FlxSprite(head.x, head.y);
        beam.makeGraphic(4, 800, Global.CYAN);
        beam.origin.set(2, 0);
        beam.angle = ang - 90;
        beam.scrollFactor.set();
        add(beam);

        new FlxTimer().start(0.15, function(t)
        {
            if (PlayState.instance.isDanmaku && FlxCollision.pixelPerfectCheck(PlayState.instance.heart, beam))
                PlayState.instance.handleOverlap(PlayState.instance.heart, beam);
            FlxTween.tween(beam, {alpha: 0}, 0.4, {onComplete: function(_) cleanup()});
        }, 1);
    }

    function cleanup():Void
    {
        FlxTween.tween(head, {alpha: 0}, 0.3, {onComplete: function(_) destroy()});
    }
}