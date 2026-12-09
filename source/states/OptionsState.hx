package states;

import backends.Paths;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backends.State;
import openfl.utils.Assets;

class OptionsState extends State
{
    var heart:FlxSprite;
    var options:Array<String> = ["FULLSCREEN", "MUSIC VOL", "SFX VOL", "BACK"];
    var values:Array<String> = ["OFF", "100%", "100%", ""];
    var texts:Array<FlxText> = [];
    var valueTexts:Array<FlxText> = [];
    var selectedIndex:Int = 0;

    override public function create()
    {
        super.create();
        var track = getSeasonMusic();
        FlxG.sound.playMusic(Paths.music(track));

        values[0] = FlxG.fullscreen ? "ON" : "OFF";
        values[1] = FlxG.sound.music != null ? Math.round(FlxG.sound.music.volume * 100) + "%" : "100%";
        values[2] = Math.round(FlxG.sound.volume * 100) + "%";

        var startY = FlxG.height * 0.2;
        var spacing = 40;

        for (i in 0...options.length)
        {
            var txt = new FlxText(FlxG.width * 0.3, startY + (i * spacing), 0, options[i], 24);
            txt.font = Paths.font('DTM-Mono'); txt.alignment = RIGHT;
            add(txt); texts.push(txt);

            var valTxt = new FlxText(FlxG.width * 0.55, startY + (i * spacing), 0, values[i], 24);
            valTxt.font = Paths.font('DTM-Mono'); valTxt.alignment = LEFT;
            add(valTxt); valueTexts.push(valTxt);
        }

        heart = new FlxSprite(0, 0, Paths.sprite('heart'));
        heart.color = FlxColor.RED; heart.scale.set(0.8, 0.8); heart.updateHitbox();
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
        if (!Assets.exists(Paths.music(key)))
            key = Assets.exists(Paths.music('options_fall')) ? 'options_fall' : 'mainmenu';
        return key;
    }

    function updateSelection():Void
    {
        for (t in texts) t.color = FlxColor.WHITE;
        for (t in valueTexts) t.color = FlxColor.WHITE;
        if (selectedIndex < texts.length)
        {
            texts[selectedIndex].color = FlxColor.RED;
            valueTexts[selectedIndex].color = FlxColor.RED;
            heart.x = texts[selectedIndex].x - heart.width - 10;
            heart.y = texts[selectedIndex].y + (texts[selectedIndex].height / 2) - (heart.height / 2);
        }
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.UP #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end)
        { selectedIndex = (selectedIndex - 1 + options.length) % options.length; updateSelection(); FlxG.sound.play(Paths.sound('menumove')); }
        else if (FlxG.keys.justPressed.DOWN #if TOUCH_CONTROLS || mobilePad.buttonDown.justPressed #end)
        { selectedIndex = (selectedIndex + 1) % options.length; updateSelection(); FlxG.sound.play(Paths.sound('menumove')); }
        else if (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
        { FlxG.sound.play(Paths.sound('menuconfirm')); toggleOption(); }
        else if (FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end)
        { adjustVolume(-10); }
        else if (FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end)
        { adjustVolume(10); }
        else if (FlxG.keys.justPressed.X #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end)
        { State.keepMusic = false; FlxG.sound.play(Paths.sound('menumove')); FlxG.switchState(new MainMenuState()); }
    }

    function toggleOption():Void
    {
        switch (selectedIndex)
        {
            case 0:
                FlxG.fullscreen = !FlxG.fullscreen;
                values[0] = FlxG.fullscreen ? "ON" : "OFF";
                valueTexts[0].text = values[0];
            case 3:
                FlxG.switchState(new MainMenuState());
            default:
                adjustVolume(10);
        }
    }

    function adjustVolume(amount:Int):Void
    {
        if (selectedIndex == 1)
        {
            if (FlxG.sound.music == null) return;
            var vol = Math.round(FlxG.sound.music.volume * 100) + amount;
            vol = Std.int(Math.max(0, Math.min(100, vol)));
            FlxG.sound.music.volume = vol / 100;
            values[1] = vol + "%"; valueTexts[1].text = values[1];
            FlxG.sound.play(Paths.sound('menumove'));
        }
        else if (selectedIndex == 2)
        {
            var vol = Math.round(FlxG.sound.volume * 100) + amount;
            vol = Std.int(Math.max(0, Math.min(100, vol)));
            FlxG.sound.volume = vol / 100;
            values[2] = vol + "%"; valueTexts[2].text = values[2];
            FlxG.sound.play(Paths.sound('menumove'));
        }
    }
}