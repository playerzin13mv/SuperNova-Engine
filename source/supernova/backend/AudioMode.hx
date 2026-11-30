package supernova.backend;

/**
 * Como o jogador quer ouvir as faixas da música.
 */
enum abstract AudioMode(String) from String to String
{
	/** Só Inst. */
	var INST_ONLY = "inst_only";

	/** Inst + um único Voices. */
	var INST_VOICES = "inst_voices";

	/** Inst + VoicesPlayer + VoicesOpponent (duas vozes separadas). */
	var INST_VOICES_SPLIT = "inst_voices_split";
}
