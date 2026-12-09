package backends;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.shapes.FlxShapeBox;
import flixel.addons.text.FlxTypeText;
import flixel.util.FlxColor;
import openfl.display.JointStyle;
import openfl.utils.Assets;

class OverworldDialogue
{
    public var active(default, null):Bool = false;

    var cam:FlxCamera;
    var box:FlxShapeBox;
    var portrait:FlxSprite;
    var text:FlxTypeText;

    var lines:Array<String> = [];
    var lineSounds:Array<String> = [];
    var idx:Int = 0;
    var onDone:Void->Void;
    var bx:Int = 0; var by:Int = 0; var bw:Int = 570; var bh:Int = 135;
    var textX:Float = 0; var textW:Float = 0;
    var pFrames:Array<String> = null;
    var pIdx:Int = 0; var pTimer:Float = 0; var pDelay:Float = 1 / 6;
    var currentPortraitKey:String = null;
    var typingDone:Bool = false;
    var typeElapsed:Float = 0;
    var typeDelay:Float = 0.04;

    public function new(cam:FlxCamera)
    {
        this.cam = cam;
    }

    public function play(lines:Array<String>, ?portraitKey:String = null, ?soundKey:String = 'txt1', ?onDone:Void->Void):Void
    {
        if (active) return;
        this.lines = lines.copy();
        this.lineSounds = [for (_ in lines) soundKey];
        this.idx = 0;
        this.onDone = onDone;
        active = true;

        bw = 570; bh = 135;
        bx = Std.int((FlxG.width - bw) / 2);
        by = Std.int(FlxG.height - bh - 30);

        box = new FlxShapeBox(bx, by, bw, bh, {thickness: 6, jointStyle: JointStyle.MITER, color: FlxColor.WHITE}, FlxColor.BLACK);
        //box.scrollFactor.set();
        box.cameras = [cam];
        FlxG.state.add(box);

        setupPortrait(portraitKey);

        text = new FlxTypeText(textX, by + 14, Std.int(textW), '', 28, true);
        text.font = Paths.font('DTM-Mono');
        text.color = FlxColor.WHITE;
        //text.scrollFactor.set();
        text.cameras = [cam];
        FlxG.state.add(text);

        showLine();
    }

    public function append(lines:Array<String>, ?portraitKey:String = null, ?soundKey:String = null):Void
    {
        if (!active) return;
        var s = soundKey != null ? soundKey : (lineSounds.length > 0 ? lineSounds[idx] : 'txt1');
        for (l in lines) { this.lines.push(l); this.lineSounds.push(s); }
        if (portraitKey != null) setupPortrait(portraitKey);
    }

    function setupPortrait(key:String):Void
    {
        if (portrait != null) { FlxG.state.remove(portrait, true); portrait = null; pFrames = null; }
        currentPortraitKey = key;

        textX = bx + 14;
        textW = bw - 28;

        if (key == null)
        {
            if (text != null) { text.x = textX; text.width = textW; }
            return;
        }

        if (Assets.exists(Paths.sprite(key)) && Assets.exists(Paths.spriteXml(key)))
        {
            portrait = new FlxSprite(bx + 12, by + 12);
            portrait.frames = Paths.getSparrowAtlas(key);
            portrait.animation.addByPrefix('idle', 'idle', 6, true);
            if (portrait.animation.getByName('idle') != null) portrait.animation.play('idle');
        }
        else if (Assets.exists(Paths.sprite(key + '_0')) && Assets.exists(Paths.sprite(key + '_1')))
        {
            pFrames = [Paths.sprite(key + '_0'), Paths.sprite(key + '_1')];
            portrait = new FlxSprite(bx + 12, by + 12, pFrames[0]);
        }
        else if (Assets.exists(Paths.sprite(key)))
        {
            portrait = new FlxSprite(bx + 12, by + 12, Paths.sprite(key));
        }

        if (portrait != null)
        {
            portrait.scrollFactor.set();
            portrait.cameras = [cam];
            FlxG.state.add(portrait);
            textX = portrait.x + portrait.width + 12;
            textW = bx + bw - 14 - textX;
            if (text != null) { text.x = textX; text.width = textW; }
        }
    }

        // cache of loaded sound assets by key
    var soundCache:Map<String, FlxSound> = [];

    function getSound(key:String):FlxSound
    {
        if (soundCache.exists(key))
            return soundCache.get(key);

        var s:FlxSound = null;
        try
        {
            if (Assets.exists(Paths.sound(key)))
                s = FlxG.sound.load(Paths.sound(key), 0.86);
            else if (Assets.exists(Paths.sound('txt1')))
                s = FlxG.sound.load(Paths.sound('txt1'), 0.86);
        }
        catch (e:Dynamic)
        {
            trace("Failed to load dialogue sound '" + key + "': " + e);
        }
        if (s != null) soundCache.set(key, s);
        return s;
    }

    function showLine():Void
    {
        typingDone = false;
        typeElapsed = 0;
        text.resetText(lines[idx]);

        var s = getSound(lineSounds[idx]);
        text.sounds = (s != null) ? [s] : [];
        text.start(typeDelay, true);
    }

    public function update(elapsed:Float):Void
    {
        if (!active) return;
        if (pFrames != null && portrait != null)
        {
            pTimer += elapsed;
            if (pTimer >= pDelay) { pTimer = 0; pIdx = 1 - pIdx; portrait.loadGraphic(pFrames[pIdx]); }
        }

        if (!typingDone)
        {
            typeElapsed += elapsed;
            if (typeElapsed >= typeDelay * lines[idx].length) typingDone = true;
        }

        var z = FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonA.justPressed #end;
        if (z)
        {
            if (!typingDone) { text.skip(); typingDone = true; return; }
            idx++;
            if (idx >= lines.length) finish();
            else showLine();
        }
    }

    function finish():Void
    {
        if (box != null) FlxG.state.remove(box, true);
        if (text != null) FlxG.state.remove(text, true);
        if (portrait != null) FlxG.state.remove(portrait, true);
        box = null; text = null; portrait = null; pFrames = null;
        lines = []; lineSounds = []; idx = 0;
        active = false;
        if (onDone != null) onDone();
    }
}