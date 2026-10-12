s = open('gui9c.py').read()
def rep(o, n, cnt=1):
    global s
    assert s.count(o) == cnt, (o[:60], s.count(o)); s = s.replace(o, n)
rep("""        chcells = []
        if top:""", """        chcells = []; first = {}
        if top:""")
rep("""            chcells = c.execute(""", """            ids3 = ','.join(str(int(x[0]) + d) for x in top for d in (-1, 0, 1))
            first = dict(c.execute('select cast(f_hz/25000 as int), min(t_unix) from obs8 where run_id=? and t_unix<=? and cast(f_hz/25000 as int) in (%s) group by 1' % ids3, (run, b)).fetchall())
            chcells = c.execute(""")
rep("""'channels': [{'f': x[3] / 1e6, 'n': x[1], 'max': x[2], 'trk': x[4], 'bin': int(x[0])} for x in top]""",
    """'channels': [{'f': x[3] / 1e6, 'n': x[1], 'max': x[2], 'trk': x[4], 'bin': int(x[0]), 'new': min(first.get(int(x[0]) + d, 1e18) for d in (-1, 0, 1)) >= a and a > t0 + 120} for x in top]""")
rep("html,body{height:100%;margin:0;background:var(--bg);color:var(--txt);font:11px", "html,body{height:100%;margin:0;background:var(--bg);color:var(--txt);font:13px")
rep("#main{display:grid;grid-template-columns:1fr 360px;", "#main{display:grid;grid-template-columns:1fr 420px;")
rep("#strip{height:46px}#ev{color:var(--al);height:14px}", "#strip{height:54px}#evr{display:flex;justify-content:space-between;min-height:20px}#ev{color:var(--al)}#hov{color:var(--ph)}\n#wf{cursor:crosshair}#xh{position:absolute;top:0;bottom:0;width:1px;background:rgba(109,255,156,.35);display:none;pointer-events:none}")
rep('<div id="ev"></div>', '<div id="evr"><span id="ev"></span><span id="hov"></span></div>')
rep('<div class="pn"><canvas id="wf"></canvas></div></div>', '<div class="pn"><canvas id="wf"></canvas><div id="xh"></div></div></div>')
rep("const FONT='11px \"DejaVu Sans Mono\",\"Liberation Mono\",\"Ubuntu Mono\",monospace';",
    "const FS=Math.max(10,Math.min(22,+(new URLSearchParams(location.search).get('fs')||13))),CW=.602*FS,LM=Math.ceil(5*CW)+12;\nconst FONT=FS+'px \"DejaVu Sans Mono\",\"Liberation Mono\",\"Ubuntu Mono\",monospace';document.body.style.fontSize=FS+'px';let WFG=null;")
rep("L=44,R=14,T=16,B=4,pw=W-L-R,ph=H-T-B,lo=d.meta.lo/1e6,hi=d.meta.hi/1e6,nc=d.ncols,cw=pw/nc;\n grat(g,L,T,pw,ph,10,5);for(let i=0;i<=5;i++)txt(g,String(50-10*i),L-6,T+ph*i/5+4,C.txt,'right');\n txt(g,'dB over slice baseline',L,11,C.txt);txt(g,'dim = peak hold '+fmt(d.win)+'   bright = newest '+Math.round(d.win*.1)+' s',L+pw,11,C.txt,'right');",
    "L=LM,R=14,T=FS+8,B=4,pw=W-L-R,ph=H-T-B,lo=d.meta.lo/1e6,hi=d.meta.hi/1e6,nc=d.ncols,cw=pw/nc;\n grat(g,L,T,pw,ph,10,5);for(let i=0;i<=5;i++)txt(g,String(50-10*i),L-6,T+ph*i/5+FS*.35,C.txt,'right');\n txt(g,'dB over slice baseline',L,FS,C.txt);txt(g,'dim = peak hold '+fmt(d.win)+'   bright = newest '+Math.round(d.win*.1)+' s',L+pw,FS,C.txt,'right');")
rep("L=44,R=14,T=4,B=16,pw=W-L-R,ph=H-T-B,lo=d.meta.lo/1e6,hi=d.meta.hi/1e6,nc=d.ncols,nr=d.nr,cw=pw/nc,rh=ph/nr;\n g.fillStyle='#07100b';g.fillRect(L,T,pw,ph);\n for(const e of d.cells){const r=Math.min(e[0],nr-1),c=e[1];if(c<0||c>=nc||r<0)continue;g.fillStyle=",
    "L=LM,R=14,T=4,B=FS+9,pw=W-L-R,ph=H-T-B,lo=d.meta.lo/1e6,hi=d.meta.hi/1e6,nc=d.ncols,nr=d.nr,cw=pw/nc,rh=ph/nr,map=new Map();\n g.fillStyle='#07100b';g.fillRect(L,T,pw,ph);\n for(const e of d.cells){const r=Math.min(e[0],nr-1),c=e[1];if(c<0||c>=nc||r<0)continue;map.set(r*65536+c,e[2]);g.fillStyle=")
rep("for(let i=0;i<=10;i++)txt(g,(lo+(hi-lo)*i/10).toFixed(1),L+pw*i/10,H-3,C.txt,'center');\n for(let i=0;i<=4;i++)txt(g,fmt(d.end-d.win*i/4),L-6,T+ph*i/4+(i?0:8)+3,C.txt,'right');",
    "for(let i=0;i<=10;i++)txt(g,(lo+(hi-lo)*i/10).toFixed(1),i===10?W-2:L+pw*i/10,H-4,C.txt,i===10?'right':'center');\n for(let i=0;i<=4;i++)txt(g,fmt(d.end-d.win*i/4),L-6,T+ph*i/4+(i?0:FS*.7)+FS*.3,C.txt,'right');\n WFG={L,T,pw,ph,lo,hi,nc,nr,end:d.end,win:d.win,map};")
rep("txt(g,'BB',x-6,a+10,C.al,'right')", "txt(g,'BB',x-6,a+FS,C.al,'right')")
rep("L=50,R=6,T=16,B=4,pw=W-L-R,ph=H-T-B,n=d.nslices", "L=Math.ceil(5*CW)+10,R=6,T=FS+8,B=4,pw=W-L-R,ph=H-T-B,n=d.nslices")
rep("txt(g,'SCHEDULER TAPE   dim = visit  bright = hit',L,11,C.txt)", "txt(g,'SCHEDULER TAPE   dim = visit  bright = hit',4,FS,C.txt)")
rep("txt(g,(lo+.9+1.6*k).toFixed(1),L-6,y+4,C.txt,'right')", "txt(g,(lo+.9+1.6*k).toFixed(1),L-6,y+FS*.35,C.txt,'right')")
rep("L=150,R=6,T=16,B=4,pw=W-L-R,ph=H-T-B,nr=d.nr,cw=pw/nr,n=Math.max(10,d.channels.length),rh=Math.min(20,ph/n);\n txt(g,'CHANNEL LOG   MHz   max dB   hits',4,11,C.txt);",
    "L=Math.ceil(4+22*CW)+6,R=6,T=FS+8,B=4,pw=W-L-R,ph=H-T-B,nr=d.nr,cw=pw/nr,n=Math.max(10,d.channels.length),rh=Math.min(FS+9,ph/n);\n txt(g,'CHANNEL LOG   MHz  dB  hits',4,FS,C.txt);")
rep("txt(g,c.f.toFixed(3)+'  '+c.max.toFixed(0).padStart(3)+'  '+String(c.n).padStart(5),4,y+rh*.7,C.ph);",
    "txt(g,c.f.toFixed(3)+' '+c.max.toFixed(0).padStart(3)+' '+String(c.n).padStart(5),4,y+rh*.72,C.ph);if(c.new)txt(g,'NEW',4+18*CW,y+rh*.72,C.al);")
rep("L=44,R=14,T=12,B=2,pw=W-L-R,ph=H-T-B,nm=", "L=LM,R=14,T=FS+3,B=2,pw=W-L-R,ph=H-T-B,nm=")
rep("L,9,C.txt);\n const x0", "L,FS-2,C.txt);\n const x0")
rep("(e.clientX-r.left-44)/(r.width-58)", "(e.clientX-r.left-LM)/(r.width-LM-14)")
rep("function render(d){", """function wfloc(e){const G=WFG;if(!G)return null;const r=$('wf').getBoundingClientRect(),x=e.clientX-r.left,y=e.clientY-r.top;if(x<G.L||x>G.L+G.pw||y<G.T||y>G.T+G.ph)return null;
 const c=Math.floor((x-G.L)/G.pw*G.nc),rr=G.nr-1-Math.floor((y-G.T)/G.ph*G.nr);let ex=null;for(let k=-1;k<=1;k++){const v=G.map.get(rr*65536+c+k);if(v!==undefined&&(ex===null||v>ex))ex=v}
 return{x,f:G.lo+(x-G.L)/G.pw*(G.hi-G.lo),t:G.end-(y-G.T)/G.ph*G.win,ex}}
$('wf').addEventListener('mousemove',e=>{const p=wfloc(e);if(!p){$('hov').textContent='';$('xh').style.display='none';return}
 $('hov').textContent=p.f.toFixed(3)+' MHz   '+fmt(p.t)+(p.ex===null?'':'   '+p.ex.toFixed(0)+' dB')+'   click = copy MHz';$('xh').style.left=p.x+'px';$('xh').style.display='block'});
$('wf').addEventListener('mouseleave',()=>{$('hov').textContent='';$('xh').style.display='none'});
$('wf').addEventListener('click',e=>{const p=wfloc(e);if(!p)return;const f=p.f.toFixed(3);if(navigator.clipboard)navigator.clipboard.writeText(f).then(()=>{$('hov').textContent='copied '+f+' MHz'},()=>{$('hov').textContent=f+' MHz (copy blocked by the browser)'})});
function render(d){""")
open('gui9d.py', 'w').write(s)
