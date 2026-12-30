package states;

import backends.Paths;
import backends.Global;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backends.State;

class NameEntryState extends State
{
    var typed:String = '';
    var cursor:Int = 0;
    var heart:CitroSprite;
    var nameText:CitroText;
    var cells:Array<CitroText> = [];
    var letters:Array<String> = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!?.-_ '.split('');
    var cols:Int = 11;
    var all:Array<String> = [];

    override public function create()
    {
        super.create();

        all = letters.copy(); all.push('DONE');

        var startX = 120, startY = 120, stepX = 44, stepY = 40;
        for (i in 0...all.length)
        {
            var c = i % cols, r = Std.int(i / cols);
            var t = new CitroText(startX + c*stepX, startY + r*stepY, 0, all[i], 24);
            t.font = Paths.font('DTM-Mono'); t.color = CitroColor.WHITE;
            t.scrollFactor.set(); add(t); cells.push(t);
        }

        var bw = 570, bh = 80;
        var bx = Std.int((CitroG.WIDTH - bw)/2), by = CitroG.HEIGHT - 140;
        var box = new CitroSprite(bx, by);
        box.makeGraphic(bw, bh, CitroColor.BLACK);
        box.scrollFactor.set(); add(box);

        nameText = new CitroText(bx+14, by+20, bw-28, '* NAME: ', 28);
        nameText.font = Paths.font('DTM-Mono'); nameText.color = CitroColor.WHITE;
        nameText.scrollFactor.set(); add(nameText);

        heart = new CitroSprite(0,0);
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED; heart.scale.set(0.8,0.8);
        heart.scrollFactor.set(); add(heart);

        #if TOUCH_CONTROLS
		addMobilePad("FULL", "A_B");
		addMobilePadCamera();
		#end

        updateCursor();
    }

    override public function update(delta:Int)
    {
        super.update(delta);

        if (cursor >= 0 && cursor < all.length)
        {
            if (HID.keyPressed(HIDKey.DLEFT) #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end)  cursor = (cursor - 1 + all.length) % all.length;
            if (HID.keyPressed(HIDKey.DRIGHT) #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end) cursor = (cursor + 1) % all.length;
            if (HID.keyPressed(HIDKey.DUP) #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end)    cursor = (cursor - cols + all.length) % all.length;
            if (HID.keyPressed(HIDKey.DDOWN) #if TOUCH_CONTROLS || mobilePad.buttonDown.justPressed #end)  cursor = (cursor + cols) % all.length;

            if (HID.keyPressed(HIDKey.B) #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end) { if (typed.length > 0) typed = typed.substr(0, typed.length-1); }

            if (HID.keyPressed(HIDKey.A) #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
            {
                if (all[cursor] == 'DONE') { Global.name = typed.length > 0 ? typed : 'CHARA'; CitroG.switchState(new OverworldState()); return; }
                if (typed.length < 6) typed += all[cursor];
            }
        }

        nameText.text = '* NAME: ' + typed;
        updateCursor();
    }

    function updateCursor()
    {
        for (i in 0...cells.length) cells[i].color = CitroColor.WHITE;
        if (cursor >= 0 && cursor < cells.length) cells[cursor].color = CitroColor.RED;
        heart.x = cells[cursor].x - heart.width - 6;
        heart.y = cells[cursor].y + (cells[cursor].height/2) - (heart.height/2);
    }
}
