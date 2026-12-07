package backends;

import flixel.FlxSprite;
import flixel.FlxG;
import flixel.addons.display.shapes.FlxShapeBox;
import flixel.addons.text.FlxTypeText;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.display.JointStyle;
import states.OverworldState;

class SavePoint extends FlxSprite
{
    public var isSaving:Bool = false;
    var phase:Int = 0;

    var spriteFrames:Array<String>;
    var fIdx:Int = 0; var fTimer:Float = 0; var fDelay:Float = 1/6;

    var box:FlxShapeBox;
    var dialogText:FlxTypeText;
    var optSave:FlxText; var optReturn:FlxText; var selHeart:FlxSprite;
    var sel:Int = 0;
    var boxH:Float = 135;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        spriteFrames = [Paths.sprite('savepoint_0'), Paths.sprite('savepoint_1')];
        loadGraphic(spriteFrames[0]);
        origin.set(Std.int(width/2), Std.int(height));
        scrollFactor.set();
        active = true;
    }

    public function nearPlayer():Bool
    {
        var p = OverworldState.instance.player;
        if (p == null) return false;
        var dx = x - (p.x + p.width/2);
        var dy = y - (p.y + p.height/2);
        return Math.sqrt(dx*dx + dy*dy) < 40;
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);
        fTimer += elapsed;
        if (fTimer >= fDelay) { fTimer = 0; fIdx = 1 - fIdx; loadGraphic(spriteFrames[fIdx]); origin.set(Std.int(width/2), Std.int(height)); }

        var confirm = FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonA.justPressed #end;

        if (phase == 0)
        {
            if (nearPlayer() && confirm) startText();
        }
        else if (phase == 1)
        {
            if (confirm) startMenu();
        }
        else if (phase == 2)
        {
            var left  = FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonLeft.justPressed #end;
            var right = FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonRight.justPressed #end;
            if (left || right) { sel = 1 - sel; FlxG.sound.play(Paths.sound('menumove')); updateMenu(); }
            if (confirm) {
                if (sel == 0) { SaveSystem.saveGame(); FlxG.sound.play(Paths.sound('save')); }
                else FlxG.sound.play(Paths.sound('menumove'));
                close();
            }
        }
    }

    function buildBox()
    {
        var bw = 570;
        var bx = Std.int((FlxG.width - bw)/2), by = 250;
        box = new FlxShapeBox(bx, by, bw, boxH, {thickness:6, jointStyle:JointStyle.MITER, color:FlxColor.WHITE}, FlxColor.BLACK);
        box.scrollFactor.set();
        FlxG.state.add(box);

        dialogText = new FlxTypeText(bx+14, by+14, bw-28, '', 32, true);
        dialogText.font = Paths.font('DTM-Mono');
        dialogText.color = FlxColor.WHITE;
        dialogText.scrollFactor.set();
        FlxG.state.add(dialogText);
    }

    function startText()
    {
        isSaving = true; phase = 1;
        buildBox();
        dialogText.resetText('* The power of the save point fills you with determination.');
        dialogText.sounds = [FlxG.sound.load(Paths.sound('txt2'), 0.86)];
        dialogText.start(0.04, true);
    }

    function startMenu()
    {
        phase = 2; sel = 0;
        Global.hp = Global.maxHp;
        dialogText.resetText('* NAME: ' + Global.name + '\n* LV: ' + Global.lv + '\n* TIME: ' + Global.formatTime());
        dialogText.skip();

        var bx = box.x, by = box.y;
        optSave   = mkOpt(bx + 60,  by + boxH - 40, 'SAVE');
        optReturn = mkOpt(bx + 300, by + boxH - 40, 'RETURN');
        FlxG.state.add(optSave); FlxG.state.add(optReturn);

        selHeart = new FlxSprite(0,0, Paths.sprite('heart'));
        selHeart.color = FlxColor.RED; selHeart.scale.set(0.8,0.8); selHeart.updateHitbox();
        selHeart.scrollFactor.set(); FlxG.state.add(selHeart);
        updateMenu();
    }

    function mkOpt(x:Float, y:Float, t:String):FlxText
    {
        var o = new FlxText(x, y, 0, t, 28);
        o.font = Paths.font('DTM-Mono'); o.scrollFactor.set();
        return o;
    }

    function updateMenu()
    {
        optSave.color = sel==0 ? FlxColor.RED : FlxColor.WHITE;
        optReturn.color = sel==1 ? FlxColor.RED : FlxColor.WHITE;
        var target = sel==0 ? optSave : optReturn;
        selHeart.x = target.x - selHeart.width - 8;
        selHeart.y = target.y + (target.height/2) - (selHeart.height/2);
    }

    function close()
    {
        FlxG.state.remove(box, true); FlxG.state.remove(dialogText, true);
        if (optSave != null) FlxG.state.remove(optSave, true);
        if (optReturn != null) FlxG.state.remove(optReturn, true);
        if (selHeart != null) FlxG.state.remove(selHeart, true);
        box = null; dialogText = null; optSave = null; optReturn = null; selHeart = null;
        phase = 0; isSaving = false;
    }
}