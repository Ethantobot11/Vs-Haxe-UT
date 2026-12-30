package states;

import backends.Paths;
import backends.Global;
import backends.CoolUtil;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroSave;
import backends.State;

class MainMenuState extends State
{
    var heart:CitroSprite;
    var btnContinue:CitroText;
    var btnReset:CitroText;
    var btnOptions:CitroText;

    var selectedIndex:Int = 0;
    var hasSave:Bool = false;
    var lastHorizontalIndex:Int = 0;

    override public function create()
    {
        super.create();
        var savePath = CoolUtil.getSavePath();
        try {
            var save:CitroSave = CitroG.save;
            hasSave = save.data.name != null;
        } catch (e:Dynamic) {
            trace("Error checking save: " + e);
            hasSave = false;
        }

        try {
            if (Paths.exists('music/mainmenu.cwav'))
                CitroG.sound.playMusic(Paths.music('mainmenu'));
        } catch (e:Dynamic) {
            trace("Music failed to play (audio init error): " + e);
        }

        btnContinue = new CitroText(CitroG.WIDTH * 0.2, CitroG.HEIGHT * 0.4, 0, hasSave ? "CONTINUE" : "NEW GAME", 32);
        btnContinue.font = Paths.font('DTM-Mono');
        btnContinue.color = CitroColor.WHITE;
        add(btnContinue);

        btnReset = new CitroText(CitroG.WIDTH * 0.6, CitroG.HEIGHT * 0.4, 0, "RESET", 32);
        btnReset.font = Paths.font('DTM-Mono');
        btnReset.color = CitroColor.WHITE;
        add(btnReset);

        btnOptions = new CitroText(CitroG.WIDTH * 0.4, CitroG.HEIGHT * 0.6, 0, "OPTIONS", 32);
        btnOptions.font = Paths.font('DTM-Mono');
        btnOptions.color = CitroColor.WHITE;
        add(btnOptions);

        heart = new CitroSprite(0, 0);
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED;
        heart.scale.set(0.8, 0.8);
        add(heart);

        #if TOUCH_CONTROLS
        addMobilePad("FULL", "A_B");
        addMobilePadCamera();
        #end

        updateSelection();
    }

    function updateSelection():Void
    {
        btnContinue.color = CitroColor.WHITE;
        btnReset.color = CitroColor.WHITE;
        btnOptions.color = CitroColor.WHITE;

        switch (selectedIndex)
        {
            case 0:
                heart.x = btnContinue.x - heart.width - 10;
                heart.y = btnContinue.y + (btnContinue.height / 2) - (heart.height / 2);
                btnContinue.color = CitroColor.RED;
                lastHorizontalIndex = 0;

            case 1:
                heart.x = btnReset.x - heart.width - 10;
                heart.y = btnReset.y + (btnReset.height / 2) - (heart.height / 2);
                btnReset.color = CitroColor.RED;
                lastHorizontalIndex = 1;

            case 2:
                heart.x = btnOptions.x - heart.width - 10;
                heart.y = btnOptions.y + (btnOptions.height / 2) - (heart.height / 2);
                btnOptions.color = CitroColor.RED;
        }
    }

    override public function update(delta:Int)
    {
        super.update(delta);

        // keyboard input handled elsewhere for 3DS
        if (selectedIndex == 0)
        {
            if (hasSave)
            {
                Global.load();
                State.keepMusic = true;
                CitroG.switchState(new OverworldState());
            }
            else
            {
                Global.hp = Global.maxHp;
                Global.room = 272;
                State.keepMusic = true;
                CitroG.switchState(new NameEntryState());
            }
        }
        else if (selectedIndex == 1)
        {
            try {
                var savePath = CoolUtil.getSavePath();
                var save:CitroSave = CitroG.save;
                save.flush();
                save.destroy();
            } catch (e:Dynamic) {
                trace("Error clearing save: " + e);
            }

            hasSave = false;
            btnContinue.text = "NEW GAME";
            selectedIndex = 0;
            updateSelection();
            try { CitroG.sound.play(Paths.sound('menuconfirm')); } catch(e:Dynamic) {}
        }
        else if (selectedIndex == 2)
        {
            State.keepMusic = false;
            CitroG.switchState(new OptionsState());
        }
    }
}
