package substates;

import backends.Paths;
import backends.Global;
import backends.SubState;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroTimer;

class MenuSubState extends SubState
{
    var menuText:CitroText;

    override public function create()
    {
        super.create();

        var uiScale = CitroG.UI_SCALE;
        var bw = Std.int(340 * uiScale), bh = Std.int(150 * uiScale);
        var bx = Std.int((CitroG.BOTTOM_WIDTH - bw)/2), by = Std.int(80 * uiScale);
        var box = new CitroSprite(bx, by);
        box.makeGraphic(bw, bh, CitroColor.BLACK);
        box.bottom = true;
        add(box);

        var fullText = '* NAME: ' + Global.name +
                      '\n* LV: ' + Global.lv +
                      '\n* HP: ' + Global.hp + '/' + Global.maxHp +
                      '\n* GOLD: ' + Global.gold +
                      '\n* TIME: ' + Global.formatTime();
        
        menuText = new CitroText(Std.int(bx + 14 * uiScale), Std.int(by + 14 * uiScale), '');
        menuText.color = CitroColor.WHITE;
        menuText.scale.set(uiScale, uiScale);
        menuText.loadFont(Paths.font('DTM-Mono'));
        menuText.bottom = true;
        add(menuText);
        
        // Typewriter effect
        var i = 0;
        CitroTimer.start(0.03, () -> {
            if (i >= fullText.length) return;
            menuText.text += fullText.charAt(i);
            i++;
        }, fullText.length + 1);

        var back = new CitroText(bx, Std.int(by + bh + 8 * uiScale), '* Press X to return');
        back.color = CitroColor.WHITE;
        back.scale.set(uiScale, uiScale);
        back.loadFont(Paths.font('DTM-Mono'));
        back.bottom = true;
        add(back);

        #if TOUCH_CONTROLS
        addMobilePad('LEFT_RIGHT', 'A');
        addMobilePadCamera();
        #end
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        // keyboard input handled elsewhere for 3DS
        close();
    }
}
