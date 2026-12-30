package substates;

import backends.Paths;
import backends.Global;
import backends.SubState;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import states.*;

class GameOverSubState extends SubState
{
    var heart:CitroSprite;
    var box:CitroSprite;
    var text:CitroText;

    var gameOverImg:CitroSprite;
    var determinedText:CitroText;
    var soul:CitroSprite;
    var optionContinue:CitroText;
    var optionLeave:CitroText;
    var selected:Int = 0;
    var menuReady:Bool = false;

    override public function create()
    {
        super.create();

        heart = PlayState.instance.heart;
        heart.color = CitroColor.RED;
        heart.visible = true;

        #if TOUCH_CONTROLS
        addMobilePad('LEFT_RIGHT', 'A');
        addMobilePadCamera();
        #end
        new CitroTimer().start(0.5, (tmr:CitroTimer) ->
        {
            CitroG.sound.music.stop();
            CitroTween.tween(heart, {y: CitroG.HEIGHT * 0.75}, 1.0, {
                onComplete: function(t:CitroTween) {
                    breakHeart();
                }
            });
        }, 1);
    }

    function breakHeart():Void
    {
        CitroG.sound.play(Paths.sound('heartbeatbreaker'));
        heart.loadGraphic(Paths.sprite('heart-broken'));
        heart.color = CitroColor.RED;

        new CitroTimer().start(0.5, (tmr:CitroTimer) ->
        {
            CitroG.sound.play(Paths.sound('heartsplosion'));
            heart.visible = false;
            spawnShards(heart.x, heart.y);
            new CitroTimer().start(0.8, (tmr2:CitroTimer) ->
            {
                gameOverImg = new CitroSprite(0, CitroG.HEIGHT + 50);
                gameOverImg.loadGraphic(Paths.sprite('gameoverbg'));
                add(gameOverImg);

                CitroTween.tween(gameOverImg, {y: CitroG.HEIGHT * 0.2}, 1.2, {
                    onComplete: function(t:CitroTween) {
                        showDeterminedText();
                    }
                });
            }, 1);
        }, 1);
    }

    function showDeterminedText():Void
    {
        determinedText = new CitroText(0, gameOverImg.y + gameOverImg.height + 30, CitroG.WIDTH, '', 24);
        determinedText.font = Paths.font('DTM-Mono');
        determinedText.color = CitroColor.WHITE;
        add(determinedText);

        typeText('* Stay determined...', determinedText, 0.06, () ->
        {
            new CitroTimer().start(1.5, (tmr:CitroTimer) -> showMenu(), 1);
        });
    }

    function spawnShards(x:Float, y:Float):Void
    {
        var offsets = [[-2,0],[0,3],[2,6],[8,0],[10,3],[12,6]];
        for (o in offsets)
        {
            var s = new HeartShard(x + o[0], y + o[1]);
            add(s);
        }
    }

    function showMenu():Void
    {
        determinedText.text = '';
        determinedText.color = CitroColor.WHITE;

        soul = new CitroSprite(0, -400);
        soul.loadGraphic(Paths.sprite('heart'));
        soul.color = CitroColor.RED;
        soul.screenCenter();
        soul.y -= 40;
        add(soul);

        optionContinue = new CitroText(0, soul.y + 60, CitroG.WIDTH / 2, 'CONTINUE', 28);
        optionContinue.font = Paths.font('DTM-Mono');
        optionContinue.color = CitroColor.WHITE;
        add(optionContinue);

        optionLeave = new CitroText(CitroG.WIDTH / 2, soul.y + 60, CitroG.WIDTH / 2, 'GIVE UP', 28);
        optionLeave.font = Paths.font('DTM-Mono');
        optionLeave.color = CitroColor.WHITE;
        add(optionLeave);

        menuReady = true;
        updateSelection();
    }

    function updateSelection():Void
    {
        optionContinue.color = selected == 0 ? CitroColor.RED : CitroColor.WHITE;
        optionLeave.color = selected == 1 ? CitroColor.RED : CitroColor.WHITE;
        soul.x = (selected == 0 ? optionContinue.x + optionContinue.width / 2 : optionLeave.x + optionLeave.width / 2) - soul.width / 2;
        soul.y = optionContinue.y - soul.height - 10;
    }

    override public function update(delta:Int)
    {
        super.update(delta);

        if (!menuReady) return;

        // keyboard input handled elsewhere for 3DS

        if (HID.keyPressed(HIDKey.DLEFT) || HID.keyPressed(HIDKey.DRIGHT))
        {
            selected = selected == 0 ? 1 : 0;
            CitroG.sound.play(Paths.sound('menumove'));
            updateSelection();
        }
        else if (HID.keyPressed(HIDKey.A))
        {
            CitroG.sound.play(Paths.sound('menuconfirm'));
            if (selected == 0)
            {
                Global.hp = Global.maxHp;
                CitroG.switchState(new PlayState());
            }
            else
            {
                CitroG.switchState(new MainMenuState());
            }
        }
    }

    function typeText(msg:String, target:CitroText, delay:Float, ?onDone:Void->Void):Void
    {
        var i = 0;
        new CitroTimer().start(delay, function(tmr:CitroTimer)
        {
            if (i >= msg.length)
            {
                tmr.cancel();
                if (onDone != null) onDone();
            }
            else
            {
                target.text += msg.charAt(i);
                i++;
            }
        }, msg.length + 1);
    }
}

private class HeartShard extends CitroSprite
{
    var born:Float = 0;
    var life:Float = 2.5;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        loadGraphic(Paths.sprite('heartshards'));
        color = CitroColor.RED;
        scrollFactor.set();
        var dir = CitroG.random.float(0, 360) * Math.PI / 180;
        var sp = 210;
        velocity.x = Math.cos(dir) * sp;
        velocity.y = Math.sin(dir) * sp;
        acceleration.y = 180;

        born = Std.int(Date.now().getTime() / 1000);
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        var age = (Std.int(Date.now().getTime() / 1000)) - born;
        if (age > life || y > CitroG.HEIGHT + 60 || x < -60 || x > CitroG.WIDTH + 60)
            destroy();
    }
}
