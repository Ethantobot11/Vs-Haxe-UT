package states;

import backends.Paths;
import backends.Global;
import backends.GasterBlaster;
import backends.Attack;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backends.State;

class TestSansBattle extends State
{
    var heart:CitroSprite;
    var label:CitroText;
    var activeAttacks:Array<Dynamic> = [];
    var isBlueSoul:Bool = false;
    var soulVelY:Float = 0;
    final GRAVITY:Float = 1400;
    final JUMP:Float = 480;
    var step:Int = 0;

    var names:Array<String> = [
        "0: HORIZONTAL SWEEP (red)",
        "1: VERTICAL FALL (red)",
        "2: BLUE WALL (blue)",
        "3: GAPPY ROW (blue)",
        "4: BONE WALL JUMP (blue)",
        "5: GASTER BLAST (red)",
        "6: (loop)"
    ];

    override public function create()
    {
        super.create();

        var uiScale = CitroG.UI_SCALE;
        box = new CitroSprite(Std.int(30 * uiScale), Std.int(140 * uiScale));
        box.makeGraphic(Std.int(340 * uiScale), Std.int(90 * uiScale), CitroColor.BLACK);
        add(box);

        heart = new CitroSprite(Std.int(200 * uiScale), Std.int(180 * uiScale));
        heart.loadGraphic(Paths.sprite('heart'));
        heart.color = CitroColor.RED;
        heart.scale.set(0.6 * uiScale, 0.6 * uiScale);
        add(heart);

        label = new CitroText(Std.int(10 * uiScale), Std.int(10 * uiScale), "Z = next pattern | X = back to menu");
        label.color = CitroColor.WHITE;
        label.scale.set(uiScale, uiScale);
        label.loadFont(Paths.font('DTM-Mono'));
        add(label);

        runStep();
    }

    var box:CitroSprite;

    function runStep():Void
    {
        activeAttacks = [];
        isBlueSoul = false;
        heart.color = CitroColor.RED;
        label.text = names[step % 6];
        var bb = bounds();
        switch (step % 6)
        {
            case 0: for (i in 0...3) CitroTimer.start(0.8*i, () -> bone('bone_long', bb.l-60, bb.t+Math.random()*(bb.b-bb.t-20), 0, CitroColor.WHITE, bb.r+60, bb.t+Math.random()*(bb.b-bb.t-20), 2.6), 1);
            case 1: for (i in 0...4) CitroTimer.start(0.6*i, () -> { var x=bb.l+(bb.r-bb.l)*(i/3); bone('BoneV', x, bb.t-60, 0, CitroColor.WHITE, x, bb.b+60, 2.2); }, 1);
            case 2: blue(); for (i in 0...5) CitroTimer.start(0.5*i, () -> bone('bone_long', bb.l-60, bb.t+i*((bb.b-bb.t)/5), 0, Global.CYAN, bb.r+60, bb.t+i*((bb.b-bb.t)/5), 3.0), 1);
            case 3: blue(); var gap=Std.int(Math.random()*4); for (i in 0...5) { if (i==gap) continue; var x=bb.l+(bb.r-bb.l)*(i/4); CitroTimer.start(0.25*i, () -> bone('BoneV', x, bb.t-60, 0, CitroColor.WHITE, x, bb.b+60, 2.4), 1); }
            case 4: blue(); for (i in 0...8) CitroTimer.start(0.7*i, () -> bone('bone_normal', bb.l-40, bb.b-14, 0, CitroColor.WHITE, bb.r+40, bb.b-14, 2.0), 1);
            case 5: for (i in 0...3) CitroTimer.start(1.0*i, () -> { var g=new GasterBlaster(bb.l+Math.random()*(bb.r-bb.l), bb.t+Math.random()*(bb.b-bb.t), heart); add(g); }, 1);
        }
    }

    function blue():Void { isBlueSoul = true; heart.color = Global.CYAN; soulVelY = 0; heart.y = bounds().b - heart.height - 6; }
    function bounds() { var l=box.x+8, r=box.x+box.width-8, t=box.y+8, b=box.y+box.height-8; return {l:l, r:r, t:t, b:b}; }

    function bone(img:String, x:Float, y:Float, ang:Int, col:CitroColor, toX:Float, toY:Float, time:Float):Void
    {
        var b = new Attack(img, x, y, 1); b.color = col; add(b); activeAttacks.push(b);
        b.x = ang; b.AttackHitbox.angle = ang;
        CitroTween.tweenObject(b, {x:toX, y:toY}, time, {onComplete: () -> { activeAttacks = activeAttacks.filter(a -> a != b); remove(b, true); }});
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        // keyboard input handled elsewhere for 3DS

        if (isBlueSoul)
        {
            if (HID.keyHeld(HIDKey.DLEFT)) heart.x -= Global.speed;
            if (HID.keyHeld(HIDKey.DRIGHT)) heart.x += Global.speed;
            soulVelY += GRAVITY / 60.0; heart.y += soulVelY / 60.0;
            var floorY = (box.y + box.height) - heart.height - 6;
            var onG = heart.y >= floorY; if (onG) { heart.y = floorY; soulVelY = 0; }
            if (HID.keyPressed(HIDKey.DUP) && onG) soulVelY = -JUMP;
            // bound heart to box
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
}
