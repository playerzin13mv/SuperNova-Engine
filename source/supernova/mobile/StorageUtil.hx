package supernova.mobile;

import haxe.io.Path;
import sys.FileSystem;
#if android
import extension.androidtools.Permissions;
import extension.androidtools.Settings;
import extension.androidtools.os.Environment;
#end

/**
 * Cuida da pasta da engine.
 *
 * Ordem de preferência no Android:
 *  1. Armazenamento principal: /storage/emulated/0/<pasta>   (precisa de "Acesso a todos os arquivos")
 *  2. Pasta de mídia do app:   /storage/emulated/0/Android/media/<pacote>/<pasta>   (sem permissão)
 */
class StorageUtil
{
	/** Pasta raiz realmente usada (depois do init). */
	public static var root(default, null):String = "";

	/** true se a pasta foi criada em algum lugar. */
	public static var ok(default, null):Bool = false;

	/** true se está no armazenamento principal (melhor caso). */
	public static var inMainStorage(default, null):Bool = false;

	/** Último erro, se houver. */
	public static var lastError(default, null):String = "";

	/** Android: o app já tem "Acesso a todos os arquivos"? */
	public static function hasAllFilesAccess():Bool
	{
		#if android
		try
		{
			return Environment.isExternalStorageManager();
		}
		catch (e:Dynamic)
		{
			lastError = 'isExternalStorageManager: $e';
			return false;
		}
		#else
		return true;
		#end
	}

	/** Android: abre a tela de configurações para conceder o acesso. */
	public static function requestAllFilesAccess():Void
	{
		#if android
		try
		{
			Permissions.requestPermissions(["READ_EXTERNAL_STORAGE", "WRITE_EXTERNAL_STORAGE"]);
		}
		catch (e:Dynamic) {}

		try
		{
			Settings.requestSetting("MANAGE_APP_ALL_FILES_ACCESS_PERMISSION");
		}
		catch (e:Dynamic)
		{
			lastError = 'requestSetting: $e';
		}
		#end
	}

	/** Cria a pasta e as subpastas no melhor lugar disponível. */
	public static function init():Void
	{
		ok = false;
		inMainStorage = false;
		root = "";

		#if android
		var storage = Path.addTrailingSlash(Environment.getExternalStorageDirectory());

		if (hasAllFilesAccess() && tryCreate(storage + Constants.FOLDER_NAME))
		{
			root = storage + Constants.FOLDER_NAME;
			inMainStorage = true;
			ok = true;
			return;
		}

		var media = storage + "Android/media/" + Constants.PACKAGE_NAME + "/" + Constants.FOLDER_NAME;
		if (tryCreate(media))
		{
			root = media;
			ok = true;
		}
		#else
		var path = Path.addTrailingSlash(Sys.getCwd()) + Constants.FOLDER_NAME;
		if (tryCreate(path))
		{
			root = path;
			inMainStorage = true;
			ok = true;
		}
		#end
	}

	static function tryCreate(base:String):Bool
	{
		try
		{
			mkdirs(base);
			for (sub in Constants.SUBFOLDERS)
				mkdirs(Path.addTrailingSlash(base) + sub);
			return FileSystem.exists(base) && FileSystem.isDirectory(base);
		}
		catch (e:Dynamic)
		{
			lastError = Std.string(e);
			return false;
		}
	}

	/** Cria a pasta e todas as pastas-pai que faltarem. */
	public static function mkdirs(path:String):Void
	{
		var current = "";
		for (part in path.split("/"))
		{
			if (part == "")
			{
				current += "/";
				continue;
			}
			current += (current == "" || current.charAt(current.length - 1) == "/" ? "" : "/") + part;
			if (!FileSystem.exists(current))
				FileSystem.createDirectory(current);
		}
	}
}
