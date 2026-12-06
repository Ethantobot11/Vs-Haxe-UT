package backends;

import flixel.FlxSprite;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.FlxCamera;

/**
 * Positions a speech bubble above Sans and types text inside it.
 * Bubble sprites available: blconabove, blconbelow, blconsmp, blconsmt,
 * blconsmt_short, blconsmt_s_hrt, blcontiny, blcontinyabove, blcontl, blconwd
 */
class SpeechBubble
{
    public var bubble:FlxSprite;
    public var text:FlxText;

    var cam:FlxCamera;
    var owner:FlxSprite;

    public function new(cam:FlxCamera, owner:FlxSprite)
    {
        this.cam = cam;
        this.owner = owner;

        bubble = new FlxSprite(0, 0, Paths.sprite('blconabove'));
        bubble.scrollFactor.set();
        bubble.cameras = [cam];
        bubble.visible = false;
        FlxG.state.add(bubble);

        text = new FlxText(0, 0, 120, '', 16);
        text.font = Paths.font('DTM-Mono');
        text.color = FlxColor.BLACK;
        text.scrollFactor.set();
        text.cameras = [cam];
        text.visible = false;
        FlxG.state.add(text);
    }

    public function say(msg:String, ?bubbleKey:String = 'blconabove', ?txtSound:String = 'txt2'):Void
    {
        bubble.loadGraphic(Paths.sprite(bubbleKey));
        bubble.updateHitbox();
        bubble.x = owner.x + (owner.width / 2) - (bubble.width / 2);
        bubble.y = owner.y - bubble.height - 10;
        bubble.visible = true;

        text.text = msg;
        text.x = bubble.x + 12;
        text.y = bubble.y + 12;
        text.visible = true;

        FlxG.sound.play(Paths.sound(txtSound));
    }

    public function hide():Void
    {
        bubble.visible = false;
        text.visible = false;
    }
}