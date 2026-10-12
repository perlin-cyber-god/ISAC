s = open('gui9b.py').read()
def rep(old, new):
    global s
    assert s.count(old) == 1, old[:50]
    s = s.replace(old, new)
rep("import sqlite3, json, sys\n", "import sqlite3, json, sys, time\n")
rep("'rule': [N_EV, S_EV, WEAK]}", "'rule': [N_EV, S_EV, WEAK], 'age': time.time() - tmax}")
rep("$('mode').textContent=(live?'LIVE':'REPLAY');$('mode').className='badge '+(live?'live':'rep');",
    "const fresh=d.age>-5&&d.age<15;$('mode').textContent=!live?'REPLAY':(fresh?'LIVE':'FINISHED RUN: no scanner is writing');$('mode').className='badge '+((live&&fresh)?'live':'rep');")
rep("+' s of '+d.elapsed.toFixed(0)+' s';", "+' s of '+d.elapsed.toFixed(0)+' s | last visit '+(d.age<3600?d.age.toFixed(0)+' s':(d.age/3600).toFixed(1)+' h')+' ago';")
rep("g.fillText(f+'',(f-lo)/(hi-lo)*W-8,H-2)", "g.fillText(f+'',Math.max(0,(f-lo)/(hi-lo)*W-8),H-2)")
open('gui9b.py', 'w').write(s)
