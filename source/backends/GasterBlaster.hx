package backends;

import citro.object.CitroSprite;
import citro.object.CitroGroup;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import citro.backend.CitroColor;
import backends.Paths;
import backends.Global;
import states.PlayState;

class GasterBlaster extends CitroGroup
{
    var head:CitroSprite;
    var beam:CitroSprite;
    var target:CitroSprite;
    var fired:Bool = false;

    public function new(x:Float, y:Float, target:CitroSprite)
    {
        super();
        this.target = target;

        head = new CitroSprite(x, y);
        if (Paths.exists('images/sprites/gasterblaster.t3x'))
            head.loadGraphic(Paths.sprite('gasterblaster'));
        else
            head.makeGraphic(48, 48, CitroColor.WHITE);
        // CitroSprite doesn't have origin, use center offset in rendering
        add(head);

        var ang = Math.atan2(target.y - y, target.x - x) * 180 / Math.PI;
        head.angle = ang;
        CitroTimer.start(0.8, () -> fire(ang), 1);
    }

    function fire(ang:Float):Void
    {
        var rad = ang * Math.PI / 180;
        beam = new CitroSprite(head.x, head.y);
        beam.makeGraphic(4, 300, Global.CYAN);
        // CitroSprite doesn't have origin
        beam.angle = ang - 90;
        add(beam);

        CitroTimer.start(0.15, () ->
        {
            if (PlayState.instance.isDanmaku && CitroG.overlaps(PlayState.instance.heart, beam))
                PlayState.instance.handleOverlap(PlayState.instance.heart, beam);
            CitroTween.tweenObject(beam, {alpha: 0}, 0.4, {onComplete: () -> cleanup()});
        }, 1);
    }

    function cleanup():Void
    {
        CitroTween.tweenObject(head, {alpha: 0}, 0.3, {onComplete: () -> destroy()});
    }
}
