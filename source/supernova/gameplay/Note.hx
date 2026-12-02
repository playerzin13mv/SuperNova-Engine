package supernova.gameplay;

import flixel.FlxSprite;
import supernova.backend.SongData;

/** Uma nota na tela (por enquanto um quadrado colorido). */
class Note extends FlxSprite
{
	public var data:NoteData;

	public function new(data:NoteData, color:Int, size:Int)
	{
		super();
		this.data = data;
		makeGraphic(size, size, color);
	}
}
