package scripting.events;

class CancellableEvent {
	@:dox(hide) public var cancelled:Bool = false;
	@:dox(hide) public var __continueCalls:Bool = true;

	public var data:Dynamic = {};

	public function preventDefault(c:Bool = false) {
		cancelled = true;
		__continueCalls = c;
	}

	@:dox(hide)
	public function cancel(c:Bool = true) {preventDefault(c);}

	public function new() {}

	public function recycleBase() {
		data = {};
		cancelled = false;
		__continueCalls = true;
	}

	public function toString():String {
		var claName = Type.getClassName(Type.getClass(this)).split(".");
		var rep = '[${claName[claName.length-1]}${cancelled ? " (Cancelled)" : ""}]';
		return rep;
	}

	public function destroy() {
		data = null;
	}
}
