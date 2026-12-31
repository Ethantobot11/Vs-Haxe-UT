package backends;

import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.backend.CitroColor;
import citro.backend.CitroTimer;
import backends.Paths;
import backends.Sans;

class SpeechBubble
{
    public var bubble:CitroSprite;
    public var text:CitroText;
    public var isTyping:Bool = false;
    public var onFinish:Void->Void;

    var owner:CitroObject;
    var fullText:String = "";
    var currentIndex:Int = 0;
    var typeTimer:Float = 0;

    public function new(owner:CitroObject)
    {
        this.owner = owner;

        bubble = new CitroSprite(0, 0);
        bubble.loadGraphic(Paths.sprite('blconabove'));
        bubble.visible = false;

        text = new CitroText(0, 0, '');
        text.color = CitroColor.BLACK;
        text.visible = false;
        text.loadFont(Paths.font('DTM-Mono'));
    }

    public function say(msg:String, ?bubbleKey:String = null, ?txtSound:String = 'txt-sans', ?callback:Void->Void = null):Void
    {
        if (bubbleKey == null)
        {
            var pool = ['blconabove', 'blconbelow', 'blconsmt', 'blconsmt2', 'blcontiny', 'blcontl', 'blconwd'];
            bubbleKey = pool[Std.int(Math.random() * pool.length)];
        }

        bubble.loadGraphic(Paths.sprite(bubbleKey));

        var sans = cast(owner, Sans);
        var headCenterX = sans.head.x + (sans.head.width / 2);
        var headTopY = sans.head.y;

        bubble.x = headCenterX - (bubble.width / 2);
        bubble.y = headTopY - bubble.height - 10;
        bubble.visible = true;

        fullText = '* ' + msg;
        currentIndex = 0;
        text.text = "";
        text.x = bubble.x + 12;
        text.y = bubble.y + 12;
        text.visible = true;

        onFinish = callback;
        isTyping = true;
        
        startTyping();
    }
    
    function startTyping():Void {
        CitroTimer.start(0.03, () -> {
            if (currentIndex >= fullText.length) {
                isTyping = false;
                if (onFinish != null) onFinish();
                return;
            }
            text.text += fullText.charAt(currentIndex);
            currentIndex++;
        }, fullText.length + 1);
    }

    public function playIntro(lines:Array<String>, ?onDone:Void->Void):Void
    {
        var i = 0;
        function next() {
            if (i >= lines.length) { hide(); if (onDone != null) onDone(); return; }
            say(lines[i], null, 'txt-sans', next);
            i++;
        }
        next();
    }

    public function skip():Void
    {
        if (isTyping) {
            text.text = fullText;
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
