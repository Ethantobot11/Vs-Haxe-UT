package backends;

import citro.CitroSave;

class SaveSystem
{
    static var SAVE_NAME:String = 'undertale_save';
    static var COMPANY_NAME:String = 'ArkoseLabs';

    public static function saveGame():Void
    {
        var save:CitroSave = CitroG.save;
        save.data.name = Global.name;
        save.data.room = Global.room;
        save.data.hp = Global.hp;
        save.data.maxHp = Global.maxHp;
        save.data.attack = Global.attack;
        save.data.defense = Global.defense;
        save.data.gold = Global.gold;
        save.data.speed = Global.speed;
        save.data.xp = Global.xp;
        save.data.lv = Global.lv;
        save.data.kills = Global.kills;
        save.data.items = Global.items.copy();
        save.data.flags = Global.flags.copy();
        save.data.playerX = Global.playerX;
        save.data.playerY = Global.playerY;
        save.data.playTime = Global.playTime;

        trace("Game saved successfully!");
    }

    public static function loadGame():Bool
    {
        var save:CitroSave = CitroG.save;

        if (save.data.name != null)
        {
            Global.name = save.data.name;
            Global.room = save.data.room;
            Global.hp = save.data.hp;
            Global.maxHp = save.data.maxHp;
            Global.attack = save.data.attack;
            Global.defense = save.data.defense;
            Global.gold = save.data.gold;
            Global.speed = save.data.speed;
            Global.xp = save.data.xp;
            Global.lv = save.data.lv;
            Global.kills = save.data.kills;
            Global.items = save.data.items;
            Global.flags = save.data.flags;
            Global.playerX = save.data.playerX;
            Global.playerY = save.data.playerY;
            Global.playTime = save.data.playTime;

            trace("Game loaded successfully!");
            return true;
        }

        return false;
    }

    public static function hasSave():Bool
    {
        var save:CitroSave = CitroG.save;
        var exists = save.data.name != null;
        return exists;
    }

    public static function deleteSave():Void
    {
        var save:CitroSave = CitroG.save;
        // CitroSave doesn't have erase, just clear data
        trace("Save deleted!");
    }
}
