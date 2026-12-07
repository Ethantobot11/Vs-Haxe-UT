package substates;

import backends.Paths;
import backends.Global;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import states.PlayState;
import states.TitleState;

class GameOverSubState extends SubState
{
    var camOver:FlxCamera;
    var heart:FlxSprite;

    var gameOverImg:FlxSprite;
    var determinedText:FlxText;
    var soul:FlxSprite;
    var optionContinue:FlxText;
    var optionLeave:FlxText;
    var selected:Int = 0;
    var menuReady:Bool = false;

    override public function create()
    {
        super.create();

        camOver = new FlxCamera();
        camOver.bgColor = FlxColor.BLACK;
        FlxG.cameras.add(camOver, false);

        heart = PlayState.instance.heart;
        heart.color = FlxColor.RED;
        heart.cameras = [camOver];
        heart.visible = true;
        heart.screenCenter();
        PlayState.instance.camGame.visible = false;

        #if TOUCH_CONTROLS
		addMobilePad('LEFT_RIGHT', 'A');
		addMobilePadCamera();
		#end
        new FlxTimer().start(0.5, (tmr:FlxTimer) ->
        {
            FlxG.sound.music.stop();
            FlxTween.tween(heart, {y: FlxG.height * 0.75}, 1.0, {
                ease: flixel.tweens.FlxEase.quadOut,
                onComplete: function(t:FlxTween) {
                    breakHeart();
                }
            });
        }, 1);
    }

    function breakHeart():Void
    {
        FlxG.sound.play(Paths.sound('heartbeatbreaker'));
        heart.loadGraphic(Paths.sprite('heart-broken'));
        heart.color = FlxColor.RED;

        new FlxTimer().start(0.5, (tmr:FlxTimer) ->
        {
            FlxG.sound.play(Paths.sound('heartsplosion'));
            heart.visible = false;
            spawnShards(heart.x, heart.y);
            new FlxTimer().start(0.8, (tmr2:FlxTimer) ->
            {
                gameOverImg = new FlxSprite(0, FlxG.height + 50, Paths.sprite('gameoverbg'));
                gameOverImg.scrollFactor.set();
                gameOverImg.cameras = [camOver];
                gameOverImg.screenCenter(X);
                add(gameOverImg);

                FlxTween.tween(gameOverImg, {y: FlxG.height * 0.2}, 1.2, {
                    ease: flixel.tweens.FlxEase.quadOut,
                    onComplete: function(t:FlxTween) {
                        showDeterminedText();
                    }
                });
            }, 1);
        }, 1);
    }

    function showDeterminedText():Void
    {
        determinedText = new FlxText(0, gameOverImg.y + gameOverImg.height + 30, FlxG.width, '', 24);
        determinedText.font = Paths.font('DTM-Mono');
        determinedText.color = FlxColor.WHITE;
        determinedText.alignment = CENTER;
        determinedText.scrollFactor.set();
        determinedText.cameras = [camOver];
        add(determinedText);

        typeText('* Stay determined...', determinedText, 0.06, () ->
        {
            new FlxTimer().start(1.5, (tmr:FlxTimer) -> showMenu(), 1);
        });
    }

    function spawnShards(x:Float, y:Float):Void
    {
        var offsets = [[-2,0],[0,3],[2,6],[8,0],[10,3],[12,6]];
        for (o in offsets)
        {
            var s = new HeartShard(x + o[0], y + o[1]);
            s.cameras = [camOver];
            add(s);
        }
    }

    function showMenu():Void
    {
        determinedText.text = '';
        determinedText.alpha = 1;

        soul = new FlxSprite(0, -400, Paths.sprite('heart'));
        soul.color = FlxColor.RED;
        soul.scrollFactor.set();
        soul.cameras = [camOver];
        soul.screenCenter();
        soul.y -= 40;
        add(soul);

        optionContinue = new FlxText(0, soul.y + 60, FlxG.width / 2, 'CONTINUE', 28);
        optionContinue.font = Paths.font('DTM-Mono');
        optionContinue.alignment = CENTER;
        optionContinue.scrollFactor.set();
        optionContinue.cameras = [camOver];
        add(optionContinue);

        optionLeave = new FlxText(FlxG.width / 2, soul.y + 60, FlxG.width / 2, 'GIVE UP', 28);
        optionLeave.font = Paths.font('DTM-Mono');
        optionLeave.alignment = CENTER;
        optionLeave.scrollFactor.set();
        optionLeave.cameras = [camOver];
        add(optionLeave);

        menuReady = true;
        updateSelection();
    }

    function updateSelection():Void
    {
        optionContinue.color = selected == 0 ? FlxColor.RED : FlxColor.WHITE;
        optionLeave.color = selected == 1 ? FlxColor.RED : FlxColor.WHITE;
        soul.x = (selected == 0 ? optionContinue.x + optionContinue.width / 2 : optionLeave.x + optionLeave.width / 2) - soul.width / 2;
        soul.y = optionContinue.y - soul.height - 10;
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (menuReady)
        {
            if (FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end || FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end)
            {
                selected = selected == 0 ? 1 : 0;
                FlxG.sound.play(Paths.sound('menumove'));
                updateSelection();
            }
            else if (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
            {
                FlxG.sound.play(Paths.sound('menuconfirm'));
                if (selected == 0)
                {
                    Global.hp = Global.maxHp;
                    PlayState.instance.isDead = false;
                    PlayState.instance.camGame.visible = true;
                    close();
                }
                else
                {
                    FlxG.switchState(new TitleState());
                }
            }
        }
    }

    function typeText(msg:String, target:FlxText, delay:Float, ?onDone:Void->Void):Void
    {
        var i = 0;
        new FlxTimer().start(delay, function(tmr:FlxTimer)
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

private class HeartShard extends FlxSprite
{
    var born:Float = 0;
    var life:Float = 2.5;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        frames = Paths.spritesheet({
            key: 'heartshards',
            sheet: [{animation: 'shard', path: 'heartshards', frames: [0, 1, 2, 3, 4]}]
        });
        animation.addByPrefix('shard', 'shard', 7, true);
        animation.play('shard');

        color = FlxColor.RED;
        scrollFactor.set();
        var dir = FlxG.random.float(0, 360) * Math.PI / 180;
        var sp = 210;
        velocity.x = Math.cos(dir) * sp;
        velocity.y = Math.sin(dir) * sp;
        acceleration.y = 180;

        born = FlxG.game.ticks / 1000;
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);
        var age = (FlxG.game.ticks / 1000) - born;
        if (age > life || y > FlxG.height + 60 || x < -60 || x > FlxG.width + 60)
            destroy();
    }
}
