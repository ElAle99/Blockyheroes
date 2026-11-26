"""Local, original PNG atlases for Visual Polish. No downloads or paid services."""
import math,sys,wave,struct
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from generate_art import save,path,ell,rect,star,ROOT

def main():
    defs='''<defs><radialGradient id="coin"><stop stop-color="#fff4a0"/><stop offset=".62" stop-color="#ffd452"/><stop offset="1" stop-color="#ef9e20"/></radialGradient><linearGradient id="rim" x2=".4" y2="1"><stop stop-color="#fff5a7"/><stop offset=".5" stop-color="#ffce3e"/><stop offset="1" stop-color="#b8681e"/></linearGradient><linearGradient id="ice" x2=".5" y2="1"><stop stop-color="#f0ffff"/><stop offset=".45" stop-color="#67e6ff"/><stop offset="1" stop-color="#167ccf"/></linearGradient></defs>'''
    sheet=defs
    for i in range(12):
        width=max(.17,abs(math.cos(i*math.tau/12)))
        coin=ell(0,0,39,41,'url(#rim)','#122d48',5)+ell(0,0,34,36,'url(#coin)','#fff4bc',3)+ell(0,0,27,29,'none','#d69427',2)
        coin+=path('M-13 -8 L-16 -22 L-4 -17 L0 -26 L8 -17 L19 -23 L15 -8Z','#fff7bc','#b87b25',2)
        coin+='<text x="1" y="22" text-anchor="middle" font-family="Arial" font-weight="bold" font-size="33" fill="#bb741f" stroke="#ffed87" stroke-width="1">B</text>'
        coin+=path('M-27 -13 Q-21 -30 -10 -31','none','#fffdf2',4)
        sheet+=f'<g transform="translate({i*96+48},48) scale({width},1)">{coin}</g>'
    save('ui/polish_coin',1152,96,sheet)
    crystal=defs+path('M48 6 L79 28 L88 51 L48 91 L8 51 L17 28Z','url(#ice)','#122e4e',6)
    crystal+=path('M48 9 L48 86 M17 29 L79 29 L48 86 L17 29 M8 51 L88 51 M48 10 L18 29','#c9ffff','#50bfe1',2)
    crystal+=path('M24 32 L35 21 M19 47 L30 37','none','#ffffff',5)+star(76,15,10)
    save('ui/polish_crystal',96,96,crystal)
    principal=defs+ell(48,48,45,45,'#fff6b6').replace('/>',' opacity=".12"/>')+star(48,48,40)
    principal+=path('M48 13 L56 34 L79 38 L61 53 L65 77','none','#fff8bf',3)+path('M29 47 L39 37','none','#fffefa',4)
    save('ui/polish_star',96,96,principal)
    warning=path('M48 8 L91 83 Q93 90 83 90 L13 90 Q3 90 7 82Z','#ffd25e','#132e49',6)+rect(43,33,10,29,'#263b54',4,'none')+ell(48,75,6,6,'#263b54')
    save('ui/polish_warning',96,96,warning)
    # Purpose-built empty slot: Q tile and a pearl outline, clearly not a collectible.
    empty=rect(7,7,82,82,'#183a54',18,'#6d9bb1',3)+path('M32 48 L64 48 M48 32 L48 64','none','#8bb5c9',5)
    save('ui/polish_empty',96,96,empty)
    for name,freq in [('coin',1260),('crystal',940)]:
        rate=22050;duration=.18
        frames=[]
        for i in range(int(duration*rate)):
            t=i/rate;env=(1-t/duration)**2
            value=(math.sin(t*math.tau*freq)+.25*math.sin(t*math.tau*freq*1.5))*env
            frames.append(struct.pack('<h',int(value*4500)))
        with wave.open(str(ROOT/'assets/audio'/f'{name}.wav'),'wb') as w:w.setparams((1,2,rate,0,'NONE','not compressed'));w.writeframes(b''.join(frames))

if __name__=='__main__':main()
