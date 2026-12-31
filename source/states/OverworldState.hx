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
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class OverworldState extends State
{
    public var player:Player;
    var bg:CitroSprite;
    var savePoint:SavePoint;
    var flowey:Flowey;
    var battleTrigger:CitroSprite;
    var battleTrigger2:CitroSprite;
    public var dialogue:OverworldDialogue;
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

        var uiScale = CitroG.UI_SCALE;
        battleTrigger = new CitroSprite(bg.width - Std.int(70 * uiScale), Std.int(bg.height / 2) - Std.int(40 * uiScale));
        battleTrigger.makeGraphic(Std.int(40 * uiScale), Std.int(80 * uiScale), CitroColor.RED);
        add(battleTrigger);

        battleTrigger2 = new CitroSprite(bg.width - Std.int(70 * uiScale), Std.int(bg.height / 2) - Std.int(70 * uiScale));
        battleTrigger2.makeGraphic(Std.int(40 * uiScale), Std.int(80 * uiScale), CitroColor.RED);
        //add(battleTrigger2);

        var infoText = new CitroText(Std.int(10 * uiScale), Std.int(10 * uiScale), "Arrows = move | Z near FLOWEY/SAVE = talk\nZ elsewhere = menu | ESC = title");
        infoText.color = CitroColor.WHITE;
        infoText.scale.set(uiScale, uiScale);
        infoText.loadFont(Paths.font('DTM-Mono'));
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
        Global.playTime += 1;

        dialogue.update(1/60.0);
        if (dialogue.active) return;
        if (substate != null) return;

        // Player movement input
        var uiScale = CitroG.UI_SCALE;
        var moveSpeed = player.speed * uiScale;
        var moved = false;

        if (HID.keyHeld(HIDKey.DUP))
        {
            player.velocity.y = -moveSpeed;
            player.setDirection('up');
            moved = true;
        }
        else if (HID.keyHeld(HIDKey.DDOWN))
        {
            player.velocity.y = moveSpeed;
            player.setDirection('down');
            moved = true;
        }
        else
        {
            player.velocity.y = 0;
        }

        if (HID.keyHeld(HIDKey.DLEFT))
        {
            player.velocity.x = -moveSpeed;
            player.setDirection('left');
            moved = true;
        }
        else if (HID.keyHeld(HIDKey.DRIGHT))
        {
            player.velocity.x = moveSpeed;
            player.setDirection('right');
            moved = true;
        }
        else
        {
            player.velocity.x = 0;
        }

        player.isMoving = moved;

        // collision resolved via rectsOverlap instead
        if (rectsOverlap(player, savePoint))
        {
            // savePoint handles interaction
        }

        if (rectsOverlap(player, flowey))
        {
            // flowey handles interaction
        }

        // Z key to interact
        if (HID.keyPressed(HIDKey.A))
        {
            if (savePoint.nearPlayer())
            {
                savePoint.startSaving();
            }
            else if (flowey.nearPlayer())
            {
                flowey.startTalking();
            }
        }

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
        {
            if (HID.keyPressed(HIDKey.B))
            {
                openSubState(new MenuSubState());
            }
        }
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
