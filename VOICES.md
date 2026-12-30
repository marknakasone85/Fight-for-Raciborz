# The Polish voices

Everything that's said in the game is spoken in Polish: the storyteller in the cut-scenes, the oaths, and the people of each level. With English chosen, the words on the screen are English and the voices stay Polish.
**Settings, "How loud the voices are"**: all the way to the left, and nobody talks.

**No actor said these lines: a computer made them**, with free programs, on one Mac. They carry an inaudible mark that says so (Chatterbox puts it in by itself).

- [Chatterbox Multilingual](https://github.com/resemble-ai/chatterbox) by Resemble AI makes the voices (MIT).
- [Whisper](https://github.com/openai/whisper) by OpenAI listens to each recording and writes it down, to check that it says what it should (MIT).
- The voices grow from three samples of the [Piper](https://huggingface.co/rhasspy/piper-voices) project's Polish voices: *darkman*, *gosia* and *mc_speech*, whose recordings were given to the public domain (CC0). They've been made higher or lower, so that 23 characters don't all sound the same. (*gosia* learnt to speak from an English reader of LibriVox first, by way of the Hi-Fi TTS collection, CC BY 4.0.)

Nobody's real voice is imitated. John Paul II and King Jan III Sobieski are read by made-up voices, the way an actor would. The real politicians of today who are named in the 2032 story don't speak: their words are only on the screen.

## Making them again
A line's name is its English text in the scripts, so nothing has to be marked. After changing or adding lines:

    python3 -I tools/voices.py --check      # which lines have no recording, or an old one
    python3 -I tools/voices.py --cast       # who has which voice (VOICES and WHO in that file)
    tools/voices_get.sh                     # once: the voice maker, about 5 GB, into material/voice_maker
    HF_HUB_OFFLINE=1 PYTORCH_ENABLE_MPS_FALLBACK=1 material/voice_maker/env/bin/python tools/voices_make.py --work=material/voice_maker --pack

`tools/voices_make.py` says at its top what has to be in DIR. The recordings are in `data/voices_<level>.bin`; `scripts/audio/voices.gd` plays them. `tests/voices.gd` checks them in the game.
