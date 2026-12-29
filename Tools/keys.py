"""Prepare recorded keyboard banks. Inputs are 48k mono s16le PCM and
definitions JSON for each switch. Run in the directory containing the inputs.
"""
import array, json, math, zlib
from pathlib import Path

out=Path(__file__).resolve().parents[1]/'Resources'
keys = ['Key'+c for c in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ']+['Digit'+c for c in '0123456789']
keys += ['Space','Enter','Backspace','Delete','Escape','Tab','ShiftLeft','ControlLeft','AltLeft','MetaLeft','CapsLock',
         'ArrowLeft','ArrowRight','ArrowDown','ArrowUp','Comma','Period','Slash','Minus','Equal','Semicolon','Quote','BracketLeft','BracketRight','Backslash','Backquote']
keys += ['F'+str(i) for i in range(1,13)]
keys += ['Home','End','PageUp','PageDown']
assert len(keys)==78

for src in ['red','brownpbt','bluepbt']:
    name=src.replace('pbt','')
    data=array.array('h',Path(src+'.pcm').read_bytes())
    defs=json.loads(Path(src+'.json').read_text())
    bank=array.array('h')
    for key in keys:
        # The brown Z recording contains an audible scrape. Use the nearby C key.
        source_key = 'KeyC' if name == 'brown' and key == 'KeyZ' else key
        halves=defs[source_key]['timing']
        for up,(a,b) in enumerate(halves):
            raw=data[round(a*48):round(b*48)]
            peak=max(map(abs,raw))
            # Keep the click before bottom-out. Skip only the quiet lead-in.
            threshold=(.23 if name!='blue' else .24)*peak
            start=max(0,next(i for i,v in enumerate(raw) if abs(v)>=threshold)-72)
            x=raw[start:start+4608]
            rms=math.sqrt(sum(v*v for v in x)/4608)
            gain=min(25500/peak,1930/max(1,rms))
            if up: gain*=.35
            # Short ramp in and smooth tail without cutting the natural release.
            n=len(x)
            bank.extend(round(v*gain*min(1,(i+1)/13,(n-i)/350)) for i,v in enumerate(x))
            bank.extend([0]*(4608-n))
    compressor = zlib.compressobj(9, wbits=-15)
    (out/(name+'.deflate')).write_bytes(compressor.compress(bank.tobytes())+compressor.flush())
