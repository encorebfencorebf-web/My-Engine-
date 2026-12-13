import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;

class PlayState extends FlxState {
	var script:ScriptEngine;

	override public function create() {
		super.create();
		script = new ScriptEngine(this);
		script.load("assets/scripts/game.hxs");
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);
		script.update(elapsed);
		if (FlxG.keys.justPressed.R) FlxG.resetState();
	}

	public function showError(msg:String) {
		add(new FlxText(10, 440, 620, "Error script: " + msg, 14));
	}
}
