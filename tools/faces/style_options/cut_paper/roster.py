"""uv run --with pillow roster.py (requires rsvg-convert)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import io,subprocess
root=Path(__file__).resolve().parent
names=[f'Player {i:02}' for i in range(1,13)]+['Lunchbox Lata','Sleepy Siddhu','Monitor Meena','Doodle Divya','Backbench Babu','Captain Karthik','Quiz Queen Zoya','Silent Sam','Fast Faiz','Head Girl Hema','Champion Chitra']
moods=['normal','happy','upset']
tones=[('#ffbd81','#df784c'),('#e78b55','#b74b33'),('#c8754f','#913e31'),('#a9563d','#75302c'),('#f7a468','#c45e37')]
# Hair silhouette, skin, jaw, accent, glasses, eye style
specs=[
('buns',4,0,'ffcc42',0,0),('curls',2,1,'064854',1,0),
('bob',2,2,'ff7062',0,1),('quiff',0,3,'007f74',0,2),
('patka',1,1,'2858bd',0,3),('braids',3,0,'ffbb26',2,0),
('crop',3,2,'f3ad40',0,1),('scarf',0,3,'008878',1,3),
('puff',1,2,'ec4955',0,2),('part',4,0,'593270',2,1),
('tails',0,1,'13baa6',0,3),('spikes',2,3,'ffa52c',0,0),
('plaits',4,2,'e53246',0,2),('mess',2,1,'f3b32b',0,4),
('knot',1,3,'8c2045',2,1),('wave',0,0,'fb6252',0,3),
('tuft',3,1,'ffa527',0,2),('band',1,0,'c92f33',0,1),
('wrap',2,2,'7442ae',1,0),('bowl',0,3,'163e67',2,0),
('sweep',4,1,'00a58b',0,3),('long',3,0,'f99b2f',0,1),
('pony',1,3,'ffce38',0,2)]
def portrait(i,m):
    if i<2:return Image.open(root.parent/f'A_{["girl","boy"][i]}_{moods[m]}.png').convert('RGBA')
    style,t,j,a,frames,e=specs[i]
    a='#'+a
    skin,shade=tones[t]
    ink='#241c37'
    hair,shine=[('#302440','#564066'),('#24203a','#474363'),('#432336','#733d46')][i%3]
    white='#fff9e9'
    s=[]
    def p(d,c=hair,w=0):
        s.append(f'<path d="{d}" fill="{c if not w else "none"}" stroke="{c}" stroke-width="{w}"/>')
    def o(x,y,r,b,c,w=0):
        s.append(f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{b}" fill="{c if not w else "none"}" stroke="{c}" stroke-width="{w}"/>')
    def mirror(fn):
        fn()
        s.append('<g transform="translate(512 0) scale(-1 1)">')
        fn()
        s.append('</g>')
    def star(x,y,c):
        p(f'M{x} {y-32} l10 21 24 3 -18 17 5 24 -21 -12 -21 12 5 -24 -18 -17 24 -3Z',c)
    if style in ('bob','long','wave','pony','knot','braids','plaits','tails'):
        p({'bob':'M56 220L91 117 399 102 450 197 474 388 382 414 100 416 31 377Z','long':'M70 167L225 56 433 155 466 458 333 439 170 440 42 455Z','wave':'M56 203L128 88 401 100 456 274 490 364 442 350 464 412 353 433 101 431 21 382 58 337 24 342Z'}.get(style,'M61 224L141 86 380 92 452 208 440 339 335 420 138 417 72 331Z'))
    if style in ('braids','plaits'):
        def braid():
            for x,y in [(82,321),(68,365),(62,406)]:
                p(f'M{x} {y-35} l39 31 -19 41 -41 1 -16 -46Z')
                p(f'M{x-30} {y-8} l42 25 -17 9Z',shine)
            p('M51 428L36 482 87 465 72 424Z')
            p('M22 408L65 425 101 404 96 447 62 438 24 455Z',a)
        mirror(braid)
    if style=='tails':
        mirror(lambda:p('M109 163L49 134 13 196 28 334 64 290 56 323 110 282Z'))
        mirror(lambda:o(89,162,27,32,a))
    if style=='pony':
        p('M300 103L386 25 464 58 496 158 466 264 444 186 411 147Z')
        p('M373 50L428 65 479 148 458 74Z',shine)
        p('M342 60L389 104',a,30)
    if style=='knot':
        p('M178 93L174 49 222 14 299 18 338 57 324 105Z')
        p('M181 75L328 79',a,22)
    if style=='puff':
        for x,y,r in [(103,175,72),(138,117,77),(213,97,81),(297,95,79),(367,127,75),(416,197,64),(85,247,61),(434,267,59),(109,353,69),(396,345,74)]:o(x,y,r,r,hair)
    scarf=style in ('scarf','wrap')
    if scarf:
        p('M36 285L62 130 142 54 245 25 361 47 447 129 480 310 442 430 336 488 184 485 71 431Z',a)
        p('M42 266L115 403 301 481 178 486 70 427Z M476 303L408 397 298 478 438 424Z','#144d60' if style=='scarf' else '#48276f')
    else:
        def ear():
            o(80,294,48,51,skin)
            p('M55 293Q66 272 87 305',shade,9)
            if style in ('bob','braids','tails','long','pony','plaits','wave','knot','puff'):
                p('M71 325l17 17 -17 21 -17 -21Z',a)
        mirror(ear)
    jaw=['93 354 154 425 253 469 355 426 419 354','94 386 144 451 340 462 413 396','78 334 112 406 191 453 310 455 394 414 434 337','107 366 162 438 240 474 314 465 397 392'][j]
    p("M77 230L"+jaw+" 435 230 355 89 150 92Z",skin)
    p('M'+jaw+' '+['340 406 247 439 165 407','332 433 151 427','380 393 299 427 193 429 128 390','300 441 239 445 174 414'][j]+'Z',shade)
    if scarf:
        p('M65 286L90 152 189 75 319 68 421 153 447 281 379 200 254 134 145 190Z',white if style=='wrap' else '#104756')
        p('M63 245L83 125 217 51 348 69 435 145 457 252 358 162 258 112 161 151Z',a)
        p('M78 174L164 71 280 44 184 94Z','#b082df' if style=='wrap' else '#37baaa')
        star(431,388,'#ffce4b')
    elif style=='patka':
        o(255,75,74,61,a)
        p('M203 59L239 28 280 31 238 47Z','#7aabff')
        p('M65 270L61 166 106 103 234 67 369 87 437 146 447 265 371 201 256 162 136 202Z',a)
        p('M65 211L202 130 362 92 269 146Z','#6595ed')
        p('M102 122L302 143 413 196 298 121Z','#183f93')
    else:
        fringe={
        'bob':'438 326 395 278 384 188 290 192 274 154 266 193 140 188 122 274 74 325',
        'quiff':'426 259 370 153 306 173 128 196 196 145 109 172 86 249',
        'braids':'423 264 335 211 252 113 187 195 81 258',
        'crop':'420 241 383 159 131 155 85 249',
        'puff':'426 244 352 165 170 158 78 243',
        'part':'424 266 370 157 321 123 246 179 117 210 149 167 86 258',
        'tails':'431 263 365 192 320 198 270 151 282 201 135 189 80 261',
        'spikes':'429 261 365 151 315 189 281 145 196 195 204 147 126 194 82 250',
        'plaits':'431 252 345 193 267 136 197 194 77 246',
        'mess':'431 261 363 168 333 208 298 164 197 213 215 160 155 212 119 182 76 268',
        'knot':'429 252 318 182 279 124 183 188 79 254',
        'wave':'421 286 368 158 283 174 309 135 191 211 105 202 80 267',
        'tuft':'430 257 390 169 135 167 80 256',
        'band':'427 248 364 168 136 170 78 255',
        'bowl':'432 275 391 198 130 198 79 277',
        'sweep':'436 253 368 146 229 196 260 152 118 191 78 255',
        'long':'431 288 384 237 246 111 184 208 193 157 81 286',
        'pony':'430 267 360 152 315 121 225 192 237 155 80 256'}[style]
        top={'spikes':'58 128 109 136 94 55 187 88 230 14 278 72 374 28 365 98 442 81','quiff':'89 133 51 73 161 82 318 17 404 53 385 91 442 135','mess':'98 126 33 94 182 81 148 29 269 64 349 22 337 77 444 64 410 132','tuft':'88 131 153 93 244 87 200 21 291 57 365 28 325 91 414 127','sweep':'90 127 22 95 142 76 75 40 305 44 385 81 433 136','crop':'78 143 125 86 366 87 426 144','bowl':'79 139 144 68 244 39 369 64 429 135'}.get(style,'84 134 157 65 260 39 363 67 428 135')
        p('M66 234L'+top+' 447 224 '+fringe+'Z')
        p({'crop':'M101 140L134 102 242 104 144 119Z','tuft':'M234 42L289 71 273 96Z','spikes':'M122 78L185 108 159 121Z M234 44L264 87 219 103Z','sweep':'M109 100L331 70 259 100Z','quiff':'M98 100L320 36 247 81Z','mess':'M84 107L245 82 152 116Z'}.get(style,'M92 159L162 80 248 54 166 103Z'),shine)
        if style=='puff':
            p('M83 226Q249 28 430 225',a,31)
            p('M208 126L139 62 132 137 205 149 263 98 245 59Z',a)
        if style=='band':
            p('M66 139L244 107 443 133 445 197 245 163 69 202Z',a)
            p('M75 169L243 135 436 161',white,10)
        if style=='bob':p('M122 125L173 105M128 150L179 130',a,16)
        if style=='wave':
            star(359,126,a);star(409,163,'#ffbe32')
        if style in ('long','plaits','knot'):o(254,199,11,12,'#ae2631')
        if style=='long':mirror(lambda:p('M102 152L141 119',a,15))
        if style=='pony':p('M103 166L130 104 154 143 179 81 202 123Z',a)
    def eye():
        if frames==1:o(173,277,68,63,a if not scarf else ink,13)
        if frames==2:p('M105 228L239 228 235 321 115 321Z',a if t!=3 else ink,14)
        if not frames:
            p(['M142 224Q172 208 201 221','M140 223Q166 193 200 215','M138 211L203 239'][m],ink,[12,16,19,10,13][e])
        if m==1:p('M139 290Q171 232 204 290',ink,17)
        elif m==2:p('M143 260L201 282 143 302',ink,16)
        elif e==4:
            p('M138 277Q169 313 201 277Z',ink)
            p('M137 277L202 277',ink,11)
        else:
            x=[175,168,181,174][e]
            o(x,276,[20,17,25,21][e],[28,24,25,32][e],ink)
            o(x+6,266,6,7,white)
            if e==3:p('M155 262L142 252',ink,9)
        y=344 if frames else 328
        if style in ('quiff','plaits','wave','tuft','spikes'):
            for x,dy in [(121,1),(141,11),(158,-4)]:o(x,y+dy,6,6,shade)
        else:o(137,y,25,11,'#f18661' if t in (2,3) else '#e76548')
    mirror(eye)
    if frames:p('M241 273Q256 265 271 273',ink if scarf or t==3 else a,14)
    p(['M252 289L239 326 270 321Z','M256 303L235 323 256 333 278 320Z','M253 291L246 320 272 329Z'][i%3],shade)
    if m==0:
        p(('M225 372L288 372' if i in (13,14,19) else 'M218 368Q253 383 294 363'),ink,14)
    elif m==1:
        p('M182 350Q257 363 330 350Q315 422 255 423Q197 418 182 350Z',ink)
        p('M202 358Q255 366 309 358L300 376Q250 385 212 374Z',white)
        p('M224 410Q253 384 285 410Q255 427 224 410','#ff7866')
    else:
        p('M202 391Q256 323 310 391',ink,17)
        p('M353 319Q313 370 353 374Q389 369 353 319Z','#83e8ff')
    svg='<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" stroke-linecap="round" stroke-linejoin="round">'+''.join(s)+'</svg>'
    return Image.open(io.BytesIO(subprocess.check_output(['rsvg-convert'],input=svg.encode()))).convert('RGBA')

def build():
    images=[]
    for i,name in enumerate(names):
        folder=root/('players' if i<12 else 'rivals')
        folder.mkdir(exist_ok=True)
        stem=('' if i<12 else f'{i-11:02}_')+name.lower().replace(' ','_')
        row=[]
        for m,mood in enumerate(moods):
            im=portrait(i,m)
            assert im.size==(512,512) and all(0<n<512 for n in im.getbbox())
            im.save(folder/f'{stem}_{mood}.png')
            row.append(im)
        images.append(row)
    for size in (60,168):
        scale=size/60
        sheet=Image.new('RGB',(int(896*scale),int(1030*scale)),'#f5f0e3')
        d=ImageDraw.Draw(sheet)
        def label(x,y,word,pt,col='#212f62',anchor='lm'):
            font=ImageFont.truetype('/usr/share/fonts/Adwaita/AdwaitaSans-Regular.ttf',round(pt*scale))
            d.text((x*scale,y*scale),word,font=font,fill=col,anchor=anchor)
        for side,title in enumerate(['PLAYERS','RIVALS']):
            x=22+side*446
            label(x,36,title,23,'#ae3729')
            for m,mood in enumerate(moods):label(x+197+m*82,38,mood.title(),15,anchor='mm')
            for r in range(12-side):
                i=12*side+r
                y=101+r*79
                d.line((x*scale,(y-39)*scale,(x+402)*scale,(y-39)*scale),'#c3cad5',max(1,int(scale)))
                label(x,y,names[i],16)
                for m,im in enumerate(images[i]):
                    face=im.resize((size,size),Image.Resampling.LANCZOS)
                    sheet.paste(face,(round((x+167+m*82)*scale),round((y-30)*scale)),face)
        label(468,965,'PEN FIGHTERS   /   CUT PAPER',17)
        label(468,993,f'23 classmates    •    {size} px',14)
        sheet.save(root/f'roster_{size}.png')
if __name__=='__main__':build()
