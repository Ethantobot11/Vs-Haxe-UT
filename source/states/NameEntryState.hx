package states;

import backends.Paths;
import backends.Global;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backends.State;
import openfl.display.JointStyle;
import flixel.addons.display.shapes.FlxShapeBox;

class NameEntryState extends State
{
    var typed:String = '';
    var cursor:Int = 0;
    var heart:FlxSprite;
    var nameText:FlxText;
    var cells:Array<FlxText> = [];
    var letters:Array<String> = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!?.-_ '.split('');
    var cols:Int = 11;
    var all:Array<String> = [];
    
    var camGame:FlxCamera;

    override public function create()
    {
        super.create();
        camGame = new FlxCamera();
        camGame.bgColor.alpha = 0;
        FlxG.cameras.add(camGame, false);

        all = letters.copy(); all.push('DONE');

        var startX = 120, startY = 120, stepX = 44, stepY = 40;
        for (i in 0...all.length)
        {
            var c = i % cols, r = Std.int(i / cols);
            var t = new FlxText(startX + c*stepX, startY + r*stepY, 0, all[i], 24);
            t.font = Paths.font('DTM-Mono'); t.color = FlxColor.WHITE;
            t.scrollFactor.set(); t.cameras = [camGame]; add(t); cells.push(t);
        }

        var bw = 570, bh = 80;
        var bx = Std.int((FlxG.width - bw)/2), by = FlxG.height - 140;
        var box = new FlxShapeBox(bx, by, bw, bh, {thickness:6, jointStyle:JointStyle.MITER, color:FlxColor.WHITE}, FlxColor.BLACK);
        box.scrollFactor.set(); box.cameras = [camGame]; add(box);

        nameText = new FlxText(bx+14, by+20, bw-28, '* NAME: ', 28);
        nameText.font = Paths.font('DTM-Mono'); nameText.color = FlxColor.WHITE;
        nameText.scrollFactor.set(); nameText.cameras = [camGame]; add(nameText);

        heart = new FlxSprite(0,0, Paths.sprite('heart'));
        heart.color = FlxColor.RED; heart.scale.set(0.8,0.8); heart.updateHitbox();
        heart.scrollFactor.set(); heart.cameras = [camGame]; add(heart);

        #if TOUCH_CONTROLS
		addMobilePad("FULL", "A_B");
		addMobilePadCamera();
		#end

        updateCursor();
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end)  cursor = (cursor - 1 + all.length) % all.length;
        if (FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end) cursor = (cursor + 1) % all.length;
        if (FlxG.keys.justPressed.UP #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end)    cursor = (cursor - cols + all.length) % all.length;
        if (FlxG.keys.justPressed.DOWN #if TOUCH_CONTROLS || mobilePad.buttonDown.justPressed #end)  cursor = (cursor + cols) % all.length;

        if (FlxG.keys.justPressed.X #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end) { if (typed.length > 0) typed = typed.substr(0, typed.length-1); }

        if (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
        {
            if (all[cursor] == 'DONE') { Global.name = typed.length > 0 ? typed : 'CHARA'; FlxG.switchState(new OverworldState()); return; }
            if (typed.length < 6) typed += all[cursor];
        }

        nameText.text = '* NAME: ' + typed;
        updateCursor();
    }

    function updateCursor()
    {
        for (i in 0...cells.length) cells[i].color = FlxColor.WHITE;
        cells[cursor].color = FlxColor.RED;
        heart.x = cells[cursor].x - heart.width - 6;
        heart.y = cells[cursor].y + (cells[cursor].height/2) - (heart.height/2);
    }
}