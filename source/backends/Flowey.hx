package backends;

import flixel.FlxSprite;
import flixel.FlxG;
import openfl.utils.Assets;
import states.OverworldState;

class Flowey extends FlxSprite
{
    var fFrames:Array<String>;
    var fIdx:Int = 0; var fTimer:Float = 0; var fDelay:Float = 1 / 6;
    var anchorX:Float; var anchorY:Float;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        anchorX = x; anchorY = y;

        fFrames = [];
        if (Assets.exists(Paths.sprite('flowey_0'))) fFrames.push(Paths.sprite('flowey_0'));
        if (Assets.exists(Paths.sprite('flowey_1'))) fFrames.push(Paths.sprite('flowey_1'));
        if (fFrames.length == 0) fFrames = [Paths.sprite('flowey_0')];

        loadGraphic(fFrames[0]);
        scale.set(2, 2);
        reposition();
        //scrollFactor.set();
        active = true;
    }

    function reposition():Void
    {
        x = anchorX - width / 2;
        y = anchorY - height;
    }

    public function nearPlayer():Bool
    {
        var p = OverworldState.instance.player;
        if (p == null) return false;
        var dx = (anchorX) - (p.x + p.width / 2);
        var dy = (anchorY - height / 2) - (p.y + p.height / 2);
        return Math.sqrt(dx * dx + dy * dy) < 45;
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (fFrames.length > 1)
        {
            fTimer += elapsed;
            if (fTimer >= fDelay) { fTimer = 0; fIdx = 1 - fIdx; loadGraphic(fFrames[fIdx]); reposition(); }
        }

        if (OverworldState.instance.dialogue.active) return;

        var z = FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonA.justPressed #end;
        if (z && nearPlayer())
        {
            OverworldState.instance.dialogue.play([
                "* Howdy! I'm FLOWEY.",
                "* FLOWEY the FLOWER!",
                "* You're new to the UNDERGROUND, huh?",
                "* Golly, you must be so confused.",
                "* Someone ought to teach you how things work around here!"
            ], null , "floweytalk1"); 
            OverworldState.instance.dialogue.append([
                    "* In this world, it's KILL or BE KILLED.",
                    "* Why, you ask? Well, in this world, it's kill or be killed.",
                    "* Why? Because this world is full of evil, and HATE.",
                    "* And I don't mean like 'hate' as in 'I hate you'.",
                    "* I mean HATE as in 'I HATE everyone and everything'.",
                    "* Got it?",
                    "* Good. Now go on and make your way through the world.",
                    "* And remember, KILL or BE KILLED."
                ], null , "floweytalk2");
            };
        }
    }