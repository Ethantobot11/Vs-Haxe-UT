package backends;

import citro.object.CitroSprite;
import citro.object.CitroText;

class OverworldDialogue
{
    public var active(default, null):Bool = false;

    var box:CitroSprite;
    var text:CitroText;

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

    public function new()
    {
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
        bx = Std.int((CitroG.WIDTH - bw) / 2);
        by = Std.int((CitroG.HEIGHT - bh - 30));

        box = new CitroSprite(bx, by);
        box.makeGraphic(bw, bh, citro.backend.CitroColor.BLACK);
        CitroG.state.add(box);

        setupPortrait(portraitKey);

        text = new CitroText(textX, by + 14, Std.int(textW), '', 28);
        text.font = Paths.font('DTM-Mono');
        text.color = citro.backend.CitroColor.WHITE;
        CitroG.state.add(text);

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
        if (portrait != null) { CitroG.state.remove(portrait, true); portrait = null; pFrames = null; }
        currentPortraitKey = key;

        textX = bx + 14;
        textW = bw - 28;

        if (key == null)
        {
            if (text != null) { text.x = textX; text.width = textW; }
            return;
        }

        if (Paths.exists(key + '.t3x') && Paths.exists(key + '.t3x'))
        {
            portrait = new CitroSprite(bx + 12, by + 12);
            portrait.loadGraphic(Paths.sprite(key));
            if (portrait != null) portrait.play('idle');
        }
        else if (Paths.exists(key + '_0.t3x') && Paths.exists(key + '_1.t3x'))
        {
            pFrames = [Paths.sprite(key + '_0'), Paths.sprite(key + '_1')];
            portrait = new CitroSprite(bx + 12, by + 12, pFrames[0]);
        }
        else if (Paths.exists(key + '.t3x'))
        {
            portrait = new CitroSprite(bx + 12, by + 12, Paths.sprite(key));
        }

        if (portrait != null)
        {
            portrait.scrollFactor.set();
            CitroG.state.add(portrait);
            textX = portrait.x + portrait.width + 12;
            textW = bx + bw - 14 - textX;
            if (text != null) { text.x = textX; text.width = textW; }
        }
    }

    var soundCache:Map<String, Dynamic> = [];

    function getSound(key:String):Dynamic
    {
        if (soundCache.exists(key))
            return soundCache.get(key);

        var s:Dynamic = null;
        try
        {
            if (Paths.exists(key + '.cwav'))
                s = CitroG.sound.load(Paths.sound(key), 0.86);
            else if (Paths.exists('txt1.cwav'))
                s = CitroG.sound.load(Paths.sound('txt1'), 0.86);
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

    public function update(delta:Float):Void
    {
        if (!active) return;
        if (pFrames != null && portrait != null)
        {
            pTimer += delta;
            if (pTimer >= pDelay) { pTimer = 0; pIdx = 1 - pIdx; portrait.loadGraphic(pFrames[pIdx]); }
        }

        if (!typingDone)
        {
            typeElapsed += delta;
            if (typeElapsed >= typeDelay * lines[idx].length) typingDone = true;
        }
    }

    function finish():Void
    {
        if (box != null) CitroG.state.remove(box, true);
        if (text != null) CitroG.state.remove(text, true);
        if (portrait != null) CitroG.state.remove(portrait, true);
        box = null; text = null; portrait = null; pFrames = null;
        lines = []; lineSounds = []; idx = 0;
        active = false;
        if (onDone != null) onDone();
    }
}
