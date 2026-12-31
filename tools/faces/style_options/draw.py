"""Run with uv run --with pillow draw.py. Requires rsvg-convert."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import subprocess,io
out=Path(__file__).resolve().parent
def vector(g,m,pen):
    ink='#234692' if pen else '#28203b'
    paper='#fffaf0'
    skin=paper if pen else ('#f4a565' if g else '#ba6542')
    hair=ink if pen else ('#302444' if g else '#272239')
    gold='#d84733' if pen else '#ffcc42'
    s=[]
    def path(d,c='none',w=0,line=ink):
        s.append(f'<path d="{d}" fill="{c}" stroke="{line}" stroke-width="{w}"/>')
    def oval(x,y,a,b,c,w=0,line=ink):
        s.append(f'<ellipse cx="{x}" cy="{y}" rx="{a}" ry="{b}" fill="{c}" stroke="{line}" stroke-width="{w}"/>')
    def both(fn):
        for k in [1,-1]:
            s.append(f'<g transform="translate({256-256*k} 0) scale({k} 1)">')
            fn()
            s.append('</g>')
    def bun():
        if pen:
            oval(103,122,77,77,paper,11)
            for i in range(7):
                path(f'M{35+i*8} 157 Q{24+i*12} {18+i*6} 158 {78+i*11}',w=6)
        else:
            path('M22 141 L36 74 104 39 163 73 181 135 109 209 47 191Z',hair)
            path('M36 74 L104 39 72 92 22 141Z','#51416a')
        path('M66 169 L128 80',w=23,line=gold)
    if g:
        both(bun)
        oval(256,234,190,193,hair)
    def ears():
        oval(79,295,48,53,skin,10 if pen else 0)
        path('M55 293 Q70 272 86 307',w=8,line=ink if pen else '#923e35')
        if g: oval(74,343,15,15,gold)
    both(ears)
    if pen:
        path('M87 259 Q70 70 256 78 Q453 69 428 275 Q450 441 257 461 Q65 444 87 259Z' if g else 'M88 198 Q85 85 277 94 Q428 102 421 256 L403 375 Q392 483 235 462 Q105 454 104 375Z',skin,12)
        path('M98 355 Q129 459 265 468 M331 451 Q394 435 407 378',w=4)
    else:
        path('M83 192 L172 90 363 113 430 217 413 361 345 437 248 469 142 430 87 354Z' if g else 'M86 178 L384 118 431 208 408 398 347 458 173 466 102 412Z',skin)
        path('M87 354 L142 430 248 469 345 437 413 361 329 419 237 439 150 404Z' if g else 'M102 412 L173 466 347 458 408 398 328 430 186 438Z','#da7247' if g else '#914432')
    if g:
        path('M75 261 Q43 49 253 43 Q451 37 437 262 Q410 176 265 120 Q218 190 75 261Z' if pen else 'M74 270 L64 169 134 76 244 28 358 57 448 156 434 268 374 195 267 130 217 192 230 147 141 225 156 181Z',hair)
        if pen:
            for i in range(7):
                path(f'M{90+i*7} {220-i*14} Q{185+i*4} {173-i*13} 249 {95-i*6} M{282+i*8} 85 Q398 {125+i*9} 422 {215+i*5}',w=4,line=paper)
        else:path('M64 169 L134 76 244 28 158 110Z M244 28 L358 57 408 115 321 72Z','#52436d')
        for j in [0,24]:path(f'M338 {113+j} l43 25',w=13,line=gold)
        oval(256,201,10,10,'#bb322b')
    else:
        for x,y,r in [(108,168,63),(155,112,70),(235,96,77),(315,107,69),(381,139,64),(412,192,44),(195,155,59),(298,154,43)]:
            oval(x,y,r,r,hair)
            if pen:
                path(f'M{x-r} {y} c-26 -69 88 -107 {r+31} -12',w=6)
                path(f'M{x-30} {y} q23 -47 54 -21 q21 27 -11 30',w=5,line=paper)
            else:path(f'M{x-42} {y-12} q18 -43 65 -25 l-26 16Z','#51405b')
    def eyes():
        if not g:
            oval(173,279,69,65,'none',12,ink if pen else '#064854')
        if m==1:path('M137 290 Q171 231 205 290',w=17)
        elif m==2:path('M143 264 L201 286 145 304',w=16)
        else:
            oval(177,278,15 if pen else 21,29,ink)
            oval(182,267,5,7,paper)
        if g: path(['M143 226 Q166 213 197 220','M139 225 Q165 198 197 214','M143 215 L203 240'][m],w=13)
        if pen:
            path('M103 329 l-10 19 m26 -18 l-10 20 m28 -18 l-9 16',w=6,line=gold)
        else:oval(132,350 if not g else 329,27,12,'#eb7755' if not g else '#e76648')
    both(eyes)
    if not g:path('M242 278 Q256 269 270 278',w=12,line=ink if pen else '#064854')
    path('M256 293 l-12 30 23 3', 'none' if pen else ('#d66d42' if g else '#8a392b'),7 if pen else 0)
    if m==0:path('M220 369 Q255 380 294 366',w=13)
    elif m==1:
        path('M183 353 Q256 367 329 353 Q316 426 252 425 Q198 420 183 353Z',ink,6)
        path('M207 362 Q256 370 305 362 L296 378 Q248 387 215 376Z',paper)
        path('M226 411 Q252 387 285 411 Q256 427 226 411','#ff7866')
    else:
        path('M202 394 Q256 328 310 394',w=17)
        path('M353 319 Q313 370 353 374 Q389 369 353 319Z',paper if pen else '#83e8ff',6 if pen else 0)
    svg='<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" stroke-linecap="round" stroke-linejoin="round">'+''.join(s)+'</svg>'
    return Image.open(io.BytesIO(subprocess.check_output(['rsvg-convert'],input=svg.encode()))).convert('RGBA')
def pixel(g,m):
    im=Image.new('RGBA',(32,32))
    d=ImageDraw.Draw(im)
    k='#201940';h='#493777';a='#ffbe28';t='#008982'
    skin,shade=('#ffb76d','#e57646') if g else ('#c9714d','#954035')
    def box(x,y,r,b,c):d.rectangle((x,y,r,b),c)
    def pair(x,y,r,b,c):
        box(x,y,r,b,c);box(31-r,y,31-x,b,c)
    if g:
        pair(1,5,8,11,k);pair(2,3,7,12,k);pair(3,4,5,5,h);pair(5,7,8,11,a)
    for y,l in enumerate([11,8,6,5,4,4,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,4,4,5,6,8,11],3):
        box(l,y,31-l,y,k)
    if g:
        pair(6,8,9,9,h);box(9,6,15,7,h);box(21,9,24,10,a)
    else:
        for x,y in [(4,7),(7,4),(12,2),(18,3),(22,6)]:
            box(x,y,x+5,y+6,k);box(x+1,y+1,x+3,y+2,h)
    pair(1,17,5,21,k);pair(2,18,5,20,shade)
    if g:pair(2,21,3,22,a)
    for y,l in enumerate(([14,12,10,8,6] if g else [14,11,8,8,5])+[5]*8+([6,7,9,11] if g else [5,6,7,9]),11):
        box(l,y,31-l,y,shade);box(l,y,30-l,y,skin)
    if g:box(15,13,16,14,'#bc302b')
    else:
        box(10,12,14,13,k);box(22,13,24,13,k)
        pair(5,15,14,21,'#103651');pair(6,16,13,20,skin);box(15,17,16,17,'#103651')
    if m==0:pair(9,17,11,19,k);pair(9,17,9,17,'white');box(13,23,18,23,k)
    elif m==1:
        pair(8,18,12,19,k);pair(9,17,11,18,k);pair(10,19,10,19,skin)
        box(11,22,20,23,k);box(12,23,19,24,k);box(13,24,18,25,k);box(12,22,19,22,'white');box(14,25,17,25,'#ff6865')
    else:
        pair(8,17,10,17,k);pair(10,18,12,18,k);pair(8,19,10,19,k)
        box(13,22,18,23,k);pair(11,23,13,24,k);pair(8,20,9,24,'#60dcff')
    if g:pair(6,20,8,20,'#f07554')
    return im.resize((512,512),Image.Resampling.NEAREST)
sheet=Image.new('RGB',(1320,1100),'#f5f0e3')
d=ImageDraw.Draw(sheet);blue='#212f62';red='#ae3729'
def label(x,y,string,size,c=blue,anchor='lm'):
    d.text((x,y),string,font=ImageFont.truetype('/usr/share/fonts/Adwaita/AdwaitaSans-Regular.ttf',size),fill=c,anchor=anchor)
label(32,43,'PEN FIGHTERS',32);label(1285,43,'CLASSMATE STUDIES    /    01',17,red,'rm')
for j in range(6):
    x=301+j*174+(j//3)*28
    label(x,93,['NORMAL','HAPPY','UPSET'][j%3],16,blue,'mm')
for i,title in enumerate(['Cut paper','Blue ink','Pixel club']):
    y=122+i*319
    d.line((30,y,1290,y),'#aab7cb',2)
    label(32,y+66,'ABC'[i],68,red);label(32,y+128,title,28)
    label(32,y+264,'60 px',18)
    for j in range(6):
        g=j<3;m=j%3;x=301+j*174+(j//3)*28
        im=pixel(g,m) if i==2 else vector(g,m,i==1)
        im.save(out/('ABC'[i]+'_'+('girl' if g else 'boy')+'_'+['normal','happy','upset'][m]+'.png'))
        for size,cy in [(164,y+114),(60,y+264)]:
            v=im.resize((size,size),Image.Resampling.LANCZOS)
            sheet.paste(v,(x-size//2,cy-size//2),v)
sheet.save(out/'style_options.png')
