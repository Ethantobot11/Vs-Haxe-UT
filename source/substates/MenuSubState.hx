package substates;

import backends.Paths;
import backends.Global;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSubState;
import flixel.addons.display.shapes.FlxShapeBox;
import flixel.addons.text.FlxTypeText;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.display.JointStyle;

class MenuSubState extends SubState
{
    override public function create()
    {
        super.create();
        var cam = new FlxCamera(); cam.bgColor.alpha = 0;
        FlxG.cameras.add(cam, false);

        var bw = 570, bh = 200;
        var bx = Std.int((FlxG.width - bw)/2), by = 200;
        var box = new FlxShapeBox(bx, by, bw, bh, {thickness:6, jointStyle:JointStyle.MITER, color:FlxColor.WHITE}, FlxColor.BLACK);
        box.scrollFactor.set(); box.cameras = [cam]; add(box);

        var txt = new FlxTypeText(bx+14, by+14, bw-28, '', 28, true);
        txt.font = Paths.font('DTM-Mono'); txt.color = FlxColor.WHITE;
        txt.scrollFactor.set(); txt.cameras = [cam]; add(txt);
        txt.resetText('* NAME: ' + Global.name +
                      '\n* LV: ' + Global.lv +
                      '\n* HP: ' + Global.hp + '/' + Global.maxHp +
                      '\n* GOLD: ' + Global.gold +
                      '\n* TIME: ' + Global.formatTime());
        txt.sounds = [FlxG.sound.load(Paths.sound('txt2'), 0.86)];
        txt.start(0.03, true);

        var back = new FlxText(bx, by + bh + 8, bw, '* Press X to return', 22);
        back.font = Paths.font('DTM-Mono'); back.color = FlxColor.WHITE;
        back.alignment = CENTER; back.scrollFactor.set(); back.cameras = [cam]; add(back);
        #if TOUCH_CONTROLS
		addMobilePad('LEFT_RIGHT', 'A');
		addMobilePadCamera();
		#end
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);
        var x = FlxG.keys.justPressed.X #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end;
        var z = FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end;
        if (x || z) { FlxG.sound.play(Paths.sound('menumove')); close(); }
    }
}