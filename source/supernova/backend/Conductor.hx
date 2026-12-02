package supernova.backend;

import flixel.sound.FlxSound;

/** Controla o tempo da música: posição em ms, steps e beats. */
class Conductor
{
	public var songPosition:Float = 0;
	public var bpm(default, null):Float = 100;
	public var crochet(default, null):Float = 600; // ms por beat
	public var stepCrochet(default, null):Float = 150; // ms por step (1/4 de beat)
	public var curStep(default, null):Int = -999;
	public var curBeat(default, null):Int = -999;

	/** Chamado a cada novo beat. */
	public var onBeat:Int->Void;

	var lastSoundTime:Float = -1;

	public function new(bpm:Float)
	{
		setBpm(bpm);
	}

	public function setBpm(value:Float):Void
	{
		bpm = value;
		crochet = 60000 / value;
		stepCrochet = crochet / 4;
	}

	/** Usa a posição do áudio; entre uma leitura e outra, avança pelo tempo do frame. */
	public function updateFromSound(sound:FlxSound, elapsedMs:Float):Void
	{
		if (sound.time != lastSoundTime)
		{
			lastSoundTime = sound.time;
			songPosition = sound.time;
		}
		else
			songPosition += elapsedMs;

		recalc();
	}

	public function setPosition(ms:Float):Void
	{
		songPosition = ms;
		recalc();
	}

	function recalc():Void
	{
		var step = Math.floor(songPosition / stepCrochet);
		if (step == curStep)
			return;

		curStep = step;
		var beat = Math.floor(step / 4);
		if (beat != curBeat)
		{
			curBeat = beat;
			if (onBeat != null)
				onBeat(beat);
		}
	}
}
