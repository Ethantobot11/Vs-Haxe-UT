package states;

import backends.Paths;
import backends.Global;
import backends.GasterBlaster;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.shapes.FlxShapeBox;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;
import flixel.util.FlxTimer;
import backends.State;
import openfl.display.JointStyle;

class TestSansBattle extends State
{
    var camGame:FlxCamera;
    var box:FlxShapeBox;
    var heart:FlxSprite;
    var label:FlxText;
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
        camGame = new FlxCamera(); camGame.bgColor.alpha = 0;
        FlxG.cameras.add(camGame, false);

        box = new FlxShapeBox(32, 250, 570, 135, {thickness:6, jointStyle:JointStyle.MITER, color:FlxColor.WHITE}, FlxColor.BLACK);
        box.scrollFactor.set(); box.cameras = [camGame]; add(box);

        heart = new FlxSprite(300, 300, Paths.sprite('heart'));
        heart.color = FlxColor.RED; heart.scrollFactor.set(); heart.cameras = [camGame]; add(heart);

        label = new FlxText(10, 10, 0, "Z = next pattern | X = back to menu", 20);
        label.font = Paths.font('Small'); label.color = FlxColor.WHITE;
        label.scrollFactor.set(); label.cameras = [camOverlay]; add(label);

        runStep();
    }

    function runStep():Void
    {
        activeAttacks = [];
        isBlueSoul = false;
        heart.color = FlxColor.RED;
        label.text = names[step % 6];
        var bb = bounds();
        switch (step % 6)
        {
            case 0: for (i in 0...3) new FlxTimer().start(0.8*i, function(t) bone('bone_long', bb.l-60, bb.t+FlxG.random.float(10,bb.b-bb.t-20), 0, FlxColor.WHITE, bb.r+60, bb.t+FlxG.random.float(10,bb.b-bb.t-20), 2.6), 1);
            case 1: for (i in 0...4) new FlxTimer().start(0.6*i, function(t){ var x=bb.l+(bb.r-bb.l)*(i/3); bone('BoneV', x, bb.t-60, 0, FlxColor.WHITE, x, bb.b+60, 2.2); }, 1);
            case 2: blue(); for (i in 0...5) new FlxTimer().start(0.5*i, function(t) bone('bone_long', bb.l-60, bb.t+i*((bb.b-bb.t)/5), 0, Global.CYAN, bb.r+60, bb.t+i*((bb.b-bb.t)/5), 3.0), 1);
            case 3: blue(); var gap=FlxG.random.int(0,4); for (i in 0...5) { if (i==gap) continue; var x=bb.l+(bb.r-bb.l)*(i/4); new FlxTimer().start(0.25*i, function(t) bone('BoneV', x, bb.t-60, 0, FlxColor.WHITE, x, bb.b+60, 2.4), 1); }
            case 4: blue(); for (i in 0...8) new FlxTimer().start(0.7*i, function(t) bone('bone_normal', bb.l-40, bb.b-14, 0, FlxColor.WHITE, bb.r+40, bb.b-14, 2.0), 1);
            case 5: for (i in 0...3) new FlxTimer().start(1.0*i, function(t){ var g=new GasterBlaster(bb.l+FlxG.random.float(0,bb.r-bb.l), bb.t+FlxG.random.float(0,bb.b-bb.t), heart); g.cameras=[camGame]; add(g); }, 1);
        }
    }

    function blue():Void { isBlueSoul = true; heart.color = Global.CYAN; soulVelY = 0; heart.y = bounds().b - heart.height - 6; }
    function bounds() { var l=box.x+8, r=box.x+box.shapeWidth-8, t=box.y+8, b=box.y+box.shapeHeight-8; return {l:l, r:r, t:t, b:b}; }

    function bone(img:String, x:Float, y:Float, ang:Int, col:FlxColor, toX:Float, toY:Float, time:Float):Void
    {
        var b = new Attack(img, x, y, 1); b.color = col; b.cameras = [camGame]; add(b); activeAttacks.push(b);
        b.AttackImage.angle = ang; b.AttackHitbox.angle = ang;
        FlxTween.tween(b, {x:toX, y:toY}, time, {onComplete: function(_) { activeAttacks.remove(b); remove(b, true); }});
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);
        if (FlxG.keys.justPressed.Z) { step++; runStep(); }
        if (FlxG.keys.justPressed.X) FlxG.switchState(new MainMenuState());

        if (isBlueSoul)
        {
            if (FlxG.keys.pressed.LEFT) heart.x -= Global.speed;
            if (FlxG.keys.pressed.RIGHT) heart.x += Global.speed;
            soulVelY += GRAVITY * elapsed; heart.y += soulVelY;
            var floorY = (box.y + box.shapeHeight) - heart.height - 6;
            var onG = heart.y >= floorY; if (onG) { heart.y = floorY; soulVelY = 0; }
            if (FlxG.keys.justPressed.UP && onG) soulVelY = -JUMP;
            FlxSpriteUtil.bound(heart, box.x, box.x + box.shapeWidth, box.y, box.y + box.shapeHeight);
        }
        else
        {
            if (FlxG.keys.pressed.UP) heart.y -= Global.speed;
            if (FlxG.keys.pressed.DOWN) heart.y += Global.speed;
            if (FlxG.keys.pressed.LEFT) heart.x -= Global.speed;
            if (FlxG.keys.pressed.RIGHT) heart.x += Global.speed;
            FlxSpriteUtil.bound(heart, box.x, box.x + box.shapeWidth, box.y, box.y + box.shapeHeight);
        }
    }
}