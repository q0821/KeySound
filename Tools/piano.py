"""Build from Tone.js Salamander MP3 files decoded to 24 kHz mono s16le in piano/."""
import array, math, zlib
from pathlib import Path
bank = array.array('h')
for midi in range(48,85,3):
    name = ['C','Ds','Fs','A'][(midi % 12)//3] + str(midi//12-1)
    samples = array.array('h',Path('piano',name+'.pcm').read_bytes())
    peak = max(map(abs,samples))
    start = max(0,next(i for i,v in enumerate(samples) if abs(v)>peak*.055)-35)
    clip = samples[start:start+10800]
    assert len(clip)==10800
    rms = math.sqrt(sum(x*x for x in clip[:4800])/4800)
    gain = min(21000/peak,3650/rms)
    bank.extend(round(x*gain*min(1,i/26)) for i,x in enumerate(clip))
compressor = zlib.compressobj(9,wbits=-15)
path = Path(__file__).resolve().parents[1]/'Resources/piano.deflate'
path.write_bytes(compressor.compress(bank.tobytes())+compressor.flush())
