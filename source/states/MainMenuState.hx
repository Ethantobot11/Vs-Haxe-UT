package states;

import backends.Paths;
import backends.Global;
import backends.CoolUtil;
import openfl.utils.Assets;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxSave;
import backends.State;

class MainMenuState extends State
{
    var heart:FlxSprite;
    var btnContinue:FlxText;
    var btnReset:FlxText;
    var btnOptions:FlxText;

    var selectedIndex:Int = 0;
    var hasSave:Bool = false;
    var lastHorizontalIndex:Int = 0;

    override public function create()
    {
        super.create();
        var savePath = CoolUtil.getSavePath();
        try {
            var save:FlxSave = new FlxSave();
            save.bind('file', savePath);
            hasSave = !save.isEmpty();
            save.destroy();
        } catch (e:Dynamic) {
            trace("Error checking save: " + e);
            hasSave = false;
        }

        try {
            if (Assets.exists(Paths.music('mainmenu')))
                FlxG.sound.playMusic(Paths.music('mainmenu'));
        } catch (e:Dynamic) {
            trace("Music failed to play (audio init error): " + e);
        }

        btnContinue = new FlxText(FlxG.width * 0.2, FlxG.height * 0.4, 0, hasSave ? "CONTINUE" : "NEW GAME", 32);
        btnContinue.font = Paths.font('DTM-Mono');
        btnContinue.alignment = CENTER;
        add(btnContinue);

        btnReset = new FlxText(FlxG.width * 0.6, FlxG.height * 0.4, 0, "RESET", 32);
        btnReset.font = Paths.font('DTM-Mono');
        btnReset.alignment = CENTER;
        add(btnReset);

        btnOptions = new FlxText(FlxG.width * 0.4, FlxG.height * 0.6, 0, "OPTIONS", 32);
        btnOptions.font = Paths.font('DTM-Mono');
        btnOptions.alignment = CENTER;
        add(btnOptions);

        heart = new FlxSprite(0, 0, Paths.sprite('heart'));
        heart.color = FlxColor.RED;
        heart.scale.set(0.8, 0.8);
        heart.updateHitbox();
        add(heart);

        #if TOUCH_CONTROLS
        addMobilePad("FULL", "A_B");
        addMobilePadCamera();
        #end

        updateSelection();
    }

    function updateSelection():Void
    {
        btnContinue.color = FlxColor.WHITE;
        btnReset.color = FlxColor.WHITE;
        btnOptions.color = FlxColor.WHITE;

        switch (selectedIndex)
        {
            case 0:
                heart.x = btnContinue.x - heart.width - 10;
                heart.y = btnContinue.y + (btnContinue.height / 2) - (heart.height / 2);
                btnContinue.color = FlxColor.RED;
                lastHorizontalIndex = 0;

            case 1:
                heart.x = btnReset.x - heart.width - 10;
                heart.y = btnReset.y + (btnReset.height / 2) - (btnReset.height / 2);
                btnReset.color = FlxColor.RED;
                lastHorizontalIndex = 1;

            case 2:
                heart.x = btnOptions.x - heart.width - 10;
                heart.y = btnOptions.y + (btnOptions.height / 2) - (heart.height / 2);
                btnOptions.color = FlxColor.RED;
        }
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.UP #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end)
        {
            if (selectedIndex == 2) selectedIndex = lastHorizontalIndex;
            updateSelection();
            try { FlxG.sound.play(Paths.sound('menumove')); } catch(e:Dynamic) {}
        }
        else if (FlxG.keys.justPressed.DOWN #if TOUCH_CONTROLS || mobilePad.buttonDown.justPressed #end)
        {
            if (selectedIndex != 2) selectedIndex = 2;
            updateSelection();
            try { FlxG.sound.play(Paths.sound('menumove')); } catch(e:Dynamic) {}
        }
        else if (FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end)
        {
            if (selectedIndex != 2) selectedIndex = 0;
            updateSelection();
            try { FlxG.sound.play(Paths.sound('menumove')); } catch(e:Dynamic) {}
        }
        else if (FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end)
        {
            if (selectedIndex != 2) selectedIndex = 1;
            updateSelection();
            try { FlxG.sound.play(Paths.sound('menumove')); } catch(e:Dynamic) {}
        }
        else if (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
        {
            try { FlxG.sound.play(Paths.sound('menuconfirm')); } catch(e:Dynamic) {}
            State.keepMusic = true;     
            confirmSelection();
        }
        else if (FlxG.keys.justPressed.X #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end)
        {
            try { FlxG.sound.play(Paths.sound('menumove')); } catch(e:Dynamic) {}
            State.keepMusic = false;     
            FlxG.switchState(new TitleState());
        }
    }

    function confirmSelection():Void
    {
        switch (selectedIndex)
        {
            case 0:
                if (hasSave)
                {
                    Global.load();
                    State.keepMusic = true;     
                    FlxG.switchState(new OverworldState());
                }
                else
                {
                    Global.hp = Global.maxHp;
                    Global.room = 272;
                    State.keepMusic = true;
                    FlxG.switchState(new NameEntryState());
                }

            case 1:
                try {
                    var savePath = CoolUtil.getSavePath();
                    var save:FlxSave = new FlxSave();
                    save.bind('file', savePath);
                    save.flush();
                    save.destroy();
                } catch (e:Dynamic) {
                    trace("Error clearing save: " + e);
                }
                
                hasSave = false;
                btnContinue.text = "NEW GAME";
                selectedIndex = 0;
                updateSelection();
                try { FlxG.sound.play(Paths.sound('menuconfirm')); } catch(e:Dynamic) {}

            case 2:
                State.keepMusic = false;
                FlxG.switchState(new OptionsState());
        }
    }
}