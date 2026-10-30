#!/usr/bin/env python3
"""Independent NumPy reference for one-active-channel Bayesian sensing.
This is a mathematical diagnostic, NOT the MATLAB IQ/CFAR experiment.
No evaluation truth enters any policy. Uses pre-generated paired observations.
"""
import argparse, csv
from pathlib import Path
import numpy as np

def transition(n=8, p_move=.72):
    T=np.eye(n)*(1-p_move)
    for i in range(n): T[i,(i+1)%n]+=p_move
    return T

def predict(b, T): return b@T

def update(b,ch,y,pd,pfa):
    L=np.full(b.size,pfa if y else 1-pfa)
    L[ch]=pd if y else 1-pd
    b=b*L
    return b/b.sum()

def simulate(seed,nslots=120,mode='ring'):
    rng=np.random.default_rng(seed)
    n=8; true=np.zeros(nslots,dtype=int);true[0]=rng.integers(n)
    for s in range(1,nslots):
        if mode=='ring': true[s]=(true[s-1]+(rng.random()<.72))%n
        elif mode=='iid': true[s]=rng.integers(n)
        elif mode=='static': true[s]=true[s-1]
    # Same prospective outcome for every policy at each slot and channel.
    obs=(rng.random((nslots,n))<.08)
    obs[np.arange(nslots),true]=rng.random(nslots)<1.0
    return true,obs

def run_policy(seed,variant,truth,obs,mode='ring'):
    rng=np.random.default_rng(seed+1234567)
    n=obs.shape[1];b=np.full(n,1/n)
    if variant in ('oracle','oracle_eps','oracle_wrongobs'):
        T=transition(n) if mode=='ring' else (np.eye(n) if mode=='static' else np.ones((n,n))/n)
    elif variant=='structured60': T=transition(n,.60)
    else: T=np.ones((n,n))/n
    if variant=='ring_grid':
        grid=np.array([.05,.2,.35,.5,.65,.8,.95])
        gridT=np.array([transition(n,x) for x in grid]);gridB=np.ones((len(grid),n))/n
        gridW=np.ones(len(grid))/len(grid)
    pd,pfa=(.70,.01) if variant in ('legacy','oracle_wrongobs') else (.999,.082)
    nsel=0;nhit=0;false=0; correct_pred=[]
    rr=0
    for s in range(len(truth)):
        if s:
            if variant=='ring_grid':
                gridB=np.einsum('ki,kij->kj',gridB,gridT)
            else: b=predict(b,T)
        if variant=='ring_grid': b=gridW@gridB
        if variant=='roundrobin': ch=s%n
        elif variant=='random': ch=rng.integers(n)
        elif variant in ('oracle_eps',) and rng.random()<.10: ch=rng.integers(n)
        elif variant=='ring_grid' and rng.random()<.05: ch=rng.integers(n)
        else: ch=np.argmax(b)
        y=bool(obs[s,ch]); active=ch==truth[s]
        nsel+=active;nhit+=active and y;false+=(not active) and y
        if variant=='ring_grid':
            L=np.full(n,pfa if y else 1-pfa);L[ch]=pd if y else 1-pd
            z=(gridB*L).sum(1);gridB=gridB*L/z[:,None]
            gridW=gridW*z;gridW=gridW/gridW.sum()
        elif variant not in ('roundrobin','random'):
            b=update(b,ch,y,pd,pfa)
    return np.array([nsel,nhit,false],float)/len(truth)

def checks():
    n=8
    u=np.ones(n)/n
    rng=np.random.default_rng(500)
    for _ in range(1000):
        b=rng.dirichlet(np.ones(n));e=rng.uniform(0,.999)
        assert np.argmax(b)==np.argmax((1-e)*b+e*u), 'uniform blending changed argmax'
    for p in [.01,.28,.72,.98]:
        T=transition(n,p)
        assert np.allclose(T.sum(1),1)
        for _ in range(50):
            b=rng.dirichlet(np.ones(n));c=rng.integers(n);y=rng.random()<.5
            assert abs(update(b,c,y,.93,.07).sum()-1)<1e-13
    # Exact enumeration for one-step observation posterior.
    b=np.array([.2,.3,.5]);ch=1;pd=.91;pfa=.06
    posterior=np.array([b[i]*(pd if i==ch else pfa) for i in range(3)])
    posterior/=posterior.sum()
    assert np.allclose(update(b,ch,True,pd,pfa),posterior)
    return True

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--seeds',type=int,default=200)
    ap.add_argument('--slots',type=int,default=120)
    ap.add_argument('--out',default='')
    args=ap.parse_args(); checks()
    variants=['roundrobin','random','legacy','calibrated_uniform','structured60','ring_grid','oracle_wrongobs','oracle','oracle_eps']
    rows=[]
    for mode in ['ring','iid','static']:
        for i in range(args.seeds):
            sd=900000+i;truth,obs=simulate(sd,args.slots,mode)
            for v in variants:
                selection,hit,false=run_policy(sd,v,truth,obs,mode)
                rows.append(dict(mode=mode,seed=sd,variant=v,selection=selection,hit=hit,false=false))
    for mode in ['ring','iid','static']:
        print('\n',mode,'independent abstract sensing runs:',args.seeds, 'x', args.slots)
        for v in variants:
            a=np.array([[r['hit'],r['false']] for r in rows if r['mode']==mode and r['variant']==v]);
            mu=a.mean(0);ci=1.96*a.std(0,ddof=1)/np.sqrt(args.seeds)
            print(f'  {v:19} hit={mu[0]*100:6.2f}% ± {ci[0]*100:5.2f}pp  false={mu[1]*100:5.2f}%')
    if args.out:
        with open(args.out,'w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
    print('\nPASS: 1000 exploration-order invariants, stochastic matrices, Bayes updates')
if __name__=='__main__':main()
