package states;

import backends.Paths;
import backends.State;
import backends.Player;
import backends.SavePoint;
import backends.Flowey;
import backends.OverworldDialogue;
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
    var flowey:Flowey;
    var battleTrigger:FlxSprite;
    var battleTrigger2:FlxSprite;
    public var dialogue:OverworldDialogue;

    var camGame:FlxCamera;
    public static var instance:OverworldState;

    override public function create()
    {
        super.create();
        instance = this;
        camGame = new FlxCamera();
        camGame.bgColor = FlxColor.BLACK;
        FlxG.cameras.add(camGame, false);

        dialogue = new OverworldDialogue(camOverlay);

        bg = new FlxSprite(0, 0, Paths.background('firstroom'));
        bg.cameras = [camGame];
        add(bg);

        var spawnX = Global.playerX > 0 ? Global.playerX : Std.int(bg.width / 2);
        var spawnY = Global.playerY > 0 ? Global.playerY : Std.int(bg.height / 2);
        player = new Player(spawnX, spawnY);
        player.cameras = [camGame];
        add(player);

        savePoint = new SavePoint(150, 120);
        savePoint.cameras = [camGame];
        add(savePoint);

        flowey = new Flowey(Std.int(bg.width / 2), 210);
        flowey.cameras = [camGame];
        add(flowey);

        battleTrigger = new FlxSprite(bg.width - 70, Std.int(bg.height / 2) - 40);
        battleTrigger.makeGraphic(40, 80, FlxColor.RED);
        battleTrigger.cameras = [camGame];
        add(battleTrigger);


        battleTrigger2 = new FlxSprite(bg.width - 70, Std.int(bg.height / 2) - 70);
        battleTrigger2.makeGraphic(40, 80, FlxColor.RED);
        battleTrigger2.cameras = [camGame];
        //add(battleTrigger2);

        FlxG.worldBounds.set(0, 0, Std.int(bg.width), Std.int(bg.height));
        camGame.follow(player);

        var infoText = new FlxText(10, 10, 0,
            "Arrows = move | Z near FLOWEY/SAVE = talk\nZ elsewhere = menu | ESC = title", 16);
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

        dialogue.update(elapsed);
        if (dialogue.active) return;
        if (subState != null) return;

        resolveCollision(player, savePoint);
        resolveCollision(player, flowey);

        if (FlxG.keys.justPressed.ESCAPE #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end)
        {
            State.keepMusic = false;
            FlxG.switchState(new MainMenuState());
        }

        if (!savePoint.isSaving && rectsOverlap(player, battleTrigger))
        {
            State.keepMusic = false;
            FlxG.switchState(new PlayState());
        }

        if (!savePoint.isSaving && rectsOverlap(player, battleTrigger2))
        {
            State.keepMusic = false;
            FlxG.switchState(new TestSansBattle());
        }

        var z = FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end;
        if (z && !savePoint.isSaving && !savePoint.nearPlayer() && !flowey.nearPlayer())
            openSubState(new MenuSubState());
    }

    function resolveCollision(a:FlxSprite, b:FlxSprite):Void
    {
        if (a.x < b.x + b.width && a.x + a.width > b.x && a.y < b.y + b.height && a.y + a.height > b.y)
        {
            var overlapX = Math.min(a.x + a.width - b.x, b.x + b.width - a.x);
            var overlapY = Math.min(a.y + a.height - b.y, b.y + b.height - a.y);
            
            if (overlapX < overlapY)
            {
                if (a.x < b.x) a.x -= overlapX; else a.x += overlapX;
            }
            else
            {
                if (a.y < b.y) a.y -= overlapY; else a.y += overlapY;
            }
        }
    }

    function rectsOverlap(a:FlxSprite, b:FlxSprite):Bool
    {
        return a.x < b.x + b.width && a.x + a.width > b.x
            && a.y < b.y + b.height && a.y + a.height > b.y;
    }
}