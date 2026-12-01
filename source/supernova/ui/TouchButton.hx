package supernova.ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/** Botão simples para toque: fundo colorido + texto centralizado. */
class TouchButton extends FlxSpriteGroup
{
	public var onClick:Void->Void;

	var bg:FlxSprite;
	var label:FlxText;
	var baseColor:FlxColor;

	public function new(x:Float, y:Float, w:Int, h:Int, text:String, ?onClick:Void->Void, color:FlxColor = 0xFF3B6FE0)
	{
		super(x, y);
		this.onClick = onClick;
		baseColor = color;

		bg = new FlxSprite().makeGraphic(w, h, FlxColor.WHITE);
		bg.color = color;
		add(bg);

		label = new FlxText(0, 0, w, text, 28);
		label.alignment = CENTER;
		add(label);
		label.y = y + (h - label.height) / 2;
	}

	public function setText(text:String):Void
		label.text = text;

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (!visible)
			return;

		var over = FlxG.mouse.overlaps(bg);
		bg.color = (over && FlxG.mouse.pressed) ? baseColor.getDarkened(0.35) : baseColor;

		if (over && FlxG.mouse.justPressed && onClick != null)
			onClick();
	}
}
