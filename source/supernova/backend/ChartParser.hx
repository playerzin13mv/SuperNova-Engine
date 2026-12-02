package supernova.backend;

import haxe.Json;
import supernova.backend.SongData;

/** Converte charts de outras engines para o formato interno (SongData). */
class ChartParser
{
	/** Formato do Psych Engine (e FNF antigo). */
	public static function parsePsych(text:String, fallbackName:String):SongData
	{
		var root:Dynamic = Json.parse(text);
		var s:Dynamic = (root.song != null && !Std.isOfType(root.song, String)) ? root.song : root;

		var name:String = (s.song != null && Std.isOfType(s.song, String)) ? s.song : fallbackName;
		var data:SongData = {
			name: name,
			bpm: (s.bpm != null) ? Std.parseFloat(Std.string(s.bpm)) : 100.0,
			speed: (s.speed != null) ? Std.parseFloat(Std.string(s.speed)) : 1.5,
			needsVoices: s.needsVoices != false,
			notes: []
		};

		var sections:Array<Dynamic> = s.notes;
		if (sections == null)
			sections = [];

		var warnedBpm = false;
		for (sec in sections)
		{
			var mustHit:Bool = sec.mustHitSection == true;
			var sectionNotes:Array<Dynamic> = sec.sectionNotes;
			if (sectionNotes == null)
				continue;

			if (sec.changeBPM == true && !warnedBpm)
			{
				warnedBpm = true;
				Logger.warn("Chart tem mudança de BPM (ainda não suportado, será ignorada).");
			}

			for (n in sectionNotes)
			{
				var arr:Array<Dynamic> = n;
				if (arr == null || arr.length < 2)
					continue;

				var time = Std.parseFloat(Std.string(arr[0]));
				var d = Std.int(Std.parseFloat(Std.string(arr[1])));
				if (Math.isNaN(time) || d < 0)
					continue; // eventos e dados inválidos

				var sustain = (arr.length > 2) ? Std.parseFloat(Std.string(arr[2])) : 0.0;
				if (Math.isNaN(sustain))
					sustain = 0;

				// Colunas 4 a 7 pertencem ao outro lado.
				var gottaHit = (d > 3) ? !mustHit : mustHit;
				data.notes.push({time: time, lane: d % 4, sustain: sustain, mustHit: gottaHit});
			}
		}

		data.notes.sort((a, b) -> a.time < b.time ? -1 : (a.time > b.time ? 1 : 0));
		return data;
	}
}
