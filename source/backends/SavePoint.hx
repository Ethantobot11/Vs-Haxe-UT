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
    var anchorX:Float; 
    var anchorY:Float;
    var box:FlxShapeBox;
    var dialogText:FlxTypeText;
    var txtNameLV:FlxText;
    var txtTime:FlxText;
    var optContinue:FlxText;
    var optReturn:FlxText;
    var selHeart:FlxSprite;
    var sel:Int = 0;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        anchorX = x; anchorY = y;
        spriteFrames = [Paths.sprite('savepoint_0'), Paths.sprite('savepoint_1')];
        loadGraphic(spriteFrames[0]);
        scale.set(2, 2);
        reposition();
        //scrollFactor.set();
        active = true;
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

    override public function update(elapsed:Float)
    {
        super.update(elapsed);
        fTimer += elapsed;
        if (fTimer >= fDelay)
        {
            fTimer = 0; fIdx = 1 - fIdx;
            loadGraphic(spriteFrames[fIdx]);
            reposition();
        }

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
            if (confirm)
            {
                if (sel == 0) { SaveSystem.saveGame(); FlxG.sound.play(Paths.sound('save')); }
                else FlxG.sound.play(Paths.sound('menumove'));
                close();
            }
        }
    }

    function startText():Void
    {
        isSaving = true; phase = 1;

        var bw = 570, bh = 135;
        var bx = Std.int((FlxG.width - bw)/2), by = 250;
        box = new FlxShapeBox(bx, by, bw, bh, {thickness:6, jointStyle:JointStyle.MITER, color:FlxColor.WHITE}, FlxColor.BLACK);
        box.scrollFactor.set();
        FlxG.state.add(box);

        dialogText = new FlxTypeText(bx+14, by+14, bw-28, '', 32, true);
        dialogText.font = Paths.font('DTM-Mono');
        dialogText.color = FlxColor.WHITE;
        dialogText.scrollFactor.set();
        FlxG.state.add(dialogText);

        dialogText.resetText('* The power of the save point fills you with determination.');
        dialogText.sounds = [FlxG.sound.load(Paths.sound('txt2'), 0.86)];
        dialogText.start(0.04, true);
    }

    function startMenu():Void
    {
        FlxG.state.remove(box, true); box = null;
        FlxG.state.remove(dialogText, true); dialogText = null;

        Global.hp = Global.maxHp;
        phase = 2; sel = 0;
        var bw = 340, bh = 170;
        var bx = Std.int((FlxG.width - bw)/2);
        var by = 150;

        box = new FlxShapeBox(bx, by, bw, bh, {thickness:6, jointStyle:JointStyle.MITER, color:FlxColor.WHITE}, FlxColor.BLACK);
        box.scrollFactor.set();
        FlxG.state.add(box);
        txtNameLV = mkText(bx + 12, by + 12, 150, FlxTextAlign.LEFT, Global.name + '\n* LV: ' + Global.lv, 22);
        txtTime = mkText(bx + bw - 152, by + 12, 140, FlxTextAlign.RIGHT, '* TIME: ' + Global.formatTime(), 22);
        optContinue = mkText(bx + 30, by + bh - 34, 120, FlxTextAlign.LEFT, 'CONTINUE', 26);
        optReturn = mkText(bx + bw - 110, by + bh - 34, 90, FlxTextAlign.LEFT, 'RETURN', 26);

        FlxG.state.add(txtNameLV);
        FlxG.state.add(txtTime);
        FlxG.state.add(optContinue);
        FlxG.state.add(optReturn);

        selHeart = new FlxSprite(0, 0, Paths.sprite('heart'));
        selHeart.color = FlxColor.RED; selHeart.scale.set(0.8, 0.8); selHeart.updateHitbox();
        selHeart.scrollFactor.set();
        FlxG.state.add(selHeart);

        updateMenu();
    }

    function mkText(x:Float, y:Float, w:Float, align:FlxTextAlign, content:String, size:Int):FlxText
    {
        var t = new FlxText(x, y, Std.int(w), content, size);
        t.font = Paths.font('DTM-Mono');
        t.color = FlxColor.WHITE;
        t.alignment = align;
        t.scrollFactor.set();
        return t;
    }

    function updateMenu():Void
    {
        optContinue.color = sel == 0 ? FlxColor.RED : FlxColor.WHITE;
        optReturn.color   = sel == 1 ? FlxColor.RED : FlxColor.WHITE;

        var target = sel == 0 ? optContinue : optReturn;
        selHeart.x = target.x - selHeart.width - 6;
        selHeart.y = target.y + (target.height / 2) - (selHeart.height / 2);
    }

    function close():Void
    {
        if (box != null) FlxG.state.remove(box, true);
        if (dialogText != null) FlxG.state.remove(dialogText, true);
        if (txtNameLV != null) FlxG.state.remove(txtNameLV, true);
        if (txtTime != null) FlxG.state.remove(txtTime, true);
        if (optContinue != null) FlxG.state.remove(optContinue, true);
        if (optReturn != null) FlxG.state.remove(optReturn, true);
        if (selHeart != null) FlxG.state.remove(selHeart, true);

        box = null; dialogText = null; txtNameLV = null; txtTime = null;
        optContinue = null; optReturn = null; selHeart = null;
        phase = 0; isSaving = false;
    }
}