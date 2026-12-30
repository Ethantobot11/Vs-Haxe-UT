package states;

import backends.Paths;
import backends.State;
import backends.Player;
import backends.SavePoint;
import backends.Flowey;
import backends.OverworldDialogue;
import backends.Global;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroObject;
import citro.backend.CitroColor;
import substates.MenuSubState;

class OverworldState extends State
{
    public var player:Player;
    var bg:CitroSprite;
    var savePoint:SavePoint;
    var flowey:Flowey;
    var battleTrigger:CitroSprite;
    var battleTrigger2:CitroSprite;
    public var dialogue:OverworldDialogue;

    var camOverlay:CitroObject;
    public static var instance:OverworldState;

    override public function create()
    {
        super.create();
        instance = this;

        dialogue = new OverworldDialogue();

        bg = new CitroSprite(0, 0);
        bg.loadGraphic(Paths.background('firstroom'));
        add(bg);

        var spawnX = Global.playerX > 0 ? Global.playerX : Std.int(bg.width / 2);
        var spawnY = Global.playerY > 0 ? Global.playerY : Std.int(bg.height / 2);
        player = new Player(spawnX, spawnY);
        add(player);

        savePoint = new SavePoint(150, 120);
        add(savePoint);

        flowey = new Flowey(Std.int(bg.width / 2), 210);
        add(flowey);

        battleTrigger = new CitroSprite(bg.width - 70, Std.int(bg.height / 2) - 40);
        battleTrigger.makeGraphic(40, 80, CitroColor.RED);
        add(battleTrigger);

        battleTrigger2 = new CitroSprite(bg.width - 70, Std.int(bg.height / 2) - 70);
        battleTrigger2.makeGraphic(40, 80, CitroColor.RED);
        //add(battleTrigger2);

        var infoText = new CitroText(10, 10, 0,
            "Arrows = move | Z near FLOWEY/SAVE = talk\nZ elsewhere = menu | ESC = title", 16);
        infoText.font = Paths.font('Small');
        infoText.color = CitroColor.WHITE;
        add(infoText);

        #if TOUCH_CONTROLS
        addMobilePad('FULL', 'A_B');
        addMobilePadCamera();
        #end
    }

    override public function update(delta:Int)
    {
        super.update(delta);
        Global.playerX = player.x;
        Global.playerY = player.y;
        Global.playTime += delta;

        dialogue.update(delta);
        if (dialogue.active) return;
        if (substate != null) return;

        // collision resolved via rectsOverlap instead
        if (rectsOverlap(player, savePoint))
        {
            // savePoint handles interaction
        }

        if (rectsOverlap(player, flowey))
        {
            // flowey handles interaction
        }

        // keyboard input handled elsewhere for 3DS

        if (!savePoint.isSaving && rectsOverlap(player, battleTrigger))
        {
            State.keepMusic = false;
            CitroG.switchState(new PlayState());
        }

        if (!savePoint.isSaving && rectsOverlap(player, battleTrigger2))
        {
            State.keepMusic = false;
            CitroG.switchState(new TestSansBattle());
        }

        if (!savePoint.isSaving && !savePoint.nearPlayer() && !flowey.nearPlayer())
            openSubState(new MenuSubState());
    }

    function resolveCollision(a:CitroSprite, b:CitroSprite):Void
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

    function rectsOverlap(a:CitroSprite, b:CitroSprite):Bool
    {
        return a.x < b.x + b.width && a.x + a.width > b.x
            && a.y < b.y + b.height && a.y + a.height > b.y;
    }
}
