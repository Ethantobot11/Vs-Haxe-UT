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
    var uiScale:Float;

    override public function create()
    {
        super.create();

        uiScale = CitroG.UI_SCALE;
        heart = PlayState.instance.heart;
        heart.color = CitroColor.RED;
        heart.visible = true;

        #if TOUCH_CONTROLS
        addMobilePad('LEFT_RIGHT', 'A');
        addMobilePadCamera();
        #end
        CitroTimer.start(0.5, () ->
        {
            CitroG.sound.stopMusic();
            CitroTween.tweenObject(heart, {y: Std.int(CitroG.HEIGHT * 0.75)}, 1.0, {
                onComplete: () -> breakHeart()
            });
        }, 1);
    }

    function breakHeart():Void
    {
        CitroG.sound.play(Paths.sound('heartbeatbreaker'));
        heart.loadGraphic(Paths.sprite('heart-broken'));
        heart.color = CitroColor.RED;

        CitroTimer.start(0.5, () ->
        {
            CitroG.sound.play(Paths.sound('heartsplosion'));
            heart.visible = false;
            spawnShards(heart.x, heart.y);
            CitroTimer.start(0.8, () ->
            {
                gameOverImg = new CitroSprite(0, Std.int(CitroG.HEIGHT + 50 * uiScale));
                gameOverImg.loadGraphic(Paths.sprite('gameoverbg'));
                add(gameOverImg);

                CitroTween.tweenObject(gameOverImg, {y: Std.int(CitroG.HEIGHT * 0.2)}, 1.2, {
                    onComplete: () -> showDeterminedText()
                });
            }, 1);
        }, 1);
    }

    function showDeterminedText():Void
    {
        determinedText = new CitroText(0, gameOverImg.y + gameOverImg.height + Std.int(30 * uiScale), '');
        determinedText.color = CitroColor.WHITE;
        determinedText.scale.set(uiScale, uiScale);
        determinedText.loadFont(Paths.font('DTM-Mono'));
        add(determinedText);

        typeText('* Stay determined...', determinedText, 0.06, () ->
        {
            CitroTimer.start(1.5, () -> showMenu(), 1);
        });
    }

    function spawnShards(x:Float, y:Float):Void
    {
        var offsets = [[-2,0],[0,3],[2,6],[8,0],[10,3],[12,6]];
        for (o in offsets)
        {
            var s = new HeartShard(Std.int(x + o[0] * uiScale), Std.int(y + o[1] * uiScale));
            add(s);
        }
    }

    function showMenu():Void
    {
        determinedText.text = '';
        determinedText.color = CitroColor.WHITE;

        soul = new CitroSprite(0, Std.int(-400 * uiScale));
        soul.loadGraphic(Paths.sprite('heart'));
        soul.color = CitroColor.RED;
        soul.scale.set(uiScale, uiScale);
        soul.screenCenter();
        soul.y -= Std.int(40 * uiScale);
        add(soul);

        optionContinue = new CitroText(0, soul.y + Std.int(60 * uiScale), 'CONTINUE');
        optionContinue.color = CitroColor.WHITE;
        optionContinue.scale.set(uiScale, uiScale);
        optionContinue.loadFont(Paths.font('DTM-Mono'));
        add(optionContinue);

        optionLeave = new CitroText(Std.int(CitroG.WIDTH / 2 * uiScale), soul.y + Std.int(60 * uiScale), 'GIVE UP');
        optionLeave.color = CitroColor.WHITE;
        optionLeave.scale.set(uiScale, uiScale);
        optionLeave.loadFont(Paths.font('DTM-Mono'));
        add(optionLeave);

        menuReady = true;
        updateSelection();
    }

    function updateSelection():Void
    {
        optionContinue.color = selected == 0 ? CitroColor.RED : CitroColor.WHITE;
        optionLeave.color = selected == 1 ? CitroColor.RED : CitroColor.WHITE;
        soul.x = (selected == 0 ? optionContinue.x + optionContinue.width / 2 : optionLeave.x + optionLeave.width / 2) - soul.width / 2;
        soul.y = optionContinue.y - soul.height - Std.int(10 * uiScale);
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
        CitroTimer.start(delay, () ->
        {
            if (i >= msg.length)
            {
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
    var velX:Float = 0;
    var velY:Float = 0;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        loadGraphic(Paths.sprite('heartshards'));
        color = CitroColor.RED;
        var dir = CitroG.random.floating(0, 360) * Math.PI / 180;
        var sp = 210;
        velX = Math.cos(dir) * sp;
        velY = Math.sin(dir) * sp;

        born = Std.int(Date.now().getTime() / 1000);
    }

    override public function update():Bool
    {
        super.update();
        x += velX / 60.0;
        y += velY / 60.0;
        velY += 180 / 60.0;
        var age = (Std.int(Date.now().getTime() / 1000)) - born;
        if (age > life || y > CitroG.HEIGHT + 60 || x < -60 || x > CitroG.WIDTH + 60)
            destroy();
        return true;
    }
}
