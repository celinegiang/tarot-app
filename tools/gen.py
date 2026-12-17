import math, os, sys
INK='#4a2f33'; ROSE='#dc9aa8'; PINK='#f4d8dc'; CARDP='#ecc9cf'; CREAM='#f8eddd'; GOLD='#efd9a2'; LEAF='#e3bfc5'
def st(w=.8): return f'stroke="{INK}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"'
def f(n): return f'{n:.1f}'
def spark(x,y,r=4,fill=CREAM):
    return f'<path d="M{f(x)} {f(y-r)}L{f(x+r*.24)} {f(y-r*.24)}L{f(x+r)} {f(y)}L{f(x+r*.24)} {f(y+r*.24)}L{f(x)} {f(y+r)}L{f(x-r*.24)} {f(y+r*.24)}L{f(x-r)} {f(y)}L{f(x-r*.24)} {f(y-r*.24)}Z" fill="{fill}" {st(.6)}/>'
def cross(x,y,r=2.6): return f'<path d="M{f(x)} {f(y-r)}V{f(y+r)}M{f(x-r*.8)} {f(y)}H{f(x+r*.8)}" {st(.8)}/>'
def dot(x,y,r=1): return f'<circle cx="{f(x)}" cy="{f(y)}" r="{r}" fill="{INK}"/>'
def line(x1,y1,x2,y2,w=.9,extra=''): return f'<path d="M{f(x1)} {f(y1)}L{f(x2)} {f(y2)}" {st(w)} {extra}/>'
def circ(x,y,r,fill='none',w=.9,extra=''): return f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}" fill="{fill}" {st(w)} {extra}/>'
def rect(x,y,w,h,fill=CREAM,sw=.9,rx=0): return f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" rx="{rx}" fill="{fill}" {st(sw)}/>'
def path(d,fill='none',w=.9,extra=''): return f'<path d="{d}" fill="{fill}" {st(w)} {extra}/>'
def leaf(x,y,a,l,fill=LEAF):
    return f'<g transform="translate({f(x)},{f(y)}) rotate({a})"><path d="M0 0C{f(l*.3)} {f(-l*.3)} {f(l*.7)} {f(-l*.3)} {f(l)} 0C{f(l*.7)} {f(l*.3)} {f(l*.3)} {f(l*.3)} 0 0Z" fill="{fill}" {st(.5)}/><path d="M0 0L{f(l*.92)} 0" {st(.3)}/></g>'
def starpts(cx,cy,L,M,i,n=16):
    p=[]
    for k in range(n):
        a=math.radians(k*360/n-90); r=i if k%2 else (L if k%4==0 else M)
        p.append(f'{cx+r*math.cos(a):.1f},{cy+r*math.sin(a):.1f}')
    return ' '.join(p)
def star(cx,cy,L,M,i,fill=CREAM,w=1): return f'<polygon points="{starpts(cx,cy,L,M,i)}" fill="{fill}" {st(w)}/>'
def facets(cx,cy,L,M,ir):
    s=''
    for i in range(8):
        a=math.radians(i*45-90); l=M if i%2 else L
        t=(cx+l*math.cos(a),cy+l*math.sin(a))
        v1=(cx+ir*math.cos(a-.3927),cy+ir*math.sin(a-.3927)); v2=(cx+ir*math.cos(a+.3927),cy+ir*math.sin(a+.3927))
        s+=f'<polygon points="{t[0]:.1f},{t[1]:.1f} {v1[0]:.1f},{v1[1]:.1f} {cx},{cy}" fill="{CREAM}" {st(.7)}/>'
        s+=f'<polygon points="{t[0]:.1f},{t[1]:.1f} {v2[0]:.1f},{v2[1]:.1f} {cx},{cy}" fill="{LEAF}" {st(.7)}/>'
    return s
def crescent(cx,cy,R,r,dx,dy,fill=CREAM,w=1.1):
    # outer circle (cx,cy,R) minus inner circle (cx+dx,cy+dy,r)
    x2,y2=cx+dx,cy+dy; d=math.hypot(dx,dy)
    a=(R*R-r*r+d*d)/(2*d); h=math.sqrt(R*R-a*a)
    ux,uy=dx/d,dy/d
    px,py=cx+a*ux,cy+a*uy
    P1=(px+h*uy,py-h*ux); P2=(px-h*uy,py+h*ux)
    return f'<path d="M{P1[0]:.2f} {P1[1]:.2f}A{R} {R} 0 1 0 {P2[0]:.2f} {P2[1]:.2f}A{r} {r} 0 0 1 {P1[0]:.2f} {P1[1]:.2f}Z" fill="{fill}" {st(w)}/>'
BG=[[(18,30,'s'),(82,28,'c'),(14,66,'d'),(86,62,'d'),(18,106,'c'),(84,108,'s'),(60,22,'d'),(36,24,'c')],
    [(20,28,'c'),(80,30,'s'),(14,60,'d'),(86,70,'c'),(20,108,'s'),(82,110,'d'),(40,22,'d'),(66,24,'c')],
    [(18,26,'s'),(82,26,'c'),(14,72,'c'),(86,56,'d'),(22,110,'d'),(80,108,'s'),(50,22,'d'),(34,114,'c')]]
def bg(n):
    o=''
    for x,y,t in BG[n%3]: o+= spark(x,y,3) if t=='s' else cross(x,y) if t=='c' else dot(x,y)
    return o
def pent(cx,cy,r,rot=-90):
    pts=[(cx+r*math.cos(math.radians(rot+k*72)),cy+r*math.sin(math.radians(rot+k*72))) for k in range(5)]
    o=[0,2,4,1,3]; return 'M'+'L'.join(f'{pts[i][0]:.1f} {pts[i][1]:.1f}' for i in o)+'Z'
def lemn(cx,cy,w=20,h=9): return f'M{cx} {cy}C{cx-w*.4} {cy-h*1.6} {cx-w} {cy-h} {cx-w} {cy}C{cx-w} {cy+h} {cx-w*.4} {cy+h*1.6} {cx} {cy}C{cx+w*.4} {cy-h*1.6} {cx+w} {cy-h} {cx+w} {cy}C{cx+w} {cy+h} {cx+w*.4} {cy+h*1.6} {cx} {cy}Z'
def key(x,y,ang):
    return f'<g transform="translate({x},{y}) rotate({ang}) scale(1.25)">{line(0,0,0,26,1.1)}{circ(0,-4,4,CREAM,1)}<path d="M0 26H5M0 21H4M0 16H5" {st(1)}/></g>'
def chalice(x,y):
    return f'<g transform="translate({x},{y})">{path("M-9 0H9C9 12 4 15 0 15C-4 15 -9 12 -9 0Z",CREAM,1)}{line(0,15,0,30,1.1)}{path("M-7 30H7",CREAM,1.2)}</g>'
CLOUD=f'<path d="M0 0H36a6 6 0 0 1 1 11a6 6 0 0 1-7 8a7 7 0 0 1-10 5a6 6 0 0 1-9 3a6 6 0 0 1-8 0a6 6 0 0 1-3-3Z" fill="{LEAF}" {st(.8)}/><path d="M10 9a5 5 0 1 1 5 5a2.6 2.6 0 1 1-2.6-2.6M25 6a3.5 3.5 0 1 1 3.5 3.5M6 19a4 4 0 0 1 6 2M20 17a3 3 0 0 1 5 1" fill="none" {st(.6)}/>'
def clouds():
    return (f'<g transform="translate(8,15) scale(.8)">{CLOUD}</g><g transform="translate(92,15) scale(-.8,.8)">{CLOUD}</g>'
            f'<g transform="translate(8,120) scale(.8,-.8)">{CLOUD}</g><g transform="translate(92,120) scale(-.8,-.8)">{CLOUD}</g>')
def sunrays(cx,cy,r0,r1,r2,n=12):
    o=''
    for i in range(n):
        a=math.radians(i*360/n); b=math.radians(i*360/n+180/n*.6); c=math.radians(i*360/n-180/n*.6); L=r2 if i%2 else r1
        o+=f'<path d="M{cx+r0*math.cos(c):.1f} {cy+r0*math.sin(c):.1f}L{cx+L*math.cos(a):.1f} {cy+L*math.sin(a):.1f}L{cx+r0*math.cos(b):.1f} {cy+r0*math.sin(b):.1f}Z" fill="{CREAM if i%2 else GOLD}" {st(.8)}/>'
    return o
def chain(x,y,n,broken=-1):
    o=''
    for i in range(n):
        if i==broken: continue
        ang=0 if i%2==0 else 90
        o+=f'<ellipse cx="{x+i*7}" cy="{y}" rx="{4.2 if ang==0 else 1.8}" ry="2.6" fill="none" {st(.9)}/>'
    return o

A={}
A['fool']=lambda: bg(0)+circ(74,36,9,GOLD,1)+circ(74,36,13,'none',.5,'stroke-dasharray="1 2.5"')+path('M8 98H56C62 98 66 101 67 106L68 120H8Z',CREAM,1)+path('M14 108q6-3 12 0M34 113q7-3 13 0','none',.6)+line(32,98,46,64,1.3)+circ(48,58,8,CREAM,1)+path('M42 62q6 5 12 0M44 54q4-3 8 0','none',.6)+line(46,66,43,72,.8)+path('M66 94Q84 70 88 54','none',.8,'stroke-dasharray="1.5 3"')+spark(80,86,3)
def suit_row():
    return (circ(26,86,6,CREAM,1)+f'<polygon points="{starpts(26,86,5,4,1.8,10)}" fill="none" {st(.5)}/>'
            +path('M38 80H48C48 87 45 89 43 89C41 89 38 87 38 80Z',CREAM,1)+line(43,89,43,94,1)
            +line(58,76,58,94,1.2)+line(54,84,62,84,1.2)
            +line(74,80,74,94,1.6)+spark(74,78,2.5))
A['magician']=lambda: bg(1)+path(lemn(50,32,20,9),'none',1.1)+line(50,44,50,66,1.8)+spark(50,40,4,GOLD)+circ(50,70,3,CREAM,1)+rect(14,94,72,6,CREAM,1)+suit_row()
A['priestess']=lambda: bg(2)+rect(16,44,12,62,CREAM,1)+rect(13,40,18,5,CREAM,1)+rect(13,104,18,5,CREAM,1)+rect(72,44,12,62,CREAM,1)+rect(69,40,18,5,CREAM,1)+rect(69,104,18,5,CREAM,1)+path('M28 104V74A22 22 0 0 1 72 74V104','none',.9,'stroke-dasharray="2 2"')+crescent(50,40,9,7.5,3,-1.5)+circ(50,64,3.5,GOLD,.8)+rect(41,76,18,14,CREAM,1)+line(50,76,50,90,.8)+line(44,81,48,81,.5)+line(52,81,56,81,.5)
def ring_stars(cx,cy,r,n,sr=2.8):
    return ''.join(spark(cx+r*math.cos(math.radians(i*360/n)),cy+r*math.sin(math.radians(i*360/n)),sr) for i in range(n))
A['empress']=lambda: bg(0)+ring_stars(50,66,31,12,2.6)+circ(50,58,10,CREAM,1.2)+line(50,68,50,92,1.4)+line(42,80,58,80,1.4)
A['emperor']=lambda: bg(1)+path('M34 50L34 34L42 42L50 28L58 42L66 34L66 50Z',GOLD,1)+line(34,50,66,50,1.2)+rect(15,56,12,52,CREAM,1)+rect(73,56,12,52,CREAM,1)+circ(50,82,14,CREAM,1.1)+path('M36 82Q50 90 64 82','none',.7)+line(50,56,50,68,1.4)+line(45,61,55,61,1.4)+line(36,82,64,82,.5)
A['hierophant']=lambda: bg(2)+line(50,26,50,70,1.4)+line(44,34,56,34,1.5)+line(40,43,60,43,1.5)+line(36,52,64,52,1.5)+spark(50,24,3,GOLD)+key(38,72,-38)+key(62,72,38)
A['lovers']=lambda: bg(0)+circ(50,70,40,'none',.5,'stroke-dasharray="1 3"')+path('M50 100C30 84 24 62 36 50C43 43 50 48 50 56C50 48 57 43 64 50C76 62 70 84 50 100Z',ROSE,1.1)+spark(50,30,3.5)
def wheel(cx,cy,r,spokes=8,sw=.9):
    o=circ(cx,cy,r,CREAM,sw+.3)+circ(cx,cy,r*.82,'none',.5)
    for i in range(spokes):
        a=math.radians(i*360/spokes); o+=line(cx+r*.2*math.cos(a),cy+r*.2*math.sin(a),cx+r*.82*math.cos(a),cy+r*.82*math.sin(a),.8)
    return o+circ(cx,cy,r*.2,ROSE,.8)
A['chariot']=lambda: bg(1)+rect(28,30,44,5,CREAM,1)+line(31,35,31,66,1)+line(69,35,69,66,1)+spark(40,42,2.5)+spark(50,42,2.5)+spark(60,42,2.5)+rect(24,66,52,22,CREAM,1.1)+spark(50,77,6,GOLD)+wheel(34,98,11)+wheel(66,98,11)+path('M76 74Q86 70 90 60','none',.8,'stroke-dasharray="1.5 2.5"')+line(50,30,50,20,1)+path('M50 20L60 24L50 28',GOLD,.8)
A['strength']=lambda: bg(2)+path(lemn(50,34,20,9),'none',1.1)+circ(50,78,19,'none',1.3)+circ(50,78,13,'none',.6,'stroke-dasharray="1 2.5"')+''.join(line(50+22*math.cos(math.radians(a)),78+22*math.sin(math.radians(a)),50+28*math.cos(math.radians(a)),78+28*math.sin(math.radians(a)),1) for a in range(0,360,30))+star(50,78,7,4.5,2,CREAM,.8)
A['hermit']=lambda: bg(0)+line(50,24,50,34,1)+path('M40 40L44 34H56L60 40Z',CREAM,1)+rect(40,40,20,34,CREAM,1.1)+f'<polygon points="{starpts(50,57,10,7,2.5)}" fill="{GOLD}" {st(.7)}/>'+path('M38 74H62L58 80H42Z',CREAM,1)+line(76,34,76,108,1.5)+circ(76,32,3,CREAM,1)+path('M8 114L26 94L36 104L54 86L70 104L92 94V120H8Z',CREAM,.9)
A['wheel']=lambda: bg(1)+wheel(50,66,30,8)+''.join(circ(50+36*math.cos(math.radians(a)),66+36*math.sin(math.radians(a)),2.2,CREAM,.7) for a in range(0,360,45))+''.join(cross(50+25*math.cos(math.radians(a+22.5)),66+25*math.sin(math.radians(a+22.5)),1.6) for a in range(0,360,90))
A['justice']=lambda: bg(2)+spark(50,32,4,GOLD)+line(22,50,78,50,1.5)+circ(50,50,3,CREAM,1)+line(50,53,50,102,1.6)+line(43,96,57,96,1.6)+line(22,50,12,74,.8)+line(22,50,32,74,.8)+line(78,50,68,74,.8)+line(78,50,88,74,.8)+path('M10 74Q22 88 34 74Z',CREAM,1)+path('M66 74Q78 88 90 74Z',CREAM,1)
A['hanged']=lambda: bg(0)+rect(16,26,68,6,CREAM,1.1)+line(50,32,50,56,1.2)+path('M36 56H64L50 90Z',CREAM,1.1)+star(50,68,6,4,1.8,GOLD,.7)+circ(50,98,7,'none',.9,'stroke-dasharray="1 2"')+line(24,32,24,44,.9)+line(76,32,76,44,.9)
A['death']=lambda: bg(1)+path('M34 36H66',fill='none',w=1.6)+path('M34 92H66',fill='none',w=1.6)+path('M36 36H64L50 64L64 92H36L50 64Z',CREAM,1.1)+path('M50 64L44 88H56Z',GOLD,.7)+line(50,64,50,70,.6,'stroke-dasharray="1 1.5"')+path('M12 114Q50 90 88 114V122H12Z',GOLD,1)+''.join(line(50+28*math.cos(math.radians(a)),112+14*math.sin(math.radians(a)),50+36*math.cos(math.radians(a)),112+20*math.sin(math.radians(a)),.9) for a in (200,225,250,290,315,340))
A['temperance']=lambda: bg(2)+chalice(30,50)+chalice(70,70)+path('M38 52Q54 34 66 68','none',1,'stroke-dasharray="1.5 2.5"')+spark(52,40,3.5,GOLD)+path('M18 114H82','none',.8)+spark(50,104,3)
A['devil']=lambda: bg(0)+circ(50,62,28,'none',1.1)+circ(50,62,24,'none',.4)+path(pent(50,62,22,90),CREAM,1)+chain(22,100,4)+chain(56,100,4,2)
A['tower']=lambda: bg(1)+path('M38 112V60H33V48H41V54H47V48H53V54H59V48H67V60H62V112Z',CREAM,1.1)+rect(46,64,8,12,GOLD,.8)+rect(46,86,8,12,GOLD,.8)+path('M74 22L60 54H68L54 84',GOLD,1.8)+circ(26,72,2,CREAM,.7)+rect(75,86,4,4,CREAM,.7)+circ(22,94,1.6,CREAM,.7)+rect(80,66,3,3,CREAM,.6)+circ(28,52,1.5,CREAM,.6)
A['moon']=lambda: bg(0)+crescent(44,66,30,24,13,-6,CREAM,1.2)+spark(72,50,4)+spark(66,92,3)+circ(76,70,2.4,CREAM,.8)+path('M12 112q8-6 16 0t16 0t16 0t16 0','none',.9)+path('M12 106q8-6 16 0t16 0t16 0t16 0','none',.5)
A['sun']=lambda: bg(1)+sunrays(50,67,19,35,28)+circ(50,67,17,GOLD,1.1)+circ(50,67,12.5,'none',.5)+circ(50,67,4,CREAM,.7)
def trumpet():
    return (rect(48,24,4,34,CREAM,.9)+path('M50 58L33 84H67Z',CREAM,1.1)+f'<ellipse cx="50" cy="84" rx="17" ry="3" fill="{GOLD}" {st(.9)}/>'
            +path('M52 28H76V46H52Z',CREAM,1)+line(64,30,64,44,1)+line(58,36,70,36,1)
            +path('M36 94Q50 100 64 94','none',.8)+path('M30 102Q50 110 70 102','none',.6)+path('M26 110Q50 120 74 110','none',.5))
A['judgement']=lambda: bg(2)+trumpet()+spark(24,50,3)+spark(80,70,3)
def wreath():
    o=''
    for i in range(24):
        t=math.radians(i*15); x=50+25*math.cos(t); y=67+35*math.sin(t)
        tang=math.degrees(math.atan2(35*math.cos(t),-25*math.sin(t)))
        o+=leaf(x,y,tang+(35 if i%2 else -35),9)
    return o
A['world']=lambda: bg(0)+wreath()+f'<ellipse cx="50" cy="67" rx="25" ry="35" fill="none" {st(.5)} stroke-dasharray="1 2"/>'+star(50,67,13,8,2.5,CREAM,1)+circ(50,67,2,ROSE,.6)+spark(26,38,4)+spark(74,38,4)+spark(26,96,4)+spark(74,96,4)
A['star']=lambda: clouds()+f'<ellipse cx="50" cy="66" rx="36" ry="8" transform="rotate(-24 50 66)" fill="none" {st(.8)} stroke-dasharray="3 2.5"/>'+facets(50,66,34,21,7)+circ(50,66,4,ROSE,.7)+dot(50,66,1.4)+cross(75,36,3)+cross(26,76,3)+spark(76,44,3.6)+dot(66,62)+dot(31,94)+dot(70,92)
def card_svg(key,bg_art):
    outer=rect(2,2,96,146,CREAM,1.4,4)+rect(4.5,4.5,91,141,'none',.5,2.5)
    cart=f'<path d="M38 15Q38 8 44 8H56Q62 8 62 15" fill="{CREAM}" {st(.6)}/>'
    panel=f'<clipPath id="pc"><rect x="8" y="15" width="84" height="105" rx="6"/></clipPath><rect x="8" y="15" width="84" height="105" rx="6" fill="{CARDP}"/><g clip-path="url(#pc)">{bg_art}</g><rect x="8" y="15" width="84" height="105" rx="6" fill="none" {st(1)}/><rect x="11" y="18" width="78" height="99" rx="4" fill="none" {st(.35)}/>'
    banner=f'<path d="M5 126H95L91 134L95 142H5L9 134Z" fill="{ROSE}" {st(.9)}/><path d="M12 128.5H88M12 139.5H88" fill="none" {st(.35)}/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 150" width="100%" height="100%">{outer}{cart}{panel}{banner}</svg>'
def back_svg():
    outer=rect(2,2,96,146,CREAM,1.4,5)+rect(4.5,4.5,91,141,'none',.5,3.5)
    top=f'<rect x="8" y="8" width="84" height="14" fill="{CREAM}" {st(.9)} rx="3"/>'
    art=(f'<clipPath id="pc"><rect x="8" y="22" width="84" height="98" rx="5"/></clipPath><rect x="8" y="22" width="84" height="98" rx="5" fill="{CARDP}" {st(1)}/><g clip-path="url(#pc)">'
         +spark(22,36,3.2)+spark(78,36,3.2)+spark(22,106,3.2)+spark(78,106,3.2)
         +path('M42 71C34 71 30 65 22 66C14 68 14 78 20 79C25 79 26 74 22 74M42 76C36 82 28 84 20 82M58 71C66 71 70 65 78 66C86 68 86 78 80 79C75 79 74 74 78 74M58 76C64 82 72 84 80 82','none',.9)
         +path('M20 66C16 60 22 56 28 58M80 66C84 60 78 56 72 58','none',.7)+star(50,71,25,16,5.5,CREAM,1)+circ(50,71,2.8,ROSE,.6)+'</g>')
    ban=f'<rect x="8" y="126" width="84" height="16" fill="{CARDP}" {st(.9)} rx="3"/>'+line(30,134,42,134,.9)+line(58,134,70,134,.9)+spark(50,134,5)
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 150" width="100%" height="100%">{outer}{top}{art}{ban}</svg>'
ORDER=['fool','magician','priestess','empress','emperor','hierophant','lovers','chariot','strength','hermit','wheel','justice','hanged','death','temperance','devil','tower','star','moon','sun','judgement','world']
# ---- window ----
def corner():
    return (f'<path d="M3 56C3 24 18 8 52 8C70 8 74 26 62 30C52 33 48 21 58 20" fill="none" {st(1.1)}/><path d="M56 3C24 3 8 18 8 52C8 70 26 74 30 62C33 52 21 48 20 58" fill="none" {st(1.1)}/>'
            f'<path d="M12 40C12 22 22 14 40 12" fill="none" {st(.5)}/>{circ(18,18,4.2,ROSE,.7)}{dot(18,18,1.4)}{leaf(26,26,45,16)}{leaf(24,40,70,10)}{leaf(40,24,20,10)}')
FLEUR=f'<g><path d="M-10 0q-6-9-16-3q-6 4 0 8q6 1 7-4M10 0q6-9 16-3q6 4 0 8q-6 1-7-4" fill="none" {st(.8)}/>{spark(0,0,8,ROSE)}</g>'
def lace(w,h):
    m=9;cr=22;nx=round((w-2*cr)/14);ny=round((h-2*cr)/14);sx=(w-2*cr)/nx;sy=(h-2*cr)/ny
    d=f'M{m} {cr}Q{m} {m} {cr} {m}'; e=''
    d+=''.join(f'a{sx/2} {sx/2} 0 0 1 {sx} 0' for _ in range(nx)); d+=f'Q{w-m} {m} {w-m} {cr}'
    d+=''.join(f'a{sy/2} {sy/2} 0 0 1 0 {sy}' for _ in range(ny)); d+=f'Q{w-m} {h-m} {w-cr} {h-m}'
    d+=''.join(f'a{sx/2} {sx/2} 0 0 1 {-sx} 0' for _ in range(nx)); d+=f'Q{m} {h-m} {m} {h-cr}'
    d+=''.join(f'a{sy/2} {sy/2} 0 0 1 0 {-sy}' for _ in range(ny))+'Z'
    for i in range(nx):
        x=cr+sx*(i+.5); e+=f'<ellipse cx="{x:.1f}" cy="{m+1}" rx="2" ry="2.8" fill="none" {st(.45)}/><ellipse cx="{x:.1f}" cy="{h-m-1}" rx="2" ry="2.8" fill="none" {st(.45)}/>'
    for i in range(ny):
        y=cr+sy*(i+.5); e+=f'<ellipse cx="{m+1}" cy="{y:.1f}" rx="2.8" ry="2" fill="none" {st(.45)}/><ellipse cx="{w-m-1}" cy="{y:.1f}" rx="2.8" ry="2" fill="none" {st(.45)}/>'
    return f'<path d="{d}" fill="{PINK}" {st(1.2)}/>{e}'
def window_svg(w,h):
    s=lace(w,h)+f'<rect x="24" y="24" width="{w-48}" height="{h-48}" rx="3" fill="none" {st(1.8)}/><rect x="30" y="30" width="{w-60}" height="{h-60}" rx="2" fill="none" {st(.5)}/>'
    s+=f'<g transform="translate(24,24)">{corner()}</g><g transform="translate({w-24},24) scale(-1,1)">{corner()}</g><g transform="translate(24,{h-24}) scale(1,-1)">{corner()}</g><g transform="translate({w-24},{h-24}) scale(-1,-1)">{corner()}</g>'
    for y in (24,h-24): s+=f'<rect x="{w/2-40}" y="{y-9}" width="80" height="18" fill="{PINK}"/><g transform="translate({w/2},{y})">{FLEUR}</g>'
    for x in (24,w-24): s+=f'<rect x="{x-9}" y="{h/2-26}" width="18" height="52" fill="{PINK}"/><g transform="translate({x},{h/2}) rotate(90)">{FLEUR}</g>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="100%" height="100%">{s}</svg>'
def divider_svg():
    cx=160;y=15
    s=f'<path d="M{cx-120} {y}q15-10 30 0t30 0 M{cx+120} {y}q-15-10-30 0t-30 0" fill="none" {st(.9)}/>{spark(cx,y,8,ROSE)}{dot(cx-124,y,1.6)}{dot(cx+124,y,1.6)}'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 30" width="100%" height="100%">{s}</svg>'
if __name__=='__main__':
    from playwright.sync_api import sync_playwright
    out=sys.argv[1]; os.makedirs(out+'/cards',exist_ok=True)
    jobs=[(f'{out}/cards/card_{i}.png',card_svg(k,A[k]()),352,528) for i,k in enumerate(ORDER)]
    jobs+= [(f'{out}/cards/card_back.png',back_svg(),352,528),(f'{out}/window.png',window_svg(960,760),1920,1520),(f'{out}/divider.png',divider_svg(),640,60)]
    with sync_playwright() as p:
        b=p.chromium.launch(); pg=b.new_page()
        for fn,svg,w,h in jobs:
            pg.set_viewport_size({'width':w,'height':h})
            pg.set_content(f'<html><body style="margin:0;background:transparent;width:{w}px;height:{h}px">{svg}</body></html>')
            pg.screenshot(path=fn,omit_background=True)
        b.close()
    print(len(jobs),'rendered')
