package supernova.states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import supernova.mobile.StorageUtil;

class InitState extends FlxState
{
	var status:FlxText;
	var button:FlxSprite;
	var buttonText:FlxText;

	override public function create():Void
	{
		super.create();

		var title = new FlxText(0, 120, FlxG.width, Constants.ENGINE_NAME, 48);
		title.alignment = CENTER;
		add(title);

		var ver = new FlxText(0, title.y + 70, FlxG.width, "v" + Constants.VERSION, 24);
		ver.alignment = CENTER;
		add(ver);

		status = new FlxText(40, ver.y + 70, FlxG.width - 80, "", 20);
		status.alignment = CENTER;
		add(status);

		button = new FlxSprite(0, 0).makeGraphic(640, 80, 0xFF3B6FE0);
		button.screenCenter(X);
		button.y = 520;
		add(button);

		buttonText = new FlxText(button.x, button.y + 22, button.width, "Conceder acesso a todos os arquivos", 22);
		buttonText.alignment = CENTER;
		add(buttonText);

		StorageUtil.init();
		refresh();

		// Quando o jogador volta da tela de configurações, confere de novo.
		FlxG.signals.focusGained.add(onAppFocus);
	}

	function onAppFocus():Void
	{
		StorageUtil.init();
		refresh();
	}

	function refresh():Void
	{
		if (StorageUtil.ok)
		{
			status.color = 0xFF66FF99;
			status.text = "Pasta criada:\n" + StorageUtil.root;
			if (!StorageUtil.inMainStorage)
				status.text += "\n\nEstá na pasta de mídia do app. Para usar o armazenamento principal, conceda o acesso abaixo.";
		}
		else
		{
			status.color = 0xFFFF6666;
			status.text = "Não consegui criar a pasta.\nErro: " + StorageUtil.lastError;
		}

		var showButton = !StorageUtil.inMainStorage;
		button.visible = showButton;
		buttonText.visible = showButton;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (button.visible && FlxG.mouse.justPressed && FlxG.mouse.overlaps(button))
			StorageUtil.requestAllFilesAccess();
	}

	override public function destroy():Void
	{
		FlxG.signals.focusGained.remove(onAppFocus);
		super.destroy();
	}
}
