import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import hscript.Interp;
import hscript.Parser;
import openfl.utils.Assets;

/** Jembatan antara script game dan HaxeFlixel. Tambah perintah baru di sini. */
class ScriptEngine {
	var state:PlayState;
	var interp = new Interp();
	var onUpdate:Dynamic;

	public function new(state:PlayState) {
		this.state = state;
		var v = interp.variables;
		v.set("Math", Math);
		v.set("Std", Std);
		v.set("kotak", kotak);
		v.set("teks", teks);
		v.set("gravitasi", function(s:FlxSprite, g:Float) s.acceleration.y = g);
		v.set("padat", function(a:FlxSprite, b:FlxSprite) return FlxG.collide(a, b));
		v.set("diam", function(s:FlxSprite) s.immovable = true);
		v.set("sentuh", function(a:FlxSprite, b:FlxSprite) return a.overlaps(b));
		v.set("diLantai", function(s:FlxSprite) return s.isTouching(FLOOR));
		v.set("kiri", function() return FlxG.keys.pressed.LEFT || layar(0, 213));
		v.set("kanan", function() return FlxG.keys.pressed.RIGHT || layar(427, 640));
		v.set("lompat", function() return FlxG.keys.pressed.SPACE || layar(213, 427));
	}

	// Kontrol sentuh/klik: kiri, tengah (lompat), kanan
	function layar(dari:Float, sampai:Float):Bool {
		return FlxG.mouse.pressed && FlxG.mouse.x >= dari && FlxG.mouse.x < sampai;
	}

	function kotak(x:Float, y:Float, w:Int, h:Int, warna:Int):FlxSprite {
		var s = new FlxSprite(x, y);
		s.makeGraphic(w, h, 0xFF000000 | warna);
		state.add(s);
		return s;
	}

	function teks(x:Float, y:Float, isi:String):FlxText {
		var t = new FlxText(x, y, 0, isi, 18);
		state.add(t);
		return t;
	}

	public function load(path:String) {
		try {
			var parser = new Parser();
			parser.allowTypes = true;
			interp.execute(parser.parseString(Assets.getText(path)));
			onUpdate = interp.variables.get("update");
		} catch (e:Dynamic) {
			state.showError(Std.string(e));
		}
	}

	public function update(dt:Float) {
		if (onUpdate == null) return;
		try {
			onUpdate(dt);
		} catch (e:Dynamic) {
			onUpdate = null;
			state.showError(Std.string(e));
		}
	}
}
