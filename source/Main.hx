package;

import haxe3ds.services.RomFS;
import citro.CitroGame;
import citro.CitroG;
import backend.ClientPrefs;
import backend.CrashHandler;
import states.TitleState;

#if LUA_ALLOWED
import backend.FunkinLua;
#end

class Main {
    static function u16(b:haxe.io.Bytes, p:Int):Int {
        return b.get(p) | (b.get(p + 1) << 8);
    }

    static function u32(b:haxe.io.Bytes, p:Int):Int {
        return b.get(p) | (b.get(p + 1) << 8) | (b.get(p + 2) << 16) | (b.get(p + 3) << 24);
    }

    static function mkdirs(dir:String):Void {
        if (dir == null || dir.length == 0 || sys.FileSystem.exists(dir)) return;
        mkdirs(dir.substr(0, dir.lastIndexOf('/')));
        sys.FileSystem.createDirectory(dir);
    }

    static function extractZip(zipPath:String, dest:String):Bool {
        try {
            var data:haxe.io.Bytes = sys.io.File.getBytes(zipPath);
            var pos:Int = 0;
            while (pos + 30 <= data.length && u32(data, pos) == 0x04034b50) {
                var method:Int = u16(data, pos + 8);
                var compSize:Int = u32(data, pos + 18);
                var nameLen:Int = u16(data, pos + 26);
                var extraLen:Int = u16(data, pos + 28);
                var name:String = data.getString(pos + 30, nameLen).replace('\\', '/');
                var dataStart:Int = pos + 30 + nameLen + extraLen;
                if (compSize < 0 || dataStart + compSize > data.length) return false;
                var raw:haxe.io.Bytes = data.sub(dataStart, compSize);
                var out:haxe.io.Bytes = method == 8 ? haxe.zip.Uncompress.run(raw) : raw;
                if (name.indexOf('..') == -1) {
                    var target:String = dest + name;
                    if (name.endsWith('/')) {
                        mkdirs(target);
                    } else {
                        mkdirs(target.substr(0, target.lastIndexOf('/')));
                        sys.io.File.saveBytes(target, out);
                    }
                }
                pos = dataStart + compSize;
            }
            return true;
        } catch (e:Dynamic) {
            trace('ZIP extract failed: ' + e);
            return false;
        }
    }

    public static function main():Void {
        RomFS.init();
        CrashHandler.init();

        if (CitroG.save.data == null) {
            CitroG.save.data = {};
        }

        ClientPrefs.init();

        // 3DSX has no RomFS: offer to install the asset zip on first launch.
        if (haxe3ds.Env.is3DSX && Paths.resolve('images/menuBG.t3x') == null) {
            trace("3DSX detected - need asset zip");
        }

        try {
            CitroGame.start(new TitleState());
        } catch (e:Dynamic) {
            CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
        }
    }
}
