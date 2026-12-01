package supernova.backend;

import haxe.CallStack;
import haxe.io.Path;
import lime.system.System;
import openfl.Lib;
import openfl.events.UncaughtErrorEvent;
import supernova.mobile.StorageUtil;
import sys.FileSystem;
import sys.io.File;

/**
 * Salva logs em <pasta da engine>/logs/log-AAAA-MM-DD_HH-MM-SS.txt
 * Guarda os 10 logs mais recentes e registra crashes.
 */
class Logger
{
	static inline var MAX_LOGS:Int = 10;

	static var path:String = "";
	static var pending:Array<String> = [];
	static var crashHooked:Bool = false;

	/** Chame depois de StorageUtil.init(). Pode ser chamado mais de uma vez. */
	public static function init():Void
	{
		if (!StorageUtil.ok)
			return;

		var dir = Path.addTrailingSlash(StorageUtil.root) + "logs";
		if (path != "" && Path.directory(path) == dir)
			return;

		try
		{
			if (!FileSystem.exists(dir))
				FileSystem.createDirectory(dir);
			cleanOld(dir);

			path = dir + "/log-" + DateTools.format(Date.now(), "%Y-%m-%d_%H-%M-%S") + ".txt";
			File.saveContent(path, header());

			for (line in pending)
				append(line);
			pending = [];
		}
		catch (e:Dynamic)
		{
			path = "";
			trace('Logger: não consegui criar o log: $e');
		}

		hookCrashes();
	}

	public static function info(msg:String):Void
		write("INFO", msg);

	public static function warn(msg:String):Void
		write("AVISO", msg);

	public static function error(msg:String):Void
		write("ERRO", msg);

	/** Caminho do log atual (vazio se ainda não existe). */
	public static function currentFile():String
		return path;

	static function header():String
	{
		return '== ${Constants.ENGINE_NAME} v${Constants.VERSION} ==\n'
			+ 'Data: ${Date.now().toString()}\n'
			+ 'Aparelho: ${System.deviceVendor} ${System.deviceModel}\n'
			+ 'Sistema: ${System.platformLabel} ${System.platformVersion}\n'
			+ 'Pasta: ${StorageUtil.root}\n'
			+ '==============================\n';
	}

	static function write(level:String, msg:String):Void
	{
		var line = "[" + DateTools.format(Date.now(), "%H:%M:%S") + "] [" + level + "] " + msg;
		trace(line);

		if (path == "")
		{
			if (pending.length < 200)
				pending.push(line);
		}
		else
			append(line);
	}

	static function append(line:String):Void
	{
		try
		{
			var out = File.append(path, false);
			out.writeString(line + "\n");
			out.close();
		}
		catch (e:Dynamic) {}
	}

	static function cleanOld(dir:String):Void
	{
		try
		{
			var files = FileSystem.readDirectory(dir).filter(f -> StringTools.startsWith(f, "log-"));
			files.sort((a, b) -> a < b ? -1 : (a > b ? 1 : 0));
			while (files.length >= MAX_LOGS)
				FileSystem.deleteFile(dir + "/" + files.shift());
		}
		catch (e:Dynamic) {}
	}

	static function hookCrashes():Void
	{
		if (crashHooked)
			return;
		try
		{
			Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onCrash);
			crashHooked = true;
		}
		catch (e:Dynamic) {}
	}

	static function onCrash(e:UncaughtErrorEvent):Void
	{
		var stack = CallStack.toString(CallStack.exceptionStack(true));
		error("CRASH: " + Std.string(e.error) + "\n" + stack);
	}
}
