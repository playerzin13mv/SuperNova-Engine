package supernova.states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import supernova.backend.Logger;
import supernova.mobile.StorageUtil;
import supernova.ui.TouchButton;

class MainMenuState extends FlxState
{
	var toast:FlxText;

	override public function create():Void
	{
		super.create();
		Logger.info("MainMenuState aberto");

		var title = new FlxText(0, 50, FlxG.width, Constants.ENGINE_NAME, 52);
		title.alignment = CENTER;
		add(title);

		var items:Array<{name:String, msg:String, ?go:Void->Void}> = [
			{name: "Jogar", msg: "", go: () -> FlxG.switchState(() -> new SongSelectState())},
			{name: "Mods", msg: "Em breve: gerenciador de mods (0.3.0)"},
			{name: "Controles", msg: "Em breve: Hitbox e botões de seta (0.2.0)"},
			{name: "Opções", msg: "Em breve: opções de áudio e mais"}
		];

		var w = 520;
		var h = 90;
		var y = 150.0;
		for (item in items)
		{
			var name = item.name;
			var msg = item.msg;
			var go = item.go;
			var btn = new TouchButton((FlxG.width - w) / 2, y, w, h, name, () ->
			{
				Logger.info('Botão: $name');
				if (go != null)
					go();
				else
					showToast(msg);
			});
			add(btn);
			y += h + 20;
		}

		toast = new FlxText(0, FlxG.height - 110, FlxG.width, "", 24);
		toast.alignment = CENTER;
		toast.color = 0xFFFFE066;
		toast.alpha = 0;
		add(toast);

		var info = new FlxText(10, FlxG.height - 32, FlxG.width - 20, 'v${Constants.VERSION}  |  ${StorageUtil.root}', 16);
		info.color = 0xFF888888;
		add(info);
	}

	function showToast(msg:String):Void
	{
		toast.text = msg;
		toast.alpha = 1;
		FlxTween.cancelTweensOf(toast);
		FlxTween.tween(toast, {alpha: 0}, 0.6, {startDelay: 1.8});
	}
}
