package supernova.mobile;

import haxe.io.Path;
import lime.system.System;
import sys.FileSystem;
#if android
import extension.androidtools.os.Environment;
import extension.androidtools.Permissions;
#end

class StorageUtil
{
	/** Pasta raiz realmente usada (depois do init). */
	public static var root(default, null):String = "";

	/** true se a pasta foi criada em um local acessível (armazenamento do aparelho). */
	public static var usingFallback(default, null):Bool = false;

	/** true se tudo foi criado sem erro. */
	public static var ok(default, null):Bool = false;

	/** Último erro, se houver. */
	public static var lastError(default, null):String = "";

	static function preferredRoot():String
	{
		#if android
		return Path.addTrailingSlash(Environment.getExternalStorageDirectory()) + Constants.FOLDER_NAME;
		#else
		return Path.addTrailingSlash(Sys.getCwd()) + Constants.FOLDER_NAME;
		#end
	}

	static function fallbackRoot():String
	{
		// Pasta do próprio app: sempre tem permissão de escrita.
		return Path.addTrailingSlash(System.applicationStorageDirectory) + Constants.FOLDER_NAME;
	}

	/** Pede permissão (Android) e cria a pasta e subpastas. */
	public static function init():Void
	{
		#if android
		try
		{
			Permissions.requestPermissions(["READ_EXTERNAL_STORAGE", "WRITE_EXTERNAL_STORAGE"]);
		}
		catch (e:Dynamic)
		{
			lastError = 'permissão: $e';
		}
		#end

		if (tryCreate(preferredRoot()))
		{
			root = preferredRoot();
			ok = true;
			return;
		}

		// O Android novo bloqueia a raiz do armazenamento: usa a pasta do app.
		if (tryCreate(fallbackRoot()))
		{
			root = fallbackRoot();
			usingFallback = true;
			ok = true;
			return;
		}

		ok = false;
	}

	static function tryCreate(base:String):Bool
	{
		try
		{
			createDir(base);
			for (sub in Constants.SUBFOLDERS)
				createDir(Path.addTrailingSlash(base) + sub);
			return FileSystem.exists(base) && FileSystem.isDirectory(base);
		}
		catch (e:Dynamic)
		{
			lastError = Std.string(e);
			return false;
		}
	}

	static function createDir(path:String):Void
	{
		if (!FileSystem.exists(path))
			FileSystem.createDirectory(path);
	}
}
