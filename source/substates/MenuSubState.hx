package substates;

import backends.Paths;
import backends.Global;
import backends.SubState;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;

class MenuSubState extends SubState
{
    override public function create()
    {
        super.create();

        var bw = 570, bh = 200;
        var bx = Std.int((CitroG.WIDTH - bw)/2), by = 200;
        var box = new CitroSprite(bx, by);
        box.makeGraphic(bw, bh, CitroColor.BLACK);
        add(box);

        var txt = new CitroText(bx+14, by+14, bw-28, '', 28);
        txt.font = Paths.font('DTM-Mono'); txt.color = CitroColor.WHITE;
        txt.resetText('* NAME: ' + Global.name +
                      '\n* LV: ' + Global.lv +
                      '\n* HP: ' + Global.hp + '/' + Global.maxHp +
                      '\n* GOLD: ' + Global.gold +
                      '\n* TIME: ' + Global.formatTime());
        txt.start(0.03, true);
        add(txt);

        var back = new CitroText(bx, by + bh + 8, bw, '* Press X to return', 22);
        back.font = Paths.font('DTM-Mono'); back.color = CitroColor.WHITE;
        back.scrollFactor.set();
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
