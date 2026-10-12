import sqlite3, sys, statistics as st
db = sys.argv[1] if len(sys.argv) > 1 else 'rfsi8e.db'
c = sqlite3.connect(db)
t0 = c.execute('select min(t_unix) from visits where run_id=1').fetchone()[0]
obs = c.execute('select t_unix-?, k, f_hz/1e6, excess_db, width_khz, tags, track_id from obs8 where run_id=1 order by t_unix', (t0,)).fetchall()
def pct(v, p):
    v = sorted(v); return v[min(len(v)-1, int(p/100*len(v)))] if v else float('nan')
# 1. hits per minute -> event window
pm = [0]*60
for o in obs: pm[min(59, int(o[0]//60))] += 1
base = st.median(pm)
ev = [i for i, n in enumerate(pm) if n > 5*max(base, 1)]
print('hits per minute:', pm); print('median', base, '| event minutes:', ev)
if not ev: sys.exit('no event minutes found')
a, b = ev[0]*60, (ev[-1]+1)*60
# 2. 10 s bins around the event
print('\n10 s bins (t s: obs / distinct slices / distinct 5 kHz bins):')
for s in range(max(0, int(a)-60), min(3600, int(b)+60), 10):
    w = [o for o in obs if s <= o[0] < s+10]
    print(f'{s:5d}: {len(w):4d} / {len({o[1] for o in w}):2d} / {len({round(o[2]*200) for o in w}):4d}')
E = [o for o in obs if a <= o[0] < b]
print(f'\nevent window {a:.0f}-{b:.0f} s: {len(E)} obs, outside window {len(obs)-len(E)} obs')
# 3. where: slices, 100 kHz bins, strength, width, tags
print('obs per slice k:', sorted({k: sum(1 for o in E if o[1]==k) for k in {o[1] for o in E}}.items()))
h = {}
for o in E: h[round(o[2], 1)] = h.get(round(o[2], 1), 0)+1
print('top 100 kHz bins (MHz: obs):', sorted(h.items(), key=lambda x: -x[1])[:15])
for name, i in (('excess dB', 3), ('width kHz', 4)):
    v = [o[i] for o in E]; print(f'{name}: p10 {pct(v,10):.1f} median {pct(v,50):.1f} p90 {pct(v,90):.1f} max {max(v):.1f}')
tg = {}
for o in E: tg[o[5]] = tg.get(o[5], 0)+1
print('tags:', tg)
# 4. per visit load and timing
ve = c.execute('select count(*), avg(n_events), max(n_events), avg(rms), avg(dur_ms) from visits v where run_id=1 and t_unix-? between ? and ?', (t0, a, b)).fetchone()
vo = c.execute('select count(*), avg(n_events), max(n_events), avg(rms), avg(dur_ms) from visits v where run_id=1 and (t_unix-? < ? or t_unix-? >= ?)', (t0, a, t0, b)).fetchone()
print('visits inside  (n, mean ev, max ev, mean rms, mean dur ms):', [round(x, 3) for x in ve])
print('visits outside (n, mean ev, max ev, mean rms, mean dur ms):', [round(x, 3) for x in vo])
# 5. first 12 obs of the event, in time order (sweeping interferer shows a steady f(t))
print('\nfirst obs: t s | slice | MHz | dB | kHz | tags')
for o in E[:12]: print(f'{o[0]:7.1f} {o[1]:3d} {o[2]:9.3f} {o[3]:5.1f} {o[4]:6.1f} {o[5]}')
