package supernova.mobile;

import haxe.io.Path;
import sys.FileSystem;
#if android
import extension.androidtools.os.Environment;
import extension.androidtools.Permissions;
#end

class StorageUtil
{
	/** Retorna o caminho da pasta raiz da engine. */
	public static function getRoot():String
	{
		#if android
		return Path.addTrailingSlash(Environment.getExternalStorageDirectory()) + Constants.FOLDER_NAME;
		#else
		return Path.addTrailingSlash(Sys.getCwd()) + Constants.FOLDER_NAME;
		#end
	}

	/** Pede permissão (Android) e cria a pasta e subpastas. */
	public static function init():Void
	{
		#if android
		Permissions.requestPermissions(["READ_EXTERNAL_STORAGE", "WRITE_EXTERNAL_STORAGE"]);
		#end

		createDir(getRoot());
		for (sub in Constants.SUBFOLDERS)
			createDir(Path.addTrailingSlash(getRoot()) + sub);
	}

	static function createDir(path:String):Void
	{
		try
		{
			if (!FileSystem.exists(path))
				FileSystem.createDirectory(path);
		}
		catch (e:Dynamic)
		{
			trace('Erro ao criar pasta $path: $e');
		}
	}
}
