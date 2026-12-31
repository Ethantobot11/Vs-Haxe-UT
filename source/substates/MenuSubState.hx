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

        var bw = 340, bh = 150;
        var bx = Std.int((CitroG.WIDTH - bw)/2), by = 80;
        var box = new CitroSprite(bx, by);
        box.makeGraphic(bw, bh, CitroColor.BLACK);
        add(box);

        var fullText = '* NAME: ' + Global.name +
                      '\n* LV: ' + Global.lv +
                      '\n* HP: ' + Global.hp + '/' + Global.maxHp +
                      '\n* GOLD: ' + Global.gold +
                      '\n* TIME: ' + Global.formatTime();
        
        menuText = new CitroText(bx+14, by+14, '');
        menuText.color = CitroColor.WHITE;
        add(menuText);
        
        // Typewriter effect
        var i = 0;
        CitroTimer.start(0.03, () -> {
            if (i >= fullText.length) return;
            menuText.text += fullText.charAt(i);
            i++;
        }, fullText.length + 1);

        var back = new CitroText(bx, by + bh + 8, '* Press X to return');
        back.color = CitroColor.WHITE;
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
