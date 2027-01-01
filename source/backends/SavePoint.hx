package backends;

import states.OverworldState;
import citro.object.CitroSprite;
import citro.object.CitroObject;
import citro.object.CitroText;
import citro.backend.CitroColor;
import backends.Paths;

class SavePoint extends CitroSprite
{
    public var isSaving:Bool = false;
    var phase:Int = 0;

    var spriteFrames:Array<String>;
    var fIdx:Int = 0; var fTimer:Float = 0; var fDelay:Float = 1/6;
    var anchorX:Float;
    var anchorY:Float;
    var box:CitroObject;
    var dialogText:CitroText;
    var txtNameLV:CitroText;
    var txtTime:CitroText;
    var optContinue:CitroText;
    var optReturn:CitroText;
    var selHeart:CitroSprite;
    var sel:Int = 0;
    var isActive:Bool = true;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        anchorX = x; anchorY = y;
        spriteFrames = [Paths.sprite('savepoint_0'), Paths.sprite('savepoint_1')];
        loadGraphic(spriteFrames[0]);
        scale.set(2, 2);
        reposition();
        isActive = true;
    }

    function reposition():Void
    {
        x = anchorX - width / 2;
        y = anchorY - height;
    }

    public function nearPlayer():Bool
    {
        var p = OverworldState.instance.player;
        if (p == null) return false;
        var dx = anchorX - (p.x + p.width / 2);
        var dy = (anchorY - height / 2) - (p.y + p.height / 2);
        return Math.sqrt(dx * dx + dy * dy) < 40;
    }

    override public function update():Bool
    {
        super.update();
        fTimer += 1/60.0;
        if (fTimer >= fDelay)
        {
            fTimer = 0; fIdx = 1 - fIdx;
            loadGraphic(spriteFrames[fIdx]);
            reposition();
        }
        return true;
    }

    public function startSaving():Void
    {
        isSaving = true;
        OverworldState.instance.dialogue.play([
            "* The power of the save point fills you with determination."
        ], null, 'save', () -> {
            SaveSystem.saveGame();
            isSaving = false;
        });
    }
}
