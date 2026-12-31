package states;

import backends.Paths;
import backends.Global;
import backends.CoolUtil;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.CitroSave;
import backends.State;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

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

        var uiScale = CitroG.UI_SCALE;
        btnContinue = new CitroText(Std.int(CitroG.WIDTH * 0.2 * uiScale), Std.int(CitroG.HEIGHT * 0.4 * uiScale), hasSave ? "CONTINUE" : "NEW GAME");
        btnContinue.color = CitroColor.WHITE;
        btnContinue.scale.set(uiScale, uiScale);
        btnContinue.loadFont(Paths.font('DTM-Mono'));
        add(btnContinue);

        btnReset = new CitroText(Std.int(CitroG.WIDTH * 0.6 * uiScale), Std.int(CitroG.HEIGHT * 0.4 * uiScale), "RESET");
        btnReset.color = CitroColor.WHITE;
        btnReset.scale.set(uiScale, uiScale);
        btnReset.loadFont(Paths.font('DTM-Mono'));
        add(btnReset);

        btnOptions = new CitroText(Std.int(CitroG.WIDTH * 0.4 * uiScale), Std.int(CitroG.HEIGHT * 0.6 * uiScale), "OPTIONS");
        btnOptions.color = CitroColor.WHITE;
        btnOptions.scale.set(uiScale, uiScale);
        btnOptions.loadFont(Paths.font('DTM-Mono'));
        add(btnOptions);

        heart = new CitroSprite(0, 0);
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED;
        heart.scale.set(0.8 * uiScale, 0.8 * uiScale);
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

        var uiScale = CitroG.UI_SCALE;
        
        // Handle menu navigation
        if (HID.keyPressed(HIDKey.UP) #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end)
        {
            selectedIndex = (selectedIndex - 1 + 3) % 3;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.DOWN) #if TOUCH_CONTROLS || mobilePad.buttonDown.justPressed #end)
        {
            selectedIndex = (selectedIndex + 1) % 3;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.LEFT) #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end)
        {
            selectedIndex = (selectedIndex - 1 + 3) % 3;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.RIGHT) #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end)
        {
            selectedIndex = (selectedIndex + 1) % 3;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.A) #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
        {
            CitroG.sound.play(Paths.sound('menuconfirm'));
            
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
                    save.delete();
                } catch (e:Dynamic) {
                    trace("Error clearing save: " + e);
                }

                hasSave = false;
                btnContinue.text = "NEW GAME";
                selectedIndex = 0;
                updateSelection();
            }
            else if (selectedIndex == 2)
            {
                State.keepMusic = false;
                CitroG.switchState(new OptionsState());
            }
        }
        else if (HID.keyPressed(HIDKey.B) #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end)
        {
            // Could add back functionality here if needed
        }
    }
}
