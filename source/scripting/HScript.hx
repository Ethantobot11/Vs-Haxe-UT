package scripting;

import haxe.io.Path;
import haxe.PosInfos;
import haxe.Json;
import codenamecrew.hscript.*;

class HScript extends Script {
	public var interp:Interp;
	public var parser:Parser;
	public var expr:Expr;
	public var code:String = null;
	var __importedPaths:Array<String>;

	public static function initParser() {
		var parser = new Parser();
		parser.allowJSON = parser.allowMetadata = parser.allowTypes = true;
		parser.preprocesorValues = Script.getDefaultPreprocessors();
		return parser;
	}

	public override function onCreate(path:String) {
		super.onCreate(path);

		interp = new Interp();

		try {
			if(sys.FileSystem.exists(path)) code = sys.io.File.getContent(path);
		} catch(e) trace('Error while reading $path: ${Std.string(e)}');

		parser = initParser();
		__importedPaths = [path];

		interp.errorHandler = _errorHandler;
		interp.importFailedCallback = importFailedCallback;
		interp.staticVariables = Script.staticVariables;
		interp.allowStaticVariables = interp.allowPublicVariables = true;

		set("trace", Reflect.makeVarArgs(function(el) {
			var inf = cast {fileName: path, lineNumber: interp.curExpr.line};
			var v = el.shift();
			if (el.length > 0)
				inf.customParams = el;
			haxe.Log.trace(Std.string(v), inf);
		}));

		loadFromString(code);
	}

	public override function loadFromString(code:String) {
		try {
			if (code != null && code.trim() != "") {
				expr = parser.parseString(code, rawPath);
			}
		} catch(e:Error) {
			_errorHandler(e);
		}
		return this;
	}

	private function importFailedCallback(cl:Array<String>, ?hxExt:Null<String>):Bool {
		var assetsPath = 'assets/source/${cl.join("/")}';
		for(hxExt in ["hx", "hscript", "hsc", "hxs"]) {
			var p = '$assetsPath.$hxExt';
			if (__importedPaths.contains(p)) return true;
			if (sys.FileSystem.exists(p)) {
				var code = sys.io.File.getContent(p);
				var expr:Expr = null;
				try {
					if (code != null && code.trim() != "") {
						parser.line = 1;
						expr = parser.parseString(code, cl.join("/") + "." + hxExt);
					}
				} catch(e:Error) {
					_errorHandler(e);
				}
				if (expr != null) {
					interp.exprReturn(expr);
					__importedPaths.push(p);
				}
				return true;
			}
		}
		return false;
	}

	private function _errorHandler(error:Error) {
		var fileName = error.origin;
		var fn = '$fileName:${error.line}: ';
		var err = error.toString();
		if (err.startsWith(fn)) err = err.substr(fn.length);
		trace("ERROR Caused in " + err);
	}

	public override function setParent(parent:Dynamic) {
		interp.scriptObject = parent;
	}

	public override function onLoad() {
		interp.execute(parser.mk(EBlock([]), 0, 0));
		if (expr != null) {
			interp.execute(expr);
			call("new", []);
		}
	}

	private override function onCall(funcName:String, parameters:Array<Dynamic>):Dynamic {
		if (interp == null) return null;
		if (!interp.variables.exists(funcName)) return null;
		var func = interp.variables.get(funcName);
		if (func != null && Reflect.isFunction(func))
			return Reflect.callMethod(null, func, parameters);
		return null;
	}

	public override function get(val:String):Dynamic {
		return interp.variables.get(val);
	}

	public override function set(variable:String, value:Dynamic){
		interp.variables.set(variable, value);
	}

	public override function trace(v:Dynamic) {
		var posInfo = interp.posInfos();
		trace('${fileName}:${posInfo.lineNumber}: ' + (Std.isOfType(v, String) ? v : Std.string(v)));
	}

	public override function setPublicMap(map:Map<String, Dynamic>) {
		this.interp.publicVariables = map;
	}
}

class Script {
	public var fileName:String;
	public var extension:String;
	public var path:String;
	private var rawPath:String = null;
	private var didLoad:Bool = false;
	public var remappedNames:Map<String, String> = [];

	public static var staticVariables:Map<String, Dynamic> = [];

	public static function getDefaultVariables(?script:Script):Map<String, Dynamic> {
		return [
			"Sys" => Sys,
			"Std" => Std,
			"Math" => Math,
			"Type" => Type,
			"Date" => Date,
			"Array" => Array,
			"Reflect" => Reflect,
			"StringTools" => StringTools,
			"Json" => haxe.Json,
		];
	}

	public static function getDefaultPreprocessors():Map<String, Dynamic> {
		var defines = macros.DefineMacro.defines;
		return defines;
	}

	public static var scriptExtensions:Array<String> = ["hx", "hscript", "hsc", "hxs"];
	public static var curScript:Script = null;

	public static function create(path:String):Script {
		if (sys.FileSystem.exists(path)) {
			return switch(Path.extension(path).toLowerCase()) {
				case "hx" | "hscript" | "hsc" | "hxs":
					new HScript(path);
				default:
					new DummyScript(path);
			}
		}
		return new DummyScript(path);
	}

	public static function fromString(code:String, path:String):Script {
		return switch(Path.extension(path).toLowerCase()) {
			case "hx" | "hscript" | "hsc" | "hxs":
				new HScript(path).loadFromString(code);
			default:
				new DummyScript(path).loadFromString(code);
		}
	}

	public function new(path:String) {
		super();
		rawPath = path;
		fileName = Path.withoutDirectory(path);
		extension = Path.extension(path);
		this.path = path;
		onCreate(path);
		for(k=>e in getDefaultVariables(this)) {
			set(k, e);
		}
		set("disableScript", () -> { active = false; });
		set("__script__", this);
	}

	public function load() {
		var oldScript = curScript;
		curScript = this;
		onLoad();
		curScript = oldScript;
		didLoad = true;
	}

	public function setPublicMap(map:Map<String, Dynamic>) {}
	public function reload() {}
	public function trace(v:Dynamic) {
		trace('${fileName}: ' + Std.string(v));
	}
	public function call(func:String, ?parameters:Array<Dynamic>):Dynamic {
		var oldScript = curScript;
		curScript = this;
		var result = onCall(func, parameters == null ? [] : parameters);
		curScript = oldScript;
		return result;
	}
	public function loadFromString(code:String) { return this; }
	public function setParent(variable:Dynamic) {}
	public function get(variable:String):Dynamic {return null;}
	public function set(variable:String, value:Dynamic):Void {}
	public function error(text:String, ?additionalInfo:Dynamic):Void {
		trace('${fileName}: ' + text);
	}
	override public function toString():String {
		return didLoad ? "Script(${path}, loaded)" : "Script(${path}, unloaded)";
	}
	private function onCall(func:String, parameters:Array<Dynamic>):Dynamic { return null; }
	public function onCreate(path:String) {}
	public function onLoad() {}
}

class DummyScript extends Script {
	public var variables:Map<String, Dynamic> = [];
	public override function get(v:String) {return variables.get(v);}
	public override function set(v:String, v2:Dynamic) {variables.set(v, v2);}
	public override function onCall(method:String, parameters:Array<Dynamic>):Dynamic {
		var func = variables.get(method);
		if (Reflect.isFunction(func))
			return (parameters != null && parameters.length > 0) ? Reflect.callMethod(null, func, parameters) : func();
		return null;
	}
}

@:access(CancellableEvent)
class ScriptPack extends Script {
	public var scripts:Array<Script> = [];
	public var additionalDefaultVariables:Map<String, Dynamic> = [];
	public var publicVariables:Map<String, Dynamic> = [];
	public var parent:Dynamic = null;

	public override function load() {
		for(e in scripts) {
			e.load();
			trace('Script Loaded: ${e}');
		}
	}

	public function contains(path:String) {
		for(e in scripts) if (e.path == path) return true;
		return false;
	}
	public function new(name:String) {
		additionalDefaultVariables["importScript"] = importScript;
		super(name);
	}
	public function getByPath(name:String) {
		for(s in scripts) if (s.path == name) return s;
		return null;
	}
	public function getByName(name:String) {
		for(s in scripts) if (s.fileName == name) return s;
		return null;
	}
	public function importScript(path:String):Script {
		var script = Script.create(Paths.script(path));
		if (script is DummyScript) throw 'Script at ${path} does not exist.';
		add(script);
		script.load();
		return script;
	}
	public override function call(func:String, ?parameters:Array<Dynamic>):Dynamic {
		for(e in scripts) if(e.active) e.call(func, parameters);
		return null;
	}
	public override function get(val:String):Dynamic {
		for(e in scripts) { var v = e.get(val); if (v != null) return v; }
		return null;
	}
	public override function reload() { for(e in scripts) e.reload(); }
	public override function set(val:String, value:Dynamic) { for(e in scripts) e.set(val, value); }
	public override function setParent(parent:Dynamic) {
		this.parent = parent;
		for(e in scripts) e.setParent(parent);
	}
	public override function destroy() {
		super.destroy();
		for(e in scripts) e.destroy();
	}
	public override function onCreate(path:String) {}
	public function add(script:Script) {
		scripts.push(script);
		__configureNewScript(script);
	}
	public function remove(script:Script) {
		scripts.remove(script);
	}
	public function insert(pos:Int, script:Script) {
		scripts.insert(pos, script);
		__configureNewScript(script);
	}
	private function __configureNewScript(script:Script) {
		if (parent != null) script.setParent(parent);
		script.setPublicMap(publicVariables);
		for(k=>e in additionalDefaultVariables) script.set(k, e);
	}
	override public function toString():String {
		return "ScriptPack(${scripts.length} scripts)";
	}
}

#if GLOBAL_SCRIPT
class GlobalScript {
	public static var scripts:ScriptPack;
	private static var initialized:Bool = false;
	public static function init() {
		if(initialized) return;
		initialized = true;
		onSetupScript();
	}
	public static function onSetupScript() {
		destroy();
		scripts = new ScriptPack("GlobalScript");
		var path = Paths.script('data/global', null, true);
		var script = Script.create(path);
		if (script is DummyScript) {} else {
			script.remappedNames.set(script.fileName, '${script.fileName}');
			scripts.add(script);
			script.load();
		}
	}
	public static inline function event<T:CancellableEvent>(name:String, event:T):T {
		if (scripts != null) scripts.event(name, event);
		return event;
	}
	public static inline function call(name:String, ?args:Array<Dynamic>) {
		if (scripts != null) scripts.call(name, args);
	}
	public static inline function beatHit(curBeat:Int) call("beatHit", [curBeat]);
	public static inline function stepHit(curStep:Int) call("stepHit", [curStep]);
	public static inline function destroy() if (scripts != null) {
		call("destroy");
		scripts = null;
	}
}
#end
