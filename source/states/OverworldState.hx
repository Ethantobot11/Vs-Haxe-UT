package states;

import backends.Paths;
import backends.State;
import backends.Player;
import backends.SavePoint;
import backends.Global;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import substates.MenuSubState;

class OverworldState extends State
{
    public var player:Player;
    var bg:FlxSprite;
    var savePoint:SavePoint;
    var battleTrigger:FlxSprite;

    var camGame:FlxCamera;
    public static var instance:OverworldState;

    override public function create()
    {
        super.create();
        instance = this;
        camGame = new FlxCamera();
        camGame.bgColor = FlxColor.BLACK;
        FlxG.cameras.add(camGame, false);

        bg = new FlxSprite(0, 0, Paths.background('firstroom'));
        bg.cameras = [camGame];
        add(bg);

        var spawnX = Global.playerX > 0 ? Global.playerX : Std.int(bg.width / 2);
        var spawnY = Global.playerY > 0 ? Global.playerY : Std.int(bg.height / 2);
        player = new Player(spawnX, spawnY);
        player.cameras = [camGame];
        add(player);

        savePoint = new SavePoint(200, 100);
        savePoint.cameras = [camGame];
        add(savePoint);

        battleTrigger = new FlxSprite(bg.width - 70, Std.int(bg.height / 2) - 40);
        battleTrigger.makeGraphic(40, 80, FlxColor.RED);
        battleTrigger.cameras = [camGame];
        add(battleTrigger);

        camGame.scrollTarget = player;
        camGame.setBounds(0, 0, Std.int(bg.width), Std.int(bg.height));
        FlxG.worldBounds.set(0, 0, Std.int(bg.width), Std.int(bg.height));
        var infoText = new FlxText(10, 10, 0,
            "Arrow Keys to Move\nTouch the RED block to battle\nZ near save point = save\nZ elsewhere = menu\nESC to Title", 16);
        infoText.font = Paths.font('Small');
        infoText.color = FlxColor.WHITE;
        infoText.scrollFactor.set();
        infoText.cameras = [camOverlay];
        add(infoText);

        #if TOUCH_CONTROLS
        addMobilePad('FULL', 'A_B');
        addMobilePadCamera();
        #end
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);
        Global.playerX = player.x;
        Global.playerY = player.y;
        Global.playTime += elapsed;

        if (subState != null) return;

        if (FlxG.keys.justPressed.ESCAPE #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end)
            FlxG.switchState(new TitleState());

        if (!savePoint.isSaving && rectsOverlap(player, battleTrigger))
            FlxG.switchState(new PlayState());

        var z = FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end;
        if (z && !savePoint.isSaving && !savePoint.nearPlayer())
            openSubState(new MenuSubState());
    }

    function rectsOverlap(a:FlxSprite, b:FlxSprite):Bool
    {
        return a.x < b.x + b.width && a.x + a.width > b.x
            && a.y < b.y + b.height && a.y + a.height > b.y;
    }
}