package supernova.backend;

import haxe.io.Path;
import openfl.utils.Assets;
import supernova.mobile.StorageUtil;
import sys.FileSystem;
import sys.io.File;

/** Instala um mod de teste (música gerada) em mods/ na primeira vez que o jogo abre. */
class TestMod
{
	public static final MOD_NAME:String = "SuperNova Test";

	public static function install():Void
	{
		if (!StorageUtil.ok)
			return;

		var dest = StorageUtil.root + "/mods/" + MOD_NAME;
		if (FileSystem.exists(dest + "/songs/test/Inst.ogg"))
			return;

		var prefix = "assets/testmod/";
		try
		{
			for (id in Assets.list())
			{
				if (!StringTools.startsWith(id, prefix))
					continue;

				var out = dest + "/" + id.substr(prefix.length);
				StorageUtil.mkdirs(Path.directory(out));
				File.saveBytes(out, Assets.getBytes(id));
			}
			Logger.info("Mod de teste instalado em: " + dest);
		}
		catch (e:Dynamic)
		{
			Logger.error("Falha ao instalar o mod de teste: " + e);
		}
	}
}
