package states;

import backends.Paths;
import backends.Global;
import backends.CoolUtil;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import backends.State;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class OptionsState extends State
{
    var heart:CitroSprite;
    var options:Array<String> = ["FULLSCREEN", "MUSIC VOL", "SFX VOL", "BACK"];
    var values:Array<String> = ["OFF", "100%", "100%", ""];
    var texts:Array<CitroText> = [];
    var valueTexts:Array<CitroText> = [];
    var selectedIndex:Int = 0;

    override public function create()
    {
        super.create();
        var track = getSeasonMusic();
        CitroG.sound.playMusic(Paths.music(track));

        values[0] = "OFF";
        values[1] = "100%";
        values[2] = "100%";

        var uiScale = CitroG.UI_SCALE;
        var startY = Std.int(CitroG.HEIGHT * 0.2 * uiScale);
        var spacing = Std.int(40 * uiScale);

        for (i in 0...options.length)
        {
            var txt = new CitroText(Std.int(CitroG.WIDTH * 0.3 * uiScale), startY + (i * spacing), options[i]);
            txt.color = CitroColor.WHITE;
            txt.scale.set(uiScale, uiScale);
            txt.loadFont(Paths.font('DTM-Mono'));
            add(txt); texts.push(txt);

            var valTxt = new CitroText(Std.int(CitroG.WIDTH * 0.55 * uiScale), startY + (i * spacing), values[i]);
            valTxt.color = CitroColor.WHITE;
            valTxt.scale.set(uiScale, uiScale);
            valTxt.loadFont(Paths.font('DTM-Mono'));
            add(valTxt); valueTexts.push(valTxt);
        }

        heart = new CitroSprite(0, 0);
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED; heart.scale.set(0.8 * uiScale, 0.8 * uiScale);
        add(heart);

        #if TOUCH_CONTROLS
        addMobilePad("FULL", "A_B");
        addMobilePadCamera();
        #end

        updateSelection();
    }

    function getSeasonMusic():String
    {
        var month = Date.now().getMonth();

        var season =
            if (month == 11 || month == 0 || month == 1) 'winter'
            else if (month >= 2 && month <= 4) 'spring'
            else if (month >= 5 && month <= 7) 'summer'
            else 'fall';

        var key = 'options_' + season;
        if (!Paths.exists('music/' + key + '.cwav'))
            key = Paths.exists('music/options_fall.cwav') ? 'options_fall' : 'mainmenu';
        return key;
    }

    function updateSelection():Void
    {
        for (t in texts) t.color = CitroColor.WHITE;
        for (t in valueTexts) t.color = CitroColor.WHITE;
        if (selectedIndex < texts.length)
        {
            texts[selectedIndex].color = CitroColor.RED;
            valueTexts[selectedIndex].color = CitroColor.RED;
            heart.x = texts[selectedIndex].x - heart.width - 10;
            heart.y = texts[selectedIndex].y + (texts[selectedIndex].height / 2) - (heart.height / 2);
        }
    }

    override public function update(delta:Int)
    {
        super.update(delta);

        // Menu navigation
        if (HID.keyPressed(HIDKey.UP))
        {
            selectedIndex = (selectedIndex - 1 + options.length) % options.length;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.DOWN))
        {
            selectedIndex = (selectedIndex + 1) % options.length;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.A))
        {
            if (selectedIndex == 3)
            {
                State.keepMusic = false;
                CitroG.switchState(new MainMenuState());
            }
            else
            {
                adjustVolume(10);
            }
        }
        else if (HID.keyPressed(HIDKey.B))
        {
            State.keepMusic = false;
            CitroG.switchState(new MainMenuState());
        }
    }

    function toggleOption():Void
    {
        switch (selectedIndex)
        {
            case 3:
                CitroG.switchState(new MainMenuState());
            default:
                adjustVolume(10);
        }
    }

    function adjustVolume(amount:Int):Void
    {
        if (selectedIndex == 1)
        {
            var vol = Math.round(CitroG.sound.volume * 100) + amount;
            vol = Std.int(Math.max(0, Math.min(100, vol)));
            CitroG.sound.volume = vol / 100;
            values[1] = vol + "%"; valueTexts[1].text = values[1];
            CitroG.sound.play(Paths.sound('menumove'));
        }
        else if (selectedIndex == 2)
        {
            var vol = Math.round(CitroG.sound.volume * 100) + amount;
            vol = Std.int(Math.max(0, Math.min(100, vol)));
            CitroG.sound.volume = vol / 100;
            values[2] = vol + "%"; valueTexts[2].text = values[2];
            CitroG.sound.play(Paths.sound('menumove'));
        }
    }
}
