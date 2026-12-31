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

        var uiScale = CitroG.UI_SCALE;
        
        // Top screen - name display
        var bw = Std.int(340 * uiScale), bh = Std.int(80 * uiScale);
        var bx = Std.int((CitroG.WIDTH - bw)/2), by = Std.int(CitroG.HEIGHT - 100 * uiScale);
        var box = new CitroSprite(bx, by);
        box.makeGraphic(bw, bh, CitroColor.BLACK);
        add(box);

        nameText = new CitroText(Std.int(bx + 14 * uiScale), Std.int(by + 20 * uiScale), '* NAME: ');
        nameText.color = CitroColor.WHITE;
        nameText.scale.set(uiScale, uiScale);
        nameText.loadFont(Paths.font('DTM-Mono'));
        add(nameText);

        // Bottom screen - letter grid
        all = letters.copy(); all.push('DONE');
        var startX = Std.int(60 * uiScale), startY = Std.int(80 * uiScale), stepX = Std.int(30 * uiScale), stepY = Std.int(25 * uiScale);
        for (i in 0...all.length)
        {
            var c = i % cols, r = Std.int(i / cols);
            var t = new CitroText(startX + c*stepX, startY + r*stepY, all[i]);
            t.color = CitroColor.WHITE;
            t.scale.set(uiScale, uiScale);
            t.loadFont(Paths.font('DTM-Mono'));
            t.bottom = true;
            add(t); cells.push(t);
        }

        heart = new CitroSprite(0,0);
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED; heart.scale.set(0.6 * uiScale, 0.6 * uiScale);
        heart.bottom = true;
        add(heart);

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
