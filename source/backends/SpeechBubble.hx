package backends;

import flixel.FlxSprite;
import flixel.FlxG;
import flixel.addons.text.FlxTypeText;
import flixel.util.FlxColor;
import flixel.FlxCamera;

class SpeechBubble
{
    public var bubble:FlxSprite;
    public var text:FlxTypeText;
    public var isTyping:Bool = false;
    public var onFinish:Void->Void;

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

        text = new FlxTypeText(0, 0, 120, '', 16, true);
        text.font = Paths.font('DTM-Mono');
        text.color = FlxColor.BLACK;
        text.scrollFactor.set();
        text.cameras = [cam];
        text.visible = false;
        FlxG.state.add(text);
    }

    public function say(msg:String, ?bubbleKey:String = 'blconabove', ?txtSound:String = 'txt-sans', ?callback:Void->Void = null):Void
    {
        bubble.loadGraphic(Paths.sprite(bubbleKey));
        bubble.updateHitbox();
        var sans = cast(owner, Sans);
        var headCenterX = sans.head.x + (sans.head.width / 2);
        var headTopY = sans.head.y;

        bubble.x = headCenterX - (bubble.width / 2);
        bubble.y = headTopY - bubble.height - 10;
        bubble.visible = true;

        text.resetText('* ' + msg);
        text.x = bubble.x + 12;
        text.y = bubble.y + 12;
        text.visible = true;
        
        onFinish = callback;
        isTyping = true;
        text.sounds = [FlxG.sound.load(Paths.sound(txtSound), 0.86)];
        text.start(0.04, true);
    }

    public function skip():Void
    {
        if (isTyping) {
            text.skip();
            isTyping = false;
            if (onFinish != null) onFinish();
        }
    }

    public function hide():Void
    {
        bubble.visible = false;
        text.visible = false;
        isTyping = false;
    }
}