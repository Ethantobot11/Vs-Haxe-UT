package backends;

import citro.object.CitroSprite;
import citro.object.CitroGroup;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import citro.backend.CitroColor;
import states.PlayState;

class GasterBlaster extends CitroGroup
{
    var head:CitroSprite;
    var beam:CitroSprite;
    var target:CitroSprite;
    var fired:Bool = false;

    public function new(x:Float, y:Float, target:CitroSprite)
    {
        super(x, y);
        this.target = target;

        head = new CitroSprite(x, y);
        if (Paths.exists('gasterblaster.t3x'))
            head.loadGraphic(Paths.sprite('gasterblaster'));
        else
            head.makeGraphic(48, 48, CitroColor.WHITE);
        head.origin.set(head.width / 2, head.height / 2);
        head.scrollFactor.set();
        add(head);

        var ang = Math.atan2(target.y - y, target.x - x) * 180 / Math.PI;
        head.angle = ang;
        new CitroTimer().start(0.8, function(t) fire(ang), 1);
    }

    function fire(ang:Float):Void
    {
        var rad = ang * Math.PI / 180;
        beam = new CitroSprite(head.x, head.y);
        beam.makeGraphic(4, 800, Global.CYAN);
        beam.origin.set(2, 0);
        beam.angle = ang - 90;
        beam.scrollFactor.set();
        add(beam);

        new CitroTimer().start(0.15, function(t)
        {
            if (PlayState.instance.isDanmaku && CitroG.overlaps(PlayState.instance.heart, beam))
                PlayState.instance.handleOverlap(PlayState.instance.heart, beam);
            CitroTween.tween(beam, {alpha: 0}, 0.4, {onComplete: function(_) cleanup()});
        }, 1);
    }

    function cleanup():Void
    {
        CitroTween.tween(head, {alpha: 0}, 0.3, {onComplete: function(_) destroy()});
    }
}
