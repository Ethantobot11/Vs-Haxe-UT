package backends;

import flixel.FlxSprite;
import flixel.FlxG;
import states.OverworldState;

class Player extends FlxSprite
{
    public var speed:Float = 100;
    public var isMoving:Bool = false;

    var animFrames:Map<String, Array<String>>;
    var currentAnim:String;
    var currentFrame:Int;
    var animTimer:Float;
    var walkFPS:Float = 6.0;
    var walkCycle:Array<Int> = [0, 1, 2, 3];
    var walkIndex:Int = 0;

    #if TOUCH_CONTROLS
	//public var mobilePad:MobilePad;
	#end

    public function new(x:Float, y:Float)
    {
        super(x, y);
        animFrames = new Map();
        animFrames.set('down',  [Paths.sprite('f_maincharad_0'), Paths.sprite('f_maincharad_1'), Paths.sprite('f_maincharad_2'), Paths.sprite('f_maincharad_3')]);
        animFrames.set('up',    [Paths.sprite('f_maincharau_0'), Paths.sprite('f_maincharau_1'), Paths.sprite('f_maincharau_2'), Paths.sprite('f_maincharau_3')]);
        animFrames.set('left',  [Paths.sprite('f_maincharal_0'), Paths.sprite('f_maincharal_1'), Paths.sprite('f_maincharal_2'), Paths.sprite('f_maincharal_3')]);
        animFrames.set('right', [Paths.sprite('f_maincharar_0'), Paths.sprite('f_maincharar_1'), Paths.sprite('f_maincharar_2'), Paths.sprite('f_maincharar_3')]);

        playAnim('down');
        scale.set(2, 2);
        updateHitbox();
    }

    public function playAnim(name:String)
    {
        if (currentAnim == name) return;
        currentAnim = name;
        currentFrame = 1;
        walkIndex = 0;
        animTimer = 0;
        loadGraphic(animFrames.get(currentAnim)[1]);
        updateHitbox();
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        velocity.set();
        isMoving = false;

        if (FlxG.keys.pressed.UP #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonUp.justPressed #end) { velocity.y = -speed; playAnim('up'); isMoving = true; }
        else if (FlxG.keys.pressed.DOWN #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonDown.justPressed #end) { velocity.y = speed; playAnim('down'); isMoving = true; }
        else if (FlxG.keys.pressed.LEFT #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonLeft.justPressed #end) { velocity.x = -speed; playAnim('left'); isMoving = true; }
        else if (FlxG.keys.pressed.RIGHT #if TOUCH_CONTROLS || OverworldState.instance.mobilePad.buttonRight.justPressed #end) { velocity.x = speed; playAnim('right'); isMoving = true; }

        if (isMoving)
        {
            animTimer += elapsed;
            if (animTimer >= 1 / walkFPS)
            {
                animTimer = 0;
                walkIndex = (walkIndex + 1) % walkCycle.length;
                currentFrame = walkCycle[walkIndex];
                loadGraphic(animFrames.get(currentAnim)[currentFrame]);
            }
        }
        else
        {
            if (currentFrame != 1)
            {
                currentFrame = 1;
                walkIndex = 0;
                animTimer = 0;
                loadGraphic(animFrames.get(currentAnim)[1]);
            }
        }
    }
}
