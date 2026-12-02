package supernova.states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import supernova.backend.Logger;
import supernova.backend.SongLoader;
import supernova.mobile.StorageUtil;
import supernova.ui.TouchButton;

class SongSelectState extends FlxState
{
	static inline var MAX_VISIBLE:Int = 5;

	override public function create():Void
	{
		super.create();

		var title = new FlxText(0, 30, FlxG.width, "Escolha a música", 44);
		title.alignment = CENTER;
		add(title);

		var songs = SongLoader.listSongs();
		Logger.info('SongSelectState: ${songs.length} música(s) encontrada(s)');

		if (songs.length == 0)
		{
			var msg = new FlxText(60, 220, FlxG.width - 120,
				"Nenhuma música encontrada.\nColoque mods em:\n" + StorageUtil.root + "/mods", 26);
			msg.alignment = CENTER;
			add(msg);
		}

		var w = 760;
		var h = 80;
		var y = 110.0;
		for (i in 0...songs.length)
		{
			if (i >= MAX_VISIBLE)
			{
				var more = new FlxText(0, y, FlxG.width, '...e mais ${songs.length - MAX_VISIBLE} (lista completa em breve)', 20);
				more.alignment = CENTER;
				add(more);
				break;
			}

			var entry = songs[i];
			var btn = new TouchButton((FlxG.width - w) / 2, y, w, h, entry.mod + "  /  " + entry.song, () ->
			{
				Logger.info('Música escolhida: ${entry.mod} / ${entry.song}');
				FlxG.switchState(() -> new PlayState(entry));
			});
			add(btn);
			y += h + 14;
		}

		add(new TouchButton(40, FlxG.height - 100, 220, 70, "Voltar", () -> FlxG.switchState(() -> new MainMenuState()), 0xFF8B3A3A));
	}
}
