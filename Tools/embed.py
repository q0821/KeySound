"""Turn a locally prepared, private mono WAV into a build-only Swift source."""
from pathlib import Path
import base64,sys,wave
with wave.open(sys.argv[1]) as wav:
    assert (wav.getnchannels(),wav.getsampwidth(),wav.getframerate())==(1,2,24000)
    assert wav.getnframes() == 24 * 8400
    pcm=wav.readframes(wav.getnframes())
    assert len(pcm) == 24 * 8400 * 2
    assert all(any(pcm[i+2:i+16800]) for i in range(0,len(pcm),16800))
Path(sys.argv[2]).write_text('enum Embedded { static let data = "'+base64.b64encode(pcm).decode()+'" }\n')
