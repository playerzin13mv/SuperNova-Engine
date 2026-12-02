package supernova.states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import openfl.media.Sound;
import supernova.backend.AudioMode;
import supernova.backend.ChartParser;
import supernova.backend.Conductor;
import supernova.backend.Logger;
import supernova.backend.SongData;
import supernova.backend.SongLoader;
import supernova.gameplay.Note;
import supernova.ui.TouchButton;
import sys.io.File;

/**
 * Passo 1 do gameplay: carrega o chart, toca o Inst (e Voices, se houver)
 * e faz as notas descerem. Ainda em autoplay: o input do jogador vem no próximo passo.
 */
class PlayState extends FlxState
{
	static final LANE_COLORS:Array<Int> = [0xFFC24B99, 0xFF00FFFF, 0xFF12FA05, 0xFFF9393F];
	static inline var STRUM_Y:Float = 100;
	static inline var NOTE_SIZE:Int = 100;
	static inline var LANE_GAP:Int = 120;
	static inline var START_DELAY:Float = 1500; // ms antes da música começar

	var entry:SongEntry;
	var song:SongData;
	var conductor:Conductor;

	var inst:FlxSound;
	var voices:FlxSound;
	var voicesPlayer:FlxSound;
	var voicesOpponent:FlxSound;
	var audioMode:AudioMode = AudioMode.INST_ONLY;

	var strums:Array<FlxSprite> = [];
	var notes:FlxTypedGroup<Note>;
	var nextNote:Int = 0;
	var hits:Int = 0;

	var started:Bool = false;
	var failed:Bool = false;
	var countdown:Float = START_DELAY;
	var pxPerMs:Float = 0.9;
	var hud:FlxText;

	public function new(entry:SongEntry)
	{
		super();
		this.entry = entry;
	}

	override public function create():Void
	{
		super.create();
		FlxG.camera.bgColor = 0xFF101018;

		add(new TouchButton(FlxG.width - 230, 10, 210, 60, "Voltar", exitToSelect, 0xFF8B3A3A));

		hud = new FlxText(10, 10, FlxG.width - 260, "", 18);
		add(hud);

		try
		{
			song = ChartParser.parsePsych(File.getContent(entry.chartPath), entry.song);
		}
		catch (e:Dynamic)
		{
			fail("Erro ao ler o chart:\n" + e);
			return;
		}

		inst = loadTrack(entry.instPath);
		if (inst == null)
		{
			fail("Não consegui carregar o Inst:\n" + entry.instPath);
			return;
		}
		voices = loadTrack(entry.voicesPath);
		voicesPlayer = loadTrack(entry.voicesPlayerPath);
		voicesOpponent = loadTrack(entry.voicesOpponentPath);

		if (voicesPlayer != null && voicesOpponent != null)
			audioMode = AudioMode.INST_VOICES_SPLIT;
		else if (voices != null)
			audioMode = AudioMode.INST_VOICES;
		else
			audioMode = AudioMode.INST_ONLY;

		conductor = new Conductor(song.bpm);
		conductor.setPosition(-START_DELAY);
		pxPerMs = 0.45 * song.speed;

		createStrums();
		notes = new FlxTypedGroup<Note>();
		add(notes);

		Logger.info('PlayState: ${song.name} | BPM ${song.bpm} | speed ${song.speed} | ${song.notes.length} notas | áudio $audioMode');
	}

	function loadTrack(path:String):FlxSound
	{
		if (path == "")
			return null;
		try
		{
			return FlxG.sound.load(Sound.fromFile(path));
		}
		catch (e:Dynamic)
		{
			Logger.error('Falha ao carregar áudio $path: $e');
			return null;
		}
	}

	function createStrums():Void
	{
		for (side in 0...2)
			for (lane in 0...4)
			{
				var s = new FlxSprite(laneX(side == 1, lane), STRUM_Y).makeGraphic(NOTE_SIZE, NOTE_SIZE, LANE_COLORS[lane]);
				s.alpha = 0.35;
				strums.push(s);
				add(s);
			}
	}

	inline function laneX(mustHit:Bool, lane:Int):Float
		return (mustHit ? 700 : 100) + lane * LANE_GAP;

	function fail(msg:String):Void
	{
		failed = true;
		Logger.error(msg);
		var t = new FlxText(60, 200, FlxG.width - 120, msg, 24);
		t.color = 0xFFFF6666;
		t.alignment = CENTER;
		add(t);
	}

	function startSong():Void
	{
		started = true;
		for (t in [inst, voices, voicesPlayer, voicesOpponent])
			if (t != null)
				t.play(true);
		inst.onComplete = endSong;
		Logger.info("Música iniciada");
	}

	function endSong():Void
	{
		Logger.info('Música terminou. Notas em autoplay: $hits');
		exitToSelect();
	}

	function exitToSelect():Void
	{
		for (t in [inst, voices, voicesPlayer, voicesOpponent])
			if (t != null)
				t.stop();
		FlxG.switchState(() -> new SongSelectState());
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (failed)
			return;

		var ms = elapsed * 1000;
		if (!started)
		{
			countdown -= ms;
			conductor.setPosition(-countdown);
			if (countdown <= 0)
				startSong();
		}
		else
		{
			conductor.updateFromSound(inst, ms);
			syncVoices();
		}

		spawnNotes();
		updateNotes();

		for (s in strums)
			s.alpha = Math.max(0.35, s.alpha - elapsed * 3);

		hud.text = 'Tempo: ${Math.round(conductor.songPosition / 100) / 10}s  |  Step ${conductor.curStep}  |  Beat ${conductor.curBeat}  |  BPM ${song.bpm}\n'
			+ 'Notas: $hits/${song.notes.length} (autoplay)  |  Áudio: $audioMode';
	}

	function syncVoices():Void
	{
		for (t in [voices, voicesPlayer, voicesOpponent])
			if (t != null && Math.abs(t.time - inst.time) > 40)
				t.time = inst.time;
	}

	function spawnNotes():Void
	{
		var spawnAhead = (FlxG.height - STRUM_Y + NOTE_SIZE) / pxPerMs;
		while (nextNote < song.notes.length && song.notes[nextNote].time - conductor.songPosition < spawnAhead)
		{
			var d = song.notes[nextNote++];
			var n = new Note(d, LANE_COLORS[d.lane], NOTE_SIZE);
			n.x = laneX(d.mustHit, d.lane);
			n.y = FlxG.height + NOTE_SIZE;
			notes.add(n);
		}
	}

	function updateNotes():Void
	{
		var pos = conductor.songPosition;
		var i = notes.members.length - 1;
		while (i >= 0)
		{
			var n = notes.members[i];
			i--;
			if (n == null || !n.alive)
				continue;

			n.y = STRUM_Y + (n.data.time - pos) * pxPerMs;

			// Autoplay: acerta sozinho quando chega na linha.
			if (n.data.time <= pos)
			{
				strums[(n.data.mustHit ? 4 : 0) + n.data.lane].alpha = 1;
				hits++;
				notes.remove(n, true);
				n.destroy();
			}
		}
	}
}
