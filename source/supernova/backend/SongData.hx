package supernova.backend;

/** Uma nota do chart, já no formato interno da engine. */
typedef NoteData =
{
	/** Tempo em milissegundos. */
	var time:Float;

	/** Coluna de 0 a 3 (esquerda, baixo, cima, direita). */
	var lane:Int;

	/** Duração do sustain em ms (0 = nota normal). */
	var sustain:Float;

	/** true = nota do jogador, false = nota do oponente. */
	var mustHit:Bool;
}

/** Dados de uma música, independente do formato de origem (Psych, V-Slice, Codename). */
typedef SongData =
{
	var name:String;
	var bpm:Float;
	var speed:Float;
	var needsVoices:Bool;
	var notes:Array<NoteData>;
}
