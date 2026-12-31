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
        trace('[TitleState] new() before super');
        super();
        trace('[TitleState] new() after super');
    }

    override public function create():Void {
        super.create();
        trace('[TitleState] create() started');

        // Top screen - title image
        var bgFallback = new CitroSprite(0, 0);
        bgFallback.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF1A1A2E); // Dark blue
        add(bgFallback);

        var titleImage = new CitroSprite(0, 0);
        var spritePath = Paths.sprite('titleimage');
        trace('[TitleState] Loading sprite: ' + spritePath);
        var loaded = titleImage.loadGraphic(spritePath);
        trace('[TitleState] loadGraphic returned: ' + loaded);
        if (!loaded) {
            titleImage.makeGraphic(Std.int(100 * CitroG.UI_SCALE), Std.int(50 * CitroG.UI_SCALE), 0xFFFF0000);
        }
        titleImage.scale.set(CitroG.UI_SCALE, CitroG.UI_SCALE);
        titleImage.x = (CitroG.WIDTH - titleImage.width) / 2;
        titleImage.y = (CitroG.HEIGHT - titleImage.height) / 2;
        add(titleImage);

        // Bottom screen - UI elements (scaled for 3DS bottom screen)
        var uiScale = CitroG.UI_SCALE;
        pressText = new CitroText(Std.int((CitroG.BOTTOM_WIDTH - 100 * uiScale) / 2), Std.int(200 * uiScale), '[PRESS A]');
        pressText.color = CitroColor.GRAY;
        pressText.alpha = 0.0;
        pressText.bottom = true;
        pressText.scale.set(uiScale, uiScale);
        pressText.loadFont(Paths.font('DTM-Mono'));
        add(pressText);

        // Version text on bottom screen
        var versionText = new CitroText(5, CitroG.HEIGHT - Std.int(18 * uiScale), 'Vs Haxe (Haxe Fight) v1.0');
        versionText.color = CitroColor.GRAY;
        versionText.bottom = true;
        versionText.scale.set(uiScale, uiScale);
        versionText.loadFont(Paths.font('DTM-Mono'));
        add(versionText);

        // Debug text to show asset loading status (on bottom screen)
        var debugText = new CitroText(5, 5, 'Assets: ' + (loaded ? 'OK' : 'MISSING'));
        debugText.color = loaded ? CitroColor.GREEN : CitroColor.RED;
        debugText.bottom = true;
        debugText.scale.set(uiScale, uiScale);
        debugText.loadFont(Paths.font('DTM-Mono'));
        add(debugText);

        try {
            trace('[TitleState] Playing intronoise music');
            CitroG.sound.play(Paths.music('intronoise'));
        } catch (e:Dynamic) {
            trace('[TitleState] Failed to play intronoise: ' + e);
        }

        #if TOUCH_CONTROLS
        addMobilePad("NONE", "A");
        addMobilePadCamera();
        #end
        
        trace('[TitleState] create() completed');
    }

    override public function update(delta:Int):Void {
        super.update(delta);

        // Fade in press text
        if (pressAlpha < 1.0) {
            pressAlpha += 0.02;
            if (pressAlpha > 1.0) pressAlpha = 1.0;
            pressText.alpha = pressAlpha;
        }

        // Debug: log pressAlpha and key state every 30 frames
        if (delta % 30 == 0) {
            var keyA = HID.keyPressed(HIDKey.A);
            trace('[TitleState] update: pressAlpha=' + pressAlpha + ', keyA=' + (keyA ? 'true' : 'false'));
        }

        if ((HID.keyPressed(HIDKey.A) #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end) && pressAlpha >= 1.0) {
            trace('[TitleState] A pressed, switching to MainMenuState');
            CitroG.switchState(new MainMenuState());
        }
    }
}
