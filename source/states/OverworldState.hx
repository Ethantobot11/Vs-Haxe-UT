package states;

import backends.Paths;
import backends.State;
import backends.Player;
import backends.SavePoint;
import backends.Global;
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
    public static var instance:OverworldState;

    override public function create()
    {
        super.create();
        instance = this;

        bg = new FlxSprite(0, 0, Paths.background('firstroom'));
        bg.scrollFactor.set();
        add(bg);

        player = new Player(Global.playerX > 0 ? Global.playerX : FlxG.width / 2 - 300,
                            Global.playerY > 0 ? Global.playerY : FlxG.height / 2);
        add(player);

        savePoint = new SavePoint(200, 100);
        add(savePoint);

        battleTrigger = new FlxSprite(FlxG.width - 70, FlxG.height / 2 - 40);
        battleTrigger.makeGraphic(40, 80, FlxColor.RED);
        battleTrigger.scrollFactor.set();
        add(battleTrigger);

        var infoText = new FlxText(10, 10, 0, "Arrow Keys to Move\nTouch the RED block to battle\nPress ESC to Title", 16);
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
