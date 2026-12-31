package states;

import backends.Paths;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroColor;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

/**
 * 3DS title screen for Vs-Haxe-UT.
 * Uses citro/C2D (PNG+T3X/CEA, CWAV audio).
 */
class TitleState extends CitroState {
    var pressText:CitroText;
    var pressAlpha:Float = 0.0;

    public function new() {
        super();
    }

    override public function create():Void {
        super.create();

        var titleImage = new CitroSprite(0, 0);
        titleImage.loadGraphic(Paths.sprite('titleimage'));
        titleImage.scale.set(2, 2);
        titleImage.x = (CitroG.WIDTH - titleImage.width) / 2;
        titleImage.y = (CitroG.HEIGHT - titleImage.height) / 2;
        add(titleImage);

        pressText = new CitroText((CitroG.WIDTH - 100) / 2, 355, '[PRESS A]');
        pressText.color = CitroColor.GRAY;
        pressText.alpha = 0.0;
        add(pressText);

        var versionText = new CitroText(5, CitroG.HEIGHT - 18, 'Vs Haxe (Haxe Fight) v1.0');
        versionText.color = CitroColor.GRAY;
        add(versionText);

        CitroG.sound.play(Paths.music('intronoise'));

        #if TOUCH_CONTROLS
        addMobilePad("NONE", "A");
        addMobilePadCamera();
        #end
    }

    override public function update(delta:Int):Void {
        super.update(delta);

        // Fade in press text
        if (pressAlpha < 1.0) {
            pressAlpha += 0.02;
            if (pressAlpha > 1.0) pressAlpha = 1.0;
            pressText.alpha = pressAlpha;
        }

        if ((HID.keyPressed(HIDKey.A) #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end) && pressAlpha >= 1.0) {
            CitroG.switchState(new MainMenuState());
        }
    }
}
