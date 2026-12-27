# flat scenes, no outlines: two or three tones per object
G,D,E,M,W,K,O,L,C='#1CC29F','#0F8A70','#147965','#ACE4D6','#FFFFFF','#373B3F','#EC5600','#FFB27D','#FBE6C6'
S=[('#F0B48A','#DB9468'),('#C98257','#AE6A42'),('#F6C7A2','#E5A57B'),('#8D5535','#74432A')]
HAIR='#2B2626'
def face(x,y,sk,mood='smile',turn=0,s=1):
    a,b=S[sk]
    t=turn*10
    return f'''<g transform="translate({x} {y}) scale({s})">
<path d="M-22 30 H22 V84 Q0 104 -22 84Z" fill="{b}"/>
<ellipse cx="{-50 if turn>=0 else 50}" cy="8" rx="11" ry="14" fill="{a}"/><path d="M{-53 if turn>=0 else 53} 4 q4 4 1 9" stroke="{b}" stroke-width="3" fill="none" stroke-linecap="round"/>
<path d="M-50 -30 Q-50 -66 0 -66 Q50 -66 50 -30 V8 Q50 58 0 60 Q-50 58 -50 8Z" fill="{a}"/>
<circle cx="{-18+t}" cy="0" r="4.6" fill="{HAIR}"/><circle cx="{20+t}" cy="0" r="4.6" fill="{HAIR}"/>
<path d="M{-28+t} -15 q9 -7 18 -2 M{12+t} -17 q9 -5 18 2" stroke="{HAIR}" stroke-width="4.5" fill="none" stroke-linecap="round"/>
<path d="M{2+t} -2 q7 12 -2 14" stroke="{b}" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
'''+(f'<path d="M{-15+t} 25 H{19+t} Q{17+t} 43 {2+t} 43 Q{-13+t} 43 {-15+t} 25Z" fill="{HAIR}"/><path d="M{-12+t} 25 H{16+t} v5 H{-11+t}Z" fill="{W}"/>' if mood=='laugh' else f'<path d="M{-13+t} 28 q15 13 29 -1" stroke="{HAIR}" stroke-width="4.5" fill="none" stroke-linecap="round"/>')+'</g>'
def hand_grip(x,y,r,sk,flip=1,s=1):
    a,b=S[sk]
    return f'''<g transform="translate({x} {y}) rotate({r}) scale({s*flip} {s})"><path d="M-150 -26 L-20 -30 Q14 -34 24 -10 Q34 22 8 34 L-150 30Z" fill="{a}"/><path d="M4 -26 q32 -10 46 4 q6 12 -8 14 l-34 4Z" fill="{a}"/><path d="M8 0 h36 q12 2 8 12 q-3 6 -14 6 h-30Z M6 16 h28 q10 3 6 12 q-3 6 -14 6 h-22Z" fill="{a}"/><path d="M10 1 h28 M8 17 h22" stroke="{b}" stroke-width="3" stroke-linecap="round"/></g>'''
def cup(x,y,c,cd,s=1): return f'<g transform="translate({x} {y}) scale({s})"><path d="M-24 0 H24 L18 64 H-18Z" fill="{c}"/><path d="M6 0 H24 L18 64 H4Z" fill="{cd}"/><rect x="-28" y="-9" width="56" height="12" rx="4" fill="{K}"/><path d="M4 -9 L16 -46" stroke="{O}" stroke-width="6" stroke-linecap="round"/></g>'
def friends():
    o=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 804 760"><defs><clipPath id="c"><rect width="804" height="760"/></clipPath></defs><g clip-path="url(#c)"><rect width="804" height="760" fill="{G}"/>'
    # window light and plants
    o+=f'<path d="M0 0 H804 V250 L0 714Z" fill="#33CDAC"/><path d="M0 0 H560 L0 323Z" fill="#5AD9BE"/>'
    for x,y,r,q in [(20,330,-24,1.5),(58,356,8,1.35),(-12,390,-52,1.2)]: o+=f'<g transform="translate({x} {y}) rotate({r}) scale({q})"><path d="M0 60 Q-34 0 0 -78 Q34 0 0 60Z" fill="{E}"/><path d="M0 60 Q34 0 0 -78Z" fill="{D}"/></g>'
    # friend 2 (middle, back): curly hair
    o+=f'<g transform="translate(404 262)"><path d="M-78 38 Q-118 0 -92 -44 Q-94 -92 -46 -96 Q-10 -128 36 -102 Q86 -98 88 -48 Q116 -4 80 40 Q86 78 48 78 H-50 Q-86 78 -78 38Z" fill="{HAIR}"/></g>'
    o+=f'<path d="M262 620 Q262 384 372 356 Q404 382 436 356 Q548 384 548 620Z" fill="{W}"/><path d="M436 356 Q548 384 548 620 H470 Q486 450 436 356Z" fill="#DDF3ED"/>'
    o+=face(404,274,3,'laugh',0)
    o+=f'<path d="M350 244 Q352 196 404 200 Q458 196 458 246 Q440 214 404 220 Q370 212 350 244Z" fill="{HAIR}"/>'
    # friend 1 (left): long hair, orange shirt
    o+=f'<path d="M92 330 Q84 196 184 196 Q286 198 276 330 Q276 420 296 470 H76 Q98 420 92 330Z" fill="{HAIR}"/>'
    o+=f'<path d="M24 660 Q18 446 140 418 Q184 450 228 418 Q330 440 338 660Z" fill="{O}"/><path d="M228 418 Q330 440 338 660 H264 Q272 510 228 418Z" fill="#C94700"/><path d="M146 418 Q184 462 222 418 L216 402 H152Z" fill="{S[2][1]}"/>'
    o+=face(184,322,2,'smile',.8)
    o+=f'<path d="M128 330 Q118 244 186 236 Q250 238 240 322 Q226 286 196 272 Q156 292 128 330Z" fill="{HAIR}"/>'
    # friend 3 (right): short hair, beard, charcoal shirt
    o+=f'<path d="M474 660 Q470 446 590 414 Q628 446 670 414 Q786 440 790 660Z" fill="{K}"/><path d="M670 414 Q786 440 790 660 H712 Q722 510 670 414Z" fill="#26292C"/><path d="M588 416 L628 462 L672 416 L664 398 H596Z" fill="{M}"/>'
    o+=face(630,312,1,'laugh',-.9)
    o+=f'<path d="M572 306 Q562 226 624 220 Q694 218 688 306 Q682 286 672 272 Q636 282 596 262 Q580 280 572 306Z" fill="{HAIR}"/><path d="M581 318 Q584 372 630 374 Q676 372 679 318 Q668 334 652 332 H604 Q592 332 581 318Z" fill="{HAIR}"/><path d="M606 338 H640 Q638 354 623 354 Q608 354 606 338Z" fill="{W}"/>'
    # table
    o+=f'<path d="M-20 640 Q402 560 824 640 V780 H-20Z" fill="{C}"/><path d="M-20 700 Q402 620 824 700 V780 H-20Z" fill="#EFD2A6"/>'
    # pizza in slices on the table
    o+=f'<ellipse cx="404" cy="676" rx="212" ry="62" fill="{K}"/><ellipse cx="404" cy="666" rx="212" ry="62" fill="#51575D"/>'
    import math
    for a0,a1,dx,dy in [(-85,5,12,-4),(5,95,12,5),(95,185,-10,5),(185,275,-10,-4)]:
        def P(a,r): return 404+dx+math.cos(math.radians(a))*r*3.15, 660+dy+math.sin(math.radians(a))*r*.86
        def w(r,c):
            x,y=P(a0,r);u,v=P(a1,r);return f'<path d="M{404+dx} {660+dy} L{x:.1f} {y:.1f} A{r*3.15:.1f} {r*.86:.1f} 0 0 1 {u:.1f} {v:.1f}Z" fill="{c}"/>'
        o+=w(60,'#E08B4A')+w(52,'#FFD48A')
        for f,rr in [(.28,36),(.72,38),(.5,19)]:
            x,y=P(a0+(a1-a0)*f,rr);o+=f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="17" ry="6" fill="{O}"/>'
    # arms reaching in
    o+=f'<path d="M60 640 Q80 560 150 566 L300 610 L286 650 L150 640Z" fill="#D94F00"/><path d="M292 608 q44 4 58 22 q4 10 -8 10 q-30 0 -58 8Z" fill="{S[2][0]}"/>'
    o+=f'<path d="M760 640 Q740 556 668 566 L520 612 L532 650 L668 640Z" fill="#2B2F32"/><path d="M524 610 q-44 4 -58 22 q-4 10 8 10 q30 0 58 8Z" fill="{S[1][0]}"/>'
    o+=cup(120,640,W,'#DDF3ED',1.3)+cup(702,640,M,'#86D3C0',1.3)
    return o+'</g></svg>'
def pay():
    a,b=S[1];c,d=S[2]
    o='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 804 560">'
    o+=f'<circle cx="402" cy="280" r="236" fill="#fff" opacity=".42"/><circle cx="402" cy="280" r="168" fill="#fff" opacity=".5"/>'
    # open palm from the right, below
    o+=f'<g transform="translate(470 366) rotate(-8)"><path d="M150 -10 H380 V96 H150Z" fill="{E}"/><path d="M150 50 H380 V96 H150Z" fill="#0E5E4F"/><path d="M-150 -6 Q-162 -30 -134 -30 Q-88 -22 -40 -4 Q0 -36 40 -34 Q100 -30 176 0 V78 Q100 96 30 84 Q-30 72 -120 26 Q-146 12 -150 -6Z" fill="{a}"/><path d="M-120 26 Q-30 72 30 84 Q100 96 176 78 V44 Q90 70 20 48 Q-40 28 -120 26Z" fill="{b}"/><path d="M-40 -4 Q-4 10 34 8" stroke="{b}" stroke-width="6" fill="none" stroke-linecap="round"/></g>'
    # notes
    o+=f'<g transform="translate(372 262) rotate(-14)"><g transform="rotate(9) translate(14 20)"><rect x="-150" y="-78" width="300" height="156" rx="16" fill="{E}"/></g><rect x="-150" y="-78" width="300" height="156" rx="16" fill="{G}"/><path d="M40 -78 H134 Q150 -78 150 -62 V62 Q150 78 134 78 H-50Z" fill="#17B08F"/><rect x="-130" y="-58" width="260" height="116" rx="8" fill="none" stroke="{M}" stroke-width="5"/><circle r="38" fill="{M}"/><path d="M12 -14 Q9 -23 -1 -23 Q-14 -23 -14 -12 Q-14 -3 0 -1 Q15 1 15 12 Q15 23 0 23 Q-12 23 -15 13 M0 -31 V-23 M0 23 V31" stroke="{E}" stroke-width="7" fill="none" stroke-linecap="round"/><circle cx="-98" cy="-28" r="9" fill="{M}"/><circle cx="98" cy="28" r="9" fill="{M}"/></g>'
    # giving hand from the left, above
    o+=f'<g transform="translate(236 252) rotate(14)"><path d="M-330 -62 H-120 V52 H-330Z" fill="{O}"/><path d="M-330 4 H-120 V52 H-330Z" fill="#C94700"/><path d="M-140 -48 Q-60 -72 0 -58 Q60 -46 92 -22 Q104 -8 90 0 Q70 4 30 -14 L18 -2 Q30 18 14 34 Q-40 56 -140 40Z" fill="{c}"/><path d="M-140 40 Q-40 56 14 34 Q22 24 22 14 Q-40 30 -140 8Z" fill="{d}"/><path d="M30 -14 Q8 -24 -14 -20" stroke="{d}" stroke-width="6" fill="none" stroke-linecap="round"/></g>'
    # spark marks
    o+=f'<g stroke="{O}" stroke-width="12" stroke-linecap="round"><path d="M560 118 L578 86 M606 152 L640 134 M514 100 L516 64"/></g>'
    return o+'</svg>'
open('/tmp/ic/friends.svg','w').write(friends());open('/tmp/ic/pay.svg','w').write(pay())
