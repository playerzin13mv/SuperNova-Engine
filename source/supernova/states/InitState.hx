package supernova.states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxTimer;
import supernova.backend.Logger;
import supernova.backend.TestMod;
import supernova.mobile.StorageUtil;
import supernova.ui.TouchButton;

class InitState extends FlxState
{
	var status:FlxText;
	var grantButton:TouchButton;
	var continueButton:TouchButton;
	var leaving:Bool = false;

	override public function create():Void
	{
		super.create();

		var title = new FlxText(0, 60, FlxG.width, Constants.ENGINE_NAME, 48);
		title.alignment = CENTER;
		add(title);

		var ver = new FlxText(0, title.y + 70, FlxG.width, "v" + Constants.VERSION, 24);
		ver.alignment = CENTER;
		add(ver);

		status = new FlxText(40, ver.y + 70, FlxG.width - 80, "", 20);
		status.alignment = CENTER;
		add(status);

		grantButton = new TouchButton((FlxG.width - 640) / 2, 450, 640, 80, "Conceder acesso a todos os arquivos", () -> StorageUtil.requestAllFilesAccess());
		add(grantButton);

		continueButton = new TouchButton((FlxG.width - 640) / 2, 560, 640, 80, "Continuar", goToMenu, 0xFF2E8B57);
		add(continueButton);

		StorageUtil.init();
		Logger.init();
		Logger.info("InitState aberto");
		TestMod.install();
		refresh();

		// Quando o jogador volta da tela de configurações, confere de novo.
		FlxG.signals.focusGained.add(onAppFocus);
	}

	function onAppFocus():Void
	{
		StorageUtil.init();
		Logger.init();
		TestMod.install();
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

		grantButton.visible = !StorageUtil.inMainStorage;

		// Tudo certo: entra no menu sozinho.
		if (StorageUtil.inMainStorage && !leaving)
		{
			leaving = true;
			new FlxTimer().start(1.5, _ -> goToMenu());
		}
	}

	function goToMenu():Void
	{
		leaving = true;
		FlxG.switchState(() -> new MainMenuState());
	}

	override public function destroy():Void
	{
		FlxG.signals.focusGained.remove(onAppFocus);
		super.destroy();
	}
}
