package states;

import backends.Paths;
import backends.Global;
import backends.Sans;
import backends.GasterBlaster;
import backends.TxtReader;
import backends.Attack;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.backend.CitroColor;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backends.State;
import substates.GameOverSubState;

class PlayState extends State
{
    public static var instance:PlayState;

    public var selected:Int = 0;
    public var introDone:Bool = false;

    public var monster:Sans;
    public var heart:CitroSprite;
    public var box:CitroSprite;

    public var choices:Array<String> = ["FIGHT", "ACT", "ITEM", "MERCY"];
    public var camGame:Dynamic;
    public var attackPassed:Int = 0;
    public var patternIndex:Int = 0;
    public var isDanmaku:Bool = false;
    public var scripts:Dynamic;
    public var activeAttacks:Array<Dynamic> = [];
    public var defaultText:String = "";
    public var dialogText:CitroText;
    public var arrayChoiceSelected:Bool = false;
    public var arrayChoiceMenuOpened:Bool = false;
    public var arraySelected:Int = 0;
    public var choiceChoiced:Bool = false;
    public var choiceSelected:Bool = false;
    public var attacked:Bool = false;

    public override function create()
    {
        super.create();

        instance = this;

        monster = new Sans(0, 50, "Sans");
        add(monster);

        var uiScale = CitroG.UI_SCALE;
        box = new CitroSprite(Std.int(30 * uiScale), Std.int(140 * uiScale));
        box.makeGraphic(Std.int(340 * uiScale), Std.int(90 * uiScale), CitroColor.BLACK);
        add(box);

        heart = new CitroSprite(Std.int(200 * uiScale), Std.int(180 * uiScale));
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED;
        heart.scale.set(0.6 * uiScale, 0.6 * uiScale);
        add(heart);

        #if TOUCH_CONTROLS
        addMobilePad('FULL', 'A_B');
        addMobilePadCamera();
        #end

        CitroG.sound.playMusic(Paths.music('battle1'));
    }

    override public function update(delta:Int)
    {
        super.update(delta);

        if (substate != null) return;

        // keyboard input handled elsewhere for 3DS

        if (Global.hp <= 0 && !isDead) {
            isDead = true;
            triggerGameOver(0);
        }

        // Danmaku movement
        if (isBlueSoul)
        {
            if (HID.keyHeld(HIDKey.DLEFT)) heart.x -= Global.speed;
            if (HID.keyHeld(HIDKey.DRIGHT)) heart.x += Global.speed;
            soulVelY += GRAVITY / 60.0; heart.y += soulVelY / 60.0;
            var floorY = (box.y + box.height) - heart.height - 6;
            var onG = heart.y >= floorY; if (onG) { heart.y = floorY; soulVelY = 0; }
            if (HID.keyPressed(HIDKey.DUP) && onG) soulVelY = -JUMP;
            if (heart.x < box.x) heart.x = box.x;
            if (heart.x > box.x + box.width - heart.width) heart.x = box.x + box.width - heart.width;
            if (heart.y < box.y) heart.y = box.y;
            if (heart.y > box.y + box.height - heart.height) heart.y = box.y + box.height - heart.height;
        }
        else
        {
            if (HID.keyHeld(HIDKey.DUP)) heart.y -= Global.speed;
            if (HID.keyHeld(HIDKey.DDOWN)) heart.y += Global.speed;
            if (HID.keyHeld(HIDKey.DLEFT)) heart.x -= Global.speed;
            if (HID.keyHeld(HIDKey.DRIGHT)) heart.x += Global.speed;
            if (heart.x < box.x) heart.x = box.x;
            if (heart.x > box.x + box.width - heart.width) heart.x = box.x + box.width - heart.width;
            if (heart.y < box.y) heart.y = box.y;
            if (heart.y > box.y + box.height - heart.height) heart.y = box.y + box.height - heart.height;
        }
    }

    public var isDead:Bool = false;
    public var isBlueSoul:Bool = false;
    var soulVelY:Float = 0;
    final GRAVITY:Float = 1400;
    final JUMP:Float = 480;
    var onGround:Bool = false;

    public function handleOverlap(player:CitroSprite, object:CitroSprite):Void
    {
        if (object.visible) {
            Global.hp = Std.int(Math.max(0, Global.hp - 1));
            if (Global.hp <= 0 && !isDead) { isDead = true; triggerGameOver(0); }
        }
    }

    public function triggerGameOver(dmg:Int = 0):Void
    {
        if (isDead) return;
        if (dmg > 0) Global.hp -= dmg;
        if (Global.hp > 0) return;
        isDead = true;
        openSubState(new GameOverSubState());
    }

    public function startMonsterTurn()
    {
        activeAttacks = [];
        if (!introDone)
        {
            introDone = true;
            monster.speech.playIntro([
                "it's a beautiful day outside.",
                "birds are singing,\nflowers are blooming...",
                "on days like these,\nkids like you..."
            ], () -> {
                monster.speech.playIntro(["SHOULD BURN IN HELL."], () -> startNormalTurn());
            });
            return;
        }
        startNormalTurn();
    }

    public function startNormalTurn()
    {
        monster.sayRandom(() -> {
            CitroTween.tweenObject(box, {x: 150, width: 90}, 0.5, {
                onComplete: () ->
                {
                    changeChoice();
                    heart.x = ((box.x + box.width / 2) - heart.width / 2);
                    heart.y = ((box.y + box.height / 2) - heart.height / 2);
                    heart.visible = true;
                    isDanmaku = true;
                    startAttack();
                }
            });
        });
    }

    public function startPlayerTurn():Void {
        activeAttacks = [];
        heart.visible = false;
        attacked = false;
        arrayChoiceSelected = false;
        arrayChoiceMenuOpened = false;
        arraySelected = 0;
        choiceChoiced = false;
        choiceSelected = false;
        isBlueSoul = false;
        heart.color = CitroColor.RED;
        soulVelY = 0;

        CitroTween.tweenObject(box, {x: 30, width: 340}, 0.5, {
            onComplete: () ->
            {
                changeChoice();
                dialogText.text = defaultText;
                heart.visible = true;
                isDanmaku = false;
            }
        });
    }

    public function startAttack()
    {
        scripts.call("onStartAttack");
        attackPassed++;
        isBlueSoul = false;
        heart.color = Global.CYAN;

        switch (patternIndex % 6)
        {
            case 0: patternHorizontalSweep();
            case 1: patternVerticalFall();
            case 2: patternBlueWall();
            case 3: patternGappyRow();
            case 4: patternBoneWall();
            case 5: patternGasterBlast();
        }
        patternIndex++;

        CitroTimer.start(7.0, () ->
        {
            if (isDanmaku) startPlayerTurn();
        }, 1);
    }

    public function loadCsvAttack(txt:String) {
        for (line in TxtReader.readTxtFile(txt))
        {
            var data = line.split("|");
            if(data.length < 10) continue;
            var delay = Std.parseFloat(data[0]);
            CitroTimer.start(delay, () -> {
                spawnBoneFromData(data);
            });
        }
    }

    public function spawnBoneFromData(data:Array<String>):Void
    {
        // data format: delay|image|x|y|angle|color|toX|toY|time|...
        if (data.length < 9) return;
        var image = data[1];
        var x = Std.parseFloat(data[2]);
        var y = Std.parseFloat(data[3]);
        var angle = Std.parseInt(data[4]);
        var colorStr = data[5];
        var color = colorStr == "WHITE" ? CitroColor.WHITE : 
                      colorStr == "CYAN" ? Global.CYAN : 
                      colorStr == "RED" ? CitroColor.RED : CitroColor.WHITE;
        var toX = Std.parseFloat(data[6]);
        var toY = Std.parseFloat(data[7]);
        var time = Std.parseFloat(data[8]);
        
        spawnBone(image, x, y, angle, color, toX, toY, time);
    }

    public function spawnBone(image:String, x:Float, y:Float, angle:Int, color:CitroColor, toX:Float, toY:Float, time:Float):Void
    {
        var bone:Attack = new Attack(image, x, y, 1);
        bone.color = color;
        add(bone);
        activeAttacks.push(bone);

        if (bone.AttackImage.angle != angle) bone.AttackImage.angle = angle;
        if (bone.AttackHitbox.angle != angle) bone.AttackHitbox.angle = angle;

        CitroTween.tweenObject(bone, {x: toX, y: toY}, time, {
            onComplete: () -> {
                activeAttacks = activeAttacks.filter(a -> a != bone);
                remove(bone, true);
            }
        });
    }

    function boxBounds()
    {
        var l = box.x + 8;
        var r = box.x + box.width + 8;
        var t = box.y + 8;
        var b = box.y + box.height + 8;
        return {l:l, r:r, t:t, b:b};
    }

    function patternHorizontalSweep():Void
    {
        var bb = boxBounds();
        for (i in 0...3)
            CitroTimer.start(0.8 * i, () ->
                spawnBone('bone_long', bb.l - 60, bb.t + Math.random()*(bb.b-bb.t-20), 0, CitroColor.WHITE, bb.r + 60, bb.t + Math.random()*(bb.b-bb.t-20), 2.6), 1);
    }

    function patternVerticalFall():Void
    {
        var bb = boxBounds();
        for (i in 0...4)
            CitroTimer.start(0.6 * i, () ->
            {
                var bx = bb.l + (bb.r - bb.l) * (i / 3);
                spawnBone('BoneV', bx, bb.t - 60, 0, CitroColor.WHITE, bx, bb.b + 60, 2.2);
            }, 1);
    }

    function patternBlueWall():Void
    {
        isBlueSoul = true; heart.color = Global.CYAN;
        var bb = boxBounds();
        for (i in 0...5)
            CitroTimer.start(0.5 * i, () ->
                spawnBone('bone_long', bb.l - 60, bb.t + i * ((bb.b - bb.t) / 5), 0, Global.CYAN, bb.r + 60, bb.t + i * ((bb.b - bb.t) / 5), 3.0), 1);
    }

    function patternGappyRow():Void
    {
        isBlueSoul = true; heart.color = Global.CYAN;
        var bb = boxBounds();
        var gap = CitroG.random.int(0, 4);
        for (i in 0...5)
        {
            if (i == gap) continue;
            var bx = bb.l + (bb.r - bb.l) * (i / 4);
            CitroTimer.start(0.25 * i, () ->
                spawnBone('BoneV', bx, bb.t - 60, 0, CitroColor.WHITE, bx, bb.b + 60, 2.4), 1);
        }
    }

    function patternBoneWall():Void
    {
        isBlueSoul = true; heart.color = Global.CYAN;
        var bb = boxBounds();
        for (i in 0...8)
            CitroTimer.start(0.7 * i, () ->
                spawnBone('bone_normal', bb.l - 40, bb.b - 14, 0, CitroColor.WHITE, bb.r + 40, bb.b - 14, 2.0), 1);
    }

    function patternGasterBlast():Void
    {
        isBlueSoul = false; heart.color = CitroColor.RED;
        var bb = boxBounds();
        for (i in 0...3)
            CitroTimer.start(1.0 * i, () ->
            {
                var gb = new GasterBlaster(bb.l + CitroG.random.floating(0, bb.r - bb.l), bb.t + CitroG.random.floating(0, bb.b - bb.t), heart);
                add(gb);
            }, 1);
    }

    function changeChoice(num:Int = 0):Void
    {
        if (num != 0)
            CitroG.sound.play(Paths.sound('menumove'));

        selected = (selected + num) % choices.length; if (selected < 0) selected += choices.length;
    }

}
