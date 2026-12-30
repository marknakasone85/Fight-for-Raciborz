#!/bin/zsh
# Fetches what tools/voices_make.py needs into material/voice_maker (about 5 GB, not committed): Chatterbox Multilingual and its v3 model (MIT), Whisper large v3 turbo (MIT), and the three Piper samples the
# voices grow from (CC0). Needs ffmpeg, rubberband and Python 3.12. Run it again and it goes on where it stopped; at the end it compares the big files with what their makers say they should be.
cd "$(dirname "$0")/.."; W="$PWD/material/voice_maker"; mkdir -p $W/{tts,ears,people,lines}; H=https://huggingface.co
COMMIT=ab55923c27757c90cfcc407baa57dc25a7d25217          # (Chatterbox as of December 2026: the 0.1.7 on PyPI cuts lines short)
g() { curl -sSfL --retry 5 -C - -o "$W/$2" "$H/$1" && echo "ok $2" || echo "FAILED $2" }
for f in ve.pt grapheme_mtl_merged_expanded_v1.json conds.pt Cangjie5_TC.json s3gen.pt t3_mtl23ls_v3.safetensors; do g ResembleAI/chatterbox/resolve/main/$f tts/$f; done &
for f in config.json generation_config.json merges.txt normalizer.json preprocessor_config.json special_tokens_map.json tokenizer.json tokenizer_config.json vocab.json added_tokens.json model.safetensors; do g openai/whisper-large-v3-turbo/resolve/main/$f ears/$f; done &
for q in darkman:dark mc_speech:mc gosia:gosia; do g rhasspy/piper-voices/resolve/main/pl/pl_PL/${q%:*}/medium/samples/speaker_0.mp3 people/${q#*:}.mp3; done &
[[ -d $W/env/lib/python3.12/site-packages/chatterbox ]] || { python3 -m venv $W/env && GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.version GIT_CONFIG_VALUE_0=HTTP/1.1 $W/env/bin/pip install -q --retries 10 --disable-pip-version-check "setuptools<81" soundfile "chatterbox-tts @ https://github.com/resemble-ai/chatterbox/archive/$COMMIT.zip"; echo "installed: $?" }
wait
for q in ResembleAI/chatterbox:tts openai/whisper-large-v3-turbo:ears; do
  curl -s "$H/api/models/${q%:*}/tree/main" | python3 -I -c "
import sys, json, subprocess, os
for f in json.load(sys.stdin):
    p = '$W/${q#*:}/' + f['path']
    if os.path.exists(p) and 'lfs' in f:
        print('same as theirs' if subprocess.run(["shasum", "-a", "256", p], capture_output=True, text=True).stdout[:64] == f['lfs']['oid'] else 'DIFFERENT', f['path'])"
done
