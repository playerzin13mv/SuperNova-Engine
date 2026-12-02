package supernova.backend;

import supernova.mobile.StorageUtil;
import sys.FileSystem;

/** Uma música encontrada em algum mod. Caminho vazio = faixa não existe. */
typedef SongEntry =
{
	var mod:String;
	var song:String;
	var chartPath:String;
	var instPath:String;
	var voicesPath:String;
	var voicesPlayerPath:String;
	var voicesOpponentPath:String;
}

/**
 * Procura músicas em <pasta da engine>/mods/<mod>/ usando a estrutura do Psych Engine:
 *   songs/<musica>/Inst.ogg, Voices.ogg, Voices-Player.ogg, Voices-Opponent.ogg
 *   data/<musica>/<musica>.json
 */
class SongLoader
{
	static final AUDIO_EXTS:Array<String> = ["ogg", "wav"];

	public static function listSongs():Array<SongEntry>
	{
		var result:Array<SongEntry> = [];
		if (!StorageUtil.ok)
			return result;

		var modsDir = StorageUtil.root + "/mods";
		if (!FileSystem.exists(modsDir))
			return result;

		for (mod in FileSystem.readDirectory(modsDir))
		{
			var modPath = modsDir + "/" + mod;
			var songsDir = modPath + "/songs";
			if (!FileSystem.isDirectory(modPath) || !FileSystem.exists(songsDir))
				continue;

			for (song in FileSystem.readDirectory(songsDir))
			{
				var songDir = songsDir + "/" + song;
				if (!FileSystem.isDirectory(songDir))
					continue;

				var inst = findAudio(songDir, ["Inst"]);
				var chart = findChart(modPath, song);
				if (inst == "" || chart == "")
					continue;

				result.push({
					mod: mod,
					song: song,
					chartPath: chart,
					instPath: inst,
					voicesPath: findAudio(songDir, ["Voices"]),
					voicesPlayerPath: findAudio(songDir, ["Voices-Player", "Voices-player", "VoicesPlayer"]),
					voicesOpponentPath: findAudio(songDir, ["Voices-Opponent", "Voices-opponent", "VoicesOpponent"])
				});
			}
		}
		return result;
	}

	static function findAudio(dir:String, names:Array<String>):String
	{
		for (name in names)
			for (ext in AUDIO_EXTS)
			{
				var p = dir + "/" + name + "." + ext;
				if (FileSystem.exists(p))
					return p;
			}
		return "";
	}

	static function findChart(modPath:String, song:String):String
	{
		var dir = modPath + "/data/" + song;
		if (!FileSystem.exists(dir) || !FileSystem.isDirectory(dir))
			return "";

		for (name in [song + ".json", song + "-normal.json"])
			if (FileSystem.exists(dir + "/" + name))
				return dir + "/" + name;

		// Qualquer outro .json que não seja de eventos.
		for (f in FileSystem.readDirectory(dir))
			if (StringTools.endsWith(f, ".json") && f.toLowerCase().indexOf("events") == -1)
				return dir + "/" + f;

		return "";
	}
}
