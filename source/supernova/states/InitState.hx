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
		add(title);

		var ver = new FlxText(0, title.y + 70, FlxG.width, "v" + Constants.VERSION, 24);
		ver.alignment = CENTER;
		add(ver);
	}
}
