package supernova.states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import supernova.mobile.StorageUtil;

class InitState extends FlxState
{
	override public function create():Void
	{
		super.create();
		StorageUtil.init();

		var title = new FlxText(0, 0, FlxG.width, Constants.ENGINE_NAME, 48);
		title.alignment = CENTER;
		title.screenCenter();
		title.y -= 60;
		add(title);

		var ver = new FlxText(0, title.y + 70, FlxG.width, "v" + Constants.VERSION, 24);
		ver.alignment = CENTER;
		add(ver);

		var msg:String;
		var color:Int;
		if (StorageUtil.ok)
		{
			msg = "Pasta criada:\n" + StorageUtil.root;
			if (StorageUtil.usingFallback)
				msg += "\n(usando a pasta do app: o armazenamento principal foi bloqueado pelo Android)";
			color = 0xFF66FF99;
		}
		else
		{
			msg = "Não consegui criar a pasta.\nErro: " + StorageUtil.lastError;
			color = 0xFFFF6666;
		}

		var status = new FlxText(40, ver.y + 70, FlxG.width - 80, msg, 20);
		status.alignment = CENTER;
		status.color = color;
		add(status);
	}
}
