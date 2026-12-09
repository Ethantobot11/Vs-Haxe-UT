package states;

import haxe.io.Path;
import flixel.FlxState;
import haxe.io.Bytes;
import haxe.io.Input;
import flixel.FlxSprite;
import flixel.FlxG;
import scripting.HScript;

import backends.Global;
import backends.Monster;
import backends.Paths;
import backends.State;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.shapes.FlxShapeBox;
import flixel.addons.text.FlxTypeText;
import flixel.addons.util.FlxAsyncLoop;
import flixel.group.FlxGroup;
import flixel.input.keyboard.FlxKey;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.ui.FlxBar;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;
import flixel.util.FlxTimer;
import substates.GameOverSubState;
import flixel.util.FlxCollision;

class PlayState extends State
{
	public static var instance:PlayState;

	public var selected:Int = 0;
	public var introDone:Bool = false;

	final choices:Array<String> = ['Fight', 'Act', 'Item', 'Mercy'];

	public var items:FlxTypedGroup<FlxSprite>;

	public var stats:FlxText;
	public var hpName:FlxSprite;
	public var hpBar:FlxBar;
	public var hpInfo:FlxText;

	public var box:FlxShapeBox;
	public var heart:FlxSprite;

	public var targetSpr:FlxSprite;
	public var targetAttackerUnderlay:FlxSprite;
	public var targetAttackerBase:FlxSprite;
	public var targetChoiceTween:FlxTween;

	public var attacked:Bool = false;
	public var isDanmaku:Bool = false;

	public var dialogText:ActBar = new ActBar();
	public var defaultText:String;

	public var choiceSelected:Bool = false;
	public var choiceChoiced:Bool = false;

	public var monster:Sans;

	public var camGame:FlxCamera;
	public var camAttack:FlxCamera;

	/* benim eklediğim variable'lar */
	public var arrayChoiceSelected:Bool = false;
	public var arrayChoiceMenuOpened:Bool = false;
	public var attackFix:Bool = false; 
	public var arraySelected:Int = 0;

	// Attack Sistemi
	public var activeAttacks:Array<Dynamic> = [];
	public var enemyHPBar:FlxBar;

	//Daha iyi act sistemi
	public var actPage:ActBar = new ActBar();
	public var actOptions:Array<String> = ['Fuck', 'This', 'Shit', 'Im out'];

	//Daha iyi item sistemi
	public var itemPage:ActBar = new ActBar();
	public var itemOptions:Array<String> = Global.items.copy();

	//Daha iyi mercy sistemi
	public var mercyPage:ActBar = new ActBar();
	public var mercyOptions:Array<String> = ['Mercy', 'Flee'];

	public var curArrayMenu:String = null;
	public var isDead:Bool = false; 

	public var isBlueSoul:Bool = false;
	var soulVelY:Float = 0;
	final GRAVITY:Float = 1400;
	final JUMP:Float = 480;

	public var scripts:ScriptPack;

	override public function create()
	{
		super.create();

		(scripts = new ScriptPack("PlayState")).setParent(this);
		findAndStartScripts('scripts');

		if (Global.hp != Global.maxHp)
			Global.hp = Global.maxHp;

		instance = this;

		camGame = new FlxCamera();
		camGame.bgColor.alpha = 0;
		FlxG.cameras.add(camGame, false);

		camAttack = new FlxCamera();
		camAttack.bgColor.alpha = 0;
		FlxG.cameras.add(camAttack, false);

		monster = new Sans(0, 50, "Sans");
		add(monster);

		stats = new FlxText(30, 400, 0, Global.name + '   LV ' + Global.lv, 22);
		stats.font = Paths.font('Small');
		stats.scrollFactor.set();
		stats.cameras = [camGame];
		add(stats);

		hpName = new FlxSprite(stats.x + 210, stats.y + 5, Paths.sprite('hpname'));
		hpName.scrollFactor.set();
		hpName.active = false;
		hpName.cameras = [camGame];
		add(hpName);

		hpBar = new FlxBar(hpName.x + 35, hpName.y - 5, LEFT_TO_RIGHT, Std.int(Global.maxHp * 1.2), 20, Global, 'hp', 0, Global.maxHp);
		hpBar.createFilledBar(FlxColor.RED, FlxColor.YELLOW);
		hpBar.scrollFactor.set();
		hpBar.cameras = [camGame];
		add(hpBar);

		enemyHPBar = new FlxBar(200, -200, LEFT_TO_RIGHT, Std.int(monster.data.maxHealth * 1.2), 20, monster.data, 'health', 0, monster.data.maxHealth);
		enemyHPBar.createFilledBar(FlxColor.RED, FlxColor.YELLOW);
		enemyHPBar.scrollFactor.set();
		enemyHPBar.cameras = [camGame];
		add(enemyHPBar);

		hpInfo = new FlxText((hpBar.x + 15) + hpBar.width, hpBar.y, 0, Global.hp + ' / ' + Global.maxHp, 22);
		hpInfo.font = Paths.font('Small');
		hpInfo.scrollFactor.set();
		hpInfo.cameras = [camGame];
		add(hpInfo);

		items = new FlxTypedGroup<FlxSprite>();

		for (i in 0...choices.length)
		{
			var bt:FlxSprite = new FlxSprite(0, hpBar.y + 32, Paths.sprite(choices[i].toLowerCase() + 'bt_1'));

			switch (choices[i])
			{
				case 'Fight': bt.x = 32;
				case 'Act': bt.x = 185;
				case 'Item': bt.x = 345;
				case 'Mercy': bt.x = 500;
			}

			bt.scrollFactor.set();
			bt.cameras = [camGame];
			bt.ID = i;
			items.add(bt);
		}
		add(items);

		box = new FlxShapeBox(32, 250, 570, 135, {thickness: 6, jointStyle: MITER, color: FlxColor.WHITE}, FlxColor.BLACK);
		box.scrollFactor.set();
		box.active = false;
		box.cameras = [camGame];
		add(box);

		defaultText = 'You feel like you\'re going to\n  have a bad time.';
		dialogText.createMenu(1, false); 
		dialogText.updateMenuItems([defaultText], false);

		actPage.createMenu(4, true); 
		actPage.updateMenuItems(actOptions);
		actPage.visible = false; 

		itemPage.createMenu(4, true);
		itemPage.updateMenuItems(itemOptions);
		itemPage.visible = false;

		mercyPage.createMenu(4, true);
		mercyPage.updateMenuItems(mercyOptions);
		mercyPage.visible = false;

		heart = new FlxSprite(0, 0, Paths.sprite('heart'));
		heart.color = FlxColor.RED;
		heart.scrollFactor.set();
		heart.active = false;
		heart.cameras = [camGame];
		add(heart);

		targetSpr = new FlxSprite(dialogText.textOption1.x - 2, dialogText.textOption1.y - 2, Paths.sprite('target'));
		targetSpr.scrollFactor.set();
		targetSpr.active = false;
		targetSpr.cameras = [camGame];
		targetSpr.visible = false;
		add(targetSpr);

		targetAttackerBase = new FlxSprite(dialogText.textOption1.x - 2, dialogText.textOption1.y - 10, Paths.sprite('targetchoice_1'));
		targetAttackerBase.scrollFactor.set();
		targetAttackerBase.cameras = [camGame];
		targetAttackerBase.visible = false;
		add(targetAttackerBase);

		targetAttackerUnderlay = new FlxSprite(dialogText.textOption1.x - 2, dialogText.textOption1.y - 10, Paths.sprite('targetchoice_0'));
		targetAttackerUnderlay.scrollFactor.set();
		targetAttackerUnderlay.cameras = [camGame];
		targetAttackerUnderlay.visible = false;
		add(targetAttackerUnderlay);

		changeChoice();
		choiceSelected = false;

		#if TOUCH_CONTROLS
		addMobilePad('FULL', 'A_B_C');
		addMobilePadCamera();
		#end

		FlxG.sound.playMusic(Paths.music('battle1'));
	}

	function triggerGameOver(dmg:Int = 0):Void
	{
		if (isDead) return;
		if (dmg > 0)
		{
			Global.hp -= dmg;
			if (hpInfo != null) hpInfo.text = '${Global.hp} / ${Global.maxHp}';
		}
		if (Global.hp > 0) return;

		isDead = true;

		#if TOUCH_CONTROLS
		if (mobilePad != null) mobilePad.visible = false;
		#end

		openSubState(new GameOverSubState());
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		if (subState != null) return;

		Global.playTime += elapsed;

		if (monster.speech.isTyping && (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end))
        {
            monster.speech.skip();
        }

		if (FlxG.keys.justPressed.H) {
			Global.hp -= 20;
			hpInfo.text = '${Global.hp} / ${Global.maxHp}';
			if (Global.hp <= 0 && !isDead) {
				isDead = true;
				triggerGameOver(0);
			}
		}

		if (FlxG.keys.justPressed.ESCAPE #if TOUCH_CONTROLS || mobilePad.buttonC.justPressed #end)
			FlxG.switchState(new TitleState());

		if (!arrayChoiceMenuOpened) {
			if ((FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end) && !choiceSelected)
				changeChoice(-1);
			else if ((FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end) && !choiceSelected)
				changeChoice(1);
		}
		else
		{
			if ((FlxG.keys.justPressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.justPressed #end))
				changeChoice(-1);
			else if ((FlxG.keys.justPressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.justPressed #end))
				changeChoice(1);
			else if ((FlxG.keys.justPressed.UP #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end)) // Fixed: Was RIGHT for UP
				changeChoice(-2);
			else if ((FlxG.keys.justPressed.DOWN #if TOUCH_CONTROLS || mobilePad.buttonDown.justPressed #end)) // Fixed: Was RIGHT for DOWN
				changeChoice(2);
		}

		if (Global.hp <= 0 && !isDead) {
			isDead = true; 
			triggerGameOver(0);
		}

		if (!choiceChoiced)
		{
			if (FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end)
			{
				FlxG.sound.play(Paths.sound('menuconfirm'));

				if(arrayChoiceMenuOpened) { 
					switch (curArrayMenu) {
						case 'Act': actThing();
						case 'Item': itemThing();
						case 'Mercy': mercyThing();
					}
				}
				else if (arrayChoiceSelected) { 
					TriggerAttack();
				}
				else if (choiceSelected)
				{
					heart.visible = false;
					switch (choices[selected])
					{
						case 'Fight':
							targetAttackerUnderlay.x = dialogText.textOption1.x - 2;
							targetAttackerBase.x = dialogText.textOption1.x - 2;
							choiceChoiced = true;
							attackFix = true;
							dialogText.changeText(1, '', false);
							targetSpr.visible = true;
							targetAttackerBase.visible = true;
							targetChoiceTween = FlxTween.tween(targetAttackerBase, {x: box.width + 20, y: dialogText.textOption1.y - 10}, 2, {onComplete: function(tween:FlxTween):Void
								{
									attacked = false;
									targetAttackerUnderlay.visible = false;
									targetAttackerBase.visible = false;
									targetSpr.visible = false;
									if(!isDead) TriggerAttack(); 
								}
							});
							targetChoiceTween.start();
						case 'Act':
							heart.visible = true;
							arrayChoiceMenuOpened = true;
							arraySelected = 0;
							dialogText.changeText(1, '', true);
							actPage.visible = true;
							changeChoice();
					}
				}
				else
				{
					if (choices[selected] == 'Item' && Global.items.length <= 0)
						return;

					choiceSelected = true;

					switch (choices[selected])
					{
						case 'Fight':
							heart.setPosition(box.x + 16, box.y + 26);
							dialogText.changeText(1, '${monster.data.name}', true);
						case 'Act':
							heart.setPosition(box.x + 16, box.y + 26);
							dialogText.changeText(1, '${monster.data.name}', true);
							curArrayMenu = 'Act';
						case 'Item':
							if (itemOptions != []) {
								heart.visible = true;
								arrayChoiceMenuOpened = true;
								curArrayMenu = 'Item';
								arraySelected = 0;
								dialogText.changeText(1, '', true);
								itemPage.visible = true;
								changeChoice();
							}
						case 'Mercy':
							heart.visible = true;
							arrayChoiceMenuOpened = true;
							curArrayMenu = 'Mercy';
							arraySelected = 0;
							dialogText.changeText(1, '', true);
							mercyPage.visible = true;
							changeChoice();
					}
				}
			}
			else if ((FlxG.keys.justPressed.X #if TOUCH_CONTROLS || mobilePad.buttonB.justPressed #end) && !arrayChoiceSelected)
			{
				if (arrayChoiceMenuOpened && curArrayMenu == 'Act') {
					heart.visible = true;
					arrayChoiceMenuOpened = false;
					actPage.visible = false;
					heart.setPosition(box.x + 16, box.y + 26);
					dialogText.changeText(1, '${monster.data.name}', true);
				}
				else if (choiceSelected || arrayChoiceMenuOpened) {
					itemPage.visible = false;
					mercyPage.visible = false;
					arrayChoiceMenuOpened = false;
					choiceSelected = false;
					changeChoice();
					dialogText.changeText(1, defaultText, false);
				}
			}
		}
		else
		{
			if ((FlxG.keys.justPressed.Z #if TOUCH_CONTROLS || mobilePad.buttonA.justPressed #end) && attackFix)
			{
				if (targetChoiceTween != null && targetChoiceTween.active)
				{
					if (heart != null && targetSpr != null && targetAttackerBase != null) {
						var obj1:FlxSprite = new FlxSprite(targetSpr.x, targetSpr.y).makeGraphic(Std.int(targetSpr.width / 2), Std.int(targetSpr.height));
						obj1.alpha = 0;
						obj1.cameras = [camGame];
						add(obj1);

						var obj2:FlxSprite = new FlxSprite(targetSpr.x * 7.25, targetSpr.y).makeGraphic(Std.int(targetSpr.width / 2), Std.int(targetSpr.height), FlxColor.RED);
						obj2.alpha = 0;
						obj2.cameras = [camGame];
						add(obj2);

						var centerX = targetSpr.x + targetSpr.width / 2;
						var dx = Math.abs(targetAttackerBase.x - centerX);
						var overlaped = false;
						try {
							overlaped = FlxCollision.pixelPerfectCheck(heart, obj2);
						} catch (e:Dynamic) {
							trace("Collision Error: " + e);
						}

						if (overlaped) {
							dx = Math.abs(targetAttackerBase.x - (targetSpr.x + targetSpr.width * 2));
						}

						var maxDx = targetSpr.width / 2;
						var acc = 1 - (dx / maxDx); 
						acc = Math.max(0, Math.min(1, acc)); 

						var baseDamage = 100;
						var finalDamage = Std.int(baseDamage * acc);
						if (acc > 0.98) finalDamage = Std.int(finalDamage * 1.25);

						trace("Accuracy: " + Std.int(acc * 100) + "% | Damage: " + finalDamage);
						monster.data.health -= finalDamage;

						targetChoiceTween.cancel();
						attackFix = false;
						FlxG.sound.play(Paths.sound('slice'));
						playSliceAt(monster.head.x + monster.head.width / 2, monster.head.y + monster.head.height / 2);
						targetAttackerUnderlay.x = targetAttackerBase.x;
						attacked = true;
						
						new FlxTimer().start(1, (timer:FlxTimer) ->
						{
							attacked = false;
							targetAttackerUnderlay.visible = false;
							targetAttackerBase.visible = false;
							targetSpr.visible = false;
							remove(obj1);
							remove(obj2);
							
							if(!isDead) startMonsterTurn();
						}, 1);
					}
				}
			}
			else if (attacked)
			{
				targetAttackerUnderlay.visible = !targetAttackerUnderlay.visible;
			}
						else if (isDanmaku)
			{
				if (isBlueSoul)
				{
					if (FlxG.keys.pressed.LEFT  #if TOUCH_CONTROLS || mobilePad.buttonLeft.pressed  #end) heart.x -= Global.speed;
					if (FlxG.keys.pressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.pressed #end) heart.x += Global.speed;
					soulVelY += GRAVITY * elapsed;
					heart.y += soulVelY;
					var floorY = (box.y + box.shapeHeight) - heart.height - 6;
					var onGround = heart.y >= floorY;
					if (onGround) { heart.y = floorY; soulVelY = 0; }
					var jump = FlxG.keys.justPressed.UP #if TOUCH_CONTROLS || mobilePad.buttonUp.justPressed #end;
					if (jump && onGround) soulVelY = -JUMP;
					FlxSpriteUtil.bound(heart, box.x, box.x + box.shapeWidth, box.y, box.y + box.shapeHeight);
				}
				else
				{
					if (FlxG.keys.pressed.UP    #if TOUCH_CONTROLS || mobilePad.buttonUp.pressed    #end) heart.y -= Global.speed;
					if (FlxG.keys.pressed.DOWN  #if TOUCH_CONTROLS || mobilePad.buttonDown.pressed  #end) heart.y += Global.speed;
					if (FlxG.keys.pressed.LEFT  #if TOUCH_CONTROLS || mobilePad.buttonLeft.pressed  #end) heart.x -= Global.speed;
					if (FlxG.keys.pressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.pressed #end) heart.x += Global.speed;
					FlxSpriteUtil.bound(heart, box.x, box.x + box.shapeWidth, box.y, box.y + box.shapeHeight);
				}
			}
		}

		if (isDanmaku && heart.visible) {
			for (activeAttack in activeAttacks) {
				if (activeAttack.AttackHitbox == null || !activeAttack.AttackHitbox.exists || !activeAttack.visible) continue;

				final overlaped = FlxCollision.pixelPerfectCheck(heart, activeAttack.AttackHitbox);
				if (overlaped && activeAttack.color != FlxColor.BLUE)
					handleOverlap(heart, activeAttack.AttackImage);
				else if (overlaped) {
					if (checkIsPlayerMoving())
						handleOverlap(heart, activeAttack.AttackImage);
				}
			}
		}
	}

	function checkIsPlayerMoving():Bool {
		if ((FlxG.keys.pressed.UP #if TOUCH_CONTROLS || mobilePad.buttonUp.pressed #end) && isDanmaku) return true;
		if ((FlxG.keys.pressed.DOWN #if TOUCH_CONTROLS || mobilePad.buttonDown.pressed #end) && isDanmaku) return true;
		if ((FlxG.keys.pressed.LEFT #if TOUCH_CONTROLS || mobilePad.buttonLeft.pressed #end) && isDanmaku) return true;
		if ((FlxG.keys.pressed.RIGHT #if TOUCH_CONTROLS || mobilePad.buttonRight.pressed #end) && isDanmaku) return true;
		return false;
	}

	private function changeChoice(num:Int = 0):Void
	{
		if (num != 0)
			FlxG.sound.play(Paths.sound('menumove'));

		if (arrayChoiceMenuOpened)
		{
			var currentPage:Dynamic = null;
			if (curArrayMenu == 'Act') currentPage = actPage;
			else if (curArrayMenu == 'Item') currentPage = itemPage;
			else if (curArrayMenu == 'Mercy') currentPage = mercyPage;

			var currentOptionsLength:Int = 0;
			if (curArrayMenu == 'Act') currentOptionsLength = actOptions.length;
			else if (curArrayMenu == 'Item') currentOptionsLength = itemOptions.length;
			else if (curArrayMenu == 'Mercy') currentOptionsLength = mercyOptions.length;
			
			if(currentOptionsLength == 0) return;

			arraySelected = FlxMath.wrap(arraySelected + num, 0, currentOptionsLength - 1);

			currentPage.items.forEach(function(spr:FlxTypeText)
			{
				if (spr.ID == arraySelected)
				{
					switch(spr.ID)
					{
						case 0: heart.setPosition(box.x + 16, box.y + 26);
						case 1: heart.setPosition(box.x + 316, box.y + 26);
						case 2: heart.setPosition(box.x + 16, box.y + 66);
						case 3: heart.setPosition(box.x + 316, box.y + 66);
					}
				}
			});
		}
		else
		{
			selected = FlxMath.wrap(selected + num, 0, choices.length - 1);
			items.forEach(function(spr:FlxSprite)
			{
				if (spr.ID == selected)
				{
					spr.loadGraphic(Paths.sprite(choices[spr.ID].toLowerCase() + 'bt_0'));
					heart.setPosition(spr.x + 8, spr.y + 14);
				}
				else
					spr.loadGraphic(Paths.sprite(choices[spr.ID].toLowerCase() + 'bt_1'));
			});
		}
	}

	public function handleOverlap(player:FlxSprite, object:FlxSprite):Void
	{
		if (object.visible) {
			Global.hp = Std.int(Math.max(0, Global.hp - 1));
			hpInfo.text = '${Global.hp} / ${Global.maxHp}';
			FlxG.sound.play(Paths.sound('hurtsound'));
			if (Global.hp <= 0 && !isDead) { isDead = true; triggerGameOver(0); }
		}
	}

	private function actThing()
	{
		if(actOptions.length == 0) return;
		
		switch (actOptions[arraySelected])
		{
			case 'Fuck':
				actPage.visible = false;
				arrayChoiceMenuOpened = false;
				heart.visible = false;
				dialogText.changeText(1, 'Fuck This Shit We\'re out', false);
				arrayChoiceSelected = true;
			default:
				actPage.visible = false;
				arrayChoiceMenuOpened = false;
				heart.visible = false;
				dialogText.changeText(1, 'You tried to act, but nothing happened.', false);
				arrayChoiceSelected = true;
		}
	}

	private function itemThing()
	{
		if(itemOptions.length == 0) return;
		
		var itemExist:Bool = false; 
		var eatText:String = "";
		
		switch (itemOptions[arraySelected])
		{
			case 'Pie':
				Global.hp += 99;
				eatText = 'You ate the Pie.\nYou recovered 99 HP.';
				itemExist = true;
			case 'SnowPiece':
				Global.hp += 15;
				eatText = 'You ate the SnowPiece.\nYou recovered 45 HP.';
				itemExist = true;
			case 'I. Noodles':
				Global.hp += 20;
				eatText = 'You ate the Instant Noodles.\nYou recovered 12 HP.';
				itemExist = true;
			default:
				eatText = 'You used the ' + itemOptions[arraySelected] + '.\nNothing happened.';
				itemExist = true;
		}

		if (Global.hp > Global.maxHp) {
			Global.hp = Global.maxHp;
			eatText += '\nYour HP is maxed.';
		}
		
		hpInfo.text = '${Global.hp} / ${Global.maxHp}';
		itemPage.visible = false;
		arrayChoiceMenuOpened = false;
		heart.visible = false;
		dialogText.changeText(1, eatText, false);
		arrayChoiceSelected = true;

		if (itemExist) {
			itemOptions.remove(itemOptions[arraySelected]); 
			itemPage.updateMenuItems(itemOptions); 
		}
	}

	private function mercyThing()
	{
		if(mercyOptions.length == 0) return;
		switch (mercyOptions[arraySelected])
		{
			case 'Flee':
				mercyPage.visible = false;
				arrayChoiceMenuOpened = false;
				dialogText.changeText(1, 'You escaped from sans', false);
				arrayChoiceSelected = true;
				if (Global.hp >= 98) heart.visible = false;
				Global.hp -= 98; 
				hpInfo.text = '${Global.hp} / ${Global.maxHp}';
		}
	}

	private function TriggerAttack()
	{
		heart.visible = false;
		attacked = false;
		dialogText.changeText(1, '', true);
		arrayChoiceSelected = false;
		choiceChoiced = true;
		startMonsterTurn();
	}

		public function startMonsterTurn() {
		activeAttacks = [];
		if (!introDone)
		{
			introDone = true;
			monster.speech.playIntro([
				"it's a beautiful day outside.",
				"birds are singing,\nflowers are blooming...",
				"on days like these,\nkids like you..."
			], () -> {
				monster.speech.playIntro(["SHOULD BURN IN HELL."], () -> startNormalTurn());
			});
			return;
		}
		startNormalTurn();
	}

	function startNormalTurn()
	{
		monster.sayRandom(() -> {
			var boxTween:FlxTween = FlxTween.tween(box, {x: 248.875, shapeWidth: 135}, 0.5, {
				onComplete: function(tween:FlxTween):Void
				{
					changeChoice();
					heart.x = ((box.x - box.offset.x) + box.shapeWidth / 2) - heart.width;
					heart.y = ((box.y - box.offset.y) + box.shapeHeight / 2) - heart.height;
					heart.visible = true;
					isDanmaku = true;
					startAttack();
				}
			});
			boxTween.start();
		});
	}

	public function startPlayerTurn():Void {
		activeAttacks = []; 
		heart.visible = false;
		attacked = false;
		arrayChoiceSelected = false;
		arrayChoiceMenuOpened = false;
		arraySelected = 0;
		choiceChoiced = false;
		choiceSelected = false;
		isBlueSoul = false;
		heart.color = FlxColor.RED;
		soulVelY = 0;
		
		var boxTween:FlxTween = FlxTween.tween(box, {x: 32, shapeWidth: 570}, 0.5, {
			onComplete: function(tween:FlxTween):Void
			{
				changeChoice();
				dialogText.changeText(1, defaultText, false);
				heart.visible = true;
				isDanmaku = false;
			}
		});
		boxTween.start();
	}

		var attackPassed:Int = 0;
	var patternIndex:Int = 0; // for the test/step mode

	function startAttack()
	{
		scripts.call("onStartAttack");
		attackPassed++;
		isBlueSoul = false;
		heart.color = Global.CYAN;

		switch (patternIndex % 6)
		{
			case 0: patternHorizontalSweep();
			case 1: patternVerticalFall();
			case 2: patternBlueWall();
			case 3: patternGappyRow();
			case 4: patternBoneWall();
			case 5: patternGasterBlast();
		}
		patternIndex++;

		new FlxTimer().start(7.0, function(tmr:FlxTimer)
		{
			if (isDanmaku) startPlayerTurn();
		}, 1);
	}

	public function loadCsvAttack(txt:String) {
		for (line in TxtReader.readTxtFile(txt))
		{
			var data = line.split("|");
			if(data.length < 10) continue;
			var delay = Std.parseFloat(data[0]);

			new FlxTimer().start(delay, function(tmr:FlxTimer) {
				spawnBoneAt(data);
			});
		}
	}

	function spawnBone(image:String, x:Float, y:Float, angle:Int, color:FlxColor, toX:Float, toY:Float, time:Float):Void
	{
		var bone:Attack = new Attack(image, x, y, 1);
		bone.color = color;
		bone.cameras = [camGame];
		add(bone);
		activeAttacks.push(bone);

		if (bone.AttackImage.angle != angle) bone.AttackImage.angle = angle;
		if (bone.AttackHitbox.angle != angle) bone.AttackHitbox.angle = angle;

		FlxTween.tween(bone, {x: toX, y: toY}, time, {
			onComplete: function(t:FlxTween) {
				activeAttacks.remove(bone);
				remove(bone, true);
			}
		});
	}

	function boxBounds()
	{
		var l = box.x + 8;
		var r = box.x + box.shapeWidth + 8;
		var t = box.y + 8;
		var b = box.y + box.shapeHeight + 8;
		return {l: l, r: r, t: t, b: b};
	}

	function patternHorizontalSweep():Void
	{
		var bb = boxBounds();
		for (i in 0...3)
			new FlxTimer().start(0.8 * i, function(t)
				spawnBone('bone_long', bb.l - 60, bb.t + FlxG.random.float(10, bb.b - bb.t - 20), 0, FlxColor.WHITE, bb.r + 60, bb.t + FlxG.random.float(10, bb.b - bb.t - 20), 2.6), 1);
	}

	function patternVerticalFall():Void
	{
		var bb = boxBounds();
		for (i in 0...4)
			new FlxTimer().start(0.6 * i, function(t)
			{
				var bx = bb.l + (bb.r - bb.l) * (i / 3);
				spawnBone('BoneV', bx, bb.t - 60, 0, FlxColor.WHITE, bx, bb.b + 60, 2.2);
			}, 1);
	}

	function colorOf(c:String):FlxColor
		return switch (c) { case 'BLUE': Global.CYAN; case 'ORANGE': FlxColor.ORANGE; default: FlxColor.WHITE; }

	function patternBlueWall():Void
	{
		isBlueSoul = true; heart.color = Global.CYAN;
		var bb = boxBounds();
		for (i in 0...5)
			new FlxTimer().start(0.5 * i, function(t)
				spawnBone('bone_long', bb.l - 60, bb.t + i * ((bb.b - bb.t) / 5), 0, Global.CYAN, bb.r + 60, bb.t + i * ((bb.b - bb.t) / 5), 3.0), 1);
	}

	function patternGappyRow():Void
	{
		isBlueSoul = true; heart.color = Global.CYAN;
		var bb = boxBounds();
		var gap = FlxG.random.int(0, 4);
		for (i in 0...5)
		{
			if (i == gap) continue;
			var bx = bb.l + (bb.r - bb.l) * (i / 4);
			new FlxTimer().start(0.25 * i, function(t)
				spawnBone('BoneV', bx, bb.t - 60, 0, FlxColor.WHITE, bx, bb.b + 60, 2.4), 1);
		}
	}

	function patternBoneWall():Void
	{
		isBlueSoul = true; heart.color = Global.CYAN;
		var bb = boxBounds();
		for (i in 0...8)
			new FlxTimer().start(0.7 * i, function(t)
				spawnBone('bone_normal', bb.l - 40, bb.b - 14, 0, FlxColor.WHITE, bb.r + 40, bb.b - 14, 2.0), 1);
	}

	function patternGasterBlast():Void
	{
		isBlueSoul = false; heart.color = FlxColor.RED;
		var bb = boxBounds();
		for (i in 0...3)
			new FlxTimer().start(1.0 * i, function(t)
			{
				var gb = new GasterBlaster(bb.l + FlxG.random.float(0, bb.r - bb.l), bb.t + FlxG.random.float(0, bb.b - bb.t), heart);
				gb.cameras = [camGame];
				add(gb);
			}, 1);
	}

	function patternMiniBarrage():Void
	{
		var bb = boxBounds();
		for (i in 0...6)
			new FlxTimer().start(0.4 * i, function(t)
			{
				var bx = FlxG.random.float(bb.l, bb.r - 16);
				spawnBone('bone_mini', bx, bb.t - 40, 0, FlxColor.WHITE, bx, bb.b + 40, 2.0);
			}, 1);
	}

	function patternNormalSweep():Void
	{
		var bb = boxBounds();
		new FlxTimer().start(0.0, function(t)
			spawnBone('bone_normal', bb.l - 50, bb.t + (bb.b - bb.t) * 0.3, 0, FlxColor.WHITE, bb.r + 50, bb.t + (bb.b - bb.t) * 0.3, 2.4), 1);
		new FlxTimer().start(1.2, function(t)
			spawnBone('bone_normal', bb.l - 50, bb.t + (bb.b - bb.t) * 0.7, 0, FlxColor.WHITE, bb.r + 50, bb.t + (bb.b - bb.t) * 0.7, 2.4), 1);
	}

	function spawnBoneAt(data:Array<Dynamic>):Void {
		var image = data[1];
		var startX = Std.parseFloat(data[2]);
		var endX = Std.parseFloat(data[3]);
		var startY = Std.parseFloat(data[4]);
		var endY = Std.parseFloat(data[5]);
		var scale = Std.parseInt(data[6]);
		var angle = Std.parseInt(data[7]);
		var speed = Std.parseFloat(data[8]);
		var color = data[9];

		var colorS:FlxColor = FlxColor.WHITE;
		switch (color) {
			case 'BLUE': colorS = FlxColor.BLUE;
			case 'ORANGE': colorS = FlxColor.ORANGE;
			default: colorS = FlxColor.WHITE;
		}

		var bone:Attack = new Attack(image, startX, startY, scale);
		bone.color = colorS;
		bone.cameras = [camGame];
		add(bone);
		activeAttacks.push(bone);

		if (endX != startX) FlxTween.tween(bone, {x: endX}, speed);
		if (endY != startY) FlxTween.tween(bone, {y: endY}, speed);
		
		if (bone.AttackImage.angle != angle) bone.AttackImage.angle = angle;
		if (bone.AttackHitbox.angle != angle) bone.AttackHitbox.angle = angle;
	}

	function playSliceAt(x:Float, y:Float):Void
	{
		var frames:Array<String> = [];
		for (i in 0...6) frames.push(Paths.sprite('slice_o_' + i));

		var reverse = FlxG.random.bool(50);
		var order:Array<Int> = [];
		if (reverse)
		{
			var k = 5;
			while (k >= 0) { order.push(k); k--; }
		}
		else
		{
			for (i in 0...6) order.push(i);
		}

		var slice = new FlxSprite(x, y, frames[order[0]]);
		slice.scrollFactor.set();
		slice.cameras = [camGame];
		slice.scale.set(2, 2);
		slice.origin.set(slice.width / 2, slice.height / 2);
		add(slice);

		var idx = 0;
		new FlxTimer().start(0.1, function(tmr:FlxTimer)
		{
			idx++;
			if (idx >= order.length) { remove(slice); tmr.cancel(); }
			else slice.loadGraphic(frames[order[idx]]);
		}, order.length);
	}

	inline public static function directoriesWithFile(path:String, fileToFind:String)
	{
		var foldersToCheck:Array<String> = [];
		if(FileSystem.exists(path + fileToFind))
			foldersToCheck.push(path + fileToFind);
		return foldersToCheck;
	}

	public function findAndStartScripts(scriptFolder:String)
	{
		var foldersToCheck:Array<String> = directoriesWithFile('assets/', '${scriptFolder}/');

		for (folder in foldersToCheck)
			for (file in FileSystem.readDirectory(folder))
			{
				if(file.toLowerCase().endsWith('.hsc'))
					addScript(folder + file);
			}
	}

	public function addScript(file:String) {
		trace('addScript: ${file}');
		var ext = Path.extension(file).toLowerCase();
		if (Script.scriptExtensions.contains(ext))
		{
			scripts.add(Script.create(file));
		}
	}
}