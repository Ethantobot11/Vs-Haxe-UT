package states;

import backends.Paths;
import backends.State;
import backends.Player;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class OverworldState extends State
{
    var player:Player;
    var bg:FlxSprite;
	public static var instance:OverworldState;

    override public function create()
    {
        super.create();

		instance = this;
		
        bg = new FlxSprite(0, 0, Paths.background('firstroom')); 
        bg.scrollFactor.set();
        add(bg);

        player = new Player(FlxG.width / 2 - 300, FlxG.height / 2);
        add(player);

        var infoText = new FlxText(10, 10, 0, "Arrow Keys to Move\nPress Z to Battle\nPress ESC to Title", 16);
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

        if (FlxG.keys.justPressed.ESCAPE #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end)
        {
            FlxG.switchState(new TitleState());
        }
        
        if (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
        {
            FlxG.switchState(new PlayState());
        }
    }
}
