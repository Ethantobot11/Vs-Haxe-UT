package backends;

import backends.Paths;
import citro.object.CitroSprite;
import citro.object.CitroObject;
import citro.object.CitroVector2D;
import states.OverworldState;

class Player extends CitroSprite
{
    public var speed:Float = 100;
    public var isMoving:Bool = false;
    public var velocity:CitroVector2D;

    var animFrames:Map<String, Array<String>>;
    var currentAnim:String = '';
    var loadedFrame:String = '';
    var animTimer:Float = 0;
    var walkFPS:Float = 6.0;
    var walkCycle:Array<Int> = [0, 1, 2, 3];
    var walkIndex:Int = 0;

    public function new(x:Float, y:Float)
    {
        super(x, y);
        velocity = new CitroVector2D();
        animFrames = new Map();
        animFrames.set('down',  ['f_maincharad_0','f_maincharad_1','f_maincharad_2','f_maincharad_3'].map(Paths.sprite));
        animFrames.set('up',    ['f_maincharau_0','f_maincharau_1','f_maincharau_2','f_maincharau_3'].map(Paths.sprite));
        animFrames.set('left',  ['f_maincharal_0','f_maincharal_1','f_maincharal_2','f_maincharal_3'].map(Paths.sprite));
        animFrames.set('right', ['f_maincharar_0','f_maincharar_1','f_maincharar_2','f_maincharar_3'].map(Paths.sprite));

        scale.set(2, 2);
        setDirection('down');
    }

    public function setDirection(name:String)
    {
        if (currentAnim == name) return;
        currentAnim = name;
        showFrame(animFrames.get(name)[1]);
    }

    function showFrame(path:String)
    {
        if (loadedFrame == path) return;
        loadedFrame = path;
        loadGraphic(path);
        scale.set(2, 2);
    }

    override public function update():Bool
    {
        super.update();
        isMoving = false;

        if (OverworldState.instance.dialogue.active) return true;

        // Apply velocity to position
        x += velocity.x;
        y += velocity.y;

        // keyboard input handled elsewhere for 3DS
        if (isMoving)
        {
            animTimer += 1/60.0;
            if (animTimer >= 1 / walkFPS)
            {
                animTimer = 0;
                walkIndex = (walkIndex + 1) % walkCycle.length;
                showFrame(animFrames.get(currentAnim)[walkCycle[walkIndex]]);
            }
        }
        else
        {
            animTimer = 0;
            walkIndex = 0;
            showFrame(animFrames.get(currentAnim)[1]);
        }
        return true;
    }
}
